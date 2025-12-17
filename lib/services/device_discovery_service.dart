import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:multicast_dns/multicast_dns.dart';

class NetworkDevice {
  final String name; // Nombre amigable
  final String type; // mDNS, SSDP, Spotify Connect, etc.

  final String? hostname; // Nombre DNS / mDNS (ej: Sonos-Living.local)
  final String? ipv4; // 192.168.1.50
  final String? ipv6; // fe80::xxxx

  bool isActive;

  NetworkDevice({
    required this.name,
    required this.type,
    this.hostname,
    this.ipv4,
    this.ipv6,
    this.isActive = false,
  });
}

class DeviceDiscoveryService {
  final MDnsClient _mdns = MDnsClient();

  // ============================================================
  // 1) mDNS DISCOVERY
  // ============================================================
  Future<List<NetworkDevice>> _discoverMdns() async {
    final devices = <NetworkDevice>[];

    await _mdns.start();

    const services = [
      "_spotify-connect._tcp",
      "_googlecast._tcp",
      "_airplay._tcp",
      "_raop._tcp",
    ];

    for (final service in services) {
      await for (final PtrResourceRecord ptr in _mdns.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer(service),
      )) {
        await for (final SrvResourceRecord srv
            in _mdns.lookup<SrvResourceRecord>(
              ResourceRecordQuery.service(ptr.domainName),
            )) {
          String? ipv4;
          String? ipv6;
          String? friendlyName;

          // IPv4
          await for (final ip in _mdns.lookup<IPAddressResourceRecord>(
            ResourceRecordQuery.addressIPv4(srv.target),
          )) {
            ipv4 = ip.address.address;
          }

          // IPv6
          await for (final ip in _mdns.lookup<IPAddressResourceRecord>(
            ResourceRecordQuery.addressIPv6(srv.target),
          )) {
            ipv6 = ip.address.address;
          }

          // TXT (muy importante)
          await for (final TxtResourceRecord txt
              in _mdns.lookup<TxtResourceRecord>(
                ResourceRecordQuery.text(ptr.domainName),
              )) {
            final entries = txt.text.split(';');

            for (final entry in entries) {
              final e = entry.trim();
              if (e.startsWith('fn=')) {
                friendlyName = e.substring(3);
              }
            }
          }

          final hostname = srv.target;

          if (!devices.any((d) => d.hostname == hostname)) {
            devices.add(
              NetworkDevice(
                name:
                    friendlyName ?? ptr.domainName.split('.').first, // fallback
                type: "mDNS",
                hostname: hostname,
                ipv4: ipv4,
                ipv6: ipv6,
              ),
            );
          }
        }
      }
    }

