import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceAssistantService {
  VoiceAssistantService._();
  static final VoiceAssistantService instance = VoiceAssistantService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(0.45);
      _initialized = true;
    } catch (e) {
      debugPrint('VoiceAssistant init error: $e');
    }
  }

  Future<void> speak(String text, {double rate = 0.45}) async {
    try {
      await _ensureInit();
      await _tts.stop();
      await _tts.setSpeechRate(rate.clamp(0.25, 0.85));
      await _tts.speak(text);
    } catch (e) {
      debugPrint('VoiceAssistant speak error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('VoiceAssistant stop error: $e');
    }
  }
}
