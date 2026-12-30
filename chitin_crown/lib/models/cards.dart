enum Faction {
  formicaIgnis,
  arachnidMantis,
}

enum CardType {
  troopNest,   // Pasukan-Sarang
  troopTank,   // Pasukan-Tank
  troopCannibal, // Pasukan-Kanibal
  building,    // Bangunan
  decree,      // Dekrit / Perintah
}

enum UnitSpeed {
  fast,   // 2 ticks (1.0s)
  normal, // 3 ticks (1.5s)
  slow,   // 4 ticks (2.0s)
}

extension UnitSpeedExt on UnitSpeed {
  int get tickInterval {
    switch (this) {
      case UnitSpeed.fast:
        return 2;
      case UnitSpeed.normal:
        return 3;
      case UnitSpeed.slow:
        return 4;
    }
  }

  String get labelId {
    switch (this) {
      case UnitSpeed.fast:
        return 'Cepat';
      case UnitSpeed.normal:
        return 'Normal';
      case UnitSpeed.slow:
        return 'Lambat';
    }
  }

  UnitSpeed faster() {
    switch (this) {
      case UnitSpeed.slow:
        return UnitSpeed.normal;
      case UnitSpeed.normal:
        return UnitSpeed.fast;
      case UnitSpeed.fast:
        return UnitSpeed.fast;
    }
  }
}

enum UnitKind {
  antWorker,
  antSoldier,
  antLarva,
  antDoor,
  antBomber,
  spiderSmall,
  spiderWeaver,
  spiderJumper,
  mantisBride,
}

class UnitTemplate {
  final UnitKind kind;
  final String name;
  final int maxHp;
  final int atk;
  final UnitSpeed speed;
  final int armor;
  final bool isTank;
  final bool isJumper;
  final bool isCannibal;
  final bool isWorker;
  final bool isBomber;
  final bool isWeaver;
  final String spriteKey;

  const UnitTemplate({
    required this.kind,
    required this.name,
    required this.maxHp,
    required this.atk,
    required this.speed,
    this.armor = 0,
    this.isTank = false,
    this.isJumper = false,
    this.isCannibal = false,
    this.isWorker = false,
    this.isBomber = false,
    this.isWeaver = false,
    required this.spriteKey,
  });
}

class CardDef {
  final String id;
  final String name;
  final Faction faction;
  final CardType type;
  final int cost;
  final int plotHpLv1;
  final int plotHpLv2;
  final int spawnCountLv1;
  final int spawnCountLv2;
  final UnitTemplate? unitLv1;
  final UnitTemplate? unitLv2;
  final String shortDesc;
  final String lv2Desc;
  final String spriteKey;

  const CardDef({
    required this.id,
    required this.name,
    required this.faction,
    required this.type,
    required this.cost,
    required this.plotHpLv1,
    required this.plotHpLv2,
    this.spawnCountLv1 = 0,
    this.spawnCountLv2 = 0,
    this.unitLv1,
    this.unitLv2,
    required this.shortDesc,
    required this.lv2Desc,
    required this.spriteKey,
  });

  bool get isPlotCard => type != CardType.decree;

  int plotHpForLevel(int level) => level >= 2 ? plotHpLv2 : plotHpLv1;
  int spawnCountForLevel(int level) => level >= 2 ? spawnCountLv2 : spawnCountLv1;
  UnitTemplate? unitForLevel(int level) => level >= 2 ? (unitLv2 ?? unitLv1) : unitLv1;
}

class Gate1Catalog {
  // 8 Semut Cards (Formica Ignis)
  static const sarangPekerja = CardDef(
    id: 'ant_worker_nest',
    name: 'Sarang Pekerja',
    faction: Faction.formicaIgnis,
    type: CardType.troopNest,
    cost: 1,
    plotHpLv1: 8,
    plotHpLv2: 12,
    spawnCountLv1: 2,
    spawnCountLv2: 3,
    unitLv1: UnitTemplate(
      kind: UnitKind.antWorker,
      name: 'Pekerja',
      maxHp: 4,
      atk: 1,
      speed: UnitSpeed.normal,
      isWorker: true,
      spriteKey: 'unit_ant_worker',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.antWorker,
      name: 'Pekerja Lv2',
      maxHp: 5,
      atk: 2,
      speed: UnitSpeed.normal,
      isWorker: true,
      spriteKey: 'unit_ant_worker',
    ),
    shortDesc: '2 Pekerja. Gotong bangkai pulang -> tetaskan Larva.',
    lv2Desc: 'Lv2: 3 Pekerja (HP 5, ATK 2).',
    spriteKey: 'plot_ant_worker',
  );

