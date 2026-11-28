import 'package:apple_game/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/leaderboard_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../models/game_mode.dart';
import '../../models/score_record.dart';
import '../arcade_button.dart';

class LeaderboardDialog extends StatefulWidget {
  const LeaderboardDialog({
    super.key,
    required this.leaderboard,
    required this.audio,
    required this.haptics,
    this.initialMode = GameMode.classic,
  });

  final LeaderboardService leaderboard;
  final AudioService audio;
  final HapticService haptics;
  final GameMode initialMode;

  @override
  State<LeaderboardDialog> createState() => _LeaderboardDialogState();
}

class _LeaderboardDialogState extends State<LeaderboardDialog> {
  int _selectedTab = 0; // 0 = Local, 1 = Game Center
  late GameMode _localModeFilter;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _localModeFilter = widget.initialMode == GameMode.ranked
        ? GameMode.ranked
        : GameMode.classic;
    widget.leaderboard.refreshGameCenterStatus();
  }

  Future<void> _openGameCenter(GameMode mode) async {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    final l10n = AppLocalizations.of(context)!;

    final opened =
        await widget.leaderboard.showGameCenterLeaderboard(mode: mode);
    if (!mounted) return;
    if (!opened) {
      setState(() {
        _statusMessage = l10n.gameCenterUnavailable;
      });
    } else {
      setState(() => _statusMessage = null);
    }
  }

  Future<void> _signInGameCenter() async {
    widget.audio.playButton();
    widget.haptics.onButtonTap();
    final l10n = AppLocalizations.of(context)!;
    final next =
        await widget.leaderboard.authenticateGameCenter(interactive: true);
    if (!mounted) return;
    setState(() {
      if (next.authenticated) {
        _statusMessage = null;
      } else if (next.entitlementMissing) {
        _statusMessage = l10n.gameCenterUnavailable;
      } else if (next.error != null && next.error!.isNotEmpty) {
        _statusMessage = '${l10n.gameCenterUnavailable}\n(${next.error})';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenH = MediaQuery.sizeOf(context).height;

    return AnimatedBuilder(
      animation: widget.leaderboard,
      builder: (context, _) {
        final records = _localModeFilter == GameMode.ranked
            ? widget.leaderboard.rankedRecords
            : widget.leaderboard.classicRecords;
        final gcStatus = widget.leaderboard.gameCenterStatus;

        final screenW = MediaQuery.sizeOf(context).width;
        return Dialog(
          insetPadding: EdgeInsets.symmetric(
            horizontal: screenW < 420 ? 14 : 24,
            vertical: 14,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 540,
              maxHeight: screenH * 0.88,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header + Tab Pills
                  Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.sunnyYellowShadow,
                        size: 24,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.ranking,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _TabPill(
                                  label: l10n.localRankingTab,
                                  selected: _selectedTab == 0,
                                  onTap: () {
                                    widget.audio.playButton();
                                    setState(() => _selectedTab = 0);
                                  },
                                ),
                                const SizedBox(width: 6),
                                _TabPill(
                                  label: l10n.gameCenterTab,
                                  selected: _selectedTab == 1,
                                  onTap: () {
                                    widget.audio.playButton();
                                    setState(() => _selectedTab = 1);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          widget.audio.playButton();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const Divider(height: 12, color: AppColors.cardBorder),

                  // Body
                  Flexible(
                    child: _selectedTab == 0
                        ? _buildLocalTab(l10n, records)
                        : _buildGameCenterTab(l10n, gcStatus),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLocalTab(AppLocalizations l10n, List<ScoreRecord> records) {
    final isRanked = _localModeFilter == GameMode.ranked;
    final dateFmt = DateFormat('MM/dd HH:mm');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Classic vs Ranked sub-filter
        Row(
          children: [
            _ModeSubChip(
              label: l10n.classicTab,
              selected: !isRanked,
              activeColor: AppColors.primaryGreen,
              onTap: () {
                widget.audio.playButton();
                setState(() => _localModeFilter = GameMode.classic);
              },
            ),
            const SizedBox(width: 8),
            _ModeSubChip(
              label: l10n.rankedTab,
              selected: isRanked,
              activeColor: AppColors.coralRed,
              onTap: () {
                widget.audio.playButton();
                setState(() => _localModeFilter = GameMode.ranked);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (records.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.sports_score_rounded,
                  size: 38,
                  color: AppColors.boardBorder,
                ),
                const SizedBox(height: 8),
                Text(
                  isRanked ? l10n.noRankedScoresYet : l10n.noScoresYet,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          )
        else
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: records.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final rec = records[index];
                final rank = index + 1;
                final medalColor = rank == 1
                    ? const Color(0xFFFFC107)
                    : (rank == 2
                        ? const Color(0xFFAAB4BE)
                        : (rank == 3
                            ? const Color(0xFFCD7F32)
                            : AppColors.meadowAccent));

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: rank == 1 ? const Color(0xFFFFFAEB) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: rank == 1
                          ? AppColors.sunnyYellow
                          : AppColors.cardBorder,
                      width: rank == 1 ? 2 : 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: medalColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$rank',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              color:
                                  rank <= 3 ? Colors.white : AppColors.textDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isRanked
                            ? l10n.secondsUnit(
                                rec.remainingSeconds.toStringAsFixed(2),
                              )
                            : l10n.scoreUnit(rec.score),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: isRanked
                              ? AppColors.primaryGreenShadow
                              : AppColors.coralRed,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (rec.maxCombo >= 2)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                AppColors.berryPurple.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${l10n.maxCombo} x${rec.maxCombo}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.berryPurpleShadow,
                            ),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        dateFmt.format(rec.playedAt),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildGameCenterTab(
    AppLocalizations l10n,
    GameCenterStatus gcStatus,
  ) {
    if (!widget.leaderboard.isIos) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.public_rounded,
                size: 42,
                color: AppColors.skyBlue,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.gameCenterIosOnly,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder, width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(
                    gcStatus.authenticated
                        ? Icons.verified_rounded
                        : Icons.sports_esports_rounded,
                    color: gcStatus.authenticated
                        ? AppColors.primaryGreen
                        : AppColors.skyBlue,
                    size: 30,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      gcStatus.authenticated
                          ? l10n.gameCenterSignedIn(
                              gcStatus.displayName ?? 'Player',
                            )
                          : l10n.gameCenterNotSignedIn,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (gcStatus.authenticated)
              Row(
                children: [
                  Expanded(
                    child: ArcadeButton(
                      onPressed: () => _openGameCenter(GameMode.classic),
                      color: AppColors.primaryGreen,
                      shadowColor: AppColors.primaryGreenShadow,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 11,
                      ),
                      child: Center(
                        child: Text(
                          l10n.openClassicLeaderboard,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ArcadeButton(
                      onPressed: () => _openGameCenter(GameMode.ranked),
                      color: AppColors.coralRed,
                      shadowColor: AppColors.coralRedShadow,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 11,
                      ),
                      child: Center(
                        child: Text(
                          l10n.openRankedLeaderboard,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              ArcadeButton(
                onPressed: _signInGameCenter,
                color: AppColors.skyBlue,
                shadowColor: AppColors.skyBlueShadow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.login_rounded, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      l10n.gameCenterSignIn,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
              ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _statusMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.coralRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : AppColors.meadowLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.primaryGreenShadow
                : AppColors.cardBorder,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

class _ModeSubChip extends StatelessWidget {
  const _ModeSubChip({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? activeColor : AppColors.cardBorder,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
