/// 「대항해 모페 거상」 세계 데이터: 품목·항구·선박·인력·경로·계절 시세표.
///
/// 대항해시대풍 가상 세계예요. 실존 지명을 쓰지만 역사 고증보다
/// 경제 원리(특산품은 싸고, 수요품은 비싸요)를 또렷이 보이는 데 맞췄어요.
library;

import 'dart:math' as math;

import 'sail_types.dart';

// ───────────────────────── 품목 ─────────────────────────

class SailGood {
  const SailGood({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.depth,
  });

  final String id;
  final String name;

  /// 기준가(두캇/상자).
  final int basePrice;

  /// 시장 깊이: 이만큼 사고팔면 가격이 크게(약 50%) 움직여요.
  final int depth;
}

const List<SailGood> kSailGoods = [
  SailGood(id: 'pepper', name: '후추', basePrice: 40, depth: 50),
  SailGood(id: 'clove', name: '정향', basePrice: 60, depth: 40),
  SailGood(id: 'silk', name: '비단', basePrice: 90, depth: 40),
  SailGood(id: 'porcelain', name: '도자기', basePrice: 70, depth: 40),
  SailGood(id: 'tea', name: '차', basePrice: 45, depth: 45),
  SailGood(id: 'sugar', name: '설탕', basePrice: 30, depth: 35),
  SailGood(id: 'wool', name: '모직물', basePrice: 35, depth: 35),
  SailGood(id: 'silver', name: '은', basePrice: 80, depth: 50),
  SailGood(id: 'timber', name: '목재', basePrice: 15, depth: 35),
  SailGood(id: 'ginseng', name: '인삼', basePrice: 75, depth: 30),
];

SailGood sailGood(String id) => kSailGoods.firstWhere((g) => g.id == id);

// ───────────────────────── 항구 ─────────────────────────

class SailPort {
  const SailPort({
    required this.id,
    required this.name,
    required this.country,
    required this.lon,
    required this.lat,
    required this.produces,
    required this.demands,
    required this.taxMul,
    required this.startTrust,
    required this.landmark,
    required this.intro,
    required this.labelBelow,
  });

  final String id;
  final String name;
  final String country;
  final double lon;
  final double lat;

  /// 특산품(싸게 살 수 있어요).
  final List<String> produces;

  /// 수요품(비싸게 팔 수 있어요).
  final List<String> demands;

  /// 입항세 배율.
  final double taxMul;
  final int startTrust;
  final String landmark;
  final String intro;

  /// 지도 이름표를 핀 아래에 둘지(가까운 항구끼리 겹치지 않게).
  final bool labelBelow;

  SailGoodRole roleOf(String goodId) {
    if (produces.contains(goodId)) return SailGoodRole.producer;
    if (demands.contains(goodId)) return SailGoodRole.consumer;
    return SailGoodRole.neutral;
  }

  /// 지도 좌표(1800×1050 캔버스).
  ({double x, double y}) get mapXY => sailProject(lon, lat);
}

