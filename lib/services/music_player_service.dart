import 'package:flutter/foundation.dart';
import 'package:mi_spotify_app/models/audio_device.dart';

/// Un servicio que gestiona la reproducción de música y los dispositivos de audio disponibles.
///
/// Esta clase utiliza el patrón [ChangeNotifier] para notificar a los listeners de los cambios,
/// como cuando se actualiza la lista de dispositivos disponibles o cuando cambia el
/// dispositivo activo.
class MusicPlayerService extends ChangeNotifier {
  List<AudioDevice> _devices = [];
  AudioDevice? _activeDevice;
  bool _isFetchingDevices = false;

  /// La lista de dispositivos de audio disponibles.
  List<AudioDevice> get devices => _devices;

  /// El dispositivo de audio actualmente activo.
  AudioDevice? get activeDevice => _activeDevice;

  /// Verdadero si el servicio está buscando activamente nuevos dispositivos.
  bool get isFetchingDevices => _isFetchingDevices;

  /// Inicializa el servicio y busca la lista inicial de dispositivos disponibles.
  MusicPlayerService() {
    // Cargar los dispositivos disponibles al iniciar el servicio
    fetchAvailableDevices();
  }

  /// Obtiene la lista de dispositivos de audio disponibles de forma progresiva.
  ///
  /// Este método simula la obtención de dispositivos desde una fuente remota como la API de Spotify.
  /// Los dispositivos se añaden a la lista a medida que se descubren para mejorar la UX.
  Future<void> fetchAvailableDevices() async {
    if (_isFetchingDevices) return;

    _isFetchingDevices = true;
    _devices.clear();
    _activeDevice = null;
    notifyListeners();

    // Simulación de una lista de dispositivos que se van encontrando.
    final allDevices = [
      AudioDevice(
        id: '1',
        name: 'Teléfono',
        type: 'Smartphone',
        isActive: true,
      ),
      AudioDevice(id: '2', name: 'Google Home', type: 'Speaker'),
      AudioDevice(id: '3', name: 'TV Sala', type: 'TV'),
      AudioDevice(id: '4', name: 'Laptop', type: 'Computer'),
    ];

    // Itera sobre los dispositivos y los añade uno por uno con un pequeño retardo.
    for (final device in allDevices) {
      // El retardo se ha reducido drásticamente para una búsqueda casi instantánea.
      // En una implementación real, este tiempo dependerá de la respuesta de la red.
      await Future.delayed(const Duration(milliseconds: 100));
      _devices.add(device);
      if (device.isActive) {
        _activeDevice = device;
      }
      notifyListeners();
    }

    _isFetchingDevices = false;
    notifyListeners();
  }

  /// Transfiere la reproducción a un dispositivo de audio diferente.
  ///
  /// [deviceId] es el identificador único del dispositivo al que se cambiará.
  /// Este método simula una solicitud para transferir la reproducción y actualiza el
  /// estado del dispositivo activo.
  Future<void> transferPlayback(String deviceId) async {
    // Aquí iría la lógica para transferir la reproducción al dispositivo seleccionado.
    // Esto implicaría una llamada a la API o SDK correspondiente.
    print('Transfiriendo reproducción al dispositivo $deviceId...');

    // Simulación de la transferencia
    final newActiveDevice = _devices.firstWhere((d) => d.id == deviceId);
    _devices = _devices.map((device) {
      final bool isActive = device.id == deviceId;
      return AudioDevice(
        id: device.id,
        name: device.name,
        type: device.type,
        isActive: isActive,
      );
    }).toList();
    _activeDevice = newActiveDevice;

    print('Reproducción transferida a ${newActiveDevice.name}');

    notifyListeners();
  }
}
