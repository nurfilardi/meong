import 'package:audioplayers/audioplayers.dart';

/// Efek suara sambutan.
enum Sfx { open, pop, swipe, success }

/// Semua suara Meong + mute. Jika aset atau plugin tidak tersedia, diam saja.
class SfxPlayer {
  SfxPlayer({bool muted = false}) : _muted = muted;

  final Map<Sfx, AudioPlayer> _players = <Sfx, AudioPlayer>{};
  bool _muted;
  bool _disposed = false;

  bool get muted => _muted;

  void setMuted(bool value) {
    _muted = value;
  }

  Future<void> play(Sfx sound) async {
    if (_muted || _disposed) return;
    try {
      final player = _players.putIfAbsent(sound, () => AudioPlayer());
      await player.play(AssetSource('sfx/${sound.name}.mp3'));
    } catch (_) {
      // Aset belum ada atau audio tidak tersedia: jangan crash.
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    final players = _players.values.toList(growable: false);
    _players.clear();
    for (final player in players) {
      try {
        await player.dispose();
      } catch (_) {
        // Abaikan error saat menutup audio.
      }
    }
  }
}