const List<SailPort> kSailPorts = [
  SailPort(
    id: 'lisbon',
    name: '리스본',
    country: '포르투갈',
    lon: -9.14,
    lat: 38.71,
    produces: ['sugar', 'timber'],
    demands: ['pepper', 'clove', 'porcelain', 'wool', 'tea'],
    taxMul: 1.0,
    startTrust: 50,
    landmark: '벨렝 탑',
    intro: '대항해의 출발 항구예요. 마데이라 섬 설탕과 소나무 목재가 싸고, 동방 향신료를 무척 비싸게 사 줘요.',
    labelBelow: true,
  ),
  SailPort(
    id: 'london',
    name: '런던',
    country: '잉글랜드',
    lon: -0.1,
    lat: 51.5,
    produces: ['wool'],
    demands: ['silk', 'porcelain', 'tea', 'sugar', 'pepper'],
    taxMul: 1.2,
    startTrust: 30,
    landmark: '런던 탑',
    intro: '양을 많이 키워 모직물이 싸요. 겨울이 길고 추워서 차와 설탕을 좋아해요.',
    labelBelow: false,
  ),
  SailPort(
    id: 'venice',
    name: '베네치아',
    country: '베네치아 공화국',
    lon: 12.33,
    lat: 45.44,
    produces: ['silver'],
    demands: ['pepper', 'clove', 'silk', 'sugar', 'timber'],
    taxMul: 1.3,
    startTrust: 30,
    landmark: '산 마르코 종탑과 두칼레 궁전',
    intro: '지중해 무역의 큰손이에요. 독일 광산의 은이 모이고, 배를 만드는 조선소가 목재를 많이 찾아요.',
    labelBelow: false,
  ),
  SailPort(
    id: 'alexandria',
    name: '알렉산드리아',
    country: '맘루크 이집트',
    lon: 29.92,
    lat: 31.2,
    produces: ['sugar'],
    demands: ['timber', 'wool', 'porcelain', 'clove'],
    taxMul: 1.1,
    startTrust: 30,
    landmark: '카이트베이 요새',
    intro: '나일강 덕분에 사탕수수가 잘 자라요. 숲이 적어 목재가 귀하고, 동방으로 가는 카라반 길이 열려 있어요.',
    labelBelow: true,
  ),
  SailPort(
    id: 'calicut',
    name: '캘리컷',
    country: '캘리컷 왕국',
    lon: 75.78,
    lat: 11.25,
    produces: ['pepper'],
    demands: ['silver', 'wool'],
    taxMul: 0.9,
    startTrust: 30,
    landmark: '말라바르 해안 사원',
    intro: '세계 후추의 고향이에요. 후추 값을 은으로 받는 걸 가장 좋아해요. 여름에는 몬순 폭풍이 거세요.',
    labelBelow: true,
  ),
  SailPort(
    id: 'malacca',
    name: '말라카',
    country: '말라카 술탄국',
    lon: 102.25,
    lat: 2.2,
    produces: ['clove', 'silk', 'porcelain'],
    demands: ['silver', 'ginseng', 'pepper'],
    taxMul: 1.0,
    startTrust: 30,
    landmark: '술탄 궁전',
    intro: '동서양 배가 모두 지나는 해협의 시장이에요. 향료 제도의 정향과 중국 비단·도자기가 모여요.',
    labelBelow: true,
  ),
  SailPort(
    id: 'nagasaki',
    name: '나가사키',
    country: '일본',
    lon: 129.87,
    lat: 32.75,
    produces: ['silver', 'tea'],
    demands: ['silk', 'sugar', 'ginseng'],
    taxMul: 1.1,
    startTrust: 30,
    landmark: '산 위의 성과 오층탑',
    intro: '은광에서 캔 은이 넘쳐나요. 차도 싸고, 비단과 설탕을 아주 비싸게 사 줘요.',
    labelBelow: true,
  ),
  SailPort(
    id: 'busan',
    name: '부산포',
    country: '조선',
    lon: 129.04,
    lat: 35.1,
    produces: ['ginseng', 'porcelain', 'timber'],
    demands: ['silver', 'pepper', 'sugar', 'wool'],
    taxMul: 0.8,
    startTrust: 30,
    landmark: '성문 누각',
    intro: '인삼과 백자가 이름난 항구예요. 후추가 무척 귀해서 비싸게 팔 수 있어요.',
    labelBelow: false,
  ),
];

SailPort sailPort(String id) => kSailPorts.firstWhere((p) => p.id == id);

/// 항구 역할별 가격 배율.
double sailRoleFactor(SailGoodRole role) => switch (role) {
      SailGoodRole.producer => 0.55,
      SailGoodRole.consumer => 1.65,
      SailGoodRole.neutral => 1.1,
    };

// ───────────────────────── 지도 투영 ─────────────────────────

const double kSailMapW = 1800;
const double kSailMapNorth = 85;
const double kSailMapSouth = -40;
const double kSailMapH = (kSailMapNorth - kSailMapSouth) * 10;

/// 경도 -30°~150°, 위도 85°~-40°를 1도 = 10칸으로 펼친 등장방형 지도.
({double x, double y}) sailProject(double lon, double lat) =>
    (x: (lon + 30) * 10, y: (kSailMapNorth - lat) * 10);

