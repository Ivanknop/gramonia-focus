import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// La música de fondo.
abstract interface class Musica {
  Future<void> sonar();
  Future<void> callar();
  void cerrar();
}

/// Un solo tema, en bucle y suave.
///
/// No pide el "foco de audio" de Android: así nunca corta la música de otra
/// app (si ya suena otra, Gramonia no arranca la suya; ver Controlador).
class MusicaApp implements Musica {
  static const tema = 'assets/musica/path_through_the_ferns.ogg';
  static const volumen = 0.35;

  AudioPlayer? _player;
  var _sonando = false;

  @override
  Future<void> sonar() async {
    if (_sonando) return;
    _sonando = true;
    try {
      var p = _player;
      if (p == null) {
        p = _player = AudioPlayer(
          handleInterruptions: false,
          handleAudioSessionActivation: false,
        );
        await p.setAsset(tema);
        await p.setLoopMode(LoopMode.one);
        await p.setVolume(volumen);
      }
      // play() recién termina al parar: no se espera.
      if (_sonando) unawaited(p.play());
    } catch (_) {
      // Sin música, la app anda igual.
      _sonando = false;
    }
  }

  @override
  Future<void> callar() async {
    _sonando = false;
    try {
      await _player?.pause();
    } catch (_) {}
  }

  @override
  void cerrar() => _player?.dispose();
}

/// Para los tests.
class MusicaFalsa implements Musica {
  var suena = false;

  @override
  Future<void> sonar() async => suena = true;

  @override
  Future<void> callar() async => suena = false;

  @override
  void cerrar() {}
}
