import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../services/app_localizations.dart';
import '../widgets/backgrounds.dart';
import '../widgets/diamond_badge.dart';
import '../widgets/glossy_button.dart';
import '../widgets/openblast_logo.dart';

/// Main title screen inspired by the royal blue home layout reference.
class HomeScreen extends StatelessWidget {
  final AppStrings strings;
  final PlayerProgress progress;
  final DiamondState diamondState;
  final VoidCallback onOpenSettings;
  final ValueChanged<HomeActionType> onSelectAction;

  const HomeScreen({
    super.key,
    required this.strings,
    required this.progress,
    required this.diamondState,
    required this.onOpenSettings,
    required this.onSelectAction,
  });

  String _labelForAction(HomeActionType action) {
    switch (action) {
      case HomeActionType.adventure:
        return strings.menuAdventure;
      case HomeActionType.classic:
        return strings.menuClassic;
      case HomeActionType.blitz:
        return strings.menuBlitz;
      case HomeActionType.achievements:
        return strings.menuAchievements;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoyalBlueBackdrop(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              // Top bar: Diamond counter on left, Settings gear on right
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    DiamondBadge(count: diamondState.diamonds, fontSize: 16, iconSize: 20),
                    const Spacer(),
                    GestureDetector(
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
                  ],
                ),
              ),
              const Spacer(flex: 2),
              OpenBlastLogo(subtitle: strings.logoSubtitle),
              if (progress.dailyStreak > 0) ...[
                const SizedBox(height: 16),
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
                        strings.dailyStreak(progress.dailyStreak),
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
              const Spacer(flex: 3),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 286),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: kHomeMenuItems.map((item) {
                    final maxAvailableAdventure = diamondState.adventurePackUnlocked
                        ? kTotalAdventureLevels
                        : kBaseAdventureLevels;
                    final hasUnfinishedAdventure =
                        item.action == HomeActionType.adventure &&
                            progress.completedLevels.length < maxAvailableAdventure;
                    final isBlitzLocked = item.action == HomeActionType.blitz &&
                        !diamondState.blitzUnlocked;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 13),
                      child: GlossyButton(
                        baseColor: item.baseColor,
                        bevelColor: item.bevelColor,
                        height: 54,
                        borderRadius: 14,
                        showNotificationDot:
                            item.showNotificationDot && hasUnfinishedAdventure,
                        onPressed: () => onSelectAction(item.action),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isBlitzLocked ? Icons.lock_rounded : item.icon,
                                color: Colors.white,
                                size: 25,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  _labelForAction(item.action),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                              if (isBlitzLocked) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.32),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.diamond_rounded,
                                        color: Color(0xFF63E6FF),
                                        size: 13,
                                      ),
                                      SizedBox(width: 3),
                                      Text(
                                        '$kDiamondCostBlitzMode',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
        ),
      ),
    );
  }
}