// ───────────────────────── 선박·인력 ─────────────────────────

class SailShipType {
  const SailShipType({
    required this.id,
    required this.name,
    required this.price,
    required this.capacity,
    required this.minCrew,
    required this.maxCrew,
    required this.speed,
    required this.upkeep,
    required this.defense,
    required this.maxGuards,
    required this.taxBase,
  });

  final String id;
  final String name;
  final int price;

  /// 적재량(상자).
  final int capacity;
  final int minCrew;
  final int maxCrew;

  /// 속도 배율(소형 무역선 = 1.0).
  final double speed;

  /// 운항비(정비·감가, 두캇/항해일).
  final int upkeep;

  /// 선체 방어력(해적 위험·피해를 낮춰요).
  final int defense;
  final int maxGuards;

  /// 입항세 기본값.
  final int taxBase;
}

const List<SailShipType> kSailShipTypes = [
  SailShipType(
    id: 'sloop',
    name: '소형 무역선',
    price: 1200,
    capacity: 40,
    minCrew: 6,
    maxCrew: 12,
    speed: 1.0,
    upkeep: 8,
    defense: 0,
    maxGuards: 4,
    taxBase: 30,
  ),
  SailShipType(
    id: 'caravel',
    name: '캐러벨',
    price: 3000,
    capacity: 80,
    minCrew: 10,
    maxCrew: 18,
    speed: 1.25,
    upkeep: 14,
    defense: 1,
    maxGuards: 8,
    taxBase: 50,
  ),
  SailShipType(
    id: 'carrack',
    name: '캐랙',
    price: 6500,
    capacity: 160,
    minCrew: 18,
    maxCrew: 30,
    speed: 1.05,
    upkeep: 26,
    defense: 2,
    maxGuards: 12,
    taxBase: 80,
  ),
  SailShipType(
    id: 'galleon',
    name: '갤리온',
    price: 13000,
    capacity: 260,
    minCrew: 28,
    maxCrew: 44,
    speed: 1.15,
    upkeep: 40,
    defense: 4,
    maxGuards: 20,
    taxBase: 120,
  ),
];

SailShipType sailShipType(String id) =>
    kSailShipTypes.firstWhere((t) => t.id == id);

/// 배를 팔 때 받는 비율.
const double kSailShipResale = 0.5;

class SailCrewRate {
  const SailCrewRate(this.name, this.hireFee, this.wagePerDay, this.role);
  final String name;
  final int hireFee;
  final int wagePerDay;
  final String role;
}

const SailCrewRate kSailSailor = SailCrewRate(
    '선원', 10, 3, '배를 움직여요. 최소 인원보다 많으면 한 명마다 2%씩 빨라져요.');
const SailCrewRate kSailNavigator = SailCrewRate('항해사', 40, 12,
    '날씨 예보를 더 정확히 읽고, 나쁜 날씨 때문에 늦어지는 정도와 폭풍 피해를 30%씩 줄여요(최대 2명).');
const SailCrewRate kSailGuard = SailCrewRate(
    '호위병', 20, 6, '해적·산적을 만날 확률과 빼앗기는 화물을 줄이고, 막아 낼 확률을 높여요.');

const int kSailMaxNavigators = 2;

/// 보급품(식량·물) 1명·1일 값.
const int kSailSupplyPerPersonDay = 2;

/// 모자란 보급품을 바다 위에서 급히 사면 2배.
const int kSailEmergencySupplyMul = 2;

/// 카라반(대상) 운임: 상자당·하루 1두캇 + 출발 수수료 30. 낙타·몰이꾼·식량 포함.
const int kSailCaravanPerCrateDay = 1;
const int kSailCaravanBaseFee = 30;
const int kSailCaravanMaxGuards = 10;
const int kSailCaravanTaxBase = 20;

/// 해상 기본 속력(지도 1도 = 1칸 단위, 소형 무역선 기준 하루 8도).
const double kSailSeaDegPerDay = 8.0;

/// 카라반 속력(하루 4도).
const double kSailLandDegPerDay = 4.0;

// ───────────────────────── 경로 ─────────────────────────

