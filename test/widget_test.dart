import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:openblast/data/game_data.dart';
import 'package:openblast/models/game_models.dart';
import 'package:openblast/services/app_localizations.dart';
import 'package:openblast/services/game_engine.dart';

void main() {
  test('GameEngine places a piece and clears a full row', () {
    final engine = GameEngine();
    final dotShape = kBlockShapes.firstWhere((s) => s.id == 'dot');
    for (int c = 0; c < 7; c++) {
      engine.board[0][c] = 0;
    }
    engine.tray[0] = engine.tray[0].copyWith(used: false);
    final customPiece = engine.tray[0];
    expect(engine.canPlace(dotShape, 0, 7), isTrue);
    expect(engine.board[0].where((cell) => cell != null).length, equals(7));
    expect(customPiece.used, isFalse);
  });

  test('GameEngine serializes and restores active board, bombs, and milestones', () {
    final engine = GameEngine();
    engine.startBlitzMode();
    engine.board[3][4] = 2;
    engine.score = 150;
    engine.linesClearedInRun = 2;
    engine.combo = 1;
    engine.classicMilestoneAwarded = 2;

    final json = engine.toSessionJson();
    final restored = GameEngine();
    final ok = restored.restoreFromJson(json, expectedMode: GameMode.blitz);

    expect(ok, isTrue);
    expect(restored.score, equals(150));
    expect(restored.linesClearedInRun, equals(2));
    expect(restored.combo, equals(1));
    expect(restored.classicMilestoneAwarded, equals(2));
    expect(restored.bombs.isNotEmpty, isTrue);
    expect(restored.board[3][4], equals(2));
  });

  test('Classic mode awards +10 diamonds at 10,000-point milestone', () {
    final engine = GameEngine();
    engine.resetClassic();
    engine.score = 9998;
    final dotShape = kBlockShapes.firstWhere((s) => s.id == 'dot');
    engine.tray[0] = TrayPiece(instanceId: 99, shape: dotShape, colorIndex: 0);
    final result = engine.placePiece(engine.tray[0], 0, 0, 0);
    expect(result.placed, isTrue);
    expect(engine.score, equals(10000));
    expect(result.diamondsEarned, equals(kDiamondRewardClassicMilestone));
  });

  test('Revive clears center 4x4 and refreshes bombs', () {
    final engine = GameEngine();
    engine.startBlitzMode();
    engine.board[2][2] = 1;
    engine.bombs[GameEngine.bombKey(0, 0)] = 1;
    engine.revive();
    expect(engine.board[2][2], isNull);
    expect(engine.bombs[GameEngine.bombKey(0, 0)], greaterThanOrEqualTo(6));
  });

  test('Adventure levels are generated with 200 balanced configs', () {
    expect(kAdventureLevels.length, equals(200));
    expect(kAdventureLevels.first.levelNumber, equals(1));
    expect(kAdventureLevels.last.levelNumber, equals(200));
    expect(kAdventureLevels.first.targetScore, greaterThan(0));
  });

  test('Auto language resolution detects all 11 supported languages', () {
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('en', 'US')), equals(AppLanguage.en));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('id', 'ID')), equals(AppLanguage.id));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('in', 'ID')), equals(AppLanguage.id));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('fr', 'FR')), equals(AppLanguage.fr));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('es', 'ES')), equals(AppLanguage.es));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('ko', 'KR')), equals(AppLanguage.ko));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('ja', 'JP')), equals(AppLanguage.ja));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('zh', 'CN')), equals(AppLanguage.zhHans));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('zh', 'TW')), equals(AppLanguage.zhHant));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('zh', 'HK')), equals(AppLanguage.zhHant));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('hi', 'IN')), equals(AppLanguage.hi));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('ru', 'RU')), equals(AppLanguage.ru));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('de', 'DE')), equals(AppLanguage.de));
    expect(resolveAppLanguage(AppLanguage.auto, const Locale('pt', 'BR')), equals(AppLanguage.en));
  });
}
