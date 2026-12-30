import 'cards.dart';

enum Team { player, rival }

class GridPos {
  final int col; // 0..2 (A, B, C)
  final int row; // 0..7 (0..2 Player, 3..4 Neutral M1..M2, 5..7 Rival)

  const GridPos(this.col, this.row);

  String get coordLabel {
    const cols = ['A', 'B', 'C'];
    final colStr = (col >= 0 && col < 3) ? cols[col] : '?';
    return '($colStr,${row + 1})';
  }

  String get playerLocalLabel {
    const cols = ['A', 'B', 'C'];
    return '(${cols[col]},${row + 1})';
  }

  @override
  bool operator ==(Object other) =>
      other is GridPos && other.col == col && other.row == row;

  @override
  int get hashCode => col * 31 + row;
}

class PlotInstance {
  final String uid;
  final Team team;
  final CardDef card;
  int level; // 1 or 2
  int col;   // 0..2
  int row;   // Player: 0..2, Rival: 5..7 (maps to Rival GDD 4..6 -> 5..7 in 0..7)
  int currentHp;
  int maxHp;
  int hatchesUsedThisRound;

  PlotInstance({
    required this.uid,
    required this.team,
    required this.card,
    this.level = 1,
    required this.col,
    required this.row,
  })  : maxHp = card.plotHpForLevel(level),
        currentHp = card.plotHpForLevel(level),
        hatchesUsedThisRound = 0;

  bool get isAlive => currentHp > 0;

  void upgradeToLv2() {
    level = 2;
    maxHp = card.plotHpForLevel(2);
    currentHp = maxHp;
  }

  void restoreForNextRound() {
    maxHp = card.plotHpForLevel(level);
    currentHp = maxHp;
    hatchesUsedThisRound = 0;
  }

  PlotInstance copyForSim() {
    final p = PlotInstance(
      uid: uid,
      team: team,
      card: card,
      level: level,
      col: col,
      row: row,
    );
    p.currentHp = currentHp;
    p.maxHp = maxHp;
    p.hatchesUsedThisRound = hatchesUsedThisRound;
    return p;
  }
}

class UnitInstance {
  final String uid;
  final Team team;
  final UnitTemplate template;
  final String sourcePlotUid;
  int col;
  int row;
  int hp;
  int maxHp;
  int atk;
  UnitSpeed speed;
  int armor;
  int tickCooldown;
  int entangledTicks; // >0 means cannot move or attack
  bool hasCarriedCorpse;
  bool carryingCorpse;
  bool hasPlacedWeb;
  bool isDead;

  UnitInstance({
    required this.uid,
    required this.team,
    required this.template,
    required this.sourcePlotUid,
    required this.col,
    required this.row,
    required this.hp,
    required this.maxHp,
    required this.atk,
    required this.speed,
    this.armor = 0,
  })  : tickCooldown = speed.tickInterval,
        entangledTicks = 0,
        hasCarriedCorpse = false,
        carryingCorpse = false,
        hasPlacedWeb = false,
        isDead = false;
}

class CorpseObject {
  final String uid;
  final int col;
  final int row;
  int remainingTicks; // 6s = 12 ticks

  CorpseObject({
    required this.uid,
    required this.col,
    required this.row,
    this.remainingTicks = 12,
  });
}

class WebTrap {
  final String uid;
  final Team owner;
  final int col;
  final int row;

  WebTrap({
    required this.uid,
    required this.owner,
    required this.col,
    required this.row,
  });
}

class SpawnQueueEntry {
  final String sourcePlotUid;
  final Team team;
  final int col;
  final int row;
  final UnitTemplate template;
  final int bonusAtk;
  final bool speedBoost;

  SpawnQueueEntry({
    required this.sourcePlotUid,
    required this.team,
    required this.col,
    required this.row,
    required this.template,
    required this.bonusAtk,
    required this.speedBoost,
  });
}

class CannibalWarning {
  final Team team;
  final GridPos cannibalPlot;
  final String cannibalName;
  final GridPos victimPlot;
  final String victimUnitName;
  final int remainingFromVictimPlot;
  final int gainHp;
  final int gainAtk;

  const CannibalWarning({
    required this.team,
    required this.cannibalPlot,
    required this.cannibalName,
    required this.victimPlot,
    required this.victimUnitName,
    required this.remainingFromVictimPlot,
    required this.gainHp,
    required this.gainAtk,
  });
}

class RivalIntentMarker {
  final GridPos plotPos;
  final String kind; // 'jumper', 'cannibal', 'web'
  final String label;
  final GridPos? targetPos;

  const RivalIntentMarker({
    required this.plotPos,
    required this.kind,
    required this.label,
    this.targetPos,
  });
}

class RoundAuditLog {
  final int roundNumber;
  final String roundTitle;
  final List<String> playerPlotsSnapshot;
  final List<String> rivalPlotsSnapshot;
  final String? stolenCardTaken;
  final List<String> cannibalEvents;
  final List<String> battleHighlights;
  final int playerPlotHpRemaining;
  final int playerPlotHpMax;
  final int rivalPlotHpRemaining;
  final int rivalPlotHpMax;
  final bool playerWon;
  final String winCondition; // 'Hancur Total' or 'Persentase HP Waktu Habis'
  final int colonyLivesAfter;
  final bool plotsRestoredRuleApplied;

  const RoundAuditLog({
    required this.roundNumber,
    required this.roundTitle,
    required this.playerPlotsSnapshot,
    required this.rivalPlotsSnapshot,
    this.stolenCardTaken,
    required this.cannibalEvents,
    required this.battleHighlights,
    required this.playerPlotHpRemaining,
    required this.playerPlotHpMax,
    required this.rivalPlotHpRemaining,
    required this.rivalPlotHpMax,
    required this.playerWon,
    required this.winCondition,
    required this.colonyLivesAfter,
    required this.plotsRestoredRuleApplied,
  });

  String toReadableText() {
    final buf = StringBuffer();
    buf.writeln('=== RONDE $roundNumber: $roundTitle ===');
    buf.writeln('Hasil: ${playerWon ? "MENANG" : "KALAH"} ($winCondition) | Nyawa Koloni: $colonyLivesAfter');
    buf.writeln('HP Plot Pemain: $playerPlotHpRemaining/$playerPlotHpMax | HP Plot Rival: $rivalPlotHpRemaining/$rivalPlotHpMax');
    buf.writeln('Plot Pemain: ${playerPlotsSnapshot.isEmpty ? "-" : playerPlotsSnapshot.join(", ")}');
    buf.writeln('Plot Rival: ${rivalPlotsSnapshot.join(", ")}');
    if (cannibalEvents.isNotEmpty) {
      buf.writeln('Kanibal: ${cannibalEvents.join(" | ")}');
    }
    if (stolenCardTaken != null) {
      buf.writeln('Kartu Curian Terambil: $stolenCardTaken');
    }
    if (plotsRestoredRuleApplied) {
      buf.writeln('Aturan Prototype Gate 1: Plot pemain yang hancur otomatis dipulihkan untuk ronde berikutnya.');
    }
    for (final h in battleHighlights) {
      buf.writeln(' - $h');
    }
    return buf.toString();
  }
}
