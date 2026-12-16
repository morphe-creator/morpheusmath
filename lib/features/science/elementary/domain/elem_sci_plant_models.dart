/// 「매일 화분 키우기」 장기 미션 모델.
///
/// - 시계는 [ElemSciPlantClock]으로 주입해요(테스트에서 날짜를 마음대로 넘길 수 있어요).
/// - 화분 하나의 모든 기록(돌봄 상태·관찰 일지·단계 기록)은 [PlantPot] 하나에 담겨
///   JSON으로 저장돼요. 저장 키는 `elem_sci_plant_v1:` 프리픽스만 써요.
library;

// ───────────────────────── 시계 ─────────────────────────

/// 날짜 계산에 쓰는 시계. 실제 앱은 [ElemSciPlantSystemClock]을 써요.
abstract class ElemSciPlantClock {
  const ElemSciPlantClock();
  DateTime now();
}

class ElemSciPlantSystemClock extends ElemSciPlantClock {
  const ElemSciPlantSystemClock();
  @override
  DateTime now() => DateTime.now();
}

/// 테스트·미리보기용 시계. [advanceDays]로 날짜를 넘겨요.
class ElemSciPlantManualClock extends ElemSciPlantClock {
  ElemSciPlantManualClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;

  void advanceDays(int days) => current = current.add(Duration(days: days));
  void advance(Duration d) => current = current.add(d);
}

/// 지역 날짜 → `yyyy-mm-dd`.
String plantDayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

/// `yyyy-mm-dd`를 UTC 자정으로 읽어요(서머타임과 무관하게 날짜 차이를 셀 수 있어요).
DateTime plantParseDay(String key) {
  final p = key.split('-');
  if (p.length != 3) return DateTime.utc(2000);
  return DateTime.utc(int.tryParse(p[0]) ?? 2000, int.tryParse(p[1]) ?? 1, int.tryParse(p[2]) ?? 1);
}

/// a → b 까지 지난 날 수(같은 날이면 0, b가 앞이면 음수).
int plantDaysBetween(String a, String b) => plantParseDay(b).difference(plantParseDay(a)).inDays;

// ───────────────────────── 식물 ─────────────────────────

/// 성장 6단계.
enum PlantStage {
  seed('씨앗', '흙 속에서 씨가 물을 머금고 부풀어요.'),
  cotyledon('떡잎', '떡잎 두 장이 흙을 뚫고 나왔어요.'),
  trueLeaf('본잎', '떡잎 사이에서 본잎이 새로 나왔어요.'),
  stem('줄기 자람', '줄기가 길어지고 잎이 많아졌어요.'),
  flower('꽃봉오리·꽃', '꽃봉오리가 맺히고 꽃이 피었어요.'),
  fruit('열매·씨앗', '열매 속에 새 씨가 생겼어요.');

  const PlantStage(this.label, this.line);
  final String label;
  final String line;

  static PlantStage at(int i) => values[i.clamp(0, values.length - 1)];
}

/// 키울 수 있는 식물. 강낭콩이 초3 기본이에요.
enum PlantSpecies {
  bean(
    id: 'bean',
    name: '강낭콩',
    thresholds: [0, 2, 4, 7, 10, 14],
    maxHeight: 10,
    flowerColor: 0xFFF8BBD0,
    fruitName: '꼬투리',
    note: '초3 「생물의 한살이」 기본 식물',
  ),
  balsam(
    id: 'balsam',
    name: '봉선화',
    thresholds: [0, 2, 5, 8, 12, 16],
    maxHeight: 9,
    flowerColor: 0xFFE91E63,
    fruitName: '씨주머니',
    note: '여름 꽃 · 열매가 톡 터져 씨가 퍼져요',
  ),
  sunflower(
    id: 'sunflower',
    name: '해바라기',
    thresholds: [0, 3, 6, 10, 15, 20],
    maxHeight: 14,
    flowerColor: 0xFFFFC107,
    fruitName: '씨가 꽉 찬 꽃판',
    note: '키가 아주 크게 자라요',
  );

  const PlantSpecies({
    required this.id,
    required this.name,
    required this.thresholds,
    required this.maxHeight,
    required this.flowerColor,
    required this.fruitName,
    required this.note,
  });

  final String id;
  final String name;

  /// 단계 i에 들어가는 데 필요한 성장 점수(잘 돌본 날 수).
  final List<int> thresholds;
  final int maxHeight;
  final int flowerColor;
  final String fruitName;
  final String note;

  int get daysToFruit => thresholds.last;

  static PlantSpecies byId(String? id) =>
      values.firstWhere((s) => s.id == id, orElse: () => PlantSpecies.bean);

  PlantStage stageFor(int growth) {
    var s = 0;
    for (var i = 0; i < thresholds.length; i++) {
      if (growth >= thresholds[i]) s = i;
    }
    return PlantStage.at(s);
  }
}

