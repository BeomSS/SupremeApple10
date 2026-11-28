import 'package:apple_game/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../arcade_button.dart';

class HowToPlayDialog extends StatelessWidget {
  const HowToPlayDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final screenW = MediaQuery.sizeOf(context).width;
    final useSingleColumn = screenW < 500;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: useSingleColumn ? 16 : 24,
        vertical: 16,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.help_outline_rounded,
                    color: AppColors.primaryGreenShadow,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.howToPlay,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (useSingleColumn) ...[
                _RuleCard(
                  icon: Icons.crop_free_rounded,
                  color: AppColors.skyBlue,
                  title: l10n.howToRule1Title,
                  body: l10n.howToRule1Body,
                ),
                const SizedBox(height: 8),
                _RuleCard(
                  icon: Icons.looks_one_rounded,
                  color: AppColors.coralRed,
                  title: l10n.howToRule2Title,
                  body: l10n.howToRule2Body,
                ),
                const SizedBox(height: 8),
                _RuleCard(
                  icon: Icons.grid_view_rounded,
                  color: AppColors.primaryGreen,
                  title: l10n.howToRule3Title,
                  body: l10n.howToRule3Body,
                ),
                const SizedBox(height: 8),
                _RuleCard(
                  icon: Icons.auto_awesome_rounded,
                  color: AppColors.berryPurple,
                  title: l10n.howToRule4Title,
                  body: l10n.howToRule4Body,
                ),
              ] else ...[
                // 2x2 landscape cards
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _RuleCard(
                        icon: Icons.crop_free_rounded,
                        color: AppColors.skyBlue,
                        title: l10n.howToRule1Title,
                        body: l10n.howToRule1Body,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RuleCard(
                        icon: Icons.looks_one_rounded,
                        color: AppColors.coralRed,
                        title: l10n.howToRule2Title,
                        body: l10n.howToRule2Body,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _RuleCard(
                        icon: Icons.grid_view_rounded,
                        color: AppColors.primaryGreen,
                        title: l10n.howToRule3Title,
                        body: l10n.howToRule3Body,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RuleCard(
                        icon: Icons.auto_awesome_rounded,
                        color: AppColors.berryPurple,
                        title: l10n.howToRule4Title,
                        body: l10n.howToRule4Body,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: 160,
                child: ArcadeButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: AppColors.primaryGreen,
                  shadowColor: AppColors.primaryGreenShadow,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Center(
                    child: Text(
                      l10n.ok,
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
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
