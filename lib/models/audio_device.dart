/// Representa un dispositivo de salida de audio.
class AudioDevice {
  /// Un identificador único para el dispositivo.
  final String id;

  /// El nombre del dispositivo visible para el usuario.
  final String name;

  /// El tipo de dispositivo (p. ej., 'Speaker', 'Smartphone').
  final String type;

  /// Si este dispositivo es la salida activa actualmente.
  final bool isActive;

  /// Crea una instancia de [AudioDevice].
  AudioDevice({
    required this.id,
    required this.name,
    required this.type,
    this.isActive = false,
  });
}
