import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../services/app_localizations.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';
import '../widgets/diamond_badge.dart';
import '../widgets/glossy_button.dart';

/// Game Over / Level Complete screen with Revive (5 Diamonds) option and earned Diamond badge.
class ResultScreen extends StatelessWidget {
  final AppStrings strings;
  final bool isLevelComplete;
  final int? levelNumber;
  final int score;
  final int bestScore;
  final bool isNewBest;
  final int diamonds;
  final int diamondsEarned;
  final VoidCallback? onRevive;
  final VoidCallback onPrimaryAction;
  final VoidCallback onGoHome;

  const ResultScreen({
    super.key,
    required this.strings,
    required this.isLevelComplete,
    this.levelNumber,
    required this.score,
    required this.bestScore,
    required this.isNewBest,
    required this.diamonds,
    this.diamondsEarned = 0,
    this.onRevive,
    required this.onPrimaryAction,
    required this.onGoHome,
  });

  @override
  Widget build(BuildContext context) {
    final title = isLevelComplete
        ? strings.levelCompleteTitle(levelNumber ?? 1)
        : strings.gameOverTitle;
    final canRevive = !isLevelComplete && onRevive != null && diamonds >= kDiamondCostRevive;

    return RoyalBlueBackdrop(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: DiamondBadge(count: diamonds),
                ),
              ),
              const Spacer(flex: 2),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: AppColors.cyanText,
                  height: 1.08,
                  shadows: [
                    Shadow(
                      color: Color(0x66062E6E),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
              if (isLevelComplete) ...[
                const SizedBox(height: 12),
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.gold,
                  size: 60,
                ),
              ],
              if (diamondsEarned > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A326B),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF63E6FF),
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.diamond_rounded,
                          color: Color(0xFF63E6FF), size: 18),
                      const SizedBox(width: 6),
                      Text(
                        strings.diamondEarnedToast(diamondsEarned),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              Text(
                strings.scoreLabel,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cyanText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$score',
                style: const TextStyle(
                  fontSize: 54,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    strings.bestScoreLabel,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cyanText,
                    ),
                  ),
                  if (isNewBest) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        strings.newBadge,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF543200),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$bestScore',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 28),

              if (!isLevelComplete && onRevive != null) ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 276),
                  child: GlossyButton(
                    baseColor: canRevive
                        ? const Color(0xFF1DB3E6)
                        : const Color(0xFF495A7A),
                    bevelColor: canRevive
                        ? const Color(0xFF0A739C)
                        : const Color(0xFF2D3952),
                    height: 54,
                    borderRadius: 12,
                    onPressed: canRevive ? onRevive! : () {},
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.favorite_rounded,
                              color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              canRevive
                                  ? strings.reviveWithDiamonds(kDiamondCostRevive)
                                  : strings.needDiamondsForRevive(kDiamondCostRevive),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: canRevive ? 17 : 13,
                                fontWeight: FontWeight.w800,
                                color: canRevive ? Colors.white : Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 276),
                child: GlossyButton(
                  baseColor: AppColors.greenBtn,
                  bevelColor: AppColors.greenBtnBevel,
                  height: 54,
                  borderRadius: 12,
                  onPressed: onPrimaryAction,
                  child: isLevelComplete
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                strings.nextLevel,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.play_arrow_rounded,
                                color: Colors.white, size: 26),
                          ],
                        )
                      : const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 42,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: onGoHome,
                icon: const Icon(Icons.home_rounded, color: Colors.white70, size: 22),
                label: Text(
                  strings.backToHome,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
              ),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}
