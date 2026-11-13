import 'package:morpheusmath/features/history/data/history_domains.dart';

/// 역사학습소 트리(중등·고등한국사)를 나눠 보여 주는 여섯 시대 탭.
///
/// 단원 id는 바꾸지 않고, zone id(`h2-XYZ`, `hs-XYZ`)만 보고 시대를 고른다.
/// 연표의 열 시대를 여섯으로 묶은 것이다.
/// - 선사: 선사 + 고조선·여러 나라
/// - 삼국: 삼국 + 남북국(통일 신라·발해, 후삼국)
/// - 고려 / 조선(전기·양난·후기)
/// - 근대: 개항·대한제국
/// - 일제: 일제 강점기·독립 운동
/// - 현대: 광복 이후
enum HistoryMapEra {
  prehistory,
  threeKingdoms,
  goryeo,
  joseon,
  modern,
  colonial,
  contemporary,
}

extension HistoryMapEraX on HistoryMapEra {
  String get titleKo => switch (this) {
    HistoryMapEra.prehistory => '선사',
    HistoryMapEra.threeKingdoms => '삼국',
    HistoryMapEra.goryeo => '고려',
    HistoryMapEra.joseon => '조선',
    HistoryMapEra.modern => '근대',
    HistoryMapEra.colonial => '일제',
    HistoryMapEra.contemporary => '현대',
  };

  /// 한국사 연표에서 쓰는 같은 시대의 배경 그림.
  String get backdropAsset => switch (this) {
    HistoryMapEra.prehistory => HistoryEra.prehistory.backdropAsset,
    HistoryMapEra.threeKingdoms => HistoryEra.threeKingdoms.backdropAsset,
    HistoryMapEra.goryeo => HistoryEra.goryeo.backdropAsset,
    HistoryMapEra.joseon => HistoryEra.joseonEarly.backdropAsset,
    HistoryMapEra.modern => HistoryEra.openPort.backdropAsset,
    HistoryMapEra.colonial => HistoryEra.independence.backdropAsset,
    HistoryMapEra.contemporary => HistoryEra.republic.backdropAsset,
  };
}

/// zone id → 시대. 모르는 id는 null.
HistoryMapEra? historyMapEraOfZone(String zoneId) {
  final m = RegExp(r'^(h2|hs)-(\d)(\d)(\d)$').firstMatch(zoneId);
  if (m == null) return null;
  final big = int.parse(m.group(2)!);
  final mid = int.parse(m.group(3)!);
  if (m.group(1) == 'h2') {
    // 중등한국사
    switch (zoneId) {
      case 'h2-111':
      case 'h2-112':
        return HistoryMapEra.prehistory;
      case 'h2-611': // 흥선 대원군의 정책과 개항
      case 'h2-614': // 근대 개혁의 시도와 좌절
      case 'h2-615': // 독립 협회와 대한 제국, 국권 피탈
        return HistoryMapEra.modern;
      case 'h2-616': // 일제의 식민 통치 정책 변화
      case 'h2-612': // 독립 운동
      case 'h2-621': // 식민지 경제
        return HistoryMapEra.colonial;
    }
    return switch (big) {
      1 || 2 => HistoryMapEra.threeKingdoms,
      3 => HistoryMapEra.goryeo,
      4 || 5 => HistoryMapEra.joseon,
      6 => HistoryMapEra.contemporary,
      _ => null,
    };
  }
  // 고등한국사
  if (zoneId == 'hs-111') return HistoryMapEra.prehistory;
  return switch (big) {
    1 =>
      mid <= 2
          ? HistoryMapEra.threeKingdoms
          : mid <= 4
          ? HistoryMapEra.goryeo
          : HistoryMapEra.joseon,
    2 => HistoryMapEra.modern,
    3 => HistoryMapEra.colonial,
    4 => HistoryMapEra.contemporary,
    _ => null,
  };
}

extension HistoryTreeMapEraX on HistoryTree {
  /// 이 트리에 실제로 단원이 있는 시대만, 시대 순서대로.
  List<HistoryMapEra> get mapEras => [
    for (final era in HistoryMapEra.values)
      if (zoneIdsForMapEra(era).isNotEmpty) era,
  ];

  List<String> zoneIdsForMapEra(HistoryMapEra era) => [
    for (final id in zoneIds)
      if (historyMapEraOfZone(id) == era) id,
  ];
}

extension HistoryTreeShortTitleX on HistoryTree {
  /// 좁은 화면용 짧은 이름.
  String get shortTitleKo => switch (this) {
    HistoryTree.foundation => '중등',
    HistoryTree.standard => '고등',
  };
}
