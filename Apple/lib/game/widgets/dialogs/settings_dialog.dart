import 'package:apple_game/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/theme/app_theme.dart';
import '../arcade_button.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({
    super.key,
    required this.settings,
    required this.audio,
    required this.haptics,
  });

  final SettingsService settings;
  final AudioService audio;
  final HapticService haptics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.settings_rounded,
                        color: AppColors.skyBlue,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.settings,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          audio.playButton();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const Divider(height: 16, color: AppColors.cardBorder),

                  _ToggleRow(
                    icon: Icons.volume_up_rounded,
                    iconColor: AppColors.primaryGreen,
                    title: l10n.soundEffects,
                    value: settings.soundEnabled,
                    onChanged: (v) async {
                      await settings.setSoundEnabled(v);
                      if (v) audio.playButton();
                      haptics.onButtonTap();
                    },
                  ),
                  const SizedBox(height: 8),
                  _ToggleRow(
                    icon: Icons.vibration_rounded,
                    iconColor: AppColors.coralRed,
                    title: l10n.hapticFeedback,
                    value: settings.hapticsEnabled,
                    onChanged: (v) async {
                      await settings.setHapticsEnabled(v);
                      audio.playButton();
                      if (v) haptics.onButtonTap();
                    },
                  ),
                  const SizedBox(height: 8),
                  _ToggleRow(
                    icon: Icons.calculate_rounded,
                    iconColor: AppColors.sunnyYellowShadow,
                    title: l10n.showDragSum,
                    subtitle: l10n.showDragSumDesc,
                    value: settings.showDragSum,
                    onChanged: (v) async {
                      await settings.setShowDragSum(v);
                      audio.playButton();
                      haptics.onButtonTap();
                    },
                  ),
                  const SizedBox(height: 12),

                  // Language selector
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.translate_rounded,
                          color: AppColors.berryPurple,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.language,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _LanguageChip(
                                    label: l10n.languageSystem,
                                    selected: settings.localeCode == null,
                                    onTap: () {
                                      audio.playButton();
                                      haptics.onButtonTap();
                                      settings.setLocaleCode(null);
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  _LanguageChip(
                                    label: l10n.languageKo,
                                    selected: settings.localeCode == 'ko',
                                    onTap: () {
                                      audio.playButton();
                                      haptics.onButtonTap();
                                      settings.setLocaleCode('ko');
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  _LanguageChip(
                                    label: l10n.languageEn,
                                    selected: settings.localeCode == 'en',
                                    onTap: () {
                                      audio.playButton();
                                      haptics.onButtonTap();
                                      settings.setLocaleCode('en');
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: 160,
                    child: ArcadeButton(
                      onPressed: () {
                        audio.playButton();
                        Navigator.of(context).pop();
                      },
                      color: AppColors.primaryGreen,
                      shadowColor: AppColors.primaryGreenShadow,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                        child: Text(
                          l10n.close,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.primaryGreen,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.berryPurple : AppColors.meadowLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.berryPurpleShadow : AppColors.cardBorder,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
