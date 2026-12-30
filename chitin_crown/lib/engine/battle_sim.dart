import '../models/battle_models.dart';
import '../models/cards.dart';

class BattleSimulation {
  static const int cols = 3;
  static const int rows = 8;
  static const int maxTicks = 60; // 30 seconds at 0.5s/tick

  final int roundNumber;
  final String roundTitle;
  final List<PlotInstance> playerPlots;
  final List<PlotInstance> rivalPlots;
  final int? pheromoneRow; // 0..2 if Jejak Feromon applied to a row
  final int? pheromoneCol; // 0..2 if Jejak Feromon applied to a col

  final List<UnitInstance> units = [];
  final List<SpawnQueueEntry> spawnQueue = [];
  final List<CorpseObject> corpses = [];
  final List<WebTrap> webs = [];
  final List<String> cannibalEvents = [];
  final List<String> highlights = [];

  int currentTick = 0;
  bool isFinished = false;
  bool playerWon = false;
  String winCondition = '';
  int _uidCounter = 0;

  BattleSimulation({
    required this.roundNumber,
    required this.roundTitle,
    required List<PlotInstance> playerPlotsSource,
    required List<PlotInstance> rivalPlotsSource,
    this.pheromoneRow,
    this.pheromoneCol,
  })  : playerPlots = playerPlotsSource.map((p) => p.copyForSim()).toList(),
        rivalPlots = rivalPlotsSource.map((p) => p.copyForSim()).toList() {
    _initializePreBattle();
  }

  String _nextUid(String prefix) {
    _uidCounter++;
    return '${prefix}_$_uidCounter';
  }

  static List<GridPos> _orthogonalNeighbors(int col, int row, Team team) {
    // Priority: Depan > Kiri > Kanan > Belakang
    final forwardRow = team == Team.player ? row + 1 : row - 1;
    final backwardRow = team == Team.player ? row - 1 : row + 1;
    return [
      GridPos(col, forwardRow),
      GridPos(col - 1, row),
      GridPos(col + 1, row),
      GridPos(col, backwardRow),
    ];
  }

  /// Computes deterministic pre-battle Cannibal warnings and Rival intent markers
  /// so the player can inspect threats BEFORE pressing TEMPUR.
  static ({
    List<CannibalWarning> cannibalWarnings,
    List<RivalIntentMarker> rivalIntents,
  }) analyzePreBattle({
    required List<PlotInstance> playerPlots,
    required List<PlotInstance> rivalPlots,
  }) {
    final warnings = <CannibalWarning>[];
    final intents = <RivalIntentMarker>[];

    void scanTeam(List<PlotInstance> plots, Team team) {
      final consumedCountByPlot = <String, int>{};
      for (final p in plots) {
        if (p.card.type != CardType.troopCannibal) continue;
        final neighbors = _orthogonalNeighbors(p.col, p.row, team);
        for (final nPos in neighbors) {
          final victim = plots.where((v) => v.col == nPos.col && v.row == nPos.row).firstOrNull;
          if (victim == null) continue;
          if (victim.card.cost > 1) continue;
          final totalSpawns = victim.card.spawnCountForLevel(victim.level);
          final alreadyConsumed = consumedCountByPlot[victim.uid] ?? 0;
          if (totalSpawns - alreadyConsumed <= 0) continue;
          final template = victim.card.unitForLevel(victim.level);
          if (template == null) continue;

          consumedCountByPlot[victim.uid] = alreadyConsumed + 1;
          final mult = p.level >= 2 ? 1.5 : 1.0;
          final gainHp = (template.maxHp * mult).round();
          final gainAtk = (template.atk * mult).round();

          warnings.add(CannibalWarning(
            team: team,
            cannibalPlot: GridPos(p.col, p.row),
            cannibalName: p.card.name,
            victimPlot: GridPos(victim.col, victim.row),
            victimUnitName: template.name,
            remainingFromVictimPlot: totalSpawns - (alreadyConsumed + 1),
            gainHp: gainHp,
            gainAtk: gainAtk,
          ));

          if (team == Team.rival) {
            intents.add(RivalIntentMarker(
              plotPos: GridPos(p.col, p.row),
              kind: 'cannibal',
              label: 'Kanibal: makan ${template.name} di ${GridPos(victim.col, victim.row).coordLabel}',
              targetPos: GridPos(victim.col, victim.row),
            ));
          }
          break; // Eats 1 neighbor unit
        }
      }
    }

    scanTeam(playerPlots, Team.player);
    scanTeam(rivalPlots, Team.rival);

    // Rival jumper and web intents
    for (final rp in rivalPlots) {
      if (rp.card.id == Gate1Catalog.sarangPelompat.id) {
        // Find backmost player plot in same column
        final colTargets = playerPlots.where((pp) => pp.col == rp.col).toList()
          ..sort((a, b) => a.row.compareTo(b.row));
        final target = colTargets.isNotEmpty ? GridPos(colTargets.first.col, colTargets.first.row) : GridPos(rp.col, 0);
        intents.add(RivalIntentMarker(
          plotPos: GridPos(rp.col, rp.row),
          kind: 'jumper',
          label: 'Pelompat: ancam belakang kolom ${['A', 'B', 'C'][rp.col]}',
          targetPos: target,
        ));
      } else if (rp.card.id == Gate1Catalog.kelenjarJaring.id) {
        intents.add(RivalIntentMarker(
          plotPos: GridPos(rp.col, rp.row),
          kind: 'web',
          label: 'Jaring: pasang perangkap di Medan M2',
          targetPos: GridPos(rp.col, 4),
        ));
      } else if (rp.card.id == Gate1Catalog.kantungPenenun.id) {
        intents.add(RivalIntentMarker(
          plotPos: GridPos(rp.col, rp.row),
          kind: 'web',
          label: 'Penenun: tebar Jaring saat kontak',
          targetPos: GridPos(rp.col, 3),
        ));
      }
    }

    return (cannibalWarnings: warnings, rivalIntents: intents);
  }

