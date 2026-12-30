import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../services/app_localizations.dart';
import '../services/game_engine.dart';
import '../services/platform_service.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';
import '../widgets/beveled_block.dart';
import '../widgets/diamond_badge.dart';
import '../widgets/nuclear_explosion.dart';

/// Main interactive 8x8 Block Blast gameplay screen matching the reference slate-blue layout.
class GameplayScreen extends StatefulWidget {
  final AppStrings strings;
  final GameEngine engine;
  final PlayerProgress progress;
  final DiamondState diamondState;
  final GameSettings settings;
  final VoidCallback onOpenSettings;
  final ValueChanged<PlacementResult> onPiecePlaced;
  final VoidCallback onBackFromAdventure;

  const GameplayScreen({
    super.key,
    required this.strings,
    required this.engine,
    required this.progress,
    required this.diamondState,
    required this.settings,
    required this.onOpenSettings,
    required this.onPiecePlaced,
    required this.onBackFromAdventure,
  });

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with TickerProviderStateMixin {
  final GlobalKey _boardKey = GlobalKey();
  final Random _random = Random();

  TrayPiece? _draggingPiece;
  Offset? _dragGlobalPos;
  PlacementPreview? _preview;

  // Lift piece above the player's finger so placement is clearly visible.
  static const double _fingerLiftY = 86.0;

  late final AnimationController _fxController;
  late final AnimationController _nukeController;
  bool _nukePlaying = false;
  Offset _nukeOrigin = const Offset(0.5, 0.45);
  final List<ClearParticle> _particles = [];
  final List<_ActiveCallout> _callouts = [];
  int _calloutSeq = 1;
  double _scorePopScale = 1.0;

  @override
  void initState() {
    super.initState();
    _fxController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_tickEffects);
    _nukeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _fxController.dispose();
    _nukeController.dispose();
    super.dispose();
  }

  void _tickEffects() {
    if (_particles.isEmpty && _callouts.isEmpty && _scorePopScale <= 1.005) {
      _fxController.stop();
      return;
    }
    setState(() {
      // Advance shatter particles
      for (int i = _particles.length - 1; i >= 0; i--) {
        final p = _particles[i];
        p.x += p.vx;
        p.y += p.vy;
        p.vy += 0.35; // gentle gravity
        p.life -= 0.032;
        if (p.life <= 0) _particles.removeAt(i);
      }
      // Advance floating callouts
      for (int i = _callouts.length - 1; i >= 0; i--) {
        final c = _callouts[i];
        c.life -= 0.02;
        c.offsetY -= 1.05;
        if (c.life <= 0) _callouts.removeAt(i);
      }
      // Decay score pop animation
      if (_scorePopScale > 1.0) {
        _scorePopScale = (_scorePopScale - 0.025).clamp(1.0, 1.3);
      }
    });
  }

  void _ensureFxRunning() {
    if (!_fxController.isAnimating) {
      _fxController.repeat();
    }
  }

  double? _getCellSize() {
    final renderBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;
    return (renderBox.size.width - 8) / GameEngine.boardSize; // 4px border padding per side
  }

  PlacementPreview? _computePreviewForGlobalPos(TrayPiece piece, Offset globalPos) {
    final renderBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return null;

    final cellSize = (renderBox.size.width - 8) / GameEngine.boardSize;
    final boardOrigin = renderBox.localToGlobal(const Offset(4, 4));
    final liftedCenter = Offset(globalPos.dx, globalPos.dy - _fingerLiftY);

    final piecePixelW = piece.shape.cols * cellSize;
    final piecePixelH = piece.shape.rows * cellSize;

    final topLeftX = liftedCenter.dx - (piecePixelW / 2) - boardOrigin.dx;
    final topLeftY = liftedCenter.dy - (piecePixelH / 2) - boardOrigin.dy;

    final col = (topLeftX / cellSize).round();
    final row = (topLeftY / cellSize).round();

    return widget.engine.computePreview(piece, row, col);
  }

