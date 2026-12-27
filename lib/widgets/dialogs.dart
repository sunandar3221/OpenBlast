import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/game_data.dart';
import '../models/game_models.dart';
import '../services/app_localizations.dart';
import '../services/platform_service.dart';
import '../theme/app_theme.dart';
import 'glossy_button.dart';

const String kGitHubRepoUrl = 'https://github.com/sunandar3221/OpenBlast';

/// Shared terracotta/wood-framed modal dialog container matching the reference Settings style.
class TerracottaModal extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  final Widget child;
  final double maxWidth;

  const TerracottaModal({
    super.key,
    required this.title,
    required this.onClose,
    required this.child,
    this.maxWidth = 340,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.modalFrame,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.48),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(9, 10, 9, 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
                child: Row(
                  children: [
                    const SizedBox(width: 28),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.modalTitle,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onClose,
                      behavior: HitTestBehavior.opaque,
                      child: const Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.modalTitle,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.modalBody,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppColors.modalFrameShadow,
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings modal matching the reference layout with Language picker & GitHub repo link.
class SettingsDialog extends StatefulWidget {
  final AppStrings strings;
  final GameSettings settings;
  final ValueChanged<GameSettings> onSettingsChanged;
  final VoidCallback onOpenAchievements;
  final VoidCallback onOpenMoreSettings;
  final VoidCallback onOpenLanguagePicker;
  final bool inGameplay;
  final VoidCallback? onRestart;
  final VoidCallback? onGoHome;

  const SettingsDialog({
    super.key,
    required this.strings,
    required this.settings,
    required this.onSettingsChanged,
    required this.onOpenAchievements,
    required this.onOpenMoreSettings,
    required this.onOpenLanguagePicker,
    this.inGameplay = false,
    this.onRestart,
    this.onGoHome,
  });

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late GameSettings _local;

  @override
  void initState() {
    super.initState();
    _local = widget.settings;
  }

  void _toggleSound() {
    setState(() => _local = _local.copyWith(soundEnabled: !_local.soundEnabled));
    widget.onSettingsChanged(_local);
  }

  void _toggleBgm() {
    setState(() => _local = _local.copyWith(bgmEnabled: !_local.bgmEnabled));
    widget.onSettingsChanged(_local);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return TerracottaModal(
      title: s.settingsTitle,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _ToggleTile(
                  icon: Icons.volume_up_rounded,
                  label: s.sound,
                  enabled: _local.soundEnabled,
                  onTap: _toggleSound,
                ),
              ),
              Expanded(
                child: _ToggleTile(
                  icon: Icons.music_note_rounded,
                  label: s.music,
                  enabled: _local.bgmEnabled,
                  onTap: _toggleBgm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF7D4335), thickness: 1.5, height: 1),
          const SizedBox(height: 14),
          // Language picker button
          GlossyButton(
            baseColor: AppColors.cyanBtn,
            bevelColor: AppColors.cyanBtnBevel,
            height: 46,
            borderRadius: 12,
            onPressed: () {
              Navigator.of(context).pop();
              widget.onOpenLanguagePicker();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.language_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${s.language}: ${s.currentLanguageLabel}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          GlossyButton(
            baseColor: AppColors.greenBtn,
            bevelColor: AppColors.greenBtnBevel,
            height: 48,
            borderRadius: 12,
            onPressed: () {
              Navigator.of(context).pop();
              widget.onOpenAchievements();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 23),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    s.achievementsTitle,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GlossyButton(
            baseColor: AppColors.greenBtn,
            bevelColor: AppColors.greenBtnBevel,
            height: 48,
            borderRadius: 12,
            onPressed: () {
              Navigator.of(context).pop();
              widget.onOpenMoreSettings();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.settings_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    s.moreSettings,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GlossyButton(
            baseColor: const Color(0xFF2D333B),
            bevelColor: const Color(0xFF1B1F24),
            height: 44,
            borderRadius: 12,
            onPressed: () async {
              final opened = await PlatformService.instance.openUrl(kGitHubRepoUrl);
              if (!context.mounted) return;
              if (!opened) {
                await Clipboard.setData(const ClipboardData(text: kGitHubRepoUrl));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(milliseconds: 2200),
                      content: Text(s.githubCopied),
                    ),
                  );
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.code_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    s.githubRepo,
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
          ),
          if (widget.inGameplay) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GlossyButton(
                    baseColor: AppColors.orangeBtn,
                    bevelColor: AppColors.orangeBtnBevel,
                    height: 44,
                    borderRadius: 11,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onRestart?.call();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.refresh_rounded, color: Colors.white, size: 19),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              s.restart,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GlossyButton(
                    baseColor: AppColors.cyanBtn,
                    bevelColor: AppColors.cyanBtnBevel,
                    height: 44,
                    borderRadius: 11,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onGoHome?.call();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.home_rounded, color: Colors.white, size: 19),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              s.home,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Scrollable language picker dialog supporting Auto (default) + 11 languages.
class LanguageDialog extends StatelessWidget {
  final AppStrings strings;
  final AppLanguage currentSelected;
  final ValueChanged<AppLanguage> onSelectLanguage;

  const LanguageDialog({
    super.key,
    required this.strings,
    required this.currentSelected,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedAuto = resolveAppLanguage(AppLanguage.auto);

    return TerracottaModal(
      title: strings.languageTitle,
      maxWidth: 350,
      onClose: () => Navigator.of(context).pop(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 370),
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: AppLanguage.values.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final lang = AppLanguage.values[index];
            final selected = lang == currentSelected;
            final title = lang == AppLanguage.auto
                ? '${lang.nativeName} (${resolvedAuto.nativeName})'
                : lang.nativeName;

            return GestureDetector(
              onTap: () {
                onSelectLanguage(lang);
                Navigator.of(context).pop();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF6B3D32)
                      : AppColors.modalPanel.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? AppColors.gold : Colors.white12,
                    width: selected ? 1.8 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      lang == AppLanguage.auto
                          ? Icons.phonelink_setup_rounded
                          : Icons.language_rounded,
                      color: selected ? AppColors.gold : Colors.white70,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: selected ? Colors.white : Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          if (lang == AppLanguage.auto) ...[
                            const SizedBox(height: 2),
                            Text(
                              strings.languageAutoDesc,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (selected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.gold,
                        size: 22,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                color: Colors.white.withValues(alpha: enabled ? 1.0 : 0.72),
                size: 46,
              ),
              if (!enabled)
                Transform.rotate(
                  angle: -0.78,
                  child: Container(
                    width: 48,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF2424),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Medals & Achievements dialog driven by structured kAchievements array.
class AchievementsDialog extends StatelessWidget {
  final AppStrings strings;
  final PlayerProgress progress;

  const AchievementsDialog({
    super.key,
    required this.strings,
    required this.progress,
  });

  int _currentMetric(String key) {
    switch (key) {
      case 'gamesPlayed':
        return progress.gamesPlayed;
      case 'totalLinesCleared':
        return progress.totalLinesCleared;
      case 'maxCombo':
        return progress.maxCombo;
      case 'bestScore':
        return progress.bestScore;
      case 'completedLevels':
        return progress.completedLevels.length;
      default:
        return 0;
    }
  }

  IconData _iconFor(AchievementIconType type) {
    switch (type) {
      case AchievementIconType.sparkles:
        return Icons.auto_awesome_rounded;
      case AchievementIconType.layers:
        return Icons.layers_rounded;
      case AchievementIconType.flame:
        return Icons.local_fire_department_rounded;
      case AchievementIconType.crown:
        return Icons.workspace_premium_rounded;
      case AchievementIconType.compass:
        return Icons.explore_rounded;
      case AchievementIconType.trophy:
        return Icons.emoji_events_rounded;
      case AchievementIconType.star:
        return Icons.star_rounded;
      case AchievementIconType.bolt:
        return Icons.bolt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final unlockedCount = kAchievements
        .where((a) => _currentMetric(a.metricKey) >= a.targetValue)
        .length;

    return TerracottaModal(
      title: s.achievementsTitle,
      maxWidth: 360,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.modalPanel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.unlockedProgress(unlockedCount, kAchievements.length),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.gold,
                  ),
                ),
                Text(
                  s.streakDays(progress.dailyStreak),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 330),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: kAchievements.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = kAchievements[index];
                final current = _currentMetric(item.metricKey).clamp(0, item.targetValue);
                final unlocked = current >= item.targetValue;
                final ratio = item.targetValue == 0 ? 1.0 : current / item.targetValue;

                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: unlocked
                        ? const Color(0xFF6B3D32)
                        : AppColors.modalPanel.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: unlocked ? AppColors.gold : Colors.white12,
                      width: unlocked ? 1.4 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: unlocked
                              ? AppColors.gold.withValues(alpha: 0.22)
                              : Colors.black26,
                        ),
                        child: Icon(
                          _iconFor(item.iconType),
                          color: unlocked ? AppColors.gold : Colors.white38,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.achievementTitle(item.id),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: unlocked ? Colors.white : Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.achievementDesc(item.id),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.white60,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 5,
                                backgroundColor: Colors.black26,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  unlocked ? AppColors.gold : AppColors.tealBtn,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        unlocked ? '✓' : '$current/${item.targetValue}',
                        style: TextStyle(
                          fontSize: unlocked ? 18 : 11,
                          fontWeight: FontWeight.w800,
                          color: unlocked ? AppColors.gold : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Secondary options dialog (Vibration toggle, Reset progress, App info).
class MoreSettingsDialog extends StatefulWidget {
  final AppStrings strings;
  final GameSettings settings;
  final ValueChanged<GameSettings> onSettingsChanged;
  final VoidCallback onResetProgress;

  const MoreSettingsDialog({
    super.key,
    required this.strings,
    required this.settings,
    required this.onSettingsChanged,
    required this.onResetProgress,
  });

  @override
  State<MoreSettingsDialog> createState() => _MoreSettingsDialogState();
}

class _MoreSettingsDialogState extends State<MoreSettingsDialog> {
  late GameSettings _local;
  bool _confirmingReset = false;

  @override
  void initState() {
    super.initState();
    _local = widget.settings;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return TerracottaModal(
      title: s.moreSettingsTitle,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.modalPanel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.vibration_rounded, color: Colors.white, size: 22),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          s.vibration,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _local.hapticsEnabled,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.greenBtn,
                  onChanged: (v) {
                    setState(() => _local = _local.copyWith(hapticsEnabled: v));
                    widget.onSettingsChanged(_local);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.modalPanel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OpenBlast v1.0.0',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.aboutDescription,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.white70,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!_confirmingReset)
            GlossyButton(
              baseColor: const Color(0xFFD93F3F),
              bevelColor: const Color(0xFF941F1F),
              height: 46,
              borderRadius: 12,
              onPressed: () => setState(() => _confirmingReset = true),
              child: Text(
                s.resetAllProgress,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            )
          else
            Column(
              children: [
                Text(
                  s.resetConfirmQuestion,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GlossyButton(
                        baseColor: const Color(0xFF6B778D),
                        bevelColor: const Color(0xFF475061),
                        height: 42,
                        borderRadius: 10,
                        onPressed: () => setState(() => _confirmingReset = false),
                        child: Text(
                          s.cancel,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GlossyButton(
                        baseColor: const Color(0xFFD93F3F),
                        bevelColor: const Color(0xFF941F1F),
                        height: 42,
                        borderRadius: 10,
                        onPressed: () {
                          widget.onResetProgress();
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          s.confirmDelete,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