  void _initializePreBattle() {
    // 1. Web glands place initial webs in neutral row
    for (final p in [...playerPlots, ...rivalPlots]) {
      if (p.card.id == Gate1Catalog.kelenjarJaring.id) {
        final targetRow = p.team == Team.player ? 3 : 4;
        _placeWeb(p.team, p.col, targetRow);
        if (p.level >= 2) {
          final sideCol = p.col < 2 ? p.col + 1 : p.col - 1;
          _placeWeb(p.team, sideCol, targetRow);
        }
      }
    }

    // 2. Compute neighbor bonuses from Terowongan Feromon & Jejak Feromon decree
    int bonusAtkFor(PlotInstance p) {
      int bonus = 0;
      final teamPlots = p.team == Team.player ? playerPlots : rivalPlots;
      for (final other in teamPlots) {
        if (other.card.id == Gate1Catalog.terowonganFeromon.id) {
          final dist = (other.col - p.col).abs() + (other.row - p.row).abs();
          if (dist == 1) {
            bonus += other.level >= 2 ? 2 : 1;
          }
        }
      }
      if (p.team == Team.player) {
        if (pheromoneRow != null && p.row == pheromoneRow) bonus += 2;
        if (pheromoneCol != null && p.col == pheromoneCol) bonus += 2;
      }
      return bonus;
    }

    bool speedBoostFor(PlotInstance p) {
      final teamPlots = p.team == Team.player ? playerPlots : rivalPlots;
      for (final other in teamPlots) {
        if (other.card.id == Gate1Catalog.terowonganFeromon.id && other.level >= 2) {
          final dist = (other.col - p.col).abs() + (other.row - p.row).abs();
          if (dist == 1) return true;
        }
      }
      return false;
    }

    // 3. Cannibal resolution before spawning units
    final consumedFromPlot = <String, int>{};
    final cannibalBonusByPlot = <String, ({int hp, int atk})>{};

    void resolveCannibalFor(List<PlotInstance> plots, Team team) {
      for (final p in plots) {
        if (p.card.type != CardType.troopCannibal) continue;
        final neighbors = _orthogonalNeighbors(p.col, p.row, team);
        for (final nPos in neighbors) {
          final victim = plots.where((v) => v.col == nPos.col && v.row == nPos.row).firstOrNull;
          if (victim == null || victim.card.cost > 1) continue;
          final totalSpawns = victim.card.spawnCountForLevel(victim.level);
          final already = consumedFromPlot[victim.uid] ?? 0;
          if (totalSpawns - already <= 0) continue;
          final vt = victim.card.unitForLevel(victim.level);
          if (vt == null) continue;

          consumedFromPlot[victim.uid] = already + 1;
          final mult = p.level >= 2 ? 1.5 : 1.0;
          final gHp = (vt.maxHp * mult).round();
          final gAtk = (vt.atk * mult).round();
          cannibalBonusByPlot[p.uid] = (hp: gHp, atk: gAtk);

          final who = team == Team.player ? 'Pemain' : 'Rival';
          final msg = '$who ${p.card.name} di ${GridPos(p.col, p.row).coordLabel} memakan 1 ${vt.name} dari ${GridPos(victim.col, victim.row).coordLabel} (+$gHp HP, +$gAtk ATK; sisa pasukan plot asal: ${totalSpawns - already - 1}).';
          cannibalEvents.add(msg);
          highlights.add(msg);
          break;
        }
      }
    }

    resolveCannibalFor(playerPlots, Team.player);
    resolveCannibalFor(rivalPlots, Team.rival);

    // 4. Spawn troop #1 on plot tile, remaining troops into deterministic SpawnQueue
    void spawnPlotTroops(PlotInstance p) {
      final total = p.card.spawnCountForLevel(p.level);
      if (total <= 0) return;
      final template = p.card.unitForLevel(p.level);
      if (template == null) return;

      final consumed = consumedFromPlot[p.uid] ?? 0;
      final remainingToSpawn = total - consumed;
      if (remainingToSpawn <= 0) return;

      final atkBonus = bonusAtkFor(p);
      final spdBoost = speedBoostFor(p);
      final cBonus = cannibalBonusByPlot[p.uid];

      for (int i = 0; i < remainingToSpawn; i++) {
        if (i == 0) {
          final spd = spdBoost ? template.speed.faster() : template.speed;
          final hp = template.maxHp + (cBonus?.hp ?? 0);
          final atk = template.atk + atkBonus + (cBonus?.atk ?? 0);
          units.add(UnitInstance(
            uid: _nextUid('u'),
            team: p.team,
            template: template,
            sourcePlotUid: p.uid,
            col: p.col,
            row: p.row,
            hp: hp,
            maxHp: hp,
            atk: atk,
            speed: spd,
            armor: template.armor,
          ));
        } else {
          spawnQueue.add(SpawnQueueEntry(
            sourcePlotUid: p.uid,
            team: p.team,
            col: p.col,
            row: p.row,
            template: template,
            bonusAtk: atkBonus,
            speedBoost: spdBoost,
          ));
        }
      }
    }

    for (final p in playerPlots) {
      spawnPlotTroops(p);
    }
    for (final p in rivalPlots) {
      spawnPlotTroops(p);
    }
  }