/// 식물 기분(건강).
enum PlantHealth {
  happy('싱싱해요', '잎이 반짝반짝 힘이 넘쳐요.'),
  thirsty('목말라요', '흙이 말랐어요. 물이 필요해요.'),
  dry('시들했어요', '흙이 바싹 말라 잎이 축 처졌어요.'),
  soggy('숨이 차요', '흙이 질척해서 뿌리가 숨을 못 쉬어요.'),
  pale('창백해요', '햇빛이 모자라 잎이 연해졌어요.');

  const PlantHealth(this.label, this.line);
  final String label;
  final String line;

  bool get wilted => this != PlantHealth.happy;
}

enum PlantSunSpot { window, shade }

// ───────────────────────── 기록 ─────────────────────────

class PlantJournalEntry {
  const PlantJournalEntry({
    required this.day,
    required this.date,
    required this.stage,
    required this.emoji,
    required this.chip,
    this.memo = '',
    required this.height,
    required this.leaves,
  });

  final int day;
  final String date;
  final PlantStage stage;
  final String emoji;
  final String chip;
  final String memo;
  final int height;
  final int leaves;

  Map<String, Object?> toJson() => {
        'day': day,
        'date': date,
        'stage': stage.index,
        'emoji': emoji,
        'chip': chip,
        'memo': memo,
        'height': height,
        'leaves': leaves,
      };

  static PlantJournalEntry fromJson(Map<String, Object?> j) => PlantJournalEntry(
        day: _int(j['day'], 1),
        date: '${j['date'] ?? ''}',
        stage: PlantStage.at(_int(j['stage'], 0)),
        emoji: '${j['emoji'] ?? ''}',
        chip: '${j['chip'] ?? ''}',
        memo: '${j['memo'] ?? ''}',
        height: _int(j['height'], 0),
        leaves: _int(j['leaves'], 0),
      );
}

/// 단계에 오른 날의 기록 카드.
class PlantStageRecord {
  const PlantStageRecord({required this.stage, required this.day, required this.date, required this.height});

  final PlantStage stage;
  final int day;
  final String date;
  final int height;

  Map<String, Object?> toJson() => {'stage': stage.index, 'day': day, 'date': date, 'height': height};

  static PlantStageRecord fromJson(Map<String, Object?> j) => PlantStageRecord(
        stage: PlantStage.at(_int(j['stage'], 0)),
        day: _int(j['day'], 1),
        date: '${j['date'] ?? ''}',
        height: _int(j['height'], 0),
      );
}

/// 날마다 키(블록) 기록 한 점. 성장 비교 그래프에 써요.
class PlantHeightPoint {
  const PlantHeightPoint(this.day, this.height);
  final int day;
  final int height;
}

// ───────────────────────── 화분 ─────────────────────────

/// 화분 하나의 전체 상태. 값은 엔진(`ElemSciPlantRules`)만 바꿔요.
class PlantPot {
  PlantPot({
    required this.id,
    required this.species,
    required this.startDate,
    required this.lastDate,
    this.moisture = 1,
    this.growth = 0,
    this.wateredToday = 0,
    this.restedToday = false,
    this.drainedToday = false,
    this.sunToday,
    this.grewToday = false,
    this.shadeStreak = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.careDays = 0,
    this.cardId,
    this.cardSolved = false,
    this.cardTries = 0,
    this.quizRight = 0,
    this.quizTotal = 0,
    List<String>? seenCards,
    List<PlantJournalEntry>? journal,
    List<PlantStageRecord>? records,
    List<int>? heights,
    this.finishedDate,
    this.lastCareDate,
  })  : seenCards = seenCards ?? <String>[],
        journal = journal ?? <PlantJournalEntry>[],
        records = records ?? <PlantStageRecord>[],
        heights = heights ?? <int>[];

  /// 새 화분: 씨앗을 심은 날 기록 카드 1장이 바로 생겨요.
  factory PlantPot.start(PlantSpecies species, String today, {String? id}) {
    final pot = PlantPot(id: id ?? '${species.id}-$today', species: species, startDate: today, lastDate: today);
    pot.records.add(PlantStageRecord(stage: PlantStage.seed, day: 1, date: today, height: 0));
    pot.heights.add(0);
    return pot;
  }

  final String id;
  final PlantSpecies species;
  final String startDate;
  String lastDate;

  /// 흙 촉촉함 0~6. 0 바싹 마름 · 1 마름 · 2~4 알맞음 · 5~6 질척.
  int moisture;

  /// 성장 점수(잘 돌본 날 수).
  int growth;
  int wateredToday;
  bool restedToday;
  bool drainedToday;
  PlantSunSpot? sunToday;
  bool grewToday;
  int shadeStreak;
  int streak;
  int bestStreak;
  int careDays;
  String? cardId;
  bool cardSolved;
  int cardTries;
  int quizRight;
  int quizTotal;
  final List<String> seenCards;
  final List<PlantJournalEntry> journal;
  final List<PlantStageRecord> records;

  /// 키 기록: heights[d-1] = d일째 키(블록).
  final List<int> heights;
  String? finishedDate;
  String? lastCareDate;

  static const moistureMax = 6;

