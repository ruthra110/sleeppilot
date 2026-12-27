import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/voice_assistant_service.dart';

class AccessibilityProvider extends ChangeNotifier {
  static const String _textScaleKey = 'a11y_text_scale';
  static const String _highContrastKey = 'a11y_high_contrast';
  static const String _voiceEnabledKey = 'a11y_voice_enabled';
  static const String _speechRateKey = 'a11y_speech_rate';

  double _textScale = 1.05; // Slightly larger default for senior readability
  bool _highContrast = false;
  bool _voiceEnabled = true;
  double _speechRate = 0.45;

  double get textScale => _textScale;
  bool get highContrast => _highContrast;
  bool get voiceEnabled => _voiceEnabled;
  double get speechRate => _speechRate;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _textScale = prefs.getDouble(_textScaleKey) ?? 1.05;
    _highContrast = prefs.getBool(_highContrastKey) ?? false;
    _voiceEnabled = prefs.getBool(_voiceEnabledKey) ?? true;
    _speechRate = prefs.getDouble(_speechRateKey) ?? 0.45;
    notifyListeners();
  }

  Future<void> setTextScale(double value) async {
    _textScale = value.clamp(0.95, 1.45);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_textScaleKey, _textScale);
    notifyListeners();
  }

  Future<void> setHighContrast(bool value) async {
    _highContrast = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_highContrastKey, value);
    notifyListeners();
  }

  Future<void> setVoiceEnabled(bool value) async {
    _voiceEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_voiceEnabledKey, value);
    if (!value) {
      await VoiceAssistantService.instance.stop();
    }
    notifyListeners();
  }

  Future<void> setSpeechRate(double value) async {
    _speechRate = value.clamp(0.25, 0.75);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_speechRateKey, _speechRate);
    notifyListeners();
  }

  Future<void> speak(String text) async {
    if (!_voiceEnabled) return;
    await VoiceAssistantService.instance.speak(text, rate: _speechRate);
  }
}