  void _placeWeb(Team owner, int col, int row) {
    if (col < 0 || col >= cols || row < 0 || row >= rows) return;
    webs.removeWhere((w) => w.col == col && w.row == row);
    webs.add(WebTrap(uid: _nextUid('web'), owner: owner, col: col, row: row));
  }

  UnitInstance? _unitAt(int col, int row) {
    for (final u in units) {
      if (!u.isDead && u.col == col && u.row == row) return u;
    }
    return null;
  }

  PlotInstance? _alivePlotAt(int col, int row) {
    for (final p in [...playerPlots, ...rivalPlots]) {
      if (p.isAlive && p.col == col && p.row == row) return p;
    }
    return null;
  }

  void stepTick() {
    if (isFinished) return;
    currentTick++;

    // 1. Decay corpses
    for (final c in corpses) {
      c.remainingTicks--;
    }
    corpses.removeWhere((c) => c.remainingTicks <= 0);

    // 2. Process deterministic SpawnQueue (spawns on origin tile when tile is free & plot alive)
    final spawnedEntries = <SpawnQueueEntry>[];
    for (final entry in spawnQueue) {
      final originPlot = [...playerPlots, ...rivalPlots]
          .where((p) => p.uid == entry.sourcePlotUid && p.isAlive)
          .firstOrNull;
      if (originPlot == null) {
        spawnedEntries.add(entry); // Plot destroyed, queue cancelled
        continue;
      }
      if (_unitAt(entry.col, entry.row) == null) {
        final spd = entry.speedBoost ? entry.template.speed.faster() : entry.template.speed;
        units.add(UnitInstance(
          uid: _nextUid('u'),
          team: entry.team,
          template: entry.template,
          sourcePlotUid: entry.sourcePlotUid,
          col: entry.col,
          row: entry.row,
          hp: entry.template.maxHp,
          maxHp: entry.template.maxHp,
          atk: entry.template.atk + entry.bonusAtk,
          speed: spd,
          armor: entry.template.armor,
        ));
        spawnedEntries.add(entry);
      }
    }
    for (final s in spawnedEntries) {
      spawnQueue.remove(s);
    }

    // 3. Sort active units deterministically:
    // Frontmost row first per team, then column A->C (player acts, then rival, interleaved by row priority)
    final activeUnits = units.where((u) => !u.isDead).toList()
      ..sort((a, b) {
        if (a.team != b.team) return a.team == Team.player ? -1 : 1;
        final rowCmp = a.team == Team.player ? b.row.compareTo(a.row) : a.row.compareTo(b.row);
        if (rowCmp != 0) return rowCmp;
        return a.col.compareTo(b.col);
      });

    for (final u in activeUnits) {
      if (u.isDead) continue;

      if (u.entangledTicks > 0) {
        u.entangledTicks--;
        continue;
      }

      u.tickCooldown--;
      if (u.tickCooldown > 0) continue;
      u.tickCooldown = u.speed.tickInterval;

      _actUnit(u);
    }

    // Clean dead units
    units.removeWhere((u) => u.isDead);

    // 4. Check win/loss
    _checkBattleEnd();
  }