  /// 심은 날이 1일째.
  int get dayIndex => plantDaysBetween(startDate, lastDate) + 1;
  PlantStage get stage => species.stageFor(growth);
  bool get finished => finishedDate != null;
  bool get waterDecided => wateredToday > 0 || restedToday;
  bool get careDone => waterDecided && sunToday != null;

  /// 다음 단계까지 남은 성장 점수(마지막 단계면 0).
  int get growthToNext {
    final i = stage.index;
    if (i >= PlantStage.values.length - 1) return 0;
    return species.thresholds[i + 1] - growth;
  }

  /// 키(블록 수). 성장 점수에 비례해요.
  int get height {
    if (growth <= 0) return 0;
    final h = (growth / species.daysToFruit * species.maxHeight).round();
    return h.clamp(1, species.maxHeight);
  }

  /// 잎 수(그림·일지용).
  int get leaves => switch (stage) {
        PlantStage.seed => 0,
        PlantStage.cotyledon => 2,
        PlantStage.trueLeaf => 4,
        PlantStage.stem => 4 + (growth - species.thresholds[3]) * 2,
        PlantStage.flower || PlantStage.fruit => 8 + (growth - species.thresholds[4]),
      }.clamp(0, 16);

  PlantHealth get health {
    if (moisture <= 0) return PlantHealth.dry;
    if (moisture >= 5) return PlantHealth.soggy;
    if (moisture == 1) return PlantHealth.thirsty;
    if (shadeStreak >= 2 && sunToday != PlantSunSpot.window) return PlantHealth.pale;
    return PlantHealth.happy;
  }

  String get soilLabel => switch (moisture) {
        <= 0 => '바싹 말랐어요',
        1 => '말랐어요',
        2 || 3 || 4 => '촉촉해요',
        _ => '질척해요',
      };

  PlantJournalEntry? get todayJournal {
    for (final e in journal.reversed) {
      if (e.date == lastDate) return e;
    }
    return null;
  }

  List<PlantHeightPoint> get heightPoints => [
        for (var i = 0; i < heights.length; i++) PlantHeightPoint(i + 1, heights[i]),
      ];

  Map<String, Object?> toJson() => {
        'v': 1,
        'id': id,
        'species': species.id,
        'start': startDate,
        'last': lastDate,
        'moisture': moisture,
        'growth': growth,
        'wateredToday': wateredToday,
        'restedToday': restedToday,
        'drainedToday': drainedToday,
        'sunToday': sunToday?.name,
        'grewToday': grewToday,
        'shadeStreak': shadeStreak,
        'streak': streak,
        'bestStreak': bestStreak,
        'careDays': careDays,
        'cardId': cardId,
        'cardSolved': cardSolved,
        'cardTries': cardTries,
        'quizRight': quizRight,
        'quizTotal': quizTotal,
        'seen': seenCards,
        'journal': [for (final e in journal) e.toJson()],
        'records': [for (final r in records) r.toJson()],
        'heights': heights,
        'finished': finishedDate,
        'lastCare': lastCareDate,
      };

  static PlantPot fromJson(Map<String, Object?> j) {
    final sun = j['sunToday'];
    return PlantPot(
      id: '${j['id'] ?? 'pot'}',
      species: PlantSpecies.byId(j['species'] as String?),
      startDate: '${j['start'] ?? ''}',
      lastDate: '${j['last'] ?? j['start'] ?? ''}',
      moisture: _int(j['moisture'], 1).clamp(0, moistureMax),
      growth: _int(j['growth'], 0).clamp(0, 999),
      wateredToday: _int(j['wateredToday'], 0),
      restedToday: j['restedToday'] == true,
      drainedToday: j['drainedToday'] == true,
      sunToday: sun == 'window'
          ? PlantSunSpot.window
          : sun == 'shade'
              ? PlantSunSpot.shade
              : null,
      grewToday: j['grewToday'] == true,
      shadeStreak: _int(j['shadeStreak'], 0),
      streak: _int(j['streak'], 0),
      bestStreak: _int(j['bestStreak'], 0),
      careDays: _int(j['careDays'], 0),
      cardId: j['cardId'] as String?,
      cardSolved: j['cardSolved'] == true,
      cardTries: _int(j['cardTries'], 0),
      quizRight: _int(j['quizRight'], 0),
      quizTotal: _int(j['quizTotal'], 0),
      seenCards: [for (final s in (j['seen'] as List? ?? const [])) '$s'],
      journal: [
        for (final e in (j['journal'] as List? ?? const []))
          if (e is Map) PlantJournalEntry.fromJson(e.cast<String, Object?>()),
      ],
      records: [
        for (final r in (j['records'] as List? ?? const []))
          if (r is Map) PlantStageRecord.fromJson(r.cast<String, Object?>()),
      ],
      heights: [for (final h in (j['heights'] as List? ?? const [])) _int(h, 0)],
      finishedDate: j['finished'] as String?,
      lastCareDate: j['lastCare'] as String?,
    );
  }
}

int _int(Object? v, int fallback) => v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? fallback);
