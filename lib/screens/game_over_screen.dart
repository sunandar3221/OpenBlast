import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';
import '../widgets/glossy_button.dart';

/// Game Over / Level Complete screen matching the royal blue reference layout.
class ResultScreen extends StatelessWidget {
  final bool isLevelComplete;
  final int? levelNumber;
  final int score;
  final int bestScore;
  final bool isNewBest;
  final VoidCallback onPrimaryAction;
  final VoidCallback onGoHome;

  const ResultScreen({
    super.key,
    required this.isLevelComplete,
    this.levelNumber,
    required this.score,
    required this.bestScore,
    required this.isNewBest,
    required this.onPrimaryAction,
    required this.onGoHome,
  });

  @override
  Widget build(BuildContext context) {
    final title = isLevelComplete
        ? 'Level ${levelNumber ?? 1} Selesai!'
        : 'Permainan Selesai';

    return RoyalBlueBackdrop(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 34),
          child: Column(
            children: [
              const Spacer(flex: 3),
              // Big bold sky-blue title with soft dark shadow
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 40,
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
                  size: 62,
                ),
              ],
              const SizedBox(height: 36),
              const Text(
                'Skor',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cyanText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$score',
                style: const TextStyle(
                  fontSize: 58,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Skor Terbaik',
                    style: TextStyle(
                      fontSize: 19,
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
                      child: const Text(
                        'BARU!',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF543200),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$bestScore',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 34),
              // Primary glossy green Play / Next Level button
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 250),
                child: GlossyButton(
                  baseColor: AppColors.greenBtn,
                  bevelColor: AppColors.greenBtnBevel,
                  height: 58,
                  borderRadius: 12,
                  onPressed: onPrimaryAction,
                  child: isLevelComplete
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Level Berikutnya',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(Icons.play_arrow_rounded,
                                color: Colors.white, size: 28),
                          ],
                        )
                      : const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 46,
                        ),
                ),
              ),
              const SizedBox(height: 22),
              TextButton.icon(
                onPressed: onGoHome,
                icon: const Icon(Icons.home_rounded, color: Colors.white70, size: 22),
                label: const Text(
                  'Kembali ke Beranda',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
              ),
              const Spacer(flex: 4),
            ],
          ),
        ),
      ),
    );
  }
}