  void _actUnit(UnitInstance u) {
    final dir = u.team == Team.player ? 1 : -1;

    // A. Worker corpse-carry behavior
    if (u.template.isWorker && u.carryingCorpse) {
      final homeRow = u.team == Team.player ? 0 : 7;
      if (u.row == homeRow) {
        u.carryingCorpse = false;
        u.hasCarriedCorpse = true;
        _triggerEggChamberHatch(u.team, u.col);
        return;
      }
      final backRow = u.row - dir;
      final blocker = _unitAt(u.col, backRow);
      if (blocker == null) {
        u.row = backRow;
        return;
      }
      // Restricted swap rule: only swap with movable non-tank, non-cannibal allies
      if (blocker.team == u.team &&
          !blocker.template.isTank &&
          !blocker.template.isCannibal &&
          !blocker.carryingCorpse) {
        final oldRow = u.row;
        u.row = backRow;
        blocker.row = oldRow;
        return;
      }
      // Blocked by tank/cannibal/enemy -> try adjacent col in backRow
      for (final dc in [-1, 1]) {
        final nc = u.col + dc;
        if (nc >= 0 && nc < cols && _unitAt(nc, backRow) == null) {
          u.col = nc;
          u.row = backRow;
          return;
        }
      }
      return; // Wait 1 cycle
    }

    if (u.template.isWorker && !u.hasCarriedCorpse && !u.carryingCorpse) {
      final corpseHere = corpses.where((c) => c.col == u.col && c.row == u.row).firstOrNull;
      final corpseAhead = corpses.where((c) => c.col == u.col && c.row == u.row + dir).firstOrNull;
      final targetCorpse = corpseHere ?? corpseAhead;
      if (targetCorpse != null) {
        corpses.remove(targetCorpse);
        u.carryingCorpse = true;
        return;
      }
    }

    // B. Jumper leap behavior (Rival/Player Pelompat)
    if (u.template.isJumper) {
      final enemyPlotsInCol = (u.team == Team.player ? rivalPlots : playerPlots)
          .where((p) => p.isAlive && p.col == u.col)
          .toList()
        ..sort((a, b) => u.team == Team.player ? b.row.compareTo(a.row) : a.row.compareTo(b.row));

      if (enemyPlotsInCol.isNotEmpty) {
        final backTarget = enemyPlotsInCol.first;
        // If not yet adjacent to backmost plot, leap to a free tile in front of it
        if ((u.row - backTarget.row).abs() > 1) {
          final landRow = backTarget.row - dir;
          if (landRow >= 0 && landRow < rows && _unitAt(u.col, landRow) == null) {
            u.row = landRow;
            _checkWebTrap(u);
            return;
          }
        }
      }
    }

    // C. Attack enemy unit or enemy plot directly ahead
    final frontRow = u.row + dir;
    if (frontRow >= 0 && frontRow < rows) {
      final frontUnit = _unitAt(u.col, frontRow);
      if (frontUnit != null && frontUnit.team != u.team) {
        if (u.template.isWeaver && !u.hasPlacedWeb) {
          _placeWeb(u.team, frontUnit.col, frontUnit.row);
          u.hasPlacedWeb = true;
          frontUnit.entangledTicks = 4;
          webs.removeWhere((w) => w.col == frontUnit.col && w.row == frontUnit.row);
        }
        _damageUnit(frontUnit, u.atk, attacker: u);
        return;
      }

      // Check enemy plot on front tile (or current tile if standing on enemy plot)
      final enemyPlotFront = _alivePlotAt(u.col, frontRow);
      if (enemyPlotFront != null && enemyPlotFront.team != u.team) {
        _damagePlot(enemyPlotFront, u.atk, attacker: u);
        return;
      }

      final enemyPlotHere = _alivePlotAt(u.col, u.row);
      if (enemyPlotHere != null && enemyPlotHere.team != u.team) {
        _damagePlot(enemyPlotHere, u.atk, attacker: u);
        return;
      }

      // D. Move forward if front tile is empty of units
      if (frontUnit == null) {
        u.row = frontRow;
        _checkWebTrap(u);
      }
    } else {
      // At end of lane: attack any alive enemy plot in same column, or nearest alive enemy plot
      final colPlots = (u.team == Team.player ? rivalPlots : playerPlots)
          .where((p) => p.isAlive && p.col == u.col)
          .toList();
      if (colPlots.isNotEmpty) {
        _damagePlot(colPlots.first, u.atk, attacker: u);
      } else {
        final anyPlots = (u.team == Team.player ? rivalPlots : playerPlots)
            .where((p) => p.isAlive)
            .toList();
        if (anyPlots.isNotEmpty) {
          _damagePlot(anyPlots.first, u.atk, attacker: u);
        }
      }
    }
  }

