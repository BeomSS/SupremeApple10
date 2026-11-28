import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:apple_game/l10n/app_localizations.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_theme.dart';
import '../logic/game_controller.dart';
import '../models/apple_cell.dart';
import '../models/game_effects.dart';
import '../models/game_mode.dart';
import 'apple_painter.dart';
import 'arcade_button.dart';

/// Interactive 17x10 Apple Game board with smooth drag-rectangle selection,
/// 60-120fps CustomPainter rendering, flying apple physics, sparkles, and combo banners.
class AppleBoard extends StatefulWidget {
  const AppleBoard({
    super.key,
    required this.controller,
    required this.showDragSum,
  });

  final GameController controller;
  final bool showDragSum;

  @override
  State<AppleBoard> createState() => _AppleBoardState();
}

class _AppleBoardState extends State<AppleBoard>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final math.Random _rng = math.Random();

  Offset? _dragStart;
  Offset? _dragCurrent;

  // Board geometry cached from LayoutBuilder
  double _cellSize = 36.0;
  Offset _gridOrigin = Offset.zero;
  Size _boardSize = Size.zero;

  // Visual effects
  final List<FlyingAppleEffect> _flyingApples = [];
  final List<SparkleParticle> _sparkles = [];
  final List<FloatingBannerEffect> _banners = [];

  int _lastSeenClearRevision = 0;
  int _nextEffectId = 1;
  int _nowMs = 0;

  @override
  void initState() {
    super.initState();
    _nowMs = DateTime.now().millisecondsSinceEpoch;
    _ticker = createTicker(_onTick);
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppleBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _lastSeenClearRevision = widget.controller.clearEventRevision;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _ticker.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final ctrl = widget.controller;
    if (ctrl.isPaused && (_dragStart != null || _dragCurrent != null)) {
      _dragStart = null;
      _dragCurrent = null;
    }
    if (ctrl.clearEventRevision != _lastSeenClearRevision) {
      _lastSeenClearRevision = ctrl.clearEventRevision;
      final event = ctrl.lastClearEvent;
      if (event != null) {
        _spawnClearEffects(event);
      }
    }
    _ensureTickerState();
    if (mounted) {
      setState(() {});
    }
  }

  void _ensureTickerState() {
    final needsAnimation = _flyingApples.isNotEmpty ||
        _sparkles.isNotEmpty ||
        _banners.isNotEmpty ||
        widget.controller.activeHint != null ||
        widget.controller.invalidShakeKeys.isNotEmpty;

    if (needsAnimation && !_ticker.isActive) {
      _nowMs = DateTime.now().millisecondsSinceEpoch;
      _ticker.start();
    } else if (!needsAnimation && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    _nowMs = DateTime.now().millisecondsSinceEpoch;
    _flyingApples.removeWhere(
      (e) => _nowMs - e.createdAtMs >= FlyingAppleEffect.durationMs,
    );
    _sparkles.removeWhere(
      (e) => _nowMs - e.createdAtMs >= SparkleParticle.durationMs,
    );
    _banners.removeWhere(
      (e) => _nowMs - e.createdAtMs >= FloatingBannerEffect.durationMs,
    );

    _ensureTickerState();
    if (mounted) {
      setState(() {});
    }
  }

  void _spawnClearEffects(ClearEvent event) {
    if (!mounted) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    _nowMs = now;
    final l10n = AppLocalizations.of(context);

    var sumX = 0.0;
    var minY = double.infinity;

    const sparklePalette = [
      AppColors.sunnyYellow,
      AppColors.primaryGreen,
      AppColors.coralRed,
      Colors.white,
      AppColors.skyBlue,
    ];

    for (final cell in event.cells) {
      final center = _cellCenter(cell.row, cell.col);
      sumX += center.dx;
      if (center.dy < minY) minY = center.dy;

      // Launch flying apple with cheerful arc
      final vx = (_rng.nextDouble() - 0.5) * _cellSize * 5.2;
      final vy = -_cellSize * (4.5 + _rng.nextDouble() * 3.0);
      final spin = (_rng.nextDouble() - 0.5) * 9.0;

      _flyingApples.add(
        FlyingAppleEffect(
          id: _nextEffectId++,
          value: cell.value,
          startPos: center,
          velocity: Offset(vx, vy),
          angularVelocity: spin,
          cellSize: _cellSize,
          createdAtMs: now,
        ),
      );

      // Burst sparkles around each cleared apple
      final particleCount = event.combo >= 3 ? 6 : 4;
      for (var i = 0; i < particleCount; i++) {
        final angle = (math.pi * 2 * i / particleCount) + _rng.nextDouble() * 0.6;
        final speed = _cellSize * (1.8 + _rng.nextDouble() * 2.6);
        _sparkles.add(
          SparkleParticle(
            startPos: center,
            velocity: Offset(math.cos(angle) * speed, math.sin(angle) * speed),
            color: sparklePalette[_rng.nextInt(sparklePalette.length)],
            size: _cellSize * (0.14 + _rng.nextDouble() * 0.12),
            createdAtMs: now,
            isStar: i.isEven,
          ),
        );
      }
    }

    // Center floating banner
    final cx = (sumX / event.cells.length)
        .clamp(
          _cellSize * 2.2,
          math.max(_cellSize * 2.2, _boardSize.width - _cellSize * 2.2),
        )
        .toDouble();
    final cy = (minY - _cellSize * 0.35)
        .clamp(
          _cellSize * 1.1,
          math.max(_cellSize * 1.1, _boardSize.height - _cellSize * 1.1),
        )
        .toDouble();

    final bonusText = event.bonusSeconds > 0
        ? event.bonusSeconds.toStringAsFixed(1)
        : null;
    final bonusLabel = bonusText != null
        ? (l10n?.bonusSecondsText(bonusText) ?? '+${bonusText}s')
        : null;
    final primary = bonusLabel ?? '+${event.applesCleared}';
    String? secondary;
    Color accent = bonusLabel != null
        ? AppColors.sunnyYellowShadow
        : AppColors.primaryGreen;
    var isBig = event.bonusSeconds >= 1.3;

    if (event.combo >= 2) {
      secondary = l10n?.comboBanner(event.combo) ?? '${event.combo} COMBO!';
      accent = event.combo >= 5
          ? AppColors.coralRed
          : (event.combo >= 3
              ? AppColors.berryPurple
              : AppColors.sunnyYellowShadow);
      isBig = event.combo >= 3;
    } else if (event.applesCleared >= 3) {
      secondary = l10n?.multiAppleBanner(event.applesCleared) ??
          '${event.applesCleared}x APPLE!';
      accent = AppColors.skyBlue;
      isBig = event.applesCleared >= 4;
    }

    _banners.add(
      FloatingBannerEffect(
        id: _nextEffectId++,
        position: Offset(cx, cy),
        primaryText: primary,
        secondaryText: secondary,
        accentColor: accent,
        createdAtMs: now,
        isBig: isBig,
      ),
    );

    _ensureTickerState();
  }

  Offset _cellCenter(int row, int col) {
    return Offset(
      _gridOrigin.dx + (col + 0.5) * _cellSize,
      _gridOrigin.dy + (row + 0.5) * _cellSize,
    );
  }

  Rect? get _selectionRect {
    if (_dragStart == null || _dragCurrent == null) return null;
    return Rect.fromPoints(_dragStart!, _dragCurrent!);
  }

  void _updateSelectionFromDrag() {
    final rect = _selectionRect;
    if (rect == null) {
      widget.controller.cancelSelection();
      return;
    }

    final selected = <int>{};
    final grid = widget.controller.grid;
    final rows = widget.controller.boardRows;
    final cols = widget.controller.boardCols;
    final halfHit = _cellSize * 0.30; // Forgiving 60% inner apple hitbox

    for (var r = 0; r < rows; r++) {
      final cy = _gridOrigin.dy + (r + 0.5) * _cellSize;
      if (cy + halfHit < rect.top || cy - halfHit > rect.bottom) continue;
      for (var c = 0; c < cols; c++) {
        final cell = grid[r][c];
        if (cell.isCleared) continue;
        final cx = _gridOrigin.dx + (c + 0.5) * _cellSize;
        if (cx + halfHit >= rect.left && cx - halfHit <= rect.right) {
          selected.add(cell.key);
        }
      }
    }

    widget.controller.updateSelection(selected);
  }

  Offset _clampToBoard(Offset pos) {
    return Offset(
      pos.dx.clamp(2.0, math.max(2.0, _boardSize.width - 2.0)),
      pos.dy.clamp(2.0, math.max(2.0, _boardSize.height - 2.0)),
    );
  }

  void _handlePanStart(DragStartDetails details) {
    if (widget.controller.isGameOver || widget.controller.isPaused) return;
    final clamped = _clampToBoard(details.localPosition);
    setState(() {
      _dragStart = clamped;
      _dragCurrent = clamped;
    });
    _updateSelectionFromDrag();
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (widget.controller.isGameOver ||
        widget.controller.isPaused ||
        _dragStart == null) {
      return;
    }
    setState(() {
      _dragCurrent = _clampToBoard(details.localPosition);
    });
    _updateSelectionFromDrag();
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_dragStart == null) return;
    setState(() {
      _dragStart = null;
      _dragCurrent = null;
    });
    widget.controller.commitSelection();
  }

  void _handlePanCancel() {
    if (_dragStart == null) return;
    setState(() {
      _dragStart = null;
      _dragCurrent = null;
    });
    widget.controller.cancelSelection();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = widget.controller;

    return LayoutBuilder(
      builder: (context, constraints) {
        final innerPad =
            (constraints.maxHeight < 340 || constraints.maxWidth < 380)
                ? 6.0
                : 10.0;
        final availW = math.max(100.0, constraints.maxWidth - innerPad * 2);
        final availH = math.max(80.0, constraints.maxHeight - innerPad * 2);

        final cols = ctrl.boardCols;
        final rows = ctrl.boardRows;
        final cellSize = math.min(
          availW / cols,
          availH / rows,
        );
        final gridW = cellSize * cols;
        final gridH = cellSize * rows;
        final trayW = gridW + innerPad * 2;
        final trayH = gridH + innerPad * 2;

        _cellSize = cellSize;
        _gridOrigin = Offset(innerPad, innerPad);
        _boardSize = Size(trayW, trayH);

        return Center(
          child: Container(
            width: trayW,
            height: trayH,
            decoration: BoxDecoration(
              color: AppColors.boardSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.boardBorder,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.boardOuterRim.withValues(alpha: 0.35),
                  blurRadius: 0,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: _handlePanStart,
                    onPanUpdate: _handlePanUpdate,
                    onPanEnd: _handlePanEnd,
                    onPanCancel: _handlePanCancel,
                    child: CustomPaint(
                      size: Size(trayW, trayH),
                      painter: _AppleBoardPainter(
                        grid: ctrl.grid,
                        cellSize: cellSize,
                        gridOrigin: _gridOrigin,
                        selectedKeys: ctrl.selectedKeys,
                        selectedSum: ctrl.selectedSum,
                        invalidShakeKeys: ctrl.invalidShakeKeys,
                        activeHint: ctrl.activeHint,
                        selectionRect: _selectionRect,
                        showDragSum: widget.showDragSum,
                        hideBoardForPause: ctrl.isPaused,
                        flyingApples: _flyingApples,
                        sparkles: _sparkles,
                        banners: _banners,
                        nowMs: _nowMs,
                      ),
                    ),
                  ),

                  // Non-blocking deadlock banner (no valid moves remaining)
                  if (ctrl.isDeadlocked)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardCream.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.sunnyYellowShadow,
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.sunnyYellowShadow,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      l10n.deadlockNotice,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (ctrl.mode == GameMode.practice) ...[
                                    ArcadeButton(
                                      onPressed: ctrl.shuffleRemaining,
                                      color: AppColors.skyBlue,
                                      shadowColor: AppColors.skyBlueShadow,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      borderRadius: 12,
                                      depth: 3,
                                      child: Text(
                                        l10n.shuffle,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  ArcadeButton(
                                    onPressed: ctrl.finishEarly,
                                    color: AppColors.coralRed,
                                    shadowColor: AppColors.coralRedShadow,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    borderRadius: 12,
                                    depth: 3,
                                    child: Text(
                                      l10n.finishNow,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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

class _AppleBoardPainter extends CustomPainter {
  const _AppleBoardPainter({
    required this.grid,
    required this.cellSize,
    required this.gridOrigin,
    required this.selectedKeys,
    required this.selectedSum,
    required this.invalidShakeKeys,
    required this.activeHint,
    required this.selectionRect,
    required this.showDragSum,
    required this.hideBoardForPause,
    required this.flyingApples,
    required this.sparkles,
    required this.banners,
    required this.nowMs,
  });

  final List<List<AppleCell>> grid;
  final double cellSize;
  final Offset gridOrigin;
  final Set<int> selectedKeys;
  final int selectedSum;
  final Set<int> invalidShakeKeys;
  final RectMove? activeHint;
  final Rect? selectionRect;
  final bool showDragSum;
  final bool hideBoardForPause;
  final List<FlyingAppleEffect> flyingApples;
  final List<SparkleParticle> sparkles;
  final List<FloatingBannerEffect> banners;
  final int nowMs;

  @override
  void paint(Canvas canvas, Size size) {
    // Anti-cheat safeguard: never paint board apples or hints while paused.
    if (hideBoardForPause) return;
    _paintHintHighlight(canvas);
    _paintApples(canvas);
    _paintSelectionMarquee(canvas, size);
    _paintSparkles(canvas);
    _paintFlyingApples(canvas);
    _paintFloatingBanners(canvas);
  }

  void _paintHintHighlight(Canvas canvas) {
    final hint = activeHint;
    if (hint == null) return;

    final pulse = 0.5 + 0.5 * math.sin(nowMs / 180.0);
    final rect = Rect.fromLTRB(
      gridOrigin.dx + hint.c1 * cellSize + 2,
      gridOrigin.dy + hint.r1 * cellSize + 2,
      gridOrigin.dx + (hint.c2 + 1) * cellSize - 2,
      gridOrigin.dy + (hint.r2 + 1) * cellSize - 2,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));

    canvas.drawRRect(
      rrect,
      Paint()..color = AppColors.hintFill.withValues(alpha: 0.25 + 0.22 * pulse),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = AppColors.hintBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6 + pulse * 1.2,
    );
  }

  void _paintApples(Canvas canvas) {
    final isSumTen =
        selectedKeys.length >= 2 && selectedSum == GameConstants.targetSum;
    final radius = cellSize * 0.41;
    final shakeOffset = invalidShakeKeys.isEmpty
        ? 0.0
        : math.sin(nowMs / 24.0) * cellSize * 0.09;

    final rows = grid.length;
    final cols = rows == 0 ? 0 : grid.first.length;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cell = grid[r][c];
        if (cell.isCleared) continue;

        final isSelected = selectedKeys.contains(cell.key);
        final isHinted = activeHint?.contains(r, c) ?? false;
        final isShaking = invalidShakeKeys.contains(cell.key);

        final cx =
            gridOrigin.dx + (c + 0.5) * cellSize + (isShaking ? shakeOffset : 0);
        final cy = gridOrigin.dy + (r + 0.54) * cellSize;

        final scale = isSelected
            ? (isSumTen ? 1.13 : 1.07)
            : (isHinted ? 1.04 : 1.0);

        AppleArt.drawApple(
          canvas,
          center: Offset(cx, cy),
          radius: radius,
          value: cell.value,
          isSelected: isSelected,
          isValidTen: isSelected && isSumTen,
          isHinted: isHinted && !isSelected,
          scale: scale,
        );
      }
    }
  }

  void _paintSelectionMarquee(Canvas canvas, Size boardSize) {
    final rect = selectionRect;
    if (rect == null) return;

    final isSumTen =
        selectedKeys.length >= 2 && selectedSum == GameConstants.targetSum;
    final isOverTen = selectedSum > GameConstants.targetSum;

    final fillColor = isSumTen
        ? AppColors.dragValidFill
        : (isOverTen ? AppColors.dragOverFill : AppColors.dragDefaultFill);
    final borderColor = isSumTen
        ? AppColors.dragValidBorder
        : (isOverTen ? AppColors.dragOverBorder : AppColors.dragDefaultBorder);

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    canvas.drawRRect(rrect, Paint()..color = fillColor);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSumTen ? 3.0 : 2.2,
    );

    // Optional live drag sum pill
    if (showDragSum && selectedKeys.isNotEmpty) {
      final label = isSumTen ? '10!' : '$selectedSum';
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: math.max(12.5, cellSize * 0.36),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pillW = math.max(34.0, tp.width + 16);
      final pillH = tp.height + 8;
      final pillX = (rect.center.dx - pillW / 2)
          .clamp(
            6.0,
            math.max(6.0, boardSize.width - pillW - 6.0),
          )
          .toDouble();
      final preferredY = rect.top - pillH - 6;
      final pillY = (preferredY >= 6
              ? preferredY
              : (rect.bottom + 6).clamp(
                  6.0,
                  math.max(6.0, boardSize.height - pillH - 6.0),
                ))
          .toDouble();

      final pillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pillX, pillY, pillW, pillH),
        const Radius.circular(12),
      );

      canvas.drawRRect(
        pillRect.shift(const Offset(0, 2)),
        Paint()..color = Colors.black.withValues(alpha: 0.18),
      );
      canvas.drawRRect(pillRect, Paint()..color = borderColor);
      tp.paint(
        canvas,
        Offset(
          pillX + (pillW - tp.width) / 2,
          pillY + (pillH - tp.height) / 2,
        ),
      );
    }
  }

  void _paintFlyingApples(Canvas canvas) {
    if (flyingApples.isEmpty) return;

    for (final fx in flyingApples) {
      final elapsedMs = nowMs - fx.createdAtMs;
      if (elapsedMs < 0 || elapsedMs >= FlyingAppleEffect.durationMs) continue;
      final t = elapsedMs / 1000.0;
      final progress = elapsedMs / FlyingAppleEffect.durationMs;

      final gravity = fx.cellSize * 26.0;
      final x = fx.startPos.dx + fx.velocity.dx * t;
      final y = fx.startPos.dy + fx.velocity.dy * t + 0.5 * gravity * t * t;
      final rotation = fx.angularVelocity * t;
      final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
      final scale = 1.08 - 0.25 * progress;

      AppleArt.drawApple(
        canvas,
        center: Offset(x, y),
        radius: fx.cellSize * 0.41,
        value: fx.value,
        scale: scale,
        rotation: rotation,
        opacity: opacity,
      );
    }
  }

  void _paintSparkles(Canvas canvas) {
    if (sparkles.isEmpty) return;

    for (final p in sparkles) {
      final elapsedMs = nowMs - p.createdAtMs;
      if (elapsedMs < 0 || elapsedMs >= SparkleParticle.durationMs) continue;
      final t = elapsedMs / 1000.0;
      final progress = elapsedMs / SparkleParticle.durationMs;
      final drag = 1.0 - 0.35 * progress;
      final pos = p.startPos + p.velocity * t * drag;
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final size = p.size * (1.0 - 0.4 * progress);

      final paint = Paint()..color = p.color.withValues(alpha: opacity);
      if (p.isStar) {
        _drawFourPointStar(canvas, pos, size, paint);
      } else {
        canvas.drawCircle(pos, size * 0.55, paint);
      }
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double r,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _paintFloatingBanners(Canvas canvas) {
    if (banners.isEmpty) return;

    for (final b in banners) {
      final elapsedMs = nowMs - b.createdAtMs;
      if (elapsedMs < 0 || elapsedMs >= FloatingBannerEffect.durationMs) {
        continue;
      }
      final progress = elapsedMs / FloatingBannerEffect.durationMs;

      // Elastic pop-in for first 20%, gentle float up and fade out after 65%
      final scale = progress < 0.20
          ? Curves.elasticOut.transform(progress / 0.20)
          : 1.0;
      final opacity = progress > 0.65
          ? (1.0 - (progress - 0.65) / 0.35).clamp(0.0, 1.0)
          : 1.0;
      final rise = cellSize * 1.15 * Curves.easeOut.transform(progress);

      canvas.save();
      canvas.translate(b.position.dx, b.position.dy - rise);
      canvas.scale(scale.clamp(0.2, 1.4));

      // Primary "+N" text
      final primaryPainter = TextPainter(
        text: TextSpan(
          text: b.primaryText,
          style: TextStyle(
            fontSize: b.isBig ? 24 : 20,
            fontWeight: FontWeight.w900,
            color: Colors.white.withValues(alpha: opacity),
            shadows: [
              Shadow(
                color: b.accentColor.withValues(alpha: 0.95 * opacity),
                blurRadius: 4,
              ),
              Shadow(
                color: Colors.black.withValues(alpha: 0.35 * opacity),
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      if (b.secondaryText != null) {
        final badgePainter = TextPainter(
          text: TextSpan(
            text: b.secondaryText,
            style: TextStyle(
              fontSize: b.isBig ? 14 : 12.5,
              fontWeight: FontWeight.w900,
              color: Colors.white.withValues(alpha: opacity),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final pillW = badgePainter.width + 16;
        final pillH = badgePainter.height + 6;
        final pillRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -primaryPainter.height * 0.65 - pillH * 0.4),
            width: pillW,
            height: pillH,
          ),
          const Radius.circular(12),
        );
        canvas.drawRRect(
          pillRect,
          Paint()..color = b.accentColor.withValues(alpha: 0.95 * opacity),
        );
        badgePainter.paint(
          canvas,
          Offset(
            -badgePainter.width / 2,
            pillRect.top + (pillH - badgePainter.height) / 2,
          ),
        );
      }

      primaryPainter.paint(
        canvas,
        Offset(-primaryPainter.width / 2, -primaryPainter.height / 2),
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AppleBoardPainter oldDelegate) => true;
}
