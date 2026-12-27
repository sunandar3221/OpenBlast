import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../services/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';
import '../widgets/diamond_badge.dart';
import '../widgets/glossy_button.dart';

/// Adventure tower map screen with levels 1–96 plus unlockable expansion levels 97–200 (100 Diamonds).
class AdventureScreen extends StatefulWidget {
  final AppStrings strings;
  final PlayerProgress progress;
  final DiamondState diamondState;
  final VoidCallback onBack;
  final ValueChanged<LevelConfig> onStartLevel;
  final VoidCallback onUnlockExpansion;

  const AdventureScreen({
    super.key,
    required this.strings,
    required this.progress,
    required this.diamondState,
    required this.onBack,
    required this.onStartLevel,
    required this.onUnlockExpansion,
  });

  @override
  State<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends State<AdventureScreen> {
  late int _selectedLevel;

  @override
  void initState() {
    super.initState();
    final maxAllowed = widget.diamondState.adventurePackUnlocked
        ? kTotalAdventureLevels
        : kBaseAdventureLevels;
    _selectedLevel = widget.progress.unlockedLevel.clamp(1, maxAllowed);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final expansionUnlocked = widget.diamondState.adventurePackUnlocked;
    final completedAll = widget.progress.completedLevels.length >= kTotalAdventureLevels;
    final selectedConfig = kAdventureLevels[_selectedLevel - 1];

    return SlateBlueBackdrop(
      child: Column(
        children: [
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
                    Expanded(
                      child: Text(
                        s.adventureTitle,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: DiamondBadge(
                        count: widget.diamondState.diamonds,
                        fontSize: 13.5,
                        iconSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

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
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.emoji_events_rounded,
                        size: 66,
                        color: completedAll ? AppColors.gold : const Color(0xFF1E2D59),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.adventureSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.completedProgress(
                          widget.progress.completedLevels.length,
                          expansionUnlocked
                              ? kTotalAdventureLevels
                              : kBaseAdventureLevels,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 16),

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

                      const SizedBox(height: 22),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF21315F),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: expansionUnlocked
                                ? AppColors.gold.withValues(alpha: 0.7)
                                : const Color(0xFF63E6FF).withValues(alpha: 0.45),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  expansionUnlocked
                                      ? Icons.auto_awesome_rounded
                                      : Icons.lock_rounded,
                                  color: expansionUnlocked
                                      ? AppColors.gold
                                      : const Color(0xFF63E6FF),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    s.expansionTitle,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (!expansionUnlocked) ...[
                              Text(
                                s.expansionSubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                              const SizedBox(height: 12),
                              GlossyButton(
                                baseColor: const Color(0xFF1DB3E6),
                                bevelColor: const Color(0xFF0A739C),
                                height: 46,
                                borderRadius: 12,
                                onPressed: widget.onUnlockExpansion,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.diamond_rounded,
                                          color: Colors.white, size: 19),
                                      const SizedBox(width: 7),
                                      Flexible(
                                        child: Text(
                                          s.unlockWithDiamonds(
                                            kDiamondCostAdventureExpansion,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 2,
                                runSpacing: 2,
                                alignment: WrapAlignment.center,
                                children: List.generate(
                                  kTotalAdventureLevels - kBaseAdventureLevels,
                                  (idx) {
                                    final levelNum = kBaseAdventureLevels + 1 + idx;
                                    final isUnlocked =
                                        levelNum <= widget.progress.unlockedLevel;
                                    final isCompleted = widget.progress.completedLevels
                                        .contains(levelNum);
                                    final isSelected = levelNum == _selectedLevel;

                                    return _LevelTile(
                                      size: tileSize.clamp(28.0, 36.0),
                                      levelNumber: levelNum,
                                      isUnlocked: isUnlocked,
                                      isCompleted: isCompleted,
                                      isSelected: isSelected,
                                      onTap: isUnlocked
                                          ? () => setState(() => _selectedLevel = levelNum)
                                          : null,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          s.levelTargetSummary(
                            _selectedLevel,
                            selectedConfig.targetScore,
                            selectedConfig.targetLines,
                            s.difficultyLabel(_selectedLevel),
                          ),
                          textAlign: TextAlign.center,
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
                    s.levelLabel(_selectedLevel),
                    style: const TextStyle(
                      fontSize: 22,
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
                    fontSize: (levelNumber >= 100 ? size * 0.30 : size * 0.36)
                        .clamp(8.5, 12.5),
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
