import 'dart:math';

import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 풀·매개변수형 문항을 SciencePredictItem으로 바꾼 결과(구체화 결과).
///
/// 화면·점수·대결은 [item]만 쓴다. [diagram]·[seed]·[signature]는 도형 위젯,
/// 오류 재현, 같은 조합 반복 방지에 쓰는 부가 정보다.
class ScienceMaterializedItem {
  const ScienceMaterializedItem({
    required this.item,
    required this.signature,
    this.seed,
    this.diagram,
  });

  /// 기존 형식 문항. id는 대체한 슬롯 id 그대로다.
  final SciencePredictItem item;

  /// 어떤 조합·값이 뽑혔는지(정렬된 문자열). 직전 출제와 같은지 비교하는 데 쓴다.
  final String signature;

  /// 이 문항을 만든 시드. 같은 시드와 같은 슬롯이면 같은 문항이 나온다.
  final int? seed;

  /// 도형 사양(값). 도형 위젯을 붙이기 전에는 쓰지 않는다.
  final ScienceDiagramSpec? diagram;

  /// 오류 재현용 식별자. 「슬롯 id#시드」.
  String get traceId => seed == null ? item.id : '${item.id}#$seed';

  ScienceMaterializedItem withSeed(int value) => ScienceMaterializedItem(
    item: item,
    signature: signature,
    seed: value,
    diagram: diagram,
  );
}

/// 기존 연습·퀴즈 슬롯 하나를 대신 채우는 출제 소스(보기 풀, 매개변수형).
abstract class ScienceItemSource {
  /// 대체할 기존 문항 id(예: `P-ME-C1-01-P-11`). 레벨 id·문항 id는 바꾸지 않는다.
  String get slotId;

  /// 검토표에 쓰는 종류 이름: `pool` 또는 `param`.
  String get kindLabel;

  /// 보기 수(정답 1 + 오답 N-1).
  int get choiceCount;

  /// [random]이 같으면 같은 문항을 만든다.
  ScienceMaterializedItem materialize(Random random, {int? seed});

  /// 데이터 점검용 문제 목록. 비어 있어야 정상이다.
  List<String> validate();
}

/// 슬롯 id에서 단원(주제) id를 얻는 규칙.
class ScienceItemSlots {
  ScienceItemSlots._();

  static final RegExp _slot = RegExp(r'^(.*)-(?:P|A|M|X)-[^-]+$');

  /// `P-ME-C1-07-P-G1` → `P-ME-C1-07`. 규칙에 맞지 않으면 그대로 돌려준다.
  static String topicOf(String slotId) =>
      _slot.firstMatch(slotId)?.group(1) ?? slotId;

  /// 같은 시드로 슬롯마다 서로 다른 난수열을 얻는다(문자열 해시에 의존하지 않는다).
  static int seedFor(int seed, String slotId) {
    var h = 0x811c9dc5;
    for (final unit in slotId.codeUnits) {
      h ^= unit;
      h = (h * 0x01000193) & 0xffffffff;
    }
    h ^= seed & 0xffffffff;
    h = (h * 0x01000193) & 0xffffffff;
    h ^= h >> 13;
    return h & 0x7fffffff;
  }

  static Random randomFor(int seed, String slotId) =>
      Random(seedFor(seed, slotId));
}

/// 도형 사양. 값만 담고 그리는 일은 하지 않는다(위젯은 별도 작업).
abstract class ScienceDiagramSpec {
  const ScienceDiagramSpec();

  String get kind;
}

enum ScienceArrowDirection { left, right, up, down }

class ScienceForceArrow {
  const ScienceForceArrow({
    required this.label,
    required this.magnitudeN,
    required this.direction,
  });

  final String label;
  final int magnitudeN;
  final ScienceArrowDirection direction;
}

/// 한 직선 위의 힘 화살표들과 합력.
class ScienceForceArrowsDiagram extends ScienceDiagramSpec {
  const ScienceForceArrowsDiagram({
    required this.arrows,
    required this.netMagnitudeN,
    required this.netDirection,
  });

  final List<ScienceForceArrow> arrows;
  final int netMagnitudeN;
  final ScienceArrowDirection? netDirection;

  @override
  String get kind => 'force-arrows';
}
