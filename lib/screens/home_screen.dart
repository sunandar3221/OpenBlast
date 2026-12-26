import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../widgets/backgrounds.dart';
import '../widgets/glossy_button.dart';
import '../widgets/openblast_logo.dart';

/// Main title screen inspired by the royal blue home layout reference.
class HomeScreen extends StatelessWidget {
  final PlayerProgress progress;
  final VoidCallback onOpenSettings;
  final ValueChanged<HomeActionType> onSelectAction;

  const HomeScreen({
    super.key,
    required this.progress,
    required this.onOpenSettings,
    required this.onSelectAction,
  });

  @override
  Widget build(BuildContext context) {
    return RoyalBlueBackdrop(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  // Top bar with settings gear icon
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: GestureDetector(
                        onTap: onOpenSettings,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.settings_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  // 3D colorful OpenBlast logo
                  const OpenBlastLogo(),
                  // Optional subtle daily streak pill once player has played
                  if (progress.dailyStreak > 0) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFFFC82E),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Runtun Harian: ${progress.dailyStreak}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(flex: 5),
                  // Bottom stack of glossy 3D action buttons driven by kHomeMenuItems
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 265),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: kHomeMenuItems.map((item) {
                        final hasUnfinishedAdventure =
                            item.action == HomeActionType.adventure &&
                                progress.unlockedLevel < kAdventureLevels.length;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: GlossyButton(
                            baseColor: item.baseColor,
                            bevelColor: item.bevelColor,
                            height: 58,
                            borderRadius: 14,
                            showNotificationDot:
                                item.showNotificationDot && hasUnfinishedAdventure,
                            onPressed: () => onSelectAction(item.action),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(item.icon, color: Colors.white, size: 28),
                                  const SizedBox(width: 12),
                                  Text(
                                    item.label,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
