import '../models/battle_models.dart';
import '../models/cards.dart';
import 'battle_sim.dart';
import 'rival_formations.dart';
import 'seed_rng.dart';

enum GamePhase {
  build,      // Fase susun wilayah 3x3
  battle,     // Pertempuran otomatis berjalan
  roundEnd,   // Ringkasan sebab-akibat & log ronde
  stealCard,  // Pilih 1 dari 3 kartu curian Arachnid/Mantis
  runVictory, // Menang Ronde 5
  runDefeat,  // Nyawa Koloni habis (0)
}

class Gate1GameState {
  final int seed;
  late final SeedRng rng;

  int currentRound = 1;
  static const int maxRounds = 5;
  int colonyLives = 3;
  int nectar = 3;

  final List<CardDef> drawPile = [];
  final List<CardDef> hand = [];
  final List<CardDef> discardPile = [];

  final List<PlotInstance> playerPlots = [];
  List<PlotInstance> rivalPlots = [];
  String rivalRoundTitle = '';

  int? pheromoneRow;
  int? pheromoneCol;

  GamePhase phase = GamePhase.build;
  BattleSimulation? activeSim;
  List<CardDef> stealOfferings = [];
  String? lastStolenCardName;

  final List<RoundAuditLog> auditLogs = [];
  int _plotUidCounter = 0;

  Gate1GameState({int? customSeed}) : seed = customSeed ?? 482910 {
    rng = SeedRng(seed);
    _startNewRun();
  }

  void _startNewRun() {
    drawPile
      ..clear()
      ..addAll(Gate1Catalog.buildInitialAntDeck());
    rng.shuffle(drawPile);
    hand.clear();
    discardPile.clear();
    playerPlots.clear();
    auditLogs.clear();
    currentRound = 1;
    colonyLives = 3;
    _setupRound(1);
  }

  void _setupRound(int round) {
    currentRound = round;
    nectar = 3;
    pheromoneRow = null;
    pheromoneCol = null;
    lastStolenCardName = null;

    // Restore all player plots for Gate 1 prototype rule
    for (final p in playerPlots) {
      p.restoreForNextRound();
    }

    final rivalCfg = RivalFormations.forRound(round);
    rivalRoundTitle = rivalCfg.title;
    rivalPlots = rivalCfg.plots;

    _drawCards(4);
    phase = GamePhase.build;
  }

  void _drawCards(int count) {
    for (int i = 0; i < count; i++) {
      if (drawPile.isEmpty) {
        if (discardPile.isEmpty) break;
        drawPile.addAll(discardPile);
        discardPile.clear();
        rng.shuffle(drawPile);
      }
      hand.add(drawPile.removeLast());
    }
  }

  PlotInstance? playerPlotAt(int col, int row) {
    for (final p in playerPlots) {
      if (p.col == col && p.row == row) return p;
    }
    return null;
  }

  bool get isPlayerGridFull => playerPlots.length >= 9;

  bool canPlayCardOnTile(CardDef card, int col, int row) {
    if (phase != GamePhase.build) return false;
    if (nectar < card.cost) return false;

    if (!card.isPlotCard) {
      // Jejak Feromon decree can target any tile in row 0..2 / col 0..2
      return col >= 0 && col < 3 && row >= 0 && row < 3;
    }

    final existing = playerPlotAt(col, row);
    if (existing == null) return true;
    if (existing.card.id == card.id) {
      return existing.level < 2; // Stack Lv.1 -> Lv.2
    }
    // Different card on occupied tile -> Kompos & Ganti allowed when grid is full (or anytime with confirm)
    return isPlayerGridFull;
  }

  /// Plays a card from hand onto (col, row). Returns true if succeeded.
  bool playCard(int handIndex, int col, int row, {bool decreeTargetRow = true}) {
    if (handIndex < 0 || handIndex >= hand.length) return false;
    final card = hand[handIndex];
    if (!canPlayCardOnTile(card, col, row)) return false;

    if (!card.isPlotCard) {
      nectar -= card.cost;
      if (decreeTargetRow) {
        pheromoneRow = row;
      } else {
        pheromoneCol = col;
      }
      discardPile.add(hand.removeAt(handIndex));
      return true;
    }

    final existing = playerPlotAt(col, row);
    if (existing == null) {
      nectar -= card.cost;
      _plotUidCounter++;
      playerPlots.add(PlotInstance(
        uid: 'p_$_plotUidCounter',
        team: Team.player,
        card: card,
        level: 1,
        col: col,
        row: row,
      ));
      hand.removeAt(handIndex);
      return true;
    }

    if (existing.card.id == card.id && existing.level < 2) {
      nectar -= card.cost;
      existing.upgradeToLv2();
      hand.removeAt(handIndex);
      return true;
    }

    if (isPlayerGridFull) {
      // Kompos & Ganti
      nectar -= card.cost;
      playerPlots.remove(existing);
      _plotUidCounter++;
      playerPlots.add(PlotInstance(
        uid: 'p_$_plotUidCounter',
        team: Team.player,
        card: card,
        level: 1,
        col: col,
        row: row,
      ));
      hand.removeAt(handIndex);
      return true;
    }

    return false;
  }