class SailRoute {
  const SailRoute({
    required this.id,
    required this.a,
    required this.b,
    required this.kind,
    required this.style,
    required this.name,
    required this.waypoints,
    required this.regions,
    required this.raidRisk,
    this.customsRisk = 0,
    this.tollPerCrate = 0,
    this.stormExposure = 1.0,
    required this.note,
  });

  final String id;
  final String a;
  final String b;
  final SailRouteKind kind;
  final SailRouteStyle style;
  final String name;

  /// a → b 사이 경유점(경도, 위도). 양 끝 항구는 넣지 않아요.
  final List<(double, double)> waypoints;

  /// 경로 앞에서부터 차례로 지나는 날씨 지역.
  final List<SailRegion> regions;

  /// 해적(해로)·산적(육로)을 만날 기본 확률(0~1, 한 번 이동 기준).
  final double raidRisk;

  /// 관세 검문 확률.
  final double customsRisk;

  /// 국경 통행세(상자당).
  final int tollPerCrate;

  /// 폭풍을 만나기 쉬운 정도(1.0 = 보통).
  final double stormExposure;
  final String note;

  bool connects(String x, String y) => (a == x && b == y) || (a == y && b == x);

  /// from → to 방향으로 정렬한 지도 좌표 전체(항구 포함).
  List<({double x, double y})> pathFrom(String from) {
    final pa = sailPort(a).mapXY;
    final pb = sailPort(b).mapXY;
    final mid = [for (final w in waypoints) sailProject(w.$1, w.$2)];
    final forward = [pa, ...mid, pb];
    return from == a ? forward : forward.reversed.toList();
  }

  List<SailRegion> regionsFrom(String from) =>
      from == a ? regions : regions.reversed.toList();

  /// 지도 거리(도 단위).
  double get length {
    final pts = pathFrom(a);
    var sum = 0.0;
    for (var i = 1; i < pts.length; i++) {
      final dx = pts[i].x - pts[i - 1].x;
      final dy = pts[i].y - pts[i - 1].y;
      sum += math.sqrt(dx * dx + dy * dy) / 10;
    }
    return sum;
  }
}

const _gib = [(-9.6, 37.0), (-6.0, 36.0), (-1.0, 36.6)];
const _biscaySafe = [
  (-9.8, 40.5),
  (-9.6, 43.3),
  (-6.0, 44.2),
  (-2.3, 46.6),
  (-4.8, 48.4),
  (-2.0, 49.9),
  (1.3, 51.1),
];
const _italy = [
  (4.0, 38.0),
  (9.0, 38.4),
  (12.0, 37.6),
  (15.6, 38.1),
  (17.5, 39.8),
  (19.0, 40.6),
  (16.0, 42.8),
  (13.5, 44.6),
];
const _chinaCoast = [
  (104.5, 1.6),
  (106.0, 6.0),
  (109.0, 11.0),
  (109.5, 16.0),
  (112.0, 20.5),
  (117.0, 23.0),
  (120.0, 25.5),
  (122.5, 29.0),
];