    _mdns.stop();
    return devices;
  }

  // ============================================================
  // 2) SSDP/UPnP DISCOVERY
  // ============================================================
  static const String _ssdpAddress = "239.255.255.250";
  static const int _ssdpPort = 1900;

  Future<List<NetworkDevice>> _discoverSsdp() async {
    final devices = <NetworkDevice>[];

    final RawDatagramSocket socket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      0,
    );

    socket.broadcastEnabled = true;

    const String msg = '''
      M-SEARCH * HTTP/1.1
      HOST: 239.255.255.250:1900
      MAN: "ssdp:discover"
      MX: 3
      ST: ssdp:all

      ''';

    socket.send(utf8.encode(msg), InternetAddress(_ssdpAddress), _ssdpPort);

    final completer = Completer<List<NetworkDevice>>();

    socket.listen((event) {
      if (event != RawSocketEvent.read) return;

      final datagram = socket.receive();
      if (datagram == null) return;

      final response = utf8.decode(datagram.data);
      final parsed = _parseSsdpResponse(response, datagram.address);

      if (parsed == null) return;

      final alreadyExists = devices.any(
        (d) =>
            (parsed.ipv4 != null && d.ipv4 == parsed.ipv4) ||
            (parsed.ipv6 != null && d.ipv6 == parsed.ipv6) ||
            (parsed.hostname != null && d.hostname == parsed.hostname),
      );

      if (!alreadyExists) {
        devices.add(parsed);
      }
    });

    Future.delayed(const Duration(seconds: 4), () async {
      socket.close();
      final enriched = await _resolveFriendlyNames(devices);
      completer.complete(enriched);
    });

    return completer.future;
  }

  NetworkDevice? _parseSsdpResponse(
    String response,
    InternetAddress sourceAddress,
  ) {
    final lines = response.split("\r\n");

    String? usn;
    String? location;

    for (final line in lines) {
      final lower = line.toLowerCase().trim();

      if (lower.startsWith("usn:")) {
        usn = line.substring(4).trim();
      } else if (lower.startsWith("location:")) {
        location = line.substring(9).trim();
      }
    }

    return NetworkDevice(
      name: usn ?? "Unknown UPnP Device",
      type: "SSDP/UPnP",
      hostname: Uri.tryParse(location ?? "")?.host,
      ipv4: sourceAddress.type == InternetAddressType.IPv4
          ? sourceAddress.address
          : null,
      ipv6: sourceAddress.type == InternetAddressType.IPv6
          ? sourceAddress.address
          : null,
      isActive: false,
    );
  }

  Future<List<NetworkDevice>> _resolveFriendlyNames(
    List<NetworkDevice> list,
  ) async {
    final enriched = <NetworkDevice>[];

    for (final d in list) {
      // SSDP solo puede resolver friendlyName si tenemos hostname o IPv4
      final host = d.hostname ?? d.ipv4;

      if (host == null) {
        enriched.add(d);
        continue;
      }

      // URL estándar UPnP
      final uri = Uri.tryParse("http://$host:80/description.xml");

      if (uri == null) {
        enriched.add(d);
        continue;
      }

      try {
        final client = HttpClient();
        client.connectionTimeout = const Duration(seconds: 2);

        final request = await client.getUrl(uri);
        final response = await request.close();

        if (response.statusCode != 200) {
          enriched.add(d);
          continue;
        }

        final body = await response.transform(utf8.decoder).join();

        final friendlyName =
            _extractTag(body, "friendlyName") ??
            _extractTag(body, "modelName") ??
            d.name;

        enriched.add(
          NetworkDevice(
            name: friendlyName,
            type: d.type, // 👈 no forzamos "SSDP/UPnP"
            hostname: d.hostname,
            ipv4: d.ipv4,
            ipv6: d.ipv6,
            isActive: d.isActive,
          ),
        );
      } catch (_) {
        // Si falla, devolvemos el device original
        enriched.add(d);
      }
    }

    return enriched;
  }

  String? _extractTag(String xml, String tag) {
    final exp = RegExp("<$tag>(.*?)</$tag>", caseSensitive: false);
    final match = exp.firstMatch(xml);
    return match?.group(1);
  }

  // ============================================================
  // 3) SCAN COMBINADO (mDNS + SSDP)
  // ============================================================
  Future<List<NetworkDevice>> scanAll() async {
    final mdns = await _discoverMdns();
    final ssdp = await _discoverSsdp();

    return [...mdns, ...ssdp];
  }

  /// Inicia la reproducción de una pista en un dispositivo de red.
  ///
  /// En una implementación real, este método contendría la lógica para
  /// conectarse al dispositivo (usando su `address` y `type`) y enviarle
  /// la URL del stream de audio para la `trackUri`.
  ///
  /// **Nota:** Obtener la URL del stream de audio de una `trackUri` de Spotify
  /// no es soportado oficialmente por las APIs públicas de Spotify.
  /// Esta implementación es una simulación.
  ///
  /// Devuelve `true` si la reproducción se inició con éxito, `false` en caso contrario.
  Future<bool> playOnDevice(
    String deviceAddress,
    String deviceType,
    String trackUri,
  ) async {
    print(
      "Conectando a $deviceType en $deviceAddress para reproducir $trackUri...",
    );

    // --- SIMULACIÓN DE LÓGICA DE REPRODUCCIÓN ---
    // 1. Obtener URL de stream (simulado)
    // 2. Usar una librería (ej. upnp, chromecast) para enviar la URL al dispositivo.

    await Future.delayed(
      const Duration(seconds: 1),
    ); // Simula la conexión y el envío.

    // Simula un posible fallo.
    if (deviceAddress.contains('error')) {
      print("Fallo al conectar con el dispositivo.");
      return false;
    }

    print("Comando de reproducción enviado a $deviceAddress con éxito.");
    return true;
  }
}

extension NetworkDeviceAddress on NetworkDevice {
  String? get bestAddress => hostname ?? ipv4 ?? ipv6;
}