  void _onDragStart(TrayPiece piece, Offset globalPos) {
    PlatformService.instance.playSfx('pickup', enabled: widget.settings.soundEnabled);
    PlatformService.instance.triggerHaptic(enabled: widget.settings.hapticsEnabled);
    setState(() {
      _draggingPiece = piece;
      _dragGlobalPos = globalPos;
      _preview = _computePreviewForGlobalPos(piece, globalPos);
    });
  }

  void _onDragUpdate(Offset globalPos) {
    final piece = _draggingPiece;
    if (piece == null) return;
    setState(() {
      _dragGlobalPos = globalPos;
      _preview = _computePreviewForGlobalPos(piece, globalPos);
    });
  }

  void _onDragEnd() {
    final piece = _draggingPiece;
    final preview = _preview;

    setState(() {
      _draggingPiece = null;
      _dragGlobalPos = null;
      _preview = null;
    });

    if (piece == null || preview == null || !preview.canPlace || _nukePlaying) {
      return;
    }

    final result = widget.engine.placePiece(
      piece,
      preview.row,
      preview.col,
      widget.progress.bestScore,
    );

    if (!result.placed) return;

    // Trigger epic nuclear explosion if a Mode Ledakan bomb reached 0!
    if (result.bombExploded) {
      _triggerNuclearExplosion(result);
      return;
    }

    // Clear previous callouts so text NEVER overlaps or appears doubled.
    _callouts.clear();
    _scorePopScale = 1.24;

    double nextY = -0.18;
    if (result.linesCleared > 0) {
      _spawnClearParticles(result.clearedCells);
      final callouts = widget.strings.lineClearCallouts;
      final calloutWord = result.newCombo >= 2
          ? widget.strings.comboCallout(result.newCombo)
          : callouts[_random.nextInt(callouts.length)];
      _callouts.add(
        _ActiveCallout(
          id: _calloutSeq++,
          text: '$calloutWord +${result.pointsEarned}',
          color: result.newCombo >= 2 ? AppColors.gold : const Color(0xFF7CF0FF),
          baseY: nextY,
        ),
      );
      nextY += 0.28;
      PlatformService.instance.playSfx(
        result.newCombo >= 2 ? 'combo' : 'clear',
        enabled: widget.settings.soundEnabled,
      );
      PlatformService.instance.triggerHaptic(
        enabled: widget.settings.hapticsEnabled,
        heavy: true,
      );
    } else {
      PlatformService.instance.playSfx('place', enabled: widget.settings.soundEnabled);
      PlatformService.instance.triggerHaptic(enabled: widget.settings.hapticsEnabled);
    }

    if (result.bombsDefused > 0) {
      _callouts.add(
        _ActiveCallout(
          id: _calloutSeq++,
          text: widget.strings.bombDefused(result.bombsDefused * 120),
          color: const Color(0xFFFF8F4A),
          baseY: nextY,
          fontSize: 22,
        ),
      );
      nextY += 0.24;
    }
    if (result.diamondsEarned > 0 && widget.engine.mode == GameMode.classic) {
      _callouts.add(
        _ActiveCallout(
          id: _calloutSeq++,
          text: widget.strings.diamondEarnedToast(result.diamondsEarned),
          color: const Color(0xFF63E6FF),
          baseY: nextY,
          fontSize: 22,
        ),
      );
    }
    _ensureFxRunning();

    widget.onPiecePlaced(result);
  }

  Future<void> _triggerNuclearExplosion(PlacementResult result) async {
    _callouts.clear();
    // Locate the exploding bomb tile to center the mushroom cloud there.
    Offset origin = const Offset(0.5, 0.45);
    final stackBox = context.findRenderObject() as RenderBox?;
    final boardBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox != null && boardBox != null) {
      String? explodedKey;
      for (final entry in widget.engine.bombs.entries) {
        if (entry.value <= 0) {
          explodedKey = entry.key;
          break;
        }
      }
      final cellSize = (boardBox.size.width - 8) / GameEngine.boardSize;
      double bx = boardBox.size.width / 2;
      double by = boardBox.size.height / 2;
      if (explodedKey != null) {
        final parts = explodedKey.split(',');
        if (parts.length == 2) {
          final r = int.tryParse(parts[0]) ?? 3;
          final c = int.tryParse(parts[1]) ?? 3;
          bx = 4 + (c + 0.5) * cellSize;
          by = 4 + (r + 0.5) * cellSize;
        }
      }
      final global = boardBox.localToGlobal(Offset(bx, by));
      final local = stackBox.globalToLocal(global);
      if (stackBox.size.width > 0 && stackBox.size.height > 0) {
        origin = Offset(
          (local.dx / stackBox.size.width).clamp(0.15, 0.85),
          (local.dy / stackBox.size.height).clamp(0.20, 0.72),
        );
      }
    }