  static const sarangTentara = CardDef(
    id: 'ant_soldier_nest',
    name: 'Sarang Tentara',
    faction: Faction.formicaIgnis,
    type: CardType.troopNest,
    cost: 1,
    plotHpLv1: 10,
    plotHpLv2: 14,
    spawnCountLv1: 2,
    spawnCountLv2: 3,
    unitLv1: UnitTemplate(
      kind: UnitKind.antSoldier,
      name: 'Tentara',
      maxHp: 6,
      atk: 2,
      speed: UnitSpeed.normal,
      spriteKey: 'unit_ant_soldier',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.antSoldier,
      name: 'Tentara Lv2',
      maxHp: 8,
      atk: 3,
      speed: UnitSpeed.normal,
      spriteKey: 'unit_ant_soldier',
    ),
    shortDesc: '2 Tentara petarung jarak 1 di lajur kolom.',
    lv2Desc: 'Lv2: 3 Tentara (HP 8, ATK 3).',
    spriteKey: 'plot_ant_soldier',
  );

  static const kamarTelur = CardDef(
    id: 'ant_egg_chamber',
    name: 'Kamar Telur',
    faction: Faction.formicaIgnis,
    type: CardType.building,
    cost: 2,
    plotHpLv1: 12,
    plotHpLv2: 16,
    shortDesc: 'Bangkai digotong/sekutu tetangga mati -> tetaskan Larva (maks 2).',
    lv2Desc: 'Lv2: Tetaskan Tentara (6/2), maks 3/ronde.',
    spriteKey: 'plot_egg_chamber',
  );

  static const terowonganFeromon = CardDef(
    id: 'ant_pheromone_tunnel',
    name: 'Terowongan Feromon',
    faction: Faction.formicaIgnis,
    type: CardType.building,
    cost: 1,
    plotHpLv1: 10,
    plotHpLv2: 14,
    shortDesc: 'Pasukan dari petak tetangga mendapat +1 ATK.',
    lv2Desc: 'Lv2: +2 ATK & Speed +1 tingkat ke tetangga.',
    spriteKey: 'plot_pheromone_tunnel',
  );

  static const posSemutPintu = CardDef(
    id: 'ant_door_post',
    name: 'Pos Semut Pintu',
    faction: Faction.formicaIgnis,
    type: CardType.troopTank,
    cost: 2,
    plotHpLv1: 16,
    plotHpLv2: 22,
    spawnCountLv1: 1,
    spawnCountLv2: 1,
    unitLv1: UnitTemplate(
      kind: UnitKind.antDoor,
      name: 'Semut Pintu',
      maxHp: 14,
      atk: 1,
      speed: UnitSpeed.slow,
      isTank: true,
      spriteKey: 'unit_ant_door',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.antDoor,
      name: 'Semut Pintu Lv2',
      maxHp: 20,
      atk: 2,
      speed: UnitSpeed.slow,
      armor: 1,
      isTank: true,
      spriteKey: 'unit_ant_door',
    ),
    shortDesc: '1 Tank kuat menjaga lajur kolom.',
    lv2Desc: 'Lv2: HP 20, ATK 2, Armor 1.',
    spriteKey: 'plot_ant_door',
  );

