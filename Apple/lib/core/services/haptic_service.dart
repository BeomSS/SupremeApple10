import 'package:flutter/services.dart';

import 'settings_service.dart';

/// Centralized haptic feedback wrapper honoring user settings.
class HapticService {
  HapticService(this._settings);

  final SettingsService _settings;

  void onSelectTick() {
    if (!_settings.hapticsEnabled) return;
    HapticFeedback.selectionClick();
  }

  void onButtonTap() {
    if (!_settings.hapticsEnabled) return;
    HapticFeedback.lightImpact();
  }

  void onClearSuccess({required int applesCleared, required int combo}) {
    if (!_settings.hapticsEnabled) return;
    if (applesCleared >= 4 || combo >= 5) {
      HapticFeedback.heavyImpact();
    } else if (applesCleared >= 3 || combo >= 3) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void onClearFail() {
    if (!_settings.hapticsEnabled) return;
    HapticFeedback.vibrate();
  }

  void onGameOver() {
    if (!_settings.hapticsEnabled) return;
    HapticFeedback.heavyImpact();
  }
}
