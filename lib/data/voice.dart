import 'package:flutter_tts/flutter_tts.dart';

/// The coach's voice during a session: short, calm, offline.
class Voice {
  Voice._();

  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;

  static Future<void> _prepare() async {
    if (_ready) return;
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.46);
    await _tts.setVolume(0.9);
    await _tts.setPitch(1.0);
    _ready = true;
  }

  static Future<void> say(String line) async {
    await _prepare();
    await _tts.stop();
    await _tts.speak(line);
  }

  static Future<void> ready() => say('Ready. Let us go.');

  static Future<void> rest() => say('Rest. Breathe.');

  static Future<void> move(String name) => say('Now. $name.');

  static Future<void> done() => say('Session done. Well kept.');

  static Future<void> stop() async {
    await _tts.stop();
  }
}
