import '../models/battle_models.dart';
import '../models/cards.dart';

class RivalRoundConfig {
  final int roundNumber;
  final String title;
  final List<PlotInstance> plots;

  const RivalRoundConfig({
    required this.roundNumber,
    required this.title,
    required this.plots,
  });
}

class RivalFormations {
  static RivalRoundConfig forRound(int round) {
    switch (round) {
      case 1:
        return RivalRoundConfig(
          roundNumber: 1,
          title: 'Pos Penjaga Pinggir',
          plots: [
            PlotInstance(
              uid: 'r1_a4',
              team: Team.rival,
              card: Gate1Catalog.sarangLabaKecilRival,
              level: 1,
              col: 0,
              row: 5,
            ),
            PlotInstance(
              uid: 'r1_b4',
              team: Team.rival,
              card: Gate1Catalog.kantungPenenun,
              level: 1,
              col: 1,
              row: 5,
            ),
          ],
        );
      case 2:
        return RivalRoundConfig(
          roundNumber: 2,
          title: 'Jebakan Benang',
          plots: [
            PlotInstance(
              uid: 'r2_a4',
              team: Team.rival,
              card: Gate1Catalog.kantungPenenun,
              level: 1,
              col: 0,
              row: 5,
            ),
            PlotInstance(
              uid: 'r2_c4',
              team: Team.rival,
              card: Gate1Catalog.kantungPenenun,
              level: 1,
              col: 2,
              row: 5,
            ),
            PlotInstance(
              uid: 'r2_b5',
              team: Team.rival,
              card: Gate1Catalog.kelenjarJaring,
              level: 1,
              col: 1,
              row: 6,
            ),
          ],
        );
      case 3:
        return RivalRoundConfig(
          roundNumber: 3,
          title: 'Serbuan Pelompat',
          plots: [
            PlotInstance(
              uid: 'r3_b4',
              team: Team.rival,
              card: Gate1Catalog.barikadeSutraRival,
              level: 1,
              col: 1,
              row: 5,
            ),
            PlotInstance(
              uid: 'r3_a5',
              team: Team.rival,
              card: Gate1Catalog.sarangPelompat,
              level: 1,
              col: 0,
              row: 6,
            ),
            PlotInstance(
              uid: 'r3_c5',
              team: Team.rival,
              card: Gate1Catalog.sarangPelompat,
              level: 1,
              col: 2,
              row: 6,
            ),
          ],
        );
      case 4:
        return RivalRoundConfig(
          roundNumber: 4,
          title: 'Ekspansi Sindikat',
          plots: [
            PlotInstance(
              uid: 'r4_a4',
              team: Team.rival,
              card: Gate1Catalog.kelenjarJaring,
              level: 1,
              col: 0,
              row: 5,
            ),
            PlotInstance(
              uid: 'r4_b4',
              team: Team.rival,
              card: Gate1Catalog.sarangLabaKecilRival,
              level: 1,
              col: 1,
              row: 5,
            ),
            PlotInstance(
              uid: 'r4_c4',
              team: Team.rival,
              card: Gate1Catalog.kelenjarJaring,
              level: 1,
              col: 2,
              row: 5,
            ),
            PlotInstance(
              uid: 'r4_b5',
              team: Team.rival,
              card: Gate1Catalog.altarBelalang,
              level: 1,
              col: 1,
              row: 6,
            ),
          ],
        );
      case 5:
      default:
        return RivalRoundConfig(
          roundNumber: 5,
          title: 'Perjamuan Matriarch Belalang (Mini-Boss)',
          plots: [
            PlotInstance(
              uid: 'r5_a4',
              team: Team.rival,
              card: Gate1Catalog.sarangLabaKecilRival,
              level: 2,
              col: 0,
              row: 5,
            ),
            PlotInstance(
              uid: 'r5_b4',
              team: Team.rival,
              card: Gate1Catalog.sarangLabaKecilRival,
              level: 2,
              col: 1,
              row: 5,
            ),
            PlotInstance(
              uid: 'r5_c4',
              team: Team.rival,
              card: Gate1Catalog.kelenjarJaring,
              level: 1,
              col: 2,
              row: 5,
            ),
            PlotInstance(
              uid: 'r5_a5',
              team: Team.rival,
              card: Gate1Catalog.sarangPelompat,
              level: 1,
              col: 0,
              row: 6,
            ),
            PlotInstance(
              uid: 'r5_b5',
              team: Team.rival,
              card: Gate1Catalog.altarBelalang,
              level: 2,
              col: 1,
              row: 6,
            ),
            PlotInstance(
              uid: 'r5_c5',
              team: Team.rival,
              card: Gate1Catalog.sarangPelompat,
              level: 1,
              col: 2,
              row: 6,
            ),
          ],
        );
    }
  }
}
