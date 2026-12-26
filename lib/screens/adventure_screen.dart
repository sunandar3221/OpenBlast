import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';
import '../widgets/glossy_button.dart';

/// Adventure tower map screen inspired by the reference pyramid level grid.
class AdventureScreen extends StatefulWidget {
  final PlayerProgress progress;
  final VoidCallback onBack;
  final ValueChanged<LevelConfig> onStartLevel;

  const AdventureScreen({
    super.key,
    required this.progress,
    required this.onBack,
    required this.onStartLevel,
  });

  @override
  State<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends State<AdventureScreen> {
  late int _selectedLevel;

  @override
  void initState() {
    super.initState();
    _selectedLevel = widget.progress.unlockedLevel.clamp(1, kAdventureLevels.length);
  }

  @override
  Widget build(BuildContext context) {
    final completedAll = widget.progress.completedLevels.length >= kAdventureLevels.length;
    final selectedConfig = kAdventureLevels[_selectedLevel - 1];

    return SlateBlueBackdrop(
      child: Column(
        children: [
          // Top header bar
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.barBlue,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 58,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: widget.onBack,
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFFBBD0FF),
                        size: 38,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Petualangan',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),

          // Scrollable trophy + pyramid level grid
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = 14.0;
                final availableWidth = constraints.maxWidth - (horizontalPadding * 2);
                final tileSize = (availableWidth / 11).floorToDouble().clamp(24.0, 42.0);

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      // Trophy silhouette / golden unlocked trophy
                      Icon(
                        Icons.emoji_events_rounded,
                        size: 74,
                        color: completedAll
                            ? AppColors.gold
                            : const Color(0xFF1E2D59),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Taklukkan tiap level\ndan menangkan piala!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Selesai: ${widget.progress.completedLevels.length} / ${kAdventureLevels.length}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Pyramid grid built from structured kAdventureSilhouette
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: kAdventureSilhouette.map((rowSpec) {
                          final start = rowSpec[0];
                          final count = rowSpec[1];
                          final offsetCols = rowSpec[2];

                          return SizedBox(
                            height: tileSize,
                            width: tileSize * 11,
                            child: Row(
                              children: List.generate(11, (col) {
                                final localIndex = col - offsetCols;
                                if (localIndex < 0 || localIndex >= count) {
                                  return SizedBox(width: tileSize, height: tileSize);
                                }
                                final levelNum = start + localIndex;
                                final isUnlocked = levelNum <= widget.progress.unlockedLevel;
                                final isCompleted =
                                    widget.progress.completedLevels.contains(levelNum);
                                final isSelected = levelNum == _selectedLevel;

                                return _LevelTile(
                                  size: tileSize,
                                  levelNumber: levelNum,
                                  isUnlocked: isUnlocked,
                                  isCompleted: isCompleted,
                                  isSelected: isSelected,
                                  onTap: isUnlocked
                                      ? () => setState(() => _selectedLevel = levelNum)
                                      : null,
                                );
                              }),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      // Subtle target summary for selected level
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Target Level $_selectedLevel: ${selectedConfig.targetScore} poin atau ${selectedConfig.targetLines} baris (${selectedConfig.difficultyLabel})',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                );
              },
            ),
          ),

          // Bottom pinned CTA bar
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.barBlue,
              border: const Border(
                top: BorderSide(color: AppColors.barBlueBorder, width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 54, vertical: 12),
                child: GlossyButton(
                  baseColor: AppColors.greenBtn,
                  bevelColor: AppColors.greenBtnBevel,
                  height: 52,
                  borderRadius: 12,
                  onPressed: () => widget.onStartLevel(selectedConfig),
                  child: Text(
                    'Level $_selectedLevel',
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  final double size;
  final int levelNumber;
  final bool isUnlocked;
  final bool isCompleted;
  final bool isSelected;
  final VoidCallback? onTap;

  const _LevelTile({
    required this.size,
    required this.levelNumber,
    required this.isUnlocked,
    required this.isCompleted,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? AppColors.levelCurrentBg
        : isCompleted
            ? AppColors.levelCompletedBg
            : isUnlocked
                ? const Color(0xFF4F79D9)
                : AppColors.levelLockedBg;

    final borderColor = isSelected
        ? AppColors.levelCurrentBorder
        : isCompleted
            ? AppColors.levelCompletedBorder
            : isUnlocked
                ? const Color(0xFF8AB0FF)
                : AppColors.levelLockedBorder;

    final textColor = isSelected
        ? Colors.white
        : (isCompleted || isUnlocked)
            ? Colors.white
            : AppColors.levelLockedText;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              margin: const EdgeInsets.all(0.6),
              decoration: BoxDecoration(
                color: bgColor,
                border: Border.all(color: borderColor, width: isSelected ? 2.0 : 1.0),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.55),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  '$levelNumber',
                  style: TextStyle(
                    fontSize: (size * 0.37).clamp(9.5, 13.0),
                    fontWeight: FontWeight.w800,
                    color: textColor,
                    shadows: isSelected
                        ? const [
                            Shadow(
                              color: Color(0xAA8C5400),
                              offset: Offset(0, 1),
                              blurRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
            // Floating golden gem above the selected tile
            if (isSelected)
              Positioned(
                top: -size * 0.38,
                left: 0,
                right: 0,
                child: Center(
                  child: Transform.rotate(
                    angle: 0.78,
                    child: Container(
                      width: size * 0.42,
                      height: size * 0.42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFF199), Color(0xFFFFB703)],
                        ),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 3,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