  ({
    List<CannibalWarning> cannibalWarnings,
    List<RivalIntentMarker> rivalIntents,
  }) getPreBattlePreview() {
    return BattleSimulation.analyzePreBattle(
      playerPlots: playerPlots,
      rivalPlots: rivalPlots,
    );
  }

  void startBattle() {
    if (phase != GamePhase.build) return;

    // Discard unused hand & burn remaining nectar
    discardPile.addAll(hand);
    hand.clear();
    nectar = 0;

    activeSim = BattleSimulation(
      roundNumber: currentRound,
      roundTitle: rivalRoundTitle,
      playerPlotsSource: playerPlots,
      rivalPlotsSource: rivalPlots,
      pheromoneRow: pheromoneRow,
      pheromoneCol: pheromoneCol,
    );
    phase = GamePhase.battle;
  }

  void finishBattleAndRecordLog() {
    final sim = activeSim;
    if (sim == null || !sim.isFinished) return;

    if (!sim.playerWon) {
      colonyLives = (colonyLives - 1).clamp(0, 3);
    }

    final pRem = sim.playerPlots.fold<int>(0, (s, p) => s + p.currentHp);
    final pMax = sim.playerPlots.fold<int>(0, (s, p) => s + p.maxHp);
    final rRem = sim.rivalPlots.fold<int>(0, (s, p) => s + p.currentHp);
    final rMax = sim.rivalPlots.fold<int>(0, (s, p) => s + p.maxHp);

    final anyPlayerPlotDestroyed = sim.playerPlots.any((p) => p.currentHp <= 0);

    final pSnap = sim.playerPlots
        .map((p) => '${p.card.name} Lv.${p.level} ${GridPos(p.col, p.row).coordLabel} (${p.currentHp}/${p.maxHp})')
        .toList();
    final rSnap = sim.rivalPlots
        .map((p) => '${p.card.name} Lv.${p.level} ${GridPos(p.col, p.row).coordLabel} (${p.currentHp}/${p.maxHp})')
        .toList();

    auditLogs.add(RoundAuditLog(
      roundNumber: currentRound,
      roundTitle: rivalRoundTitle,
      playerPlotsSnapshot: pSnap,
      rivalPlotsSnapshot: rSnap,
      stolenCardTaken: null,
      cannibalEvents: List.from(sim.cannibalEvents),
      battleHighlights: sim.highlights.take(5).toList(),
      playerPlotHpRemaining: pRem,
      playerPlotHpMax: pMax,
      rivalPlotHpRemaining: rRem,
      rivalPlotHpMax: rMax,
      playerWon: sim.playerWon,
      winCondition: sim.winCondition,
      colonyLivesAfter: colonyLives,
      plotsRestoredRuleApplied: anyPlayerPlotDestroyed && colonyLives > 0 && currentRound < maxRounds,
    ));

    phase = GamePhase.roundEnd;
  }

  void proceedFromRoundEnd() {
    if (colonyLives <= 0) {
      phase = GamePhase.runDefeat;
      return;
    }

    final lastLog = auditLogs.last;
    if (currentRound >= maxRounds) {
      if (lastLog.playerWon) {
        phase = GamePhase.runVictory;
      } else {
        // Lost Round 5 but still has lives -> retry Round 5 or defeat?
        // In Gate 1: Round 5 is the final battle; if lives > 0, let player retry Round 5 or advance if won.
        _setupRound(currentRound);
      }
      return;
    }

    if (lastLog.playerWon) {
      // Offer 3 of 4 stealable Arachnid/Mantis cards deterministically
      final pool = List<CardDef>.from(Gate1Catalog.stealablePool);
      rng.shuffle(pool);
      stealOfferings = pool.take(3).toList();
      phase = GamePhase.stealCard;
    } else {
      // Lost round 1..4 but lives > 0 -> advance or retry same round; advancing keeps 5-round pace
      _setupRound(currentRound + 1);
    }
  }

  void pickStolenCard(CardDef chosen) {
    discardPile.add(chosen);
    lastStolenCardName = chosen.name;
    // Update last audit log with chosen stolen card
    if (auditLogs.isNotEmpty) {
      final prev = auditLogs.removeLast();
      auditLogs.add(RoundAuditLog(
        roundNumber: prev.roundNumber,
        roundTitle: prev.roundTitle,
        playerPlotsSnapshot: prev.playerPlotsSnapshot,
        rivalPlotsSnapshot: prev.rivalPlotsSnapshot,
        stolenCardTaken: chosen.name,
        cannibalEvents: prev.cannibalEvents,
        battleHighlights: prev.battleHighlights,
        playerPlotHpRemaining: prev.playerPlotHpRemaining,
        playerPlotHpMax: prev.playerPlotHpMax,
        rivalPlotHpRemaining: prev.rivalPlotHpRemaining,
        rivalPlotHpMax: prev.rivalPlotHpMax,
        playerWon: prev.playerWon,
        winCondition: prev.winCondition,
        colonyLivesAfter: prev.colonyLivesAfter,
        plotsRestoredRuleApplied: prev.plotsRestoredRuleApplied,
      ));
    }
    _setupRound(currentRound + 1);
  }
}
