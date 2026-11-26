import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user preferences (sound, haptics, drag sum indicator, locale).
class SettingsService extends ChangeNotifier {
  static const String _keySound = 'settings_sound_enabled';
  static const String _keyHaptics = 'settings_haptics_enabled';
  static const String _keyShowDragSum = 'settings_show_drag_sum';
  static const String _keyLocale = 'settings_locale_code';

  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _showDragSum = true;
  String? _localeCode; // null = follow system, 'ko', 'en'

  bool get soundEnabled => _soundEnabled;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get showDragSum => _showDragSum;
  String? get localeCode => _localeCode;

  Locale? get locale => _localeCode == null ? null : Locale(_localeCode!);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool(_keySound) ?? true;
    _hapticsEnabled = prefs.getBool(_keyHaptics) ?? true;
    _showDragSum = prefs.getBool(_keyShowDragSum) ?? true;
    _localeCode = prefs.getString(_keyLocale);
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    if (_soundEnabled == enabled) return;
    _soundEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, enabled);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    if (_hapticsEnabled == enabled) return;
    _hapticsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHaptics, enabled);
  }

  Future<void> setShowDragSum(bool enabled) async {
    if (_showDragSum == enabled) return;
    _showDragSum = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyShowDragSum, enabled);
  }

  Future<void> setLocaleCode(String? code) async {
    if (_localeCode == code) return;
    _localeCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_keyLocale);
    } else {
      await prefs.setString(_keyLocale, code);
    }
  }
}
