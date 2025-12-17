import 'package:flutter/material.dart';
import 'package:mi_spotify_app/models/audio_device.dart';
import 'package:mi_spotify_app/services/music_player_service.dart';
import 'package:provider/provider.dart';

/// Un widget que muestra una lista de dispositivos de audio disponibles en un
/// `ModalBottomSheet`.
///
/// Utiliza [MusicPlayerService] para obtener la lista de dispositivos y para
/// manejar la transferencia de la reproducción cuando un usuario selecciona un dispositivo.
class DeviceListBottomSheet extends StatefulWidget {
  /// Crea una instancia de [DeviceListBottomSheet].
  const DeviceListBottomSheet({super.key});

  @override
  State<DeviceListBottomSheet> createState() => _DeviceListBottomSheetState();
}

class _DeviceListBottomSheetState extends State<DeviceListBottomSheet> {
  @override
  void initState() {
    super.initState();
    // Inicia la búsqueda de dispositivos tan pronto como el widget se muestra.
    // Usamos addPostFrameCallback para asegurarnos de que el context está disponible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MusicPlayerService>(context, listen: false)
          .fetchAvailableDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Usamos Consumer para escuchar los cambios en MusicPlayerService
    return Consumer<MusicPlayerService>(
      builder: (context, musicPlayerService, child) {
        final devices = musicPlayerService.devices;
        final isFetching = musicPlayerService.isFetchingDevices;

        return Container(
          padding: const EdgeInsets.all(16.0),
          // Usamos SingleChildScrollView para evitar que el contenido se desborde
          // y para asegurar que la vista se actualice correctamente.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Conectar a un dispositivo',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                // La lista de dispositivos se construye dinámicamente.
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(), // El scroll lo maneja el SingleChildScrollView
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    return ListTile(
                      leading: Icon(_getDeviceIcon(device.type)),
                      title: Text(
                        device.name,
                        style: TextStyle(
                          color: device.isActive ? Colors.green : null,
                          fontWeight: device.isActive
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(device.type),
                      onTap: () {
                        if (!device.isActive) {
                          musicPlayerService.transferPlayback(device.id);
                        }
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
                // El indicador de progreso se muestra al final de la lista mientras busca.
                if (isFetching)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                // Mensaje si no se encuentran dispositivos después de la búsqueda.
                if (!isFetching && devices.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Center(child: Text('No se encontraron dispositivos.')),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Devuelve un [IconData] apropiado para el tipo de dispositivo dado.
  IconData _getDeviceIcon(String deviceType) {
    switch (deviceType.toLowerCase()) {
      case 'smartphone':
        return Icons.smartphone;
      case 'speaker':
        return Icons.speaker;
      case 'tv':
        return Icons.tv;
      case 'computer':
        return Icons.laptop;
      default:
        return Icons.device_unknown;
    }
  }
}