const List<SailRoute> kSailRoutes = [
  SailRoute(
    id: 'lis-lon-safe',
    a: 'lisbon',
    b: 'london',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.safe,
    name: '연안 안전 항로',
    waypoints: _biscaySafe,
    regions: [SailRegion.atlantic],
    raidRisk: 0.06,
    note: '해안을 따라 돌아가서 조금 느리지만 폭풍을 덜 만나요.',
  ),
  SailRoute(
    id: 'lis-lon-short',
    a: 'lisbon',
    b: 'london',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.shortcut,
    name: '비스케이 만 직항',
    waypoints: [(-10.5, 43.6), (-6.5, 47.8), (-1.5, 50.2), (1.3, 51.1)],
    regions: [SailRegion.atlantic],
    raidRisk: 0.06,
    stormExposure: 1.8,
    note: '먼바다를 가로질러 빠르지만, 거친 비스케이 만에서 폭풍을 자주 만나요.',
  ),
  SailRoute(
    id: 'lis-ven',
    a: 'lisbon',
    b: 'venice',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.normal,
    name: '지브롤터·지중해 항로',
    waypoints: [..._gib, ..._italy],
    regions: [SailRegion.atlantic, SailRegion.mediterranean, SailRegion.mediterranean],
    raidRisk: 0.15,
    note: '지브롤터 해협을 지나 지중해로 들어가요. 바르바리 해적이 가끔 나타나요.',
  ),
  SailRoute(
    id: 'lis-alx',
    a: 'lisbon',
    b: 'alexandria',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.normal,
    name: '지중해 남부 항로',
    waypoints: [..._gib, (4.0, 37.6), (11.5, 37.4), (18.0, 34.5), (25.0, 33.5)],
    regions: [SailRegion.atlantic, SailRegion.mediterranean, SailRegion.mediterranean],
    raidRisk: 0.18,
    note: '아프리카 북쪽 바다를 지나요. 해적이 자주 노리는 길이에요.',
  ),
  SailRoute(
    id: 'ven-alx-safe',
    a: 'venice',
    b: 'alexandria',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.safe,
    name: '그리스 연안 항로',
    waypoints: [
      (13.5, 44.6),
      (16.0, 42.8),
      (19.0, 40.6),
      (20.5, 38.2),
      (22.0, 36.4),
      (25.0, 35.4),
      (28.0, 34.0),
    ],
    regions: [SailRegion.mediterranean],
    raidRisk: 0.08,
    note: '섬과 항구가 많은 길이라 조금 돌아가도 안전해요.',
  ),
  SailRoute(
    id: 'ven-alx-short',
    a: 'venice',
    b: 'alexandria',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.shortcut,
    name: '이오니아 해 직항',
    waypoints: [(14.5, 43.5), (18.8, 40.2), (20.0, 36.5), (26.0, 32.8)],
    regions: [SailRegion.mediterranean],
    raidRisk: 0.25,
    note: '곧장 가로질러 빠르지만, 숨어 있는 해적선을 만나기 쉬워요.',
  ),
  SailRoute(
    id: 'lis-cal',
    a: 'lisbon',
    b: 'calicut',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.normal,
    name: '희망봉 항로',
    waypoints: [
      (-12.0, 34.0),
      (-17.0, 27.0),
      (-19.0, 16.0),
      (-15.0, 6.0),
      (-8.0, 0.0),
      (2.0, -12.0),
      (8.0, -24.0),
      (16.0, -35.5),
      (23.0, -36.0),
      (32.0, -30.0),
      (40.0, -20.0),
      (42.0, -11.0),
      (46.0, -2.0),
      (56.0, 6.0),
      (66.0, 10.0),
    ],
    regions: [SailRegion.atlantic, SailRegion.atlantic, SailRegion.indian, SailRegion.indian],
    raidRisk: 0.12,
    stormExposure: 1.2,
    note: '아프리카를 한 바퀴 돌아가는 아주 먼 길이에요. 대신 중간에 세금을 내지 않아요.',
  ),
  SailRoute(
    id: 'alx-cal-land',
    a: 'alexandria',
    b: 'calicut',
    kind: SailRouteKind.land,
    style: SailRouteStyle.normal,
    name: '카이로·홍해 카라반 길',
    waypoints: [
      (31.2, 30.0),
      (32.5, 29.9),
      (35.5, 25.0),
      (39.0, 19.0),
      (43.0, 13.0),
      (45.0, 12.6),
      (52.0, 13.5),
      (62.0, 13.0),
      (70.0, 12.0),
    ],
    regions: [SailRegion.desert, SailRegion.desert, SailRegion.indian],
    raidRisk: 0.22,
    customsRisk: 0.4,
    tollPerCrate: 3,
    note: '낙타 대상으로 사막을 건너고 홍해에서 다우선으로 갈아타요. 배가 없어도 갈 수 있지만 통행세와 산적이 걱정이에요.',
  ),
  SailRoute(
    id: 'ven-lon-land',
    a: 'venice',
    b: 'london',
    kind: SailRouteKind.land,
    style: SailRouteStyle.shortcut,
    name: '알프스 넘는 카라반 길',
    waypoints: [
      (11.1, 46.5),
      (9.5, 47.6),
      (8.2, 49.2),
      (6.5, 50.3),
      (4.3, 50.9),
      (1.9, 51.0),
    ],
    regions: [SailRegion.alps, SailRegion.alps],
    raidRisk: 0.15,
    customsRisk: 0.35,
    tollPerCrate: 2,
    note: '바다로 돌아가는 것보다 훨씬 짧아요. 대신 상자마다 통행세를 내고, 겨울엔 눈보라가 길을 막아요.',
  ),
  SailRoute(
    id: 'ven-lon-sea',
    a: 'venice',
    b: 'london',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.safe,
    name: '지브롤터 우회 항로',
    waypoints: [
      (13.5, 44.6),
      (16.0, 42.8),
      (19.0, 40.6),
      (17.5, 39.8),
      (15.6, 38.1),
      (12.0, 37.6),
      (9.0, 38.4),
      (4.0, 38.0),
      (-1.0, 36.6),
      (-6.0, 36.0),
      (-9.6, 37.0),
      ..._biscaySafe,
    ],
    regions: [SailRegion.mediterranean, SailRegion.mediterranean, SailRegion.atlantic],
    raidRisk: 0.12,
    note: '이탈리아와 이베리아반도를 빙 돌아가는 먼 바닷길이에요. 통행세가 없어요.',
  ),
  SailRoute(
    id: 'cal-mal-safe',
    a: 'calicut',
    b: 'malacca',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.safe,
    name: '벵골 연안 안전 항로',
    waypoints: [
      (75.5, 8.5),
      (77.5, 7.2),
      (80.2, 8.5),
      (80.5, 13.0),
      (84.0, 17.0),
      (90.0, 19.0),
      (94.0, 15.0),
      (97.0, 9.0),
      (99.0, 6.0),
      (100.0, 3.5),
    ],
    regions: [SailRegion.indian],
    raidRisk: 0.08,
    note: '벵골만 해안을 따라 크게 돌아가요. 느리지만 해적이 드물어요.',
  ),
  SailRoute(
    id: 'cal-mal-short',
    a: 'calicut',
    b: 'malacca',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.shortcut,
    name: '인도양 직항',
    waypoints: [(76.5, 7.5), (85.0, 5.5), (95.0, 5.2), (99.5, 3.8)],
    regions: [SailRegion.indian],
    raidRisk: 0.3,
    note: '곧장 가로질러 아주 빠르지만, 해협 입구에 해적이 진을 치고 있어요.',
  ),
  SailRoute(
    id: 'mal-nag-safe',
    a: 'malacca',
    b: 'nagasaki',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.safe,
    name: '중국 연안 항로',
    waypoints: [..._chinaCoast, (126.0, 31.5)],
    regions: [SailRegion.eastAsia],
    raidRisk: 0.1,
    note: '항구가 많은 중국 해안을 따라가요. 태풍이 오면 피할 곳이 있어요.',
  ),
  SailRoute(
    id: 'mal-nag-short',
    a: 'malacca',
    b: 'nagasaki',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.shortcut,
    name: '남중국해 직항',
    waypoints: [
      (104.5, 1.6),
      (110.0, 8.0),
      (116.0, 15.0),
      (121.0, 21.0),
      (125.0, 27.0),
      (128.0, 31.0),
    ],
    regions: [SailRegion.eastAsia],
    raidRisk: 0.12,
    stormExposure: 2.0,
    note: '먼바다를 곧장 가로질러 빠르지만, 여름·가을 태풍을 만나면 피할 곳이 없어요.',
  ),
  SailRoute(
    id: 'mal-bus',
    a: 'malacca',
    b: 'busan',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.normal,
    name: '동중국해 항로',
    waypoints: [..._chinaCoast, (124.5, 32.5), (127.0, 34.0)],
    regions: [SailRegion.eastAsia],
    raidRisk: 0.14,
    note: '중국 해안을 따라 올라가 조선 남해로 들어가요.',
  ),
  SailRoute(
    id: 'nag-bus',
    a: 'nagasaki',
    b: 'busan',
    kind: SailRouteKind.sea,
    style: SailRouteStyle.normal,
    name: '대한 해협 항로',
    waypoints: [(129.4, 33.6), (129.4, 34.4)],
    regions: [SailRegion.eastAsia],
    raidRisk: 0.08,
    note: '하루면 닿는 가까운 바닷길이에요.',
  ),
];

