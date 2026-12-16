// 2026-12-04 한국사 · 한국지리 · 세계지리 전수 점검 보강 검증
//  · 18단원 전체 핵심 용어 카드 7 ~ 8개(4개 × 2탭) · 개념대화 바로 앞
//  · 과목별 누락 핵심 논점: 개념 자료와 실전 문항에 모두 등장
//  · 실전 문항 보강 수 · 한자 0건 · 표 고대비 색 규칙 · 사실 정정 회귀 방지
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/catalog.dart';
import 'package:morpheusmath/features/social/high_v2/hist_geo_units/soc_kit.dart' show kGlossHead;

bool _isGloss(MaterialSpec m) => m is TableSpec && m.rows.isNotEmpty && m.rows.first.join('|') == kGlossHead.join('|');

Iterable<String> _screenTexts(ScreenSpec s) sync* {
  for (final b in s.blocks) {
    if (b is BubbleB) yield* [...b.paras, ...?b.short];
    if (b is AnswerB) yield b.text;
    if (b is CardB) yield* b.lines.map((e) => e.text);
  }
  for (final m in s.materials) {
    if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
    if (m is PassageSpec) yield* [for (final e in m.entries) ...[e.$1, e.$2], ?m.title];
    if (m is FlowSpec) yield* [for (final n in m.nodes) ...[n.label, ?n.sub], ?m.title];
    if (m is BarSpec) yield* [for (final b in m.bars) b.label, ?m.caption];
  }
}

Iterable<String> _mockTexts(UnitSpec u) sync* {
  for (final it in u.mock) {
    yield* [it.title, it.stem, it.bubble, it.trap, ...it.steps, ...it.choices, for (final b in it.boxes) ...[b.text, b.reason]];
    for (final m in [...it.materials, ...it.solutionMaterials]) {
      if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
      if (m is PassageSpec) yield* [for (final e in m.entries) e.$2, ?m.title];
    }
  }
}

List<(String, String)> _glossTerms(UnitSpec u) => [
      for (final s in u.concept)
        for (final m in s.materials)
          if (_isGloss(m)) for (final r in (m as TableSpec).rows.skip(1)) (r[0], r[1]),
    ];

String _concept(Iterable<UnitSpec> us) => [for (final u in us) for (final s in u.concept) ..._screenTexts(s)].join('\n');
String _mocks(Iterable<UnitSpec> us) => [for (final u in us) ..._mockTexts(u)].join('\n');
String _all(UnitSpec u) => [
      _concept([u]),
      _mocks([u]),
      for (final s in [...u.deep, for (final st in u.steps) ...st.dialogue]) ..._screenTexts(s),
      for (final st in u.steps) ...() {
        final i = st.rule.build(st.rule.defaults);
        return [i.stem, i.solutionBubble, i.trapNote, ...i.solutionSteps.map((e) => e.text)];
      }(),
      if (u.game != null) ...[u.game!.title],
    ].join('\n');

