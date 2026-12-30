import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../engine/game_state.dart';
import '../engine/sfx.dart';
import '../models/battle_models.dart';
import '../models/cards.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late Gate1GameState game;
  int? selectedHandIndex;
  bool is2xSpeed = false;
  bool isPaused = false;
  Timer? _battleTimer;
  String? _statusToast;

  @override
  void initState() {
    super.initState();
    game = Gate1GameState(customSeed: 482910);
  }

  @override
  void dispose() {
    _battleTimer?.cancel();
    super.dispose();
  }

  void _showToast(String msg) {
    setState(() => _statusToast = msg);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _statusToast == msg) {
        setState(() => _statusToast = null);
      }
    });
  }

  void _restartRun({int? newSeed}) {
    _battleTimer?.cancel();
    setState(() {
      selectedHandIndex = null;
      isPaused = false;
      game = Gate1GameState(customSeed: newSeed ?? DateTime.now().millisecondsSinceEpoch & 0xFFFFFF);
    });
  }

  void _onTapPlayerTile(int col, int row) {
    if (game.phase != GamePhase.build) return;
    final idx = selectedHandIndex;
    if (idx == null || idx >= game.hand.length) {
      final p = game.playerPlotAt(col, row);
      if (p != null) {
        BugSfx.tapChitin();
        _showToast('${p.card.name} Lv.${p.level} (HP ${p.maxHp}): ${p.card.shortDesc}');
      }
      return;
    }

    final card = game.hand[idx];
    if (game.nectar < card.cost) {
      BugSfx.errorBuzz();
      _showToast('Nektar tidak cukup (butuh ${card.cost}).');
      return;
    }

    if (!card.isPlotCard) {
      // Jejak Feromon decree: ask Row or Col quickly
      _showDecreeDialog(idx, col, row);
      return;
    }

    final existing = game.playerPlotAt(col, row);
    if (existing != null && existing.card.id != card.id && game.isPlayerGridFull) {
      _showKomposConfirmDialog(idx, col, row, existing, card);
      return;
    }

    final ok = game.playCard(idx, col, row);
    if (ok) {
      if (existing != null && existing.card.id == card.id) {
        BugSfx.upgradeLv2();
        _showToast('${card.name} naik ke Lv.2!');
      } else {
        BugSfx.placePlot();
      }
      setState(() => selectedHandIndex = null);
    } else {
      BugSfx.errorBuzz();
      _showToast('Petak sudah terisi. Pilih petak kosong atau kartu sama (Lv.1).');
    }
  }

  Future<void> _showDecreeDialog(int handIdx, int col, int row) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF241C2B),
        title: const Text('Jejak Feromon (+2 ATK)', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Text(
          'Terapkan ke seluruh Baris ${row + 1} atau Kolom ${['A', 'B', 'C'][col]}?',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Baris ${row + 1}', style: const TextStyle(color: Color(0xFFF28C38))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Kolom ${['A', 'B', 'C'][col]}', style: const TextStyle(color: Color(0xFFF28C38))),
          ),
        ],
      ),
    );
    if (res != null && mounted) {
      if (game.playCard(handIdx, col, row, decreeTargetRow: res)) {
        BugSfx.placePlot();
        setState(() => selectedHandIndex = null);
      }
    }
  }

  Future<void> _showKomposConfirmDialog(
    int handIdx,
    int col,
    int row,
    PlotInstance existing,
    CardDef newCard,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF241C2B),
        title: const Text('Kompos & Ganti Petak?', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Text(
          'Wilayah penuh (9/9). Hancurkan ${existing.card.name} Lv.${existing.level} dan ganti dengan ${newCard.name} Lv.1?',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD94E28)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ganti', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      if (game.playCard(handIdx, col, row)) {
        BugSfx.placePlot();
        setState(() => selectedHandIndex = null);
      }
    }
  }

  void _startBattle() {
    BugSfx.cannibalCrunch();
    setState(() {
      selectedHandIndex = null;
      isPaused = false;
      game.startBattle();
    });
    _scheduleBattleTimer();
  }

  void _scheduleBattleTimer() {
    _battleTimer?.cancel();
    final ms = is2xSpeed ? 250 : 500;
    _battleTimer = Timer.periodic(Duration(milliseconds: ms), (timer) {
      if (!mounted || game.phase != GamePhase.battle) {
        timer.cancel();
        return;
      }
      if (isPaused) return;
      final sim = game.activeSim;
      if (sim == null) return;
      setState(() {
        sim.stepTick();
        if (sim.isFinished) {
          timer.cancel();
          game.finishBattleAndRecordLog();
        }
      });
    });
  }

  void _openAuditLogModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A141E),
      builder: (ctx) {
        final fullText = StringBuffer()
          ..writeln('CHITIN CROWN — LOG MINI-RUN GATE 1')
          ..writeln('SEED: #${game.seed} | Versi: 0.1.0+1')
          ..writeln('Ronde Saat Ini: ${game.currentRound}/5 | Nyawa: ${game.colonyLives}/3\n');
        for (final log in game.auditLogs) {
          fullText.writeln(log.toReadableText());
        }
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollCtrl) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Log Audit Ronde',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: fullText.toString()));
                        Navigator.pop(ctx);
                        _showToast('Log disalin ke clipboard!');
                      },
                      icon: const Icon(Icons.copy, color: Color(0xFFF28C38), size: 18),
                      label: const Text('Salin Log', style: TextStyle(color: Color(0xFFF28C38))),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollCtrl,
                    child: Text(
                      game.auditLogs.isEmpty ? 'Belum ada ronde selesai.' : fullText.toString(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sprite(String key, {double size = 32}) {
    return Image.asset(
      'assets/sprites/$key.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.none,
      errorBuilder: (_, __, ___) => Icon(Icons.bug_report, size: size, color: Colors.white54),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141018),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            if (_statusToast != null)
              Container(
                width: double.infinity,
                color: const Color(0xFF33263E),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(
                  _statusToast!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFF7D070), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            Expanded(child: _buildBodyByPhase()),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: const Color(0xFF1E1724),
      child: Row(
        children: [
          const Text(
            'CHITIN CROWN',
            style: TextStyle(color: Color(0xFFF28C38), fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.6),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFF2D2238), borderRadius: BorderRadius.circular(4)),
            child: Text('R${game.currentRound}/5', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 6),
          Row(
            children: List.generate(
              3,
              (i) => Icon(
                i < game.colonyLives ? Icons.favorite : Icons.favorite_border,
                color: i < game.colonyLives ? const Color(0xFFFF4458) : Colors.white24,
                size: 16,
              ),
            ),
          ),
          const Spacer(),
          Text(
            '#${game.seed}',
            style: const TextStyle(color: Colors.white54, fontFamily: 'monospace', fontSize: 11),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: _openAuditLogModal,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF33263E),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.white24),
              ),
              child: const Text('Log', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyByPhase() {
    switch (game.phase) {
      case GamePhase.build:
        return _buildBuildPhase();
      case GamePhase.battle:
        return _buildBattlePhase();
      case GamePhase.roundEnd:
        return _buildRoundEndPhase();
      case GamePhase.stealCard:
        return _buildStealPhase();
      case GamePhase.runVictory:
      case GamePhase.runDefeat:
        return _buildFinalScreen();
    }
  }

  Widget _buildBuildPhase() {
    final preview = game.getPreBattlePreview();
    final cannibalTargets = preview.cannibalWarnings.map((w) => w.victimPlot).toSet();
    final rivalIntentMap = <GridPos, RivalIntentMarker>{};
    for (final m in preview.rivalIntents) {
      rivalIntentMap[m.plotPos] = m;
    }
    final threatenedPlayerTiles = preview.rivalIntents
        .where((m) => m.targetPos != null && m.targetPos!.row < 3)
        .map((m) => m.targetPos!)
        .toSet();

    return Column(
      children: [
        // 35% TOP: RIVAL KINGDOM (3x3)
        Expanded(
          flex: 33,
          child: Container(
            margin: const EdgeInsets.fromLTRB(8, 6, 8, 2),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF201629),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF5C348A)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'RIVAL: ${game.rivalRoundTitle}',
                      style: const TextStyle(color: Color(0xFF6EEB4F), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${game.rivalPlots.length} Plot',
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: _build3x3Grid(
                    isPlayer: false,
                    plots: game.rivalPlots,
                    cannibalVictims: cannibalTargets,
                    rivalIntents: rivalIntentMap,
                    threatenedTiles: const {},
                  ),
                ),
              ],
            ),
          ),
        ),

        // PRE-BATTLE WARNINGS STRIP (CANNIBAL & RIVAL INTENTS)
        if (preview.cannibalWarnings.isNotEmpty || preview.rivalIntents.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF3A1A22),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFFF4458)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final w in preview.cannibalWarnings)
                  Text(
                    'KANIBAL (${w.team == Team.player ? "Pemain" : "Rival"}): ${w.cannibalName} akan makan 1 ${w.victimUnitName} di ${w.victimPlot.coordLabel} (+${w.gainHp}/+${w.gainAtk}, sisa: ${w.remainingFromVictimPlot}).',
                    style: const TextStyle(color: Color(0xFFFFB3BA), fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                for (final intent in preview.rivalIntents.where((i) => i.kind != 'cannibal').take(2))
                  Text(
                    'NIAT RIVAL: ${intent.label}',
                    style: const TextStyle(color: Color(0xFFD6B4FF), fontSize: 11),
                  ),
              ],
            ),
          ),

        // 40% MIDDLE: PLAYER KINGDOM (3x3)
        Expanded(
          flex: 40,
          child: Container(
            margin: const EdgeInsets.fromLTRB(8, 2, 8, 4),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF241B19),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD94E28)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'WILAYAH SEMUT (${game.playerPlots.length}/9 Petak)',
                      style: const TextStyle(color: Color(0xFFF28C38), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    if (game.pheromoneRow != null || game.pheromoneCol != null)
                      Text(
                        game.pheromoneRow != null
                            ? 'Feromon: Baris ${game.pheromoneRow! + 1} (+2 ATK)'
                            : 'Feromon: Kolom ${['A', 'B', 'C'][game.pheromoneCol!]} (+2 ATK)',
                        style: const TextStyle(color: Color(0xFFF7D070), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: _build3x3Grid(
                    isPlayer: true,
                    plots: game.playerPlots,
                    cannibalVictims: cannibalTargets,
                    rivalIntents: const {},
                    threatenedTiles: threatenedPlayerTiles,
                  ),
                ),
              ],
            ),
          ),
        ),

        // 27% BOTTOM: HAND CARDS + NECTAR + TEMPUR
        Container(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          color: const Color(0xFF1A141E),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF332618),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFF7D070)),
                    ),
                    child: Text(
                      'Nektar: ${game.nectar}/3',
                      style: const TextStyle(color: Color(0xFFF7D070), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Deck: ${game.drawPile.length} | Buang: ${game.discardPile.length}',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD94E28),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _startBattle,
                    child: const Text(
                      'TEMPUR',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 104,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: game.hand.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final card = game.hand[idx];
                    final isSel = selectedHandIndex == idx;
                    final affordable = game.nectar >= card.cost;
                    return GestureDetector(
                      onTap: () {
                        BugSfx.tapChitin();
                        setState(() => selectedHandIndex = isSel ? null : idx);
                      },
                      child: Container(
                        width: 96,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isSel ? const Color(0xFF3E2620) : const Color(0xFF271F2E),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSel
                                ? const Color(0xFFF7D070)
                                : (affordable ? const Color(0xFF7D5A8F) : Colors.white12),
                            width: isSel ? 2 : 1,
                          ),
                        ),
                        child: Opacity(
                          opacity: affordable ? 1.0 : 0.45,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _sprite(card.spriteKey, size: 24),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7D070),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${card.cost}',
                                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                card.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, height: 1.1),
                              ),
                              const Spacer(),
                              Text(
                                card.isPlotCard ? 'HP ${card.plotHpLv1}' : 'Dekrit',
                                style: const TextStyle(color: Color(0xFFF28C38), fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _build3x3Grid({
    required bool isPlayer,
    required List<PlotInstance> plots,
    required Set<GridPos> cannibalVictims,
    required Map<GridPos, RivalIntentMarker> rivalIntents,
    required Set<GridPos> threatenedTiles,
  }) {
    // Player rows: top-to-bottom visually is Row 2 -> Row 1 -> Row 0 (frontmost at top)
    // Rival rows: top-to-bottom visually is Row 7 -> Row 6 -> Row 5 (frontmost at bottom)
    final rowOrder = isPlayer ? [2, 1, 0] : [7, 6, 5];
    final selectedCard = (isPlayer && selectedHandIndex != null && selectedHandIndex! < game.hand.length)
        ? game.hand[selectedHandIndex!]
        : null;

    return Column(
      children: [
        for (final r in rowOrder)
          Expanded(
            child: Row(
              children: [
                for (int c = 0; c < 3; c++)
                  Expanded(
                    child: Builder(
                      builder: (_) {
                        final pos = GridPos(c, r);
                        final plot = plots.where((p) => p.col == c && p.row == r).firstOrNull;
                        final isCannibalVictim = cannibalVictims.contains(pos);
                        final intent = rivalIntents[pos];
                        final isThreatened = threatenedTiles.contains(pos);

                        Color borderColor = Colors.white12;
                        Color bgColor = const Color(0xFF1A141E);

                        if (isPlayer && selectedCard != null) {
                          if (game.canPlayCardOnTile(selectedCard, c, r)) {
                            if (plot == null) {
                              borderColor = const Color(0xFF6EEB4F);
                              bgColor = const Color(0xFF1C2B1E);
                            } else if (plot.card.id == selectedCard.id) {
                              borderColor = const Color(0xFFF7D070);
                              bgColor = const Color(0xFF332B18);
                            } else if (!selectedCard.isPlotCard) {
                              borderColor = const Color(0xFFF28C38);
                            } else {
                              borderColor = const Color(0xFFD94E28);
                            }
                          }
                        } else if (isCannibalVictim) {
                          borderColor = const Color(0xFFFF4458);
                          bgColor = const Color(0xFF3A161E);
                        } else if (isThreatened) {
                          borderColor = const Color(0xFFB366FF);
                        }

                        return GestureDetector(
                          onTap: () {
                            if (isPlayer) {
                              _onTapPlayerTile(c, r);
                            } else if (plot != null) {
                              BugSfx.tapChitin();
                              _showToast('Rival ${plot.card.name} Lv.${plot.level} (HP ${plot.maxHp}): ${plot.card.shortDesc}');
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: borderColor, width: isCannibalVictim ? 2 : 1),
                            ),
                            child: plot == null
                                ? Center(
                                    child: Text(
                                      pos.coordLabel,
                                      style: const TextStyle(color: Colors.white12, fontSize: 10),
                                    ),
                                  )
                                : Stack(
                                    children: [
                                      Center(child: _sprite(plot.card.spriteKey, size: 28)),
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: plot.level >= 2 ? const Color(0xFFF7D070) : Colors.black87,
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                          child: Text(
                                            'L${plot.level}',
                                            style: TextStyle(
                                              color: plot.level >= 2 ? Colors.black : Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 3),
                                          color: Colors.black54,
                                          child: Text(
                                            '${plot.currentHp}',
                                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                      if (intent != null)
                                        Positioned(
                                          top: 0,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: intent.kind == 'cannibal'
                                                  ? const Color(0xFFFF4458)
                                                  : (intent.kind == 'jumper'
                                                      ? const Color(0xFF9256CC)
                                                      : const Color(0xFF3E6888)),
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                            child: Text(
                                              intent.kind == 'cannibal'
                                                  ? 'KNB'
                                                  : (intent.kind == 'jumper' ? 'LMP' : 'JRG'),
                                              style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                      if (isCannibalVictim)
                                        const Positioned(
                                          bottom: 0,
                                          left: 0,
                                          child: Icon(Icons.warning_amber_rounded, color: Color(0xFFFF4458), size: 13),
                                        ),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBattlePhase() {
    final sim = game.activeSim!;
    final sec = (sim.currentTick * 0.5).toStringAsFixed(1);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          color: const Color(0xFF241C2B),
          child: Row(
            children: [
              Text('TEMPUR • ${sec}s / 30.0s', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    is2xSpeed = !is2xSpeed;
                    _scheduleBattleTimer();
                  });
                },
                child: Text(is2xSpeed ? '2× Speed' : '1× Speed', style: const TextStyle(color: Color(0xFFF7D070), fontWeight: FontWeight.bold)),
              ),
              IconButton(
                onPressed: () => setState(() => isPaused = !isPaused),
                icon: Icon(isPaused ? Icons.play_arrow : Icons.pause, color: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(8),
            child: Column(
              children: [
                // 8 rows top-to-bottom: 7..5 (Rival), 4..3 (Neutral M2..M1), 2..0 (Player)
                for (int r = 7; r >= 0; r--)
                  Expanded(
                    child: Row(
                      children: [
                        for (int c = 0; c < 3; c++)
                          Expanded(
                            child: Builder(
                              builder: (_) {
                                final isNeutral = r == 3 || r == 4;
                                final isRivalZone = r >= 5;
                                final plot = [...sim.playerPlots, ...sim.rivalPlots]
                                    .where((p) => p.isAlive && p.col == c && p.row == r)
                                    .firstOrNull;
                                final unit = sim.units
                                    .where((u) => !u.isDead && u.col == c && u.row == r)
                                    .firstOrNull;
                                final hasWeb = sim.webs.any((w) => w.col == c && w.row == r);
                                final hasCorpse = sim.corpses.any((cp) => cp.col == c && cp.row == r);
                                final qCount = sim.spawnQueue.where((q) => q.col == c && q.row == r).length;

                                return Container(
                                  margin: const EdgeInsets.all(1.5),
                                  decoration: BoxDecoration(
                                    color: isNeutral
                                        ? const Color(0xFF1F241D)
                                        : (isRivalZone ? const Color(0xFF21172B) : const Color(0xFF261C19)),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: plot != null
                                          ? (plot.team == Team.player ? const Color(0xFF9C4227) : const Color(0xFF5C348A))
                                          : Colors.white10,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      if (plot != null)
                                        Positioned.fill(
                                          child: Opacity(
                                            opacity: 0.45,
                                            child: Center(child: _sprite(plot.card.spriteKey, size: 22)),
                                          ),
                                        ),
                                      if (hasWeb)
                                        Center(child: _sprite('web_trap', size: 26)),
                                      if (hasCorpse)
                                        Center(child: _sprite('corpse', size: 20)),
                                      if (unit != null)
                                        Center(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _sprite(unit.template.spriteKey, size: 24),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                                color: unit.team == Team.player ? const Color(0xFFCC4125) : const Color(0xFF5C348A),
                                                child: Text(
                                                  '${unit.hp}',
                                                  style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (unit != null && unit.entangledTicks > 0)
                                        const Positioned(
                                          top: 1,
                                          right: 1,
                                          child: Icon(Icons.grid_4x4, color: Colors.white70, size: 11),
                                        ),
                                      if (unit != null && unit.carryingCorpse)
                                        const Positioned(
                                          top: 1,
                                          left: 1,
                                          child: Icon(Icons.inventory_2, color: Color(0xFFF7D070), size: 11),
                                        ),
                                      if (plot != null)
                                        Positioned(
                                          bottom: 1,
                                          right: 2,
                                          child: Text(
                                            'P:${plot.currentHp}',
                                            style: const TextStyle(color: Colors.white70, fontSize: 8),
                                          ),
                                        ),
                                      if (qCount > 0)
                                        Positioned(
                                          top: 1,
                                          left: 2,
                                          child: Text(
                                            '+$qCount',
                                            style: const TextStyle(color: Color(0xFFF7D070), fontSize: 9, fontWeight: FontWeight.bold),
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
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoundEndPhase() {
    final log = game.auditLogs.last;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: log.playerWon ? const Color(0xFF1D3322) : const Color(0xFF3A1A22),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: log.playerWon ? const Color(0xFF6EEB4F) : const Color(0xFFFF4458)),
            ),
            child: Column(
              children: [
                Text(
                  log.playerWon ? 'RONDE ${log.roundNumber} MENANG!' : 'RONDE ${log.roundNumber} KALAH!',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kondisi: ${log.winCondition} • Nyawa Koloni: ${log.colonyLivesAfter}/3',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  'HP Plot Pemain: ${log.playerPlotHpRemaining}/${log.playerPlotHpMax} | Rival: ${log.rivalPlotHpRemaining}/${log.rivalPlotHpMax}',
                  style: const TextStyle(color: Color(0xFFF7D070), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (log.plotsRestoredRuleApplied)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2338),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF28C38)),
              ),
              child: const Text(
                'Aturan Prototype Gate 1: Plot wilayahmu yang hancur otomatis dipulihkan untuk ronde berikutnya.',
                style: TextStyle(color: Color(0xFFF7D070), fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          const Text('Ringkasan Sebab-Akibat:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              children: [
                if (log.battleHighlights.isEmpty)
                  const Text('• Pertarungan lajur langsung tanpa efek khusus tambahan.', style: TextStyle(color: Colors.white70, fontSize: 13)),
                for (final h in log.battleHighlights)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text('• $h', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD94E28),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              BugSfx.tapChitin();
              setState(() => game.proceedFromRoundEnd());
            },
            child: Text(
              log.playerWon && game.currentRound < Gate1GameState.maxRounds
                  ? 'CURI KARTU RIVAL'
                  : 'LANJUTKAN',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStealPhase() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'RAMPASAN KOLONI: CURI 1 KARTU RIVAL',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF6EEB4F), fontSize: 17, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          const Text(
            'Kartu curian masuk ke deck Semutmu untuk menciptakan kerajaan campuran!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              itemCount: game.stealOfferings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final card = game.stealOfferings[i];
                return InkWell(
                  onTap: () {
                    BugSfx.upgradeLv2();
                    setState(() => game.pickStolenCard(card));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF241830),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF9256CC), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        _sprite(card.spriteKey, size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${card.name} (Biaya ${card.cost} | HP ${card.plotHpLv1})',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(card.shortDesc, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalScreen() {
    final won = game.phase == GamePhase.runVictory;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            won ? Icons.emoji_events : Icons.heart_broken,
            size: 64,
            color: won ? const Color(0xFFF7D070) : const Color(0xFFFF4458),
          ),
          const SizedBox(height: 12),
          Text(
            won ? 'MINI-RUN GATE 1 SELESAI!' : 'KOLONI TUMBANG',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'Sisa Nyawa: ${game.colonyLives}/3 • SEED: #${game.seed}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFF28C38))),
            onPressed: _openAuditLogModal,
            child: const Text('Lihat & Salin Log Audit 5 Ronde', style: TextStyle(color: Color(0xFFF28C38))),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD94E28),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => _restartRun(),
            child: const Text('MAIN LAGI (SEED BARU)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