  void _checkWebTrap(UnitInstance u) {
    final trap = webs.where((w) => w.col == u.col && w.row == u.row && w.owner != u.team).firstOrNull;
    if (trap != null) {
      webs.remove(trap);
      u.entangledTicks = 4; // 2 seconds
    }
  }

  void _damageUnit(UnitInstance target, int rawDmg, {UnitInstance? attacker}) {
    final dmg = (rawDmg - target.armor).clamp(1, 999);
    target.hp -= dmg;
    if (target.hp <= 0 && !target.isDead) {
      target.isDead = true;
      _onUnitDied(target);
    }
  }

  void _damagePlot(PlotInstance plot, int dmg, {UnitInstance? attacker}) {
    plot.currentHp = (plot.currentHp - dmg).clamp(0, plot.maxHp);
    if (plot.card.id == Gate1Catalog.barikadeRanting.id &&
        plot.level >= 2 &&
        attacker != null &&
        !attacker.isDead) {
      _damageUnit(attacker, 1);
    }
    if (plot.currentHp <= 0) {
      final side = plot.team == Team.player ? 'Pemain' : 'Rival';
      highlights.add('${plot.card.name} $side di ${GridPos(plot.col, plot.row).coordLabel} hancur!');
    }
  }

  void _onUnitDied(UnitInstance u) {
    // Bomber explosion
    if (u.template.isBomber) {
      final dir = u.team == Team.player ? 1 : -1;
      final blastTiles = [
        GridPos(u.col, u.row + dir),
        GridPos(u.col - 1, u.row),
        GridPos(u.col + 1, u.row),
      ];
      for (final bt in blastTiles) {
        webs.removeWhere((w) => w.col == bt.col && w.row == bt.row);
        final enemy = _unitAt(bt.col, bt.row);
        if (enemy != null && enemy.team != u.team) {
          _damageUnit(enemy, 4);
        }
        final ep = _alivePlotAt(bt.col, bt.row);
        if (ep != null && ep.team != u.team) {
          _damagePlot(ep, 4);
        }
      }
      highlights.add('${u.template.name} meledak (4 dmg + bersih Jaring) di ${GridPos(u.col, u.row).coordLabel}!');
    }

    // Leave corpse if max 1 corpse per tile
    if (!corpses.any((c) => c.col == u.col && c.row == u.row)) {
      corpses.add(CorpseObject(uid: _nextUid('c'), col: u.col, row: u.row));
    }

    // Kamar Telur neighbor death trigger
    final teamPlots = u.team == Team.player ? playerPlots : rivalPlots;
    for (final p in teamPlots) {
      if (p.isAlive && p.card.id == Gate1Catalog.kamarTelur.id) {
        final maxH = p.level >= 2 ? 3 : 2;
        if (p.hatchesUsedThisRound < maxH) {
          final dist = (p.col - u.col).abs() + (p.row - u.row).abs();
          if (dist <= 1) {
            p.hatchesUsedThisRound++;
            final tpl = p.level >= 2
                ? Gate1Catalog.tentaraTetasanTemplate
                : Gate1Catalog.larvaTentaraTemplate;
            spawnQueue.add(SpawnQueueEntry(
              sourcePlotUid: p.uid,
              team: p.team,
              col: p.col,
              row: p.row,
              template: tpl,
              bonusAtk: 0,
              speedBoost: false,
            ));
            break;
          }
        }
      }
    }
  }

