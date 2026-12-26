import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'data/game_data.dart';
import 'models/game_models.dart';
import 'screens/adventure_screen.dart';
import 'screens/game_over_screen.dart';
import 'screens/gameplay_screen.dart';
import 'screens/home_screen.dart';
import 'screens/loading_screen.dart';
import 'services/game_engine.dart';
import 'services/platform_service.dart';
import 'widgets/dialogs.dart';
import 'widgets/glossy_button.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const OpenBlastApp());
}

class OpenBlastApp extends StatelessWidget {
  const OpenBlastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OpenBlast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'sans-serif',
        useMaterial3: true,
      ),
      home: const OpenBlastShell(),
    );
  }
}

class OpenBlastShell extends StatefulWidget {
  const OpenBlastShell({super.key});

  @override
  State<OpenBlastShell> createState() => _OpenBlastShellState();
}

class _OpenBlastShellState extends State<OpenBlastShell>
    with WidgetsBindingObserver {
  final GameEngine _engine = GameEngine();
  AppRoute _route = AppRoute.home;
  PlayerProgress _progress = const PlayerProgress();
  DiamondState _diamondState = const DiamondState();
  GameSettings _settings = const GameSettings();
  int _lastResultDiamondsEarned = 0;
  bool _loaded = false;
  String? _toastMessage;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initData();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _persistActiveSessionIfPlaying();
    }
  }

  String _sessionKeyFor(GameMode mode, {int? levelNumber}) {
    if (mode == GameMode.adventure && levelNumber != null) {
      return 'adventure_$levelNumber';
    }
    if (mode == GameMode.blitz) {
      return 'blitz';
    }
    return 'classic';
  }

  void _persistActiveSessionIfPlaying() {
    if (_route != AppRoute.playing) return;
    if (!_engine.hasActiveProgress) return;
    final key = _sessionKeyFor(
      _engine.mode,
      levelNumber: _engine.currentLevel?.levelNumber,
    );
    PlatformService.instance.saveGameSession(key, _engine.toSessionJson());
  }

  Future<void> _initData() async {
    final splashDelay = Future<void>.delayed(const Duration(milliseconds: 4800));
    final progressFuture = PlatformService.instance.loadProgress();
    final vaultFuture = PlatformService.instance.loadVault();
    final settingsFuture = PlatformService.instance.loadSettings();

    final progress = await progressFuture;
    final vault = await vaultFuture;
    final settings = await settingsFuture;
    // Merge rewarded levels from the signed vault so completed levels stay synced after reinstall.
    final mergedCompleted = {...progress.completedLevels, ...vault.rewardedLevels};
    final highestCompleted = mergedCompleted.isEmpty
        ? 0
        : mergedCompleted.reduce(max);
    final maxAllowed = vault.adventurePackUnlocked
        ? kTotalAdventureLevels
        : kBaseAdventureLevels;
    final mergedUnlocked = max(
      progress.unlockedLevel,
      min(maxAllowed, highestCompleted + 1),
    );
    var updatedProgress = _updateDailyStreak(
      progress.copyWith(
        completedLevels: mergedCompleted,
        unlockedLevel: mergedUnlocked,
      ),
    );
    PlatformService.instance.setBgmEnabled(settings.bgmEnabled);
    if (updatedProgress.lastPlayDate != progress.lastPlayDate ||
        updatedProgress.completedLevels.length != progress.completedLevels.length) {
      await PlatformService.instance.saveProgress(updatedProgress);
    }

    await splashDelay;
    if (!mounted) return;
    setState(() {
      _progress = updatedProgress;
      _diamondState = vault;
      _settings = settings;
      _loaded = true;
    });

    if (vault.tamperedDetected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showMessage(
          'Perubahan tidak sah pada brankas diamond terdeteksi & dipulihkan.',
        );
      });
    }
  }

  PlayerProgress _updateDailyStreak(PlayerProgress current) {
    final now = DateTime.now();
    final todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (current.lastPlayDate == todayKey) return current;

    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

    final newStreak =
        current.lastPlayDate == yesterdayKey ? current.dailyStreak + 1 : 1;
    return current.copyWith(dailyStreak: newStreak, lastPlayDate: todayKey);
  }

  void _clickSfx() {
    PlatformService.instance.playSfx('click', enabled: _settings.soundEnabled);
    PlatformService.instance.triggerHaptic(enabled: _settings.hapticsEnabled);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
    });
  }

  void _dismissToast() {
    _toastTimer?.cancel();
    if (_toastMessage != null && mounted) {
      setState(() => _toastMessage = null);
    }
  }

  void _handleBackNavigation() {
    if (!_loaded) return;
    _clickSfx();
    switch (_route) {
      case AppRoute.adventure:
      case AppRoute.gameOver:
        setState(() => _route = AppRoute.home);
        break;
      case AppRoute.playing:
        _persistActiveSessionIfPlaying();
        setState(() {
          _route = _engine.mode == GameMode.adventure
              ? AppRoute.adventure
              : AppRoute.home;
        });
        break;
      case AppRoute.levelComplete:
        setState(() => _route = AppRoute.adventure);
        break;
      case AppRoute.home:
        break;
    }
  }

  void _updateSettings(GameSettings next) {
    setState(() => _settings = next);
    PlatformService.instance.saveSettings(next);
    PlatformService.instance.setBgmEnabled(next.bgmEnabled);
  }

  void _openSettingsDialog({bool inGameplay = false}) {
    _clickSfx();
    if (inGameplay) {
      _persistActiveSessionIfPlaying();
    }
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (ctx) => SettingsDialog(
        settings: _settings,
        onSettingsChanged: _updateSettings,
        inGameplay: inGameplay,
        onOpenAchievements: _openAchievementsDialog,
        onOpenMoreSettings: _openMoreSettingsDialog,
        onRestart: inGameplay ? _restartCurrentMode : null,
        onGoHome: inGameplay
            ? () {
                _persistActiveSessionIfPlaying();
                setState(() => _route = AppRoute.home);
              }
            : null,
      ),
    );
  }

  void _openAchievementsDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (ctx) => AchievementsDialog(progress: _progress),
    );
  }

  void _openMoreSettingsDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (ctx) => MoreSettingsDialog(
        settings: _settings,
        onSettingsChanged: _updateSettings,
        onResetProgress: () async {
          await PlatformService.instance.resetAllData();
          if (!mounted) return;
          setState(() {
            _progress = _updateDailyStreak(const PlayerProgress());
            _route = AppRoute.home;
          });
          await PlatformService.instance.saveProgress(_progress);
          _showMessage('Progres papan direset. Diamond & kunci mode tetap aman.');
        },
      ),
    );
  }

  Future<void> _confirmUnlock({
    required String title,
    required String description,
    required int cost,
    required String unlockType,
    required VoidCallback onUnlocked,
  }) async {
    if (_diamondState.diamonds < cost) {
      _showMessage(
        'Diamond belum cukup (butuh $cost 💎). Mainkan Petualangan (+10 💎) atau raih tiap 10.000 poin di Klasik (+10 💎)!',
      );
      return;
    }

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => TerracottaModal(
        title: title,
        onClose: () => Navigator.of(ctx).pop(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.diamond_rounded, color: Color(0xFF63E6FF), size: 48),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Saldo saat ini: ${_diamondState.diamonds} 💎',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            GlossyButton(
              baseColor: const Color(0xFF1DB3E6),
              bevelColor: const Color(0xFF0A739C),
              height: 48,
              borderRadius: 12,
              onPressed: () async {
                Navigator.of(ctx).pop();
                final res = await PlatformService.instance.spendDiamonds(
                  cost,
                  unlockType: unlockType,
                );
                if (!mounted) return;
                setState(() => _diamondState = res.state);
                if (res.ok) {
                  PlatformService.instance.playSfx('win', enabled: _settings.soundEnabled);
                  onUnlocked();
                } else {
                  _showMessage('Diamond tidak mencukupi.');
                }
              },
              child: Text(
                'Buka Sekarang ($cost 💎)',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openClassicMode() async {
    final saved = await PlatformService.instance.loadGameSession('classic');
    if (saved != null &&
        _engine.restoreFromJson(saved, expectedMode: GameMode.classic)) {
      if (!mounted) return;
      setState(() => _route = AppRoute.playing);
      return;
    }
    _engine.resetClassic();
    if (!mounted) return;
    setState(() => _route = AppRoute.playing);
  }

  Future<void> _openBlitzMode() async {
    if (!_diamondState.blitzUnlocked) {
      await _confirmUnlock(
        title: 'Mode Ledakan',
        description:
            'Buka mode seru dengan bom waktu, bonus jinakkan bom +120 poin, dan kombo ekstra secara permanen!',
        cost: kDiamondCostBlitzMode,
        unlockType: 'blitz',
        onUnlocked: () {
          _engine.startBlitzMode();
          setState(() => _route = AppRoute.playing);
        },
      );
      return;
    }
    final saved = await PlatformService.instance.loadGameSession('blitz');
    if (saved != null &&
        _engine.restoreFromJson(saved, expectedMode: GameMode.blitz)) {
      if (!mounted) return;
      setState(() => _route = AppRoute.playing);
      return;
    }
    _engine.startBlitzMode();
    if (!mounted) return;
    setState(() => _route = AppRoute.playing);
  }

  Future<void> _handleHomeAction(HomeActionType action) async {
    _clickSfx();
    switch (action) {
      case HomeActionType.adventure:
        setState(() => _route = AppRoute.adventure);
        break;
      case HomeActionType.classic:
        await _openClassicMode();
        break;
      case HomeActionType.blitz:
        await _openBlitzMode();
        break;
      case HomeActionType.achievements:
        _openAchievementsDialog();
        break;
    }
  }

  Future<void> _startAdventureLevel(LevelConfig level, {bool forceFresh = false}) async {
    _clickSfx();
    final key = _sessionKeyFor(GameMode.adventure, levelNumber: level.levelNumber);
    if (!forceFresh) {
      final saved = await PlatformService.instance.loadGameSession(key);
      if (saved != null &&
          _engine.restoreFromJson(
            saved,
            expectedMode: GameMode.adventure,
            level: level,
          )) {
        if (!mounted) return;
        setState(() => _route = AppRoute.playing);
        return;
      }
    } else {
      await PlatformService.instance.clearGameSession(key);
    }
    _engine.startAdventureLevel(level);
    if (!mounted) return;
    setState(() => _route = AppRoute.playing);
  }

  Future<void> _restartCurrentMode() async {
    _clickSfx();
    if (_engine.mode == GameMode.adventure && _engine.currentLevel != null) {
      await _startAdventureLevel(_engine.currentLevel!, forceFresh: true);
    } else if (_engine.mode == GameMode.blitz) {
      await PlatformService.instance.clearGameSession('blitz');
      _engine.startBlitzMode();
      if (!mounted) return;
      setState(() => _route = AppRoute.playing);
    } else {
      await PlatformService.instance.clearGameSession('classic');
      _engine.resetClassic();
      if (!mounted) return;
      setState(() => _route = AppRoute.playing);
    }
  }

  Future<void> _handleRevive() async {
    _clickSfx();
    final res = await PlatformService.instance.spendDiamonds(kDiamondCostRevive);
    if (!mounted) return;
    setState(() => _diamondState = res.state);
    if (!res.ok) {
      _showMessage('Butuh $kDiamondCostRevive 💎 untuk revive.');
      return;
    }
    _engine.revive();
    final sessionKey = _sessionKeyFor(
      _engine.mode,
      levelNumber: _engine.currentLevel?.levelNumber,
    );
    await PlatformService.instance.saveGameSession(sessionKey, _engine.toSessionJson());
    PlatformService.instance.playSfx('combo', enabled: _settings.soundEnabled);
    setState(() => _route = AppRoute.playing);
  }

  Future<void> _handlePiecePlaced(PlacementResult result) async {
    final newBest = max(_progress.bestScore, _engine.score);
    final sessionKey = _sessionKeyFor(
      _engine.mode,
      levelNumber: _engine.currentLevel?.levelNumber,
    );
    var updated = _progress.copyWith(
      bestScore: newBest,
      totalLinesCleared: _progress.totalLinesCleared + result.linesCleared,
      maxCombo: max(_progress.maxCombo, result.newCombo),
    );

    if (result.isLevelComplete && _engine.currentLevel != null) {
      final lvl = _engine.currentLevel!.levelNumber;
      final claim = await PlatformService.instance.claimAdventureReward(
        lvl,
        kDiamondRewardAdventure,
      );
      final awardedAmount = claim.awarded ? kDiamondRewardAdventure : 0;
      final completed = {
        ...updated.completedLevels,
        ...claim.state.rewardedLevels,
        lvl,
      };
      final maxReachable = claim.state.adventurePackUnlocked
          ? kTotalAdventureLevels
          : kBaseAdventureLevels;
      final nextUnlocked = min(
        maxReachable,
        max(updated.unlockedLevel, lvl + 1),
      );
      updated = updated.copyWith(
        completedLevels: completed,
        unlockedLevel: nextUnlocked,
        gamesPlayed: updated.gamesPlayed + 1,
      );
      PlatformService.instance.clearGameSession(sessionKey);
      PlatformService.instance.playSfx('win', enabled: _settings.soundEnabled);
      if (!mounted) return;
      setState(() {
        _diamondState = claim.state;
        _progress = updated;
        _lastResultDiamondsEarned = awardedAmount;
        _route = AppRoute.levelComplete;
      });
      PlatformService.instance.saveProgress(updated);
      if (!claim.awarded) {
        _showMessage('Hadiah diamond level ini sudah pernah diklaim.');
      }
      return;
    }

    // Award diamonds for non-Adventure modes (Classic 10,000-point milestones).
    if (result.diamondsEarned > 0) {
      final vault = await PlatformService.instance.earnDiamonds(result.diamondsEarned);
      if (mounted) {
        setState(() => _diamondState = vault);
      }
    }

    if (result.isGameOver) {
      updated = updated.copyWith(gamesPlayed: updated.gamesPlayed + 1);
      // Save board state temporarily? No—clear saved session on defeat so restarting begins clean.
      PlatformService.instance.clearGameSession(sessionKey);
      PlatformService.instance.playSfx('gameover', enabled: _settings.soundEnabled);
      if (!mounted) return;
      setState(() {
        _progress = updated;
        _lastResultDiamondsEarned = result.diamondsEarned;
        _route = AppRoute.gameOver;
      });
      PlatformService.instance.saveProgress(updated);
      return;
    }

    // Immediately save active run after every valid move (safe against force-close).
    PlatformService.instance.saveGameSession(sessionKey, _engine.toSessionJson());
    if (!mounted) return;
    setState(() => _progress = updated);
    PlatformService.instance.saveProgress(updated);
  }

  void _handleResultPrimaryAction() {
    _clickSfx();
    if (_route == AppRoute.levelComplete && _engine.currentLevel != null) {
      final nextLevelNum = _engine.currentLevel!.levelNumber + 1;
      final maxAllowed = _diamondState.adventurePackUnlocked
          ? kTotalAdventureLevels
          : kBaseAdventureLevels;
      if (nextLevelNum <= maxAllowed) {
        _startAdventureLevel(kAdventureLevels[nextLevelNum - 1]);
        return;
      }
      setState(() => _route = AppRoute.adventure);
      return;
    }
    _restartCurrentMode();
  }

  @override
  Widget build(BuildContext context) {
    final canPopApp = _loaded && _route == AppRoute.home;

    return PopScope(
      canPop: canPopApp,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackNavigation();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: !_loaded
                  ? const KeyedSubtree(
                      key: ValueKey('loading'),
                      child: LoadingScreen(),
                    )
                  : KeyedSubtree(
                      key: ValueKey(_route),
                      child: _buildCurrentView(),
                    ),
            ),
            if (_toastMessage != null)
              Positioned(
                left: 18,
                right: 18,
                bottom: 24,
                child: SafeArea(
                  top: false,
                  child: GestureDetector(
                    onTap: _dismissToast,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xEE10244E),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF63E6FF).withValues(alpha: 0.75),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.38),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFF63E6FF),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _toastMessage!,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.close_rounded,
                            color: Colors.white60,
                            size: 18,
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

  Widget _buildCurrentView() {
    switch (_route) {
      case AppRoute.home:
        return HomeScreen(
          progress: _progress,
          diamondState: _diamondState,
          onOpenSettings: () => _openSettingsDialog(inGameplay: false),
          onSelectAction: _handleHomeAction,
        );
      case AppRoute.adventure:
        return AdventureScreen(
          progress: _progress,
          diamondState: _diamondState,
          onBack: () {
            _clickSfx();
            setState(() => _route = AppRoute.home);
          },
          onStartLevel: (level) => _startAdventureLevel(level),
          onUnlockExpansion: () {
            _confirmUnlock(
              title: 'Level 97–200',
              description:
                  'Buka ekspansi 104 level Master & Legenda secara permanen dengan 100 Diamond!',
              cost: kDiamondCostAdventureExpansion,
              unlockType: 'adventurePack',
              onUnlocked: () {
                setState(() {
                  _progress = _progress.copyWith(
                    unlockedLevel: max(_progress.unlockedLevel, 97),
                  );
                });
                PlatformService.instance.saveProgress(_progress);
                _showMessage('Ekspansi Level 97–200 berhasil dibuka!');
              },
            );
          },
        );
      case AppRoute.playing:
        return GameplayScreen(
          engine: _engine,
          progress: _progress,
          diamondState: _diamondState,
          settings: _settings,
          onOpenSettings: () => _openSettingsDialog(inGameplay: true),
          onPiecePlaced: _handlePiecePlaced,
          onBackFromAdventure: () {
            _clickSfx();
            _persistActiveSessionIfPlaying();
            setState(() => _route = AppRoute.adventure);
          },
        );
      case AppRoute.gameOver:
        return ResultScreen(
          isLevelComplete: false,
          score: _engine.score,
          bestScore: _progress.bestScore,
          isNewBest: _engine.achievedNewBestThisRun,
          diamonds: _diamondState.diamonds,
          diamondsEarned: _lastResultDiamondsEarned,
          onRevive: _handleRevive,
          onPrimaryAction: _handleResultPrimaryAction,
          onGoHome: () {
            _clickSfx();
            setState(() => _route = AppRoute.home);
          },
        );
      case AppRoute.levelComplete:
        return ResultScreen(
          isLevelComplete: true,
          levelNumber: _engine.currentLevel?.levelNumber,
          score: _engine.score,
          bestScore: _progress.bestScore,
          isNewBest: _engine.achievedNewBestThisRun,
          diamonds: _diamondState.diamonds,
          diamondsEarned: _lastResultDiamondsEarned,
          onPrimaryAction: _handleResultPrimaryAction,
          onGoHome: () {
            _clickSfx();
            setState(() => _route = AppRoute.home);
          },
        );
    }
  }
}