  static const sarangPeledak = CardDef(
    id: 'ant_bomber_nest',
    name: 'Sarang Peledak',
    faction: Faction.formicaIgnis,
    type: CardType.troopNest,
    cost: 2,
    plotHpLv1: 8,
    plotHpLv2: 12,
    spawnCountLv1: 1,
    spawnCountLv2: 2,
    unitLv1: UnitTemplate(
      kind: UnitKind.antBomber,
      name: 'Peledak',
      maxHp: 5,
      atk: 2,
      speed: UnitSpeed.fast,
      isBomber: true,
      spriteKey: 'unit_ant_bomber',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.antBomber,
      name: 'Peledak Lv2',
      maxHp: 5,
      atk: 2,
      speed: UnitSpeed.fast,
      isBomber: true,
      spriteKey: 'unit_ant_bomber',
    ),
    shortDesc: 'Mati: ledakan 4 dmg depan & samping + hancurkan Jaring.',
    lv2Desc: 'Lv2: 2 Semut Peledak.',
    spriteKey: 'plot_ant_bomber',
  );

  static const barikadeRanting = CardDef(
    id: 'ant_twig_barricade',
    name: 'Barikade Ranting',
    faction: Faction.formicaIgnis,
    type: CardType.building,
    cost: 1,
    plotHpLv1: 14,
    plotHpLv2: 22,
    shortDesc: 'Pelindung lajur wilayah (HP 14).',
    lv2Desc: 'Lv2: HP 22, pantulkan 1 dmg tiap diserang.',
    spriteKey: 'plot_barricade',
  );

  static const jejakFeromon = CardDef(
    id: 'ant_pheromone_trail',
    name: 'Jejak Feromon',
    faction: Faction.formicaIgnis,
    type: CardType.decree,
    cost: 1,
    plotHpLv1: 0,
    plotHpLv2: 0,
    shortDesc: 'Dekrit: +2 ATK semua pasukan di 1 baris/kolom pilihan.',
    lv2Desc: 'Dekrit sekali pakai per ronde.',
    spriteKey: 'card_pheromone',
  );

  // 4 Stealable Arachnid & Mantis Cards
  static const kelenjarJaring = CardDef(
    id: 'arachnid_web_gland',
    name: 'Kelenjar Jaring',
    faction: Faction.arachnidMantis,
    type: CardType.building,
    cost: 1,
    plotHpLv1: 10,
    plotHpLv2: 14,
    shortDesc: 'Tebar Jaring di Medan Tengah kolomnya (jerat 2 dtk).',
    lv2Desc: 'Lv2: Tebar Jaring ke kolomnya + kolom sebelah.',
    spriteKey: 'plot_web_gland',
  );

  static const altarBelalang = CardDef(
    id: 'mantis_altar',
    name: 'Altar Belalang',
    faction: Faction.arachnidMantis,
    type: CardType.troopCannibal,
    cost: 2,
    plotHpLv1: 12,
    plotHpLv2: 16,
    spawnCountLv1: 1,
    spawnCountLv2: 1,
    unitLv1: UnitTemplate(
      kind: UnitKind.mantisBride,
      name: 'Belalang',
      maxHp: 9,
      atk: 3,
      speed: UnitSpeed.normal,
      isCannibal: true,
      spriteKey: 'unit_mantis',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.mantisBride,
      name: 'Matriarch Belalang',
      maxHp: 12,
      atk: 4,
      speed: UnitSpeed.normal,
      isCannibal: true,
      spriteKey: 'unit_mantis',
    ),
    shortDesc: 'Kanibal: makan 1 pasukan tetangga biaya 1 -> serap HP/ATK.',
    lv2Desc: 'Lv2: Serap 1.5x HP/ATK pasukan yang dimakan.',
    spriteKey: 'plot_mantis',
  );

  static const sarangPelompat = CardDef(
    id: 'arachnid_jumper_nest',
    name: 'Sarang Pelompat',
    faction: Faction.arachnidMantis,
    type: CardType.troopNest,
    cost: 2,
    plotHpLv1: 8,
    plotHpLv2: 12,
    spawnCountLv1: 2,
    spawnCountLv2: 3,
    unitLv1: UnitTemplate(
      kind: UnitKind.spiderJumper,
      name: 'Pelompat',
      maxHp: 5,
      atk: 3,
      speed: UnitSpeed.fast,
      isJumper: true,
      spriteKey: 'unit_spider_jumper',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.spiderJumper,
      name: 'Pelompat Lv2',
      maxHp: 6,
      atk: 4,
      speed: UnitSpeed.fast,
      isJumper: true,
      spriteKey: 'unit_spider_jumper',
    ),
    shortDesc: '2 Pelompat: lompati baris depan ke target paling belakang.',
    lv2Desc: 'Lv2: 3 Pelompat (HP 6, ATK 4).',
    spriteKey: 'plot_spider_jumper',
  );