    setState(() {
      _nukePlaying = true;
      _nukeOrigin = origin;
    });

    // Loud, massive nuclear boom SFX + double heavy haptic impact!
    PlatformService.instance.playSfx('nuke', enabled: widget.settings.soundEnabled);
    PlatformService.instance.triggerHaptic(
      enabled: widget.settings.hapticsEnabled,
      heavy: true,
    );
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) {
        PlatformService.instance.triggerHaptic(
          enabled: widget.settings.hapticsEnabled,
          heavy: true,
        );
      }
    });

    await _nukeController.forward(from: 0.0);
    if (!mounted) return;
    setState(() => _nukePlaying = false);
    widget.onPiecePlaced(result);
  }

  void _spawnClearParticles(List<PresetCell> cells) {
    final cellSize = _getCellSize() ?? 40.0;
    for (final cell in cells) {
      final palette = kBlockColors[cell.colorIndex % kBlockColors.length];
      final cx = 4 + (cell.col + 0.5) * cellSize;
      final cy = 4 + (cell.row + 0.5) * cellSize;
      for (int i = 0; i < 4; i++) {
        final angle = _random.nextDouble() * pi * 2;
        final speed = 1.5 + _random.nextDouble() * 4.5;
        _particles.add(
          ClearParticle(
            x: cx,
            y: cy,
            vx: cos(angle) * speed,
            vy: sin(angle) * speed - 2.0,
            size: 5 + _random.nextDouble() * 6,
            color: i.isEven ? palette.highlightTop : palette.base,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdventure = widget.engine.mode == GameMode.adventure;
    final level = widget.engine.currentLevel;
    final displayBest = max(widget.progress.bestScore, widget.engine.score);

    double shakeX = 0;
    double shakeY = 0;
    if (_nukePlaying) {
      final t = _nukeController.value;
      final intensity = (1.0 - t) * (1.0 - t) * 20.0;
      shakeX = sin(t * 95.0) * intensity;
      shakeY = cos(t * 112.0) * intensity * 0.85;
    }

    return SlateBlueBackdrop(
      child: Stack(
        children: [
          Transform.translate(
            offset: Offset(shakeX, shakeY),
            child: SafeArea(
            child: Column(
              children: [
                // Top bar: Crown + Best Score (or Back + Level), Settings gear
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 16, 4),
                  child: Row(
                    children: [
                      if (isAdventure) ...[
                        GestureDetector(
                          onTap: widget.onBackFromAdventure,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.chevron_left_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.strings.levelLabel(level?.levelNumber ?? 1),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                      ] else if (widget.engine.mode == GameMode.blitz) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7D25C2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_fire_department_rounded,
                                  color: Colors.amberAccent, size: 17),
                              const SizedBox(width: 4),
                              Text(
                                widget.strings.blitzBadge,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        const Icon(
                          Icons.workspace_premium_rounded,
                          color: AppColors.gold,
                          size: 32,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$displayBest',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                      const Spacer(),
                      DiamondBadge(
                        count: widget.diamondState.diamonds,
                        fontSize: 13.5,
                        iconSize: 16,
                      ),
                      const SizedBox(width: 6),
                      // Settings gear button
                      GestureDetector(
                        onTap: widget.onOpenSettings,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.settings_rounded,
                            color: Color(0xFFD5E2FF),
                            size: 30,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Centered large score display
                const SizedBox(height: 6),
                Transform.scale(
                  scale: _scorePopScale,
                  child: Text(
                    '${widget.engine.score}',
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.0,
                      shadows: [
                        Shadow(
                          color: Color(0x44000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),

                // Adventure mode target progress bar
                if (isAdventure && level != null) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.strings.targetHud(
                                widget.engine.score,
                                level.targetScore,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              widget.strings.linesHud(
                                widget.engine.linesClearedInRun,
                                level.targetLines,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.gold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: max(
                              (widget.engine.score / level.targetScore).clamp(0.0, 1.0),
                              (widget.engine.linesClearedInRun / level.targetLines)
                                  .clamp(0.0, 1.0),
                            ),
                            minHeight: 7,
                            backgroundColor: AppColors.boardBg,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.greenBtn,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 14),
                ],

                // 8x8 Game Board centered cleanly
                Expanded(
                  flex: 6,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: Container(
                          key: _boardKey,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.boardBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.boardBorder,
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CustomPaint(
                                size: Size.infinite,
                                painter: _BoardPainter(
                                  board: widget.engine.board,
                                  bombs: widget.engine.bombs,
                                  draggingPiece: _draggingPiece,
                                  preview: _preview,
                                  particles: _particles,
                                ),
                              ),
                              // Floating combo & score callouts (strictly staggered, never overlapping)
                              ..._callouts.map(
                                (c) => Positioned.fill(
                                  child: IgnorePointer(
                                    child: Align(
                                      alignment: Alignment(0, c.baseY + (c.offsetY / 220)),
                                      child: Opacity(
                                        opacity: c.life.clamp(0.0, 1.0),
                                        child: Text(
                                          c.text,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: c.fontSize,
                                            fontWeight: FontWeight.w900,
                                            color: c.color,
                                            shadows: const [
                                              Shadow(
                                                color: Colors.black87,
                                                blurRadius: 8,
                                                offset: Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom 3-slot piece tray
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: widget.engine.tray.map((piece) {
                        final isDraggingThis =
                            _draggingPiece?.instanceId == piece.instanceId;
                        final canFit = !piece.used &&
                            widget.engine.canShapeFitAnywhere(piece.shape);

                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (piece.used || _nukePlaying)
                                ? null
                                : (details) =>
                                    _onDragStart(piece, details.globalPosition),
                            onPanUpdate: (piece.used || _nukePlaying)
                                ? null
                                : (details) => _onDragUpdate(details.globalPosition),
                            onPanEnd: (piece.used || _nukePlaying)
                                ? null
                                : (_) => _onDragEnd(),
                            onPanCancel: (piece.used || _nukePlaying)
                                ? null
                                : () => _onDragEnd(),
                            child: Center(
                              child: (piece.used || isDraggingThis)
                                  ? const SizedBox.shrink()
                                  : Opacity(
                                      opacity: canFit ? 1.0 : 0.42,
                                      child: PolyominoPreview(
                                        shape: piece.shape,
                                        colorIndex: piece.colorIndex,
                                        cellSize: _trayCellSize(piece.shape),
                                      ),
                                    ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),

          // Full-size lifted piece following the player's finger during drag
          if (_draggingPiece != null && _dragGlobalPos != null)
            _buildFloatingDraggedPiece(),

          // Full-screen nuclear explosion overlay in Mode Ledakan
          if (_nukePlaying)
            Positioned.fill(
              child: NuclearExplosionOverlay(
                progress: _nukeController.value,
                originNormalized: _nukeOrigin,
              ),
            ),
        ],
      ),
    );
  }

  double _trayCellSize(BlockShape shape) {
    final maxDim = max(shape.rows, shape.cols);
    if (maxDim >= 5) return 15.0;
    if (maxDim == 4) return 17.5;
    if (maxDim == 3) return 20.5;
    return 23.0;
  }

  Widget _buildFloatingDraggedPiece() {
    final piece = _draggingPiece!;
    final globalPos = _dragGlobalPos!;
    final cellSize = _getCellSize() ?? 42.0;
    final pieceW = piece.shape.cols * cellSize;
    final pieceH = piece.shape.rows * cellSize;

    final stackBox = context.findRenderObject() as RenderBox?;
    final localPos = stackBox?.globalToLocal(globalPos) ?? globalPos;

    return Positioned(
      left: localPos.dx - (pieceW / 2),
      top: localPos.dy - _fingerLiftY - (pieceH / 2),
      child: IgnorePointer(
        child: PolyominoPreview(
          shape: piece.shape,
          colorIndex: piece.colorIndex,
          cellSize: cellSize,
          opacity: 0.96,
        ),
      ),
    );
  }
}

class _ActiveCallout {
  final int id;
  final String text;
  final Color color;
  final double baseY;
  final double fontSize;
  double life = 1.0;
  double offsetY = 0.0;

  _ActiveCallout({
    required this.id,
    required this.text,
    required this.color,
    this.baseY = -0.18,
    this.fontSize = 27,
  });
}

class _BoardPainter extends CustomPainter {
  final List<List<int?>> board;
  final Map<String, int> bombs;
  final TrayPiece? draggingPiece;
  final PlacementPreview? preview;
  final List<ClearParticle> particles;

  const _BoardPainter({
    required this.board,
    required this.bombs,
    required this.draggingPiece,
    required this.preview,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / GameEngine.boardSize;

    // 1. Subtle recessed inner grid lines
    final gridPaint = Paint()
      ..color = AppColors.boardInnerGrid
      ..strokeWidth = 0.9;
    for (int i = 0; i <= GameEngine.boardSize; i++) {
      final pos = i * cellSize;
      canvas.drawLine(Offset(pos, 0), Offset(pos, size.height), gridPaint);
      canvas.drawLine(Offset(0, pos), Offset(size.width, pos), gridPaint);
    }

    // 2. Highlight rows/cols that will clear if dropped here
    final previewRows = preview?.previewClearRows ?? const <int>{};
    final previewCols = preview?.previewClearCols ?? const <int>{};

    // 3. Draw occupied board tiles
    for (int r = 0; r < GameEngine.boardSize; r++) {
      for (int c = 0; c < GameEngine.boardSize; c++) {
        final colorIdx = board[r][c];
        if (colorIdx == null) continue;
        final willClear = previewRows.contains(r) || previewCols.contains(c);
        final rect = Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize);
        final palette = (willClear && draggingPiece != null)
            ? kBlockColors[draggingPiece!.colorIndex % kBlockColors.length]
            : kBlockColors[colorIdx % kBlockColors.length];
        paintBeveledBlock(
          canvas,
          rect,
          palette,
          highlightGlow: willClear,
        );

        // Draw glowing countdown badge if this tile holds a Mode Ledakan time bomb
        final bombTurns = bombs[GameEngine.bombKey(r, c)];
        if (bombTurns != null) {
          final center = rect.center;
          final urgent = bombTurns <= 3;
          canvas.drawCircle(
            center,
            cellSize * 0.34,
            Paint()..color = urgent ? const Color(0xFFE61C1C) : const Color(0xFF1A1D29),
          );
          canvas.drawCircle(
            center,
            cellSize * 0.34,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0
              ..color = urgent ? const Color(0xFFFFD045) : const Color(0xFFFF8F4A),
          );
          final tp = TextPainter(
            text: TextSpan(
              text: '$bombTurns',
              style: TextStyle(
                fontSize: cellSize * 0.38,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
        }
      }
    }

    // 4. Draw translucent ghost placement preview
    if (draggingPiece != null && preview != null && preview!.canPlace) {
      final palette = kBlockColors[draggingPiece!.colorIndex % kBlockColors.length];
      final shape = draggingPiece!.shape;
      for (int r = 0; r < shape.rows; r++) {
        for (int c = 0; c < shape.cols; c++) {
          if (shape.matrix[r][c] == 1) {
            final rect = Rect.fromLTWH(
              (preview!.col + c) * cellSize,
              (preview!.row + r) * cellSize,
              cellSize,
              cellSize,
            );
            paintBeveledBlock(canvas, rect, palette, opacity: 0.45);
          }
        }
      }
    }

    // 5. Draw shatter clear particles on top
    for (final p in particles) {
      final paint = Paint()
        ..color = p.color.withValues(alpha: p.life.clamp(0.0, 1.0));
      canvas.drawRect(
        Rect.fromCenter(center: Offset(p.x, p.y), width: p.size, height: p.size),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) => true;
}