void main() {
  test('핵심 용어 카드: 18단원 전체 7 ~ 8개 · 4개씩 2탭 · 개념대화 바로 앞', () {
    expect(allUnits.length, 18);
    for (final u in allUnits) {
      expect(u.concept.length, 4, reason: '${u.badge} 쉬운 예 → 개념학습 → 용어 카드 → 개념대화');
      final idx = [for (var i = 0; i < u.concept.length; i++) if (u.concept[i].materials.any(_isGloss)) i];
      expect(idx, [u.concept.length - 2], reason: '${u.badge} 용어 카드 = 개념대화 바로 앞 한 화면');
      final tabs = u.concept[idx.single].materials.where(_isGloss).toList();
      expect(tabs.length, 2, reason: '${u.badge} 용어 카드 2탭');
      for (final t in tabs.cast<TableSpec>()) {
        expect(t.rows.length - 1, inInclusiveRange(3, 4), reason: '${u.badge} 탭당 용어 4개 이하');
      }
      final terms = _glossTerms(u);
      expect(terms.length, inInclusiveRange(7, 8), reason: '${u.badge} 용어 7 ~ 8개');
      expect(terms.map((e) => e.$1).toSet().length, terms.length, reason: '${u.badge} 용어 중복');
      for (final t in terms) {
        expect(t.$1.trim(), isNotEmpty);
        expect(t.$2.length, inInclusiveRange(8, 42), reason: '${u.badge} "${t.$1}" 풀이는 쉬운 한 줄 (8 ~ 42자)');
      }
      final g = u.concept[idx.single];
      expect(g.blocks.whereType<CardB>().single.lines.length, inInclusiveRange(2, 3), reason: '${u.badge} 기억 요령 2 ~ 3줄');
      expect(u.concept[idx.single - 1].actions.single.single.label, contains('개념학습 이어서'), reason: '${u.badge} 용어 카드 앞 화면 버튼');
    }
  });

  test('과목별 필수 용어가 용어 카드에 모두 있음', () {
    const need = {
      SubjArea.korhist: ['골품제', '녹읍', '관료전', '전시과', '음서', '교정도감', '권문세족', '대동법', '붕당', '실학', '세도 정치', '갑신정변', '집강소', '군국기무처', '구본신참', '을사늑약', '무단 통치', '문화 통치', '민족 말살 통치', '신간회', '의열단', '한국광복군', '유신 헌법', '6월 민주 항쟁', '3저 호황', '금융 실명제', '외환 위기'],
      SubjArea.korgeo: ['통상 기선', '직선 기선', '배타적 경제 수역', '감조 하천', '하안 단구', '석호', '돌리네', '주상 절리', '높새바람', '푄 현상', '열섬 현상', '다우지', '소우지', '부도심', '젠트리피케이션', '원료 지향', '시장 지향', '적환지', '집적 이익', '초고령 사회', '노년 부양비', '혁신 도시'],
      SubjArea.worldgeo: ['지역화', '지리적 표시제', '날짜 변경선', 'Af', 'Aw', 'BW', 'Cs', 'Cfa', 'Cfb', 'Df', 'ET', '발산 경계', '수렴 경계', '피오르', '메사', '할랄', '인구 변천', '편재성', '가채 연수', '신재생 에너지', '메르코수르', 'USMCA', 'ASEAN', '유럽 연합'],
    };
    for (final e in need.entries) {
      final terms = [for (final u in allUnits.where((u) => u.area == e.key)) ..._glossTerms(u).map((t) => t.$1)].join('|');
      expect([for (final w in e.value) if (!terms.contains(w)) w], isEmpty, reason: '${e.key.label} 용어 카드 누락');
    }
  });

  test('누락 핵심 논점: 개념 자료와 실전 문항에 모두 등장', () {
    const need = {
      SubjArea.korhist: ['전시과', '실학', '세도', '홍경래', '흥선 대원군', '호포제', '갑신정변', '갑오개혁', '대한 제국', '신간회', '민족 말살', '국가 총동원법', '금융 실명제', '6 · 15'],
      SubjArea.korgeo: ['배타적 경제 수역', '통상 기선', '직선 기선', '돌리네', '칼데라', '열섬', '열대야', '부도심', '젠트리피케이션', '여수', '초고령 사회'],
      SubjArea.worldgeo: ['Af', 'Cs', 'Df', 'ET', '메사', '버트', '할랄', '힌두교', '불교', '이슬람교', '석유', '천연가스', 'OPEC', '메르코수르', 'USMCA', '관세 동맹', '날짜 변경선', '시차'],
    };
    for (final e in need.entries) {
      final us = allUnits.where((u) => u.area == e.key).toList();
      final concept = _concept(us), mocks = _mocks(us);
      final miss = [
        for (final w in e.value) ...[
          if (!concept.contains(w)) '개념:$w',
          if (!mocks.contains(w)) '실전:$w',
        ],
      ];
      expect(miss, isEmpty, reason: '${e.key.label} 누락 논점');
    }
  });

  test('실전 문항 보강 수 (단원당 3문항 이상 · 한사1-03 · 04 4문항)', () {
    for (final u in allUnits) {
      expect(u.mock.length, greaterThanOrEqualTo(3), reason: '${u.badge} 실전 2 → 3문항 이상');
    }
    expect(allUnits.firstWhere((u) => u.badge == '한사1-03').mock.length, 4, reason: '실학 · 세도 정치 보강');
    expect(allUnits.firstWhere((u) => u.badge == '한사1-04').mock.length, 4, reason: '흥선 대원군 · 갑신 · 갑오 보강');
    expect(allUnits.fold<int>(0, (s, u) => s + u.mock.length), greaterThanOrEqualTo(56));
  });

  test('새 원고에 한자 표기 없음 (GothicA1 깨짐 방지) — 18단원 전 화면', () {
    final han = RegExp(r'[\u3400-\u4DBF\u4E00-\u9FFF\uF900-\uFAFF]');
    for (final u in allUnits) {
      final hits = _all(u).split('\n').where(han.hasMatch).toList();
      expect(hits, isEmpty, reason: '${u.badge} 한자: ${hits.join(' / ')}');
    }
    for (final f in Directory('lib/features/social/high_v2/hist_geo_units').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      expect(han.hasMatch(f.readAsStringSync()), isFalse, reason: '${f.path} 원고 파일에 한자');
    }
  });

  test('표 고대비 색 규칙: 흰 바탕 · 헤더 #F8FAFC · 글자 #1A2332 · 테마색은 테두리만', () {
    final src = File('lib/features/social/high_v2/template/template.dart').readAsStringSync();
    expect(src.contains('const ink = Color(0xFF1A2332);'), isTrue);
    expect(src.contains('const headerBg = Color(0xFFF8FAFC);'), isTrue);
    expect(src.contains('color: r == 0 ? headerBg : Colors.white'), isTrue);
    expect(src.contains('border: Border.all(color: accent, width: outerW)'), isTrue);
  });

  test('사실 정정 회귀 방지', () {
    final kh = allUnits.where((u) => u.area == SubjArea.korhist).map(_all).join('\n');
    expect(kh.contains('독립문을 세우고 『독립신문』'), isFalse, reason: '독립신문 창간은 서재필(1896. 4) · 독립 협회 창립(1896. 7) 이전');
    expect(kh.contains('관련 기록물이 유네스코'), isFalse, reason: '4 · 19 기록물도 2023년 등재 → 5 · 18 단독 단서 아님');
    final wg = allUnits.where((u) => u.area == SubjArea.worldgeo).map(_all).join('\n');
    expect(wg.contains('유럽 연합은 회원국 사이에 공동 화폐를 사용한다'), isFalse, reason: '유로 미사용 회원국 존재');
  });
}