SailRoute sailRoute(String id) => kSailRoutes.firstWhere((r) => r.id == id);

List<SailRoute> sailRoutesBetween(String x, String y) =>
    [for (final r in kSailRoutes) if (r.connects(x, y)) r];

/// 한 항구에서 바로 갈 수 있는 이웃 항구들.
List<String> sailNeighbors(String portId) {
  final out = <String>{};
  for (final r in kSailRoutes) {
    if (r.a == portId) out.add(r.b);
    if (r.b == portId) out.add(r.a);
  }
  return out.toList();
}

// ───────────────────────── 계절 시세표 ─────────────────────────

/// 품목·계절별 배율 (특산 항구 = 공급 쪽, 수요 항구 = 수요 쪽).
class SailSeasonEffect {
  const SailSeasonEffect(this.producer, this.consumer, this.hint);
  final double producer;
  final double consumer;
  final String hint;
}

const SailSeasonEffect _flat = SailSeasonEffect(1.0, 1.0, '');

const Map<String, Map<SailSeason, SailSeasonEffect>> kSailSeasonTable = {
  'pepper': {
    SailSeason.summer: SailSeasonEffect(1.15, 1.1, '몬순 폭풍으로 후추 배가 묶여 값이 올라요.'),
    SailSeason.winter: SailSeasonEffect(0.85, 1.0, '후추 수확철이라 캘리컷 후추가 싸져요.'),
  },
  'clove': {
    SailSeason.summer: SailSeasonEffect(1.1, 1.0, '정향 꽃봉오리가 덜 여물어 공급이 줄어요.'),
    SailSeason.autumn: SailSeasonEffect(0.85, 1.0, '정향 수확철이라 말라카 정향이 싸져요.'),
  },
  'silk': {
    SailSeason.summer: SailSeasonEffect(0.85, 1.0, '누에고치를 거두는 철이라 비단이 많이 나와요.'),
    SailSeason.winter: SailSeasonEffect(1.0, 1.1, '겨울 옷감으로 비단을 많이 찾아요.'),
  },
  'porcelain': {
    SailSeason.spring: SailSeasonEffect(0.95, 1.0, '가마를 다시 열어 도자기가 조금 늘어요.'),
    SailSeason.winter: SailSeasonEffect(1.1, 1.0, '추워서 가마를 덜 때 도자기가 줄어요.'),
  },
  'tea': {
    SailSeason.spring: SailSeasonEffect(0.8, 1.0, '햇차를 따는 철이라 차가 싸져요.'),
    SailSeason.autumn: SailSeasonEffect(1.0, 1.05, '날이 쌀쌀해지며 차를 찾는 사람이 늘어요.'),
    SailSeason.winter: SailSeasonEffect(1.05, 1.25, '추운 겨울엔 따뜻한 차 수요가 크게 뛰어요.'),
  },
  'sugar': {
    SailSeason.summer: SailSeasonEffect(1.0, 1.1, '과일 절임을 만드느라 설탕을 많이 찾아요.'),
    SailSeason.autumn: SailSeasonEffect(0.8, 1.0, '사탕수수 수확철이라 설탕이 싸져요.'),
  },
  'wool': {
    SailSeason.spring: SailSeasonEffect(0.9, 1.0, '양털을 깎는 철이라 모직물이 늘어요.'),
    SailSeason.summer: SailSeasonEffect(1.0, 0.85, '더운 여름엔 모직물이 잘 안 팔려요.'),
    SailSeason.winter: SailSeasonEffect(1.0, 1.3, '겨울엔 모직물 수요가 크게 뛰어요.'),
  },
  'silver': {},
  'timber': {
    SailSeason.spring: SailSeasonEffect(1.0, 1.15, '봄에 배를 많이 지어 목재를 많이 찾아요.'),
    SailSeason.winter: SailSeasonEffect(1.1, 1.0, '눈 때문에 나무를 실어 나르기 어려워요.'),
  },
  'ginseng': {
    SailSeason.autumn: SailSeasonEffect(0.8, 1.0, '인삼을 캐는 철이라 인삼이 싸져요.'),
    SailSeason.winter: SailSeasonEffect(1.0, 1.15, '겨울 보약으로 인삼을 많이 찾아요.'),
  },
};

