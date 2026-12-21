import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 영문법학습소 맵을 세 구간으로 나눈 탭.
///
/// 1. 문장의 뼈대 — 시작 ~ 총괄평가2 (E-GR-D-51-*) 포함
/// 2. 다양한 수식어구 — 그 다음 ~ 가정법 총정리 (E-GR-D-53C-*) 포함
/// 3. 다양한 응용표현 — 나머지
enum GrammarMapTab { sentenceCore, modifiers, applications }

extension GrammarMapTabX on GrammarMapTab {
  String get labelKo => switch (this) {
    GrammarMapTab.sentenceCore => '문장의 뼈대',
    GrammarMapTab.modifiers => '다양한 수식어구',
    GrammarMapTab.applications => '다양한 응용표현',
  };

  /// 트리 이용권 가격 (만능별).
  int get treePassRedCost => switch (this) {
    GrammarMapTab.sentenceCore => StarEconomy.englishGrammarCoreTreeRedCost,
    GrammarMapTab.modifiers => StarEconomy.englishGrammarModifiersTreeRedCost,
    GrammarMapTab.applications =>
      StarEconomy.englishGrammarApplicationsTreeRedCost,
  };

  String get treePassStorageSuffix => switch (this) {
    GrammarMapTab.sentenceCore => 'core',
    GrammarMapTab.modifiers => 'modifiers',
    GrammarMapTab.applications => 'applications',
  };

  /// 이 탭 구간의 끝 단원(연습 노드 id). 해당 id까지 포함.
  String get endLevelId => switch (this) {
    GrammarMapTab.sentenceCore => 'E-GR-D-51-P',
    GrammarMapTab.modifiers => 'E-GR-D-53C-P',
    GrammarMapTab.applications => '', // 리스트 끝까지
  };

  /// 이전 탭의 끝 id (이 탭 시작 = 그 다음 인덱스).
  String get previousEndLevelId => switch (this) {
    GrammarMapTab.sentenceCore => '',
    GrammarMapTab.modifiers => 'E-GR-D-51-P',
    GrammarMapTab.applications => 'E-GR-D-53C-P',
  };

  int startIndex(List<GrammarLevel> all) {
    final prev = previousEndLevelId;
    if (prev.isEmpty) return 0;
    final i = all.indexWhere((l) => l.id == prev);
    if (i < 0) return 0;
    return (i + 1).clamp(0, all.length);
  }

  int endIndexInclusive(List<GrammarLevel> all) {
    final endId = endLevelId;
    if (endId.isEmpty) return all.isEmpty ? -1 : all.length - 1;
    final i = all.indexWhere((l) => l.id == endId);
    if (i >= 0) return i;
    // 폴백: 이론 노드만 있을 때
    final theory = endId.replaceAll('-P', '-T');
    final t = all.indexWhere((l) => l.id == theory);
    if (t >= 0) return t;
    return all.isEmpty ? -1 : all.length - 1;
  }

  List<GrammarLevel> slice(List<GrammarLevel> all) {
    if (all.isEmpty) return const [];
    final start = startIndex(all);
    final end = endIndexInclusive(all);
    if (start > end || start >= all.length) return const [];
    return all.sublist(start, end + 1);
  }

  /// 보고용: 탭의 첫/마지막 레벨 id.
  (String?, String?) bounds(List<GrammarLevel> all) {
    final s = slice(all);
    if (s.isEmpty) return (null, null);
    return (s.first.id, s.last.id);
  }
}

/// 다양한 수식어구 라인에서 단원이 바뀌어도 열어 볼 공통 용어.
/// 절·구·완전한 절은 접속사·관계사·분사구문에서 반복해서 쓰이므로 한곳에 둔다.
const modifierLineSharedGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '구',
    definition:
        '주어와 핵심 동사가 갖춰지지 않은 말의 덩어리. in the park, walking home, to see her.',
  ),
  GrammarGlossaryEntry(
    term: '절',
    definition: '주어와 동사가 들어 있어 하나의 관계를 이루는 문장 속 덩어리.',
  ),
  GrammarGlossaryEntry(
    term: '완전한 절',
    definition:
        '이 단원에서 ‘완전한 절’은 주어와 동사뿐 아니라 그 동사가 요구하는 자리까지 채워져 있다는 뜻이에요. '
        'when I walked home은 안쪽에 빠진 자리가 없어요. 다만 ‘내가 집에 걸어갈 때’라는 뜻이므로, '
        '보통 뒤에 무슨 일이 있었는지 이어 줘요. When I walked home, it started to rain.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심 문장에 시간·장소·방법·설명 같은 추가 정보를 붙이는 말. 구일 수도 있고 절일 수도 있다.',
  ),
  GrammarGlossaryEntry(
    term: '준동사',
    definition: '동사의 뜻은 남아 있지만 문장의 시제를 직접 담당하는 핵심 동사는 아닌 형태. to-V, V-ing, p.p.',
  ),
];

/// 다양한 수식어구 탭: 등위접속사1(D-52) ~ 가정법 총정리(D-53C).
bool isModifierLineLevelId(String levelId) {
  final theoryId = levelId.endsWith('-P')
      ? '${levelId.substring(0, levelId.length - 2)}-T'
      : levelId;
  if (theoryId.startsWith('E-GR-D-52')) return true;
  if (theoryId == 'E-GR-D-53-T') return true;
  if (theoryId.startsWith('E-GR-D-53B')) return true;
  if (theoryId.startsWith('E-GR-D-53C')) return true;
  return false;
}

/// 수식어구 라인이면 공통 용어를 앞에 붙인다. 단원 정의가 있으면 그 뜻을 쓴다.
List<GrammarGlossaryEntry> withModifierLineSharedGlossary(
  String levelId,
  List<GrammarGlossaryEntry> unit,
) {
  if (!isModifierLineLevelId(levelId)) return unit;
  final byTerm = {for (final e in unit) e.term: e};
  final sharedTerms = {for (final e in modifierLineSharedGlossary) e.term};
  return [
    for (final e in modifierLineSharedGlossary) byTerm[e.term] ?? e,
    ...unit.where((e) => !sharedTerms.contains(e.term)),
  ];
}
