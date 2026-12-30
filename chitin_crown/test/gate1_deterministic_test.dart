import 'package:flutter_test/flutter_test.dart';
import 'package:chitin_crown/engine/battle_sim.dart';
import 'package:chitin_crown/engine/game_state.dart';
import 'package:chitin_crown/models/battle_models.dart';
import 'package:chitin_crown/models/cards.dart';

void main() {
  test('1. Deterministic battle simulation produces identical results on same seed/setup', () {
    final pPlots1 = [
      PlotInstance(uid: 'p1', team: Team.player, card: Gate1Catalog.sarangTentara, level: 1, col: 0, row: 2),
      PlotInstance(uid: 'p2', team: Team.player, card: Gate1Catalog.sarangPekerja, level: 1, col: 1, row: 2),
    ];
    final rPlots1 = [
      PlotInstance(uid: 'r1', team: Team.rival, card: Gate1Catalog.sarangLabaKecilRival, level: 1, col: 0, row: 5),
      PlotInstance(uid: 'r2', team: Team.rival, card: Gate1Catalog.kantungPenenun, level: 1, col: 1, row: 5),
    ];

    final simA = BattleSimulation(
      roundNumber: 1,
      roundTitle: 'Pos Penjaga Pinggir',
      playerPlotsSource: pPlots1,
      rivalPlotsSource: rPlots1,
    )..runToEnd();

    final simB = BattleSimulation(
      roundNumber: 1,
      roundTitle: 'Pos Penjaga Pinggir',
      playerPlotsSource: pPlots1,
      rivalPlotsSource: rPlots1,
    )..runToEnd();

    expect(simA.currentTick, simB.currentTick);
    expect(simA.playerWon, simB.playerWon);
    expect(simA.winCondition, simB.winCondition);
    expect(simA.highlights, simB.highlights);
    for (int i = 0; i < simA.playerPlots.length; i++) {
      expect(simA.playerPlots[i].currentHp, simB.playerPlots[i].currentHp);
    }
  });

  test('2. Cannibal eats 1 unit from neighbor plot, leaves remaining unit, and keeps neighbor plot intact', () {
    final altar = PlotInstance(uid: 'c1', team: Team.player, card: Gate1Catalog.altarBelalang, level: 1, col: 1, row: 1);
    // Neighbor in Depan (col 1, row 2) with 2 workers
    final workerNest = PlotInstance(uid: 'w1', team: Team.player, card: Gate1Catalog.sarangPekerja, level: 1, col: 1, row: 2);

    final preview = BattleSimulation.analyzePreBattle(playerPlots: [altar, workerNest], rivalPlots: []);
    expect(preview.cannibalWarnings.length, 1);
    expect(preview.cannibalWarnings.first.victimPlot, const GridPos(1, 2));
    expect(preview.cannibalWarnings.first.remainingFromVictimPlot, 1);

    final sim = BattleSimulation(
      roundNumber: 1,
      roundTitle: 'Cannibal Check',
      playerPlotsSource: [altar, workerNest],
      rivalPlotsSource: [
        PlotInstance(uid: 'r1', team: Team.rival, card: Gate1Catalog.barikadeSutraRival, level: 1, col: 1, row: 5),
      ],
    );

    // Altar spawned 1 Belalang with 9 + 4 = 13 HP, 3 + 1 = 4 ATK
    final belalang = sim.units.firstWhere((u) => u.template.isCannibal);
    expect(belalang.hp, 13);
    expect(belalang.atk, 4);

    // Worker nest had 2 workers, 1 eaten -> 1 worker spawned, 0 in spawnQueue
    final workers = sim.units.where((u) => u.template.isWorker).toList();
    expect(workers.length, 1);
    expect(sim.spawnQueue.where((q) => q.sourcePlotUid == 'w1').length, 0);
  });

  test('3. Deterministic spawn queue spawns 2nd unit on origin tile after 1st unit advances', () {
    final soldierNest = PlotInstance(uid: 's1', team: Team.player, card: Gate1Catalog.sarangTentara, level: 1, col: 0, row: 2);
    final sim = BattleSimulation(
      roundNumber: 1,
      roundTitle: 'Queue Check',
      playerPlotsSource: [soldierNest],
      rivalPlotsSource: [
        PlotInstance(uid: 'r1', team: Team.rival, card: Gate1Catalog.barikadeSutraRival, level: 1, col: 2, row: 5),
      ],
    );

    expect(sim.units.length, 1);
    expect(sim.spawnQueue.length, 1);
    expect(sim.units.first.row, 2);

    // Tick 1..3: Tentara (Normal = 3 ticks) moves from row 2 -> row 3 on tick 3
    sim.stepTick();
    sim.stepTick();
    sim.stepTick();
    expect(sim.units.first.row, 3);

    // Tick 4: Origin tile (0,2) is now free -> 2nd Tentara spawns at (0,2)!
    sim.stepTick();
    expect(sim.units.length, 2);
    expect(sim.spawnQueue.isEmpty, true);
    expect(sim.units.any((u) => u.col == 0 && u.row == 2), true);
  });

  test('4. Full 5-round Mini-Run simulation with SEED 482910 and complete RoundAuditLog', () {
    final game = Gate1GameState(customSeed: 482910);
    expect(game.drawPile.length + game.hand.length, 12);

    for (int round = 1; round <= 5; round++) {
      expect(game.phase, GamePhase.build);
      // Place affordable cards onto 3x3 deterministically
      int safety = 0;
      while (game.hand.isNotEmpty && safety < 10) {
        safety++;
        bool played = false;
        for (int h = 0; h < game.hand.length; h++) {
          final card = game.hand[h];
          if (game.nectar < card.cost) continue;
          // Try stack Lv.2 first, then empty tile
          for (int r = 2; r >= 0 && !played; r--) {
            for (int c = 0; c < 3 && !played; c++) {
              if (game.canPlayCardOnTile(card, c, r)) {
                played = game.playCard(h, c, r);
              }
            }
          }
          if (played) break;
        }
        if (!played) break;
      }

      game.startBattle();
      game.activeSim!.runToEnd();
      game.finishBattleAndRecordLog();
      expect(game.auditLogs.length, round);

      // Print audit log for verification
      // ignore: avoid_print
      print(game.auditLogs.last.toReadableText());

      game.proceedFromRoundEnd();
      if (game.phase == GamePhase.stealCard) {
        expect(game.stealOfferings.length, 3);
        game.pickStolenCard(game.stealOfferings.first);
      } else if (game.phase == GamePhase.runDefeat || game.phase == GamePhase.runVictory) {
        break;
      }
    }

    expect(game.auditLogs.isNotEmpty, true);
  });
}
