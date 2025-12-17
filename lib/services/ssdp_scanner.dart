import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:xml/xml.dart';

class SsdpDevice {
  final String usn;
  final String location;
  final String server;
  final String st;

  // AGREGADO: nombre real del dispositivo
  String? friendlyName;
  String? modelName;
  String? manufacturer;

  SsdpDevice({
    required this.usn,
    required this.location,
    required this.server,
    required this.st,
    this.friendlyName,
    this.modelName,
    this.manufacturer,
  });

  @override
  String toString() {
    return friendlyName != null
        ? "$friendlyName ($modelName)"
        : "$usn - $location";
  }
}

class SsdpScanner {
  static const String _ssdpAddress = "239.255.255.250";
  static const int _ssdpPort = 1900;

  final Duration timeout;

  SsdpScanner({this.timeout = const Duration(seconds: 4)});

  Future<List<SsdpDevice>> discover() async {
    final devices = <SsdpDevice>[];

    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);

    socket.broadcastEnabled = true;

    final String searchRequest = [
      'M-SEARCH * HTTP/1.1',
      'HOST: $_ssdpAddress:$_ssdpPort',
      'MAN: "ssdp:discover"',
      'MX: 3',
      'ST: ssdp:all',
      '',
      '',
    ].join('\r\n');

    socket.send(
      utf8.encode(searchRequest),
      InternetAddress(_ssdpAddress),
      _ssdpPort,
    );

    final completer = Completer<List<SsdpDevice>>();

    socket.listen((event) async {
      if (event == RawSocketEvent.read) {
        final datagram = socket.receive();
        if (datagram == null) return;

        final data = utf8.decode(datagram.data);

        final device = _parseResponse(data);

        if (device != null && !devices.any((d) => d.usn == device.usn)) {
          devices.add(device);

          // 🔥 EXTRA: Obtener Friendly Name desde DESCRIPTION.XML
          await _fetchDeviceDetails(device);
        }
      }
    });

    Future.delayed(timeout, () {
      socket.close();
      completer.complete(devices);
    });

    return completer.future;
  }

  SsdpDevice? _parseResponse(String response) {
    final lines = response.split("\r\n");

    String? usn;
    String? location;
    String? server;
    String? st;

    for (final line in lines) {
      final l = line.toLowerCase();

      if (l.startsWith("usn:")) usn = line.substring(4).trim();
      if (l.startsWith("location:")) location = line.substring(9).trim();
      if (l.startsWith("server:")) server = line.substring(7).trim();
      if (l.startsWith("st:")) st = line.substring(3).trim();
    }

    if (usn == null || location == null || server == null || st == null) {
      return null;
    }

    return SsdpDevice(usn: usn, location: location, server: server, st: st);
  }

  // -----------------------------------------------------
  // 🔥 NUEVO: Leer device_description.xml y extraer NOMBRE
  // -----------------------------------------------------
  Future<void> _fetchDeviceDetails(SsdpDevice device) async {
    try {
      final uri = Uri.parse(device.location);
      final client = HttpClient();
      final request = await client.getUrl(uri);
      final response = await request.close();

      final xmlString = await response.transform(utf8.decoder).join();
      final xmlDoc = XmlDocument.parse(xmlString);

      final friendly = xmlDoc.findAllElements('friendlyName').first.text;
      final model = xmlDoc.findAllElements('modelName').first.text;
      final manufacturer = xmlDoc.findAllElements('manufacturer').first.text;

      device.friendlyName = friendly;
      device.modelName = model;
      device.manufacturer = manufacturer;
    } catch (e) {
      print("Error leyendo description.xml: $e");
    }
  }
}
