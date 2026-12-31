/// 2026-12-29 고난도 02·03권 난이도 조정.
/// 표시 위치가 바뀐 유형도 원래 진도 키를 계속 읽고 쓴다.
/// 저장된 기록을 복사하거나 삭제하지 않는다. 매핑은 한 번만 적용한다.
library;

abstract final class ElemHardRelevelProgress {
  static const Map<String, String> aliases = {
    // 02-06 이동
    '고1-방정식-01/adv2/type-3': '고1-방정식-01/adv4/type-5',
    // 02-07 이동
    '고1-방정식-01/adv3/type-6': '고1-방정식-01/adv5/type-3',
    // 02-12 이동
    '고1-경우-01/adv2/type-3': '고1-경우-01/adv3/type-2',
    // 02-14 신규: 02-12의 이전 키 회피
    '고1-경우-01/adv3/type-2': '고1-경우-01/adv3/type-3',
    // 02-13 이동
    '고3-경우-01/adv2/type-5': '고3-경우-01/adv3/type-4',
    // 03-08 이동
    '고1-직선-01/adv2/type-6': '고1-직선-01/adv3/type-5',
    // 03-12 이동 없음, 03-10 제외로 순서 변경
    '고1-원-01/adv3/type-4': '고1-원-01/adv3/type-5',
    // 03-15 이동
    '고1-이동-05/adv3/type-3': '고1-이동-05/adv5/type-2',
  };

  static String resolve(String currentId) => aliases[currentId] ?? currentId;

  // 03-10: 고난도 목록에서는 제외했지만 기존 학생의 진도와 복습 접근은 유지한다.
  static const String circle310TypeId = 'h1_cir_hd_10';
  static const String circle310TreeId = '고1-원-01';
  static const int circle310Level = 3;
  static const String circle310ProgressId = '고1-원-01/adv3/type-4';
  static const String circle310OxId = '고1-원-01/adv3/type-4/ox';
  static const String circle310Title = '두 원의 위치 관계 (서로 다른 두 교점)';

  /// 재배치로 소유자를 고정한 실제 저장 키. /ox와 등급 기록도 함께 예약한다.
  static const Map<String, String> reservedOwners = {
    '고1-방정식-01/adv4/type-5': 'h1_ineq_hd_06',
    '고1-방정식-01/adv5/type-3': 'h1_ineq_hd_07',
    '고1-경우-01/adv3/type-2': 'h1_cnt_hd_12',
    '고1-경우-01/adv3/type-3': 'h1_cnt_hd_14',
    '고1-경우-01/adv4/type-1': 'h1_cnt_hd_15',
    '고3-경우-01/adv3/type-4': 'h3_comb_hd_13',
    '고1-직선-01/adv3/type-5': 'h1_line_hd_08',
    '고1-원-01/adv3/type-4': circle310TypeId,
    '고1-원-01/adv3/type-5': 'h1_cir_hd_12',
    '고1-이동-05/adv5/type-2': 'h1_mov_hd_15',
  };

  /// 향후 새 유형에 사용할 고정 ID 기반 저장 키.
  static String dedicatedKey(String treeId, String typeId) {
    if (!RegExp(r'^[a-z0-9_]+$').hasMatch(typeId)) {
      throw ArgumentError.value(typeId, 'typeId', '사용할 수 없는 유형 ID');
    }
    return '$treeId/hard-type/$typeId';
  }

  /// (표시 키, 유형 ID 또는 빈 문자열, 제목) 목록에서 충돌을 찾는다.
  /// 매핑은 한 번만 적용한다.
  static List<String> collisions(
    Iterable<(String, String, String)> active,
  ) {
    final errors = <String>[];
    final used = <String, String>{};
    final displays = <String>{};
    for (final (display, owner, title) in active) {
      final saved = resolve(display);
      if (!displays.add(display)) errors.add('중복 표시 위치: $display');
      final previous = used[saved];
      if (previous != null) {
        errors.add('실제 저장 키 충돌: $saved ($previous, $display)');
      } else {
        used[saved] = display;
      }
      if (saved == circle310ProgressId || saved == circle310OxId) {
        errors.add('03-10 예약 키 사용: $display -> $saved');
      }
      final reserved = reservedOwners[saved];
      if (reserved != null && reserved != owner) {
        errors.add('예약 키의 소유자 불일치: $saved ($reserved, $owner, $title)');
      }
      if (saved.endsWith('/type-final') || saved.endsWith('/ox')) {
        errors.add('평가 또는 OX 키 사용: $display -> $saved');
      }
    }
    return errors;
  }
}
