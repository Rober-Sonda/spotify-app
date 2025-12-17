import 'package:flutter/material.dart';
import '../services/ssdp_scanner.dart';

class SsdpPage extends StatefulWidget {
  @override
  _SsdpPageState createState() => _SsdpPageState();
}

class _SsdpPageState extends State<SsdpPage> {
  final scanner = SsdpScanner();
  List<SsdpDevice> devices = [];

  @override
  void initState() {
    super.initState();
    search();
  }

  void search() async {
    final result = await scanner.discover();
    setState(() => devices = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Dispositivos UPnP / SSDP")),
      body: ListView.builder(
        itemCount: devices.length,
        itemBuilder: (_, i) {
          final d = devices[i];
          return ListTile(title: Text(d.usn), subtitle: Text(d.location));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: search,
        child: Icon(Icons.refresh),
      ),
    );
  }
}
