import 'package:flutter/material.dart';
import '../services/device_discovery_service.dart';

class DeviceScannerPage extends StatefulWidget {
  @override
  State<DeviceScannerPage> createState() => _DeviceScannerPageState();
}

class _DeviceScannerPageState extends State<DeviceScannerPage> {
  final service = DeviceDiscoveryService();
  List<NetworkDevice> devices = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    scan();
  }

  void scan() async {
    setState(() => loading = true);

    final result = await service.scanAll();

    setState(() {
      devices = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Dispositivos de Audio en la Red")),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: devices.length,
              itemBuilder: (_, i) {
                final d = devices[i];
                return ListTile(
                  title: Text(d.name),
                  subtitle: Text(
                    "${d.type} - ${d.bestAddress ?? 'sin dirección'}",
                  ),
                  leading: Icon(
                    d.type == "mDNS" ? Icons.wifi : Icons.surround_sound,
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: scan,
        child: Icon(Icons.refresh),
      ),
    );
  }
}