SailSeasonEffect sailSeasonEffect(String goodId, SailSeason s) =>
    kSailSeasonTable[goodId]?[s] ?? _flat;

/// 항구 역할에 맞춘 계절 배율.
double sailSeasonFactor(String goodId, SailSeason s, SailGoodRole role) {
  final e = sailSeasonEffect(goodId, s);
  return switch (role) {
    SailGoodRole.producer => e.producer,
    SailGoodRole.consumer => e.consumer,
    SailGoodRole.neutral => (e.producer + e.consumer) / 2,
  };
}

// ───────────────────────── 계절별 날씨 확률 ─────────────────────────

Map<SailWeather, double> sailWeatherWeights(SailRegion r, SailSeason s) {
  Map<SailWeather, double> sea(double c, double t, double h, double f, double st) => {
        SailWeather.clear: c,
        SailWeather.tailwind: t,
        SailWeather.headwind: h,
        SailWeather.fog: f,
        SailWeather.storm: st,
      };
  Map<SailWeather, double> land(SailWeather special, double c, double rain, double sp) => {
        SailWeather.clear: c,
        SailWeather.heavyRain: rain,
        special: sp,
      };
  return switch (r) {
    SailRegion.atlantic => switch (s) {
        SailSeason.spring => sea(.35, .25, .2, .12, .08),
        SailSeason.summer => sea(.45, .25, .15, .1, .05),
        SailSeason.autumn => sea(.3, .2, .25, .1, .15),
        SailSeason.winter => sea(.2, .15, .3, .1, .25),
      },
    SailRegion.mediterranean => switch (s) {
        SailSeason.spring => sea(.45, .2, .15, .12, .08),
        SailSeason.summer => sea(.6, .2, .12, .05, .03),
        SailSeason.autumn => sea(.4, .2, .2, .1, .1),
        SailSeason.winter => sea(.3, .15, .25, .1, .2),
      },
    SailRegion.indian => switch (s) {
        SailSeason.spring => sea(.45, .25, .15, .1, .05),
        SailSeason.summer => sea(.15, .3, .15, .1, .3),
        SailSeason.autumn => sea(.35, .25, .2, .1, .1),
        SailSeason.winter => sea(.45, .35, .1, .05, .05),
      },
    SailRegion.eastAsia => switch (s) {
        SailSeason.spring => sea(.35, .2, .15, .2, .1),
        SailSeason.summer => sea(.3, .2, .15, .1, .25),
        SailSeason.autumn => sea(.35, .2, .15, .1, .2),
        SailSeason.winter => sea(.35, .15, .3, .1, .1),
      },
    SailRegion.desert => switch (s) {
        SailSeason.spring => land(SailWeather.sandstorm, .7, .05, .25),
        SailSeason.summer => land(SailWeather.sandstorm, .6, .02, .38),
        SailSeason.autumn => land(SailWeather.sandstorm, .75, .05, .2),
        SailSeason.winter => land(SailWeather.sandstorm, .75, .15, .1),
      },
    SailRegion.alps => switch (s) {
        SailSeason.spring => land(SailWeather.snowstorm, .6, .3, .1),
        SailSeason.summer => land(SailWeather.snowstorm, .7, .3, 0),
        SailSeason.autumn => land(SailWeather.snowstorm, .55, .35, .1),
        SailSeason.winter => land(SailWeather.snowstorm, .45, .1, .45),
      },
  };
}

/// 항구 앞바다 날씨 지역(항구 화면 날씨 연출용).
SailRegion sailPortRegion(String portId) => switch (portId) {
      'lisbon' || 'london' => SailRegion.atlantic,
      'venice' || 'alexandria' => SailRegion.mediterranean,
      'calicut' || 'malacca' => SailRegion.indian,
      _ => SailRegion.eastAsia,
    };