  static const kantungPenenun = CardDef(
    id: 'arachnid_weaver_sac',
    name: 'Kantung Penenun',
    faction: Faction.arachnidMantis,
    type: CardType.troopNest,
    cost: 1,
    plotHpLv1: 8,
    plotHpLv2: 12,
    spawnCountLv1: 1,
    spawnCountLv2: 2,
    unitLv1: UnitTemplate(
      kind: UnitKind.spiderWeaver,
      name: 'Penenun',
      maxHp: 6,
      atk: 1,
      speed: UnitSpeed.normal,
      isWeaver: true,
      spriteKey: 'unit_spider_weaver',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.spiderWeaver,
      name: 'Penenun Lv2',
      maxHp: 6,
      atk: 1,
      speed: UnitSpeed.normal,
      isWeaver: true,
      spriteKey: 'unit_spider_weaver',
    ),
    shortDesc: 'Penenun menaruh 1 Jaring di petak pertama bertemu musuh.',
    lv2Desc: 'Lv2: 2 Laba-Laba Penenun.',
    spriteKey: 'plot_spider_weaver',
  );

  // Rival-only helper plots (defined in GDD section 4)
  static const sarangLabaKecilRival = CardDef(
    id: 'rival_spider_small_nest',
    name: 'Sarang Laba Kecil',
    faction: Faction.arachnidMantis,
    type: CardType.troopNest,
    cost: 1,
    plotHpLv1: 8,
    plotHpLv2: 12,
    spawnCountLv1: 2,
    spawnCountLv2: 3,
    unitLv1: UnitTemplate(
      kind: UnitKind.spiderSmall,
      name: 'Laba Kecil',
      maxHp: 4,
      atk: 2,
      speed: UnitSpeed.fast,
      spriteKey: 'unit_spider_small',
    ),
    unitLv2: UnitTemplate(
      kind: UnitKind.spiderSmall,
      name: 'Laba Kecil Lv2',
      maxHp: 4,
      atk: 2,
      speed: UnitSpeed.fast,
      spriteKey: 'unit_spider_small',
    ),
    shortDesc: '2 Laba-Laba Kecil cepat (umpan Kanibal).',
    lv2Desc: 'Lv2: 3 Laba-Laba Kecil.',
    spriteKey: 'plot_spider_small',
  );

  static const barikadeSutraRival = CardDef(
    id: 'rival_silk_barricade',
    name: 'Barikade Sutra',
    faction: Faction.arachnidMantis,
    type: CardType.building,
    cost: 1,
    plotHpLv1: 12,
    plotHpLv2: 18,
    shortDesc: 'Pelindung sutra di lajur Rival.',
    lv2Desc: 'Lv2: HP 18.',
    spriteKey: 'plot_silk_barricade',
  );

  static const larvaTentaraTemplate = UnitTemplate(
    kind: UnitKind.antLarva,
    name: 'Larva Tentara',
    maxHp: 3,
    atk: 1,
    speed: UnitSpeed.fast,
    spriteKey: 'unit_ant_larva',
  );

  static const tentaraTetasanTemplate = UnitTemplate(
    kind: UnitKind.antSoldier,
    name: 'Tentara Tetasan',
    maxHp: 6,
    atk: 2,
    speed: UnitSpeed.normal,
    spriteKey: 'unit_ant_soldier',
  );

  static List<CardDef> buildInitialAntDeck() => [
        sarangPekerja,
        sarangPekerja,
        sarangTentara,
        sarangTentara,
        kamarTelur,
        kamarTelur,
        terowonganFeromon,
        posSemutPintu,
        sarangPeledak,
        barikadeRanting,
        jejakFeromon,
        jejakFeromon,
      ];

  static const List<CardDef> stealablePool = [
    kelenjarJaring,
    altarBelalang,
    sarangPelompat,
    kantungPenenun,
  ];
}