  void _triggerEggChamberHatch(Team team, int fallbackCol) {
    final teamPlots = team == Team.player ? playerPlots : rivalPlots;
    for (final p in teamPlots) {
      if (p.isAlive && p.card.id == Gate1Catalog.kamarTelur.id) {
        final maxH = p.level >= 2 ? 3 : 2;
        if (p.hatchesUsedThisRound < maxH) {
          p.hatchesUsedThisRound++;
          final tpl = p.level >= 2
              ? Gate1Catalog.tentaraTetasanTemplate
              : Gate1Catalog.larvaTentaraTemplate;
          spawnQueue.add(SpawnQueueEntry(
            sourcePlotUid: p.uid,
            team: team,
            col: p.col,
            row: p.row,
            template: tpl,
            bonusAtk: 0,
            speedBoost: false,
          ));
          highlights.add('Pekerja menggotong bangkai -> Kamar Telur menetaskan ${tpl.name}!');
          return;
        }
      }
    }
  }

  void _checkBattleEnd() {
    final rivalUnitsAlive = units.any((u) => !u.isDead && u.team == Team.rival) ||
        spawnQueue.any((q) => q.team == Team.rival);
    final rivalPlotsAlive = rivalPlots.any((p) => p.isAlive);

    final playerUnitsAlive = units.any((u) => !u.isDead && u.team == Team.player) ||
        spawnQueue.any((q) => q.team == Team.player);
    final playerPlotsAlive = playerPlots.any((p) => p.isAlive);

    if (!rivalUnitsAlive && !rivalPlotsAlive) {
      isFinished = true;
      playerWon = true;
      winCondition = 'Hancur Total';
      return;
    }

    if (!playerUnitsAlive && !playerPlotsAlive) {
      isFinished = true;
      playerWon = false;
      winCondition = 'Hancur Total';
      return;
    }

    if (currentTick >= maxTicks) {
      isFinished = true;
      final pRem = playerPlots.fold<int>(0, (s, p) => s + p.currentHp);
      final pMax = playerPlots.fold<int>(0, (s, p) => s + p.maxHp);
      final rRem = rivalPlots.fold<int>(0, (s, p) => s + p.currentHp);
      final rMax = rivalPlots.fold<int>(0, (s, p) => s + p.maxHp);

      final pPct = pMax > 0 ? pRem / pMax : 0.0;
      final rPct = rMax > 0 ? rRem / rMax : 0.0;

      playerWon = pPct > rPct;
      winCondition = 'Persentase HP Waktu Habis';
    }
  }

  void runToEnd() {
    while (!isFinished && currentTick < maxTicks) {
      stepTick();
    }
  }
}
