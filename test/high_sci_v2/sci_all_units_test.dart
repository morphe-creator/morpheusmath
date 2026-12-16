// 모든 단원 × 모든 Step: 수치 변형 전수 검증 + 문제 그림 단서 금지 검증
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart';
import 'package:morpheusmath/features/science/high_sci_v2/units/catalog.dart';
import 'package:morpheusmath/features/science/high_sci_v2/common.dart' show mathCommands;
import 'sci_option_logic.dart';

Iterable<String> screenTexts(ScreenSpec s) sync* {
  for (final b in s.blocks) {
    if (b is BubbleB) yield* [...b.paras, ...?b.short];
    if (b is AnswerB) yield b.text;
    if (b is CardB) yield* b.lines.map((e) => e.text);
    if (b is QuizB) yield* [for (final o in b.options) ...[o.text, o.why, ?o.short]];
  }
  yield* matTexts(s.materials);
}

Iterable<String> matTexts(List<MaterialSpec> ms) sync* {
  for (final m in ms) {
    if (m is TableSpec) yield* [for (final r in m.rows) ...r, ?m.caption];
    if (m is FlowSpec) yield* [for (final n in m.nodes) ...[n.label, ?n.sub], ...m.edges, ...m.notes, ?m.title, ?m.caption];
    if (m is BarSpec) yield* [for (final b in m.bars) b.label, ?m.caption, m.yTitle];
    if (m is GraphSpec) yield* [for (final l in m.labels) l.text, ?m.caption];
    if (m is IconSceneSpec) yield* [for (final t in m.tiles) t.$2, ?m.caption];
    if (m is BogiSpec) yield* m.items;
  }
}

List<String> unitTexts(UnitSpec u) => [
      u.title, u.conceptTitle, u.conceptHint, u.deepTitle, u.deepHint,
      for (final s in [...u.concept, ...u.deep, for (final st in u.steps) ...st.dialogue]) ...screenTexts(s),
      for (final it in u.mock) ...[it.stem, it.bubble, it.trap, if (it.guide != null) ...[it.guide!.type, it.guide!.approach, it.guide!.read], ...it.steps, ...it.choices, for (final b in it.boxes) ...[b.text, b.reason], ...matTexts([...it.materials, ...it.solutionMaterials])],
      for (final st in u.steps) ...[st.title, st.hint],
      for (final st in u.steps)
        for (final p in [st.rule.defaults]) ...() {
          final i = st.rule.build(p);
          return [i.stem, i.solutionBubble, i.trapNote, ...?i.choices, ...i.solutionSteps.map((e) => e.text), ...matTexts([...i.questionMaterials, ...i.solutionMaterials])];
        }(),
    ];

Iterable<Map<String, int>> _all(List<ParamRange> ps, [int i = 0, Map<String, int> cur = const {}]) sync* {
  if (i == ps.length) {
    yield cur;
    return;
  }
  for (var x = ps[i].min; x <= ps[i].max; x += ps[i].step) {
    yield* _all(ps, i + 1, {...cur, ps[i].name: x});
  }
}

void main() {
  test('단원 카탈로그 구조 (선택과학 4과목 × 6단원 = 24단원)', () {
    final badges = allUnits.map((u) => u.badge).toList();
    expect(badges, [
      for (final s in ['물리1', '화학1', '생명1', '지구1'])
        for (var i = 1; i <= 6; i++) '$s-0$i',
    ]);
    expect(badges.toSet().length, 24, reason: '배지 중복 없음');
    // 같은 템플릿을 쓰는 진로선택 「역학과 에너지」(SciArea.mechanics)는 mech_all_units_test 에서 따로 검사
    for (final area in SciArea.values.where((a) => a != SciArea.mechanics)) {
      expect(allUnits.where((u) => u.area == area).length, 6, reason: '${area.deepSubject} 6단원');
    }
    for (final u in allUnits) {
      expect(u.concept.length, inInclusiveRange(4, 5), reason: '${u.badge} 개념 노드 = 쉬운 예 → 개념학습(1~2) → 핵심 용어 카드 → 개념대화');
      expect(conceptPhaseOf(0, u.concept.length), 0);
      expect(conceptPhaseOf(u.concept.length - 1, u.concept.length), 2);
      expect(u.steps.length, 2, reason: '${u.badge} Step 1 · 2');
      expect(u.deep, isNotEmpty, reason: '${u.badge} 심화(확장) 노드');
      expect(u.deepLabel, isNotNull, reason: '${u.badge} 선택과목 확장 띠');
      expect(u.steps.map((s) => s.kind).toSet().length, 2, reason: '${u.badge} Step 자료 종류 다양성');
      expect(u.mock.map((e) => e.form).toSet(), MockForm.values.toSet(), reason: '${u.badge} 실전 = 합답형 + 자료 결합');
      expect(u.mock.length, greaterThanOrEqualTo(2), reason: '${u.badge} 실전 2문항 이상');
    }
  });

  // ───────── 대화형 설명 · 질문 충실도 ([t2880u]: 설명과 질문에 부족함이 없어야 한다) ─────────
  String plain(String t) => t.replaceAll(RegExp(r'\$[^$]*\$'), 'X').replaceAll('**', '').replaceAll(RegExp(r'</?[gpbro]>'), '');
  int sentences(String t) => RegExp(r'[.?!](\s|$)|요\s*$').allMatches(plain(t)).length;

  test('설명 우선 → 이해 확인: 모든 Step = dataExplain(충분한 설명) → dataCheck(보기별 피드백 퀴즈)', () {
    final report = <String>[];
    for (final u in allUnits) {
      final first = u.concept.first.blocks;
      final fb = first.whereType<BubbleB>().first;
      expect(fb.paras.length, 2, reason: '${u.badge} 개념 첫 화면 = 설명 먼저 + 질문');
      expect(sentences(fb.paras.first), greaterThanOrEqualTo(2), reason: '${u.badge} 개념 첫 설명 2문장 이상');
      expect(u.concept.last.blocks.whereType<AnswerB>(), hasLength(1), reason: '${u.badge} 개념대화 = 질문 → 학생 답');
      for (var si = 0; si < u.steps.length; si++) {
        final d = u.steps[si].dialogue;
        final ctx = '${u.badge} Step ${si + 1}';
        expect(d.length, 2, reason: '$ctx 설명 → 확인 2화면');
        // ① 설명: 질문 없이 원리를 차근차근 (4문장 · 200자 이상, 비유·자료 읽기 포함)
        expect(d[0].blocks.whereType<AnswerB>(), isEmpty, reason: '$ctx 설명 화면에는 질문 없음');
        expect(d[0].blocks.whereType<QuizB>(), isEmpty, reason: '$ctx 설명 화면에는 퀴즈 없음');
        expect(d[0].actions.single.single.label, contains('이해했는지 확인해 볼게요'), reason: '$ctx 설명 화면 버튼');
        final eb = d[0].blocks.whereType<BubbleB>().first;
        final explain = eb.paras.join(' ');
        final n = sentences(explain), len = plain(explain).length;
        expect(n, greaterThanOrEqualTo(4), reason: '$ctx 설명 4문장 이상 (현재 $n): $explain');
        expect(len, greaterThanOrEqualTo(200), reason: '$ctx 설명 200자 이상 (현재 $len)');
        expect(eb.short, isNotNull, reason: '$ctx 폰 가로용 압축 설명');
        expect(plain(eb.short!.join()).length, greaterThanOrEqualTo(35), reason: '$ctx 폰 압축 설명도 원리를 담아야 함');
        expect(d[0].blocks.whereType<CardB>(), isNotEmpty, reason: '$ctx 핵심 정리 카드');
        // ② 확인 질문: 보기 3~5개 · 정답 1개 · 보기마다 구체적 피드백
        final ask = d[1].blocks.whereType<BubbleB>().first.paras.join();
        expect(plain(ask).length, greaterThanOrEqualTo(25), reason: '$ctx 확인 질문이 구체적이어야 함');
        final qz = d[1].blocks.whereType<QuizB>().single;
        expect(qz.options.length, inInclusiveRange(3, 5), reason: '$ctx 보기 수');
        expect(qz.options.where((o) => o.ok), hasLength(1), reason: '$ctx 정답 1개');
        expect(qz.options.map((o) => o.text).toSet().length, qz.options.length, reason: '$ctx 보기 중복');
        expect(qz.options.map((o) => o.why).toSet().length, qz.options.length, reason: '$ctx 보기별 피드백이 서로 달라야 함');
        for (final o in qz.options) {
          expect(plain(o.why).length, greaterThanOrEqualTo(o.ok ? 45 : 35), reason: '$ctx 보기 "${o.text}" 피드백이 너무 짧음');
          if (o.ok) {
            expect(o.why.startsWith('정답'), isTrue, reason: '$ctx 정답 피드백은 "정답!" 으로 시작 + 원리 정리');
            expect(sentences(o.why), greaterThanOrEqualTo(2), reason: '$ctx 정답 피드백 = 확인 + 원리 정리 2문장 이상');
          } else {
            expect(o.why.startsWith('정답'), isFalse, reason: '$ctx 오답 "${o.text}" 피드백은 왜 틀렸는지 설명');
          }
        }
        final nums = [for (final o in qz.options) leadingNumber(o.text.replaceAll(r'$', ''))];
        if (nums.every((e) => e != null)) {
          expect([...nums.cast<double>()]..sort(), nums, reason: '$ctx 수치 보기 오름차순');
        }
        report.add('$ctx 설명 $n문장 $len자 · 보기 ${qz.options.length}개 피드백 평균 ${(qz.options.map((o) => plain(o.why).length).reduce((a, b) => a + b) / qz.options.length).round()}자');
      }
    }
    // ignore: avoid_print
    print(report.join('\n'));
  });

  test('수식 명령: 지원하지 않는 \\명령 사용 금지 (조용히 사라짐 방지)', () {
    final cmd = RegExp(r'\\([A-Za-z]+)');
    final all = <String>[for (final u in allUnits) ...unitTexts(u)];
    for (final t in all) {
      for (final mm in cmd.allMatches(t)) {
        expect(mathCommands.contains(mm.group(1)), isTrue, reason: '지원하지 않는 수식 명령 \\${mm.group(1)}: "$t"');
      }
    }
  });

  test(r'조판 규칙: 유니코드 첨자·½·√·날 ^ 금지, 수식은 $..$ 로', () {
    final bad = RegExp('[₀-₉⁰-⁹²³½√]');
    for (final u in allUnits) {
      for (final t in unitTexts(u)) {
        expect(bad.hasMatch(t), isFalse, reason: '${u.badge} 유니코드 첨자/근호 금지: "$t"');
        final outside = t.split(r'$').asMap().entries.where((e) => e.key.isEven).map((e) => e.value).join();
        expect(outside.contains('^'), isFalse, reason: '${u.badge} 수식 밖 ^ 금지: "$t"');
        expect('\$'.allMatches(t).length.isEven, isTrue, reason: '${u.badge} \$ 짝: "$t"');
      }
    }
  });

  test('실전(학력평가형) 문항 논리', () {
    for (final u in allUnits) {
      for (var i = 0; i < u.mock.length; i++) {
        checkMockLogic(u.mock[i], '${u.badge} 실전 ${i + 1}');
      }
    }
  });

  for (final u in allUnits) {
    for (var si = 0; si < u.steps.length; si++) {
      test('${u.badge} Step ${si + 1} 변형 전수 검증', () {
        final r = u.steps[si].rule;
        expect(r.valid(r.defaults), isTrue, reason: '기본값 유효');
        var n = 0;
        for (final p in _all(r.params)) {
          if (!r.valid(p)) continue;
          final inst = r.build(p);
          expect(inst.questionMaterials.every((m) => m.isCleanForQuestion), isTrue, reason: '$p 문제 그림 단서 금지');
          expect(inst.solutionMaterials.any((m) => !m.isCleanForQuestion), isTrue, reason: '$p 해설 그림에는 풀이 표시가 있어야 함');
          expect(inst.stem.replaceAll(RegExp(r'\$[^$]*\$'), '').contains('^'), isFalse, reason: '$p 발문에 날 ^ 표기 금지');
          for (final t in [inst.stem, inst.solutionBubble, inst.trapNote, ...inst.solutionSteps.map((e) => e.text), ...matTexts([...inst.questionMaterials, ...inst.solutionMaterials])]) {
            expect(RegExp('[₀-₉⁰-⁹²³½√]').hasMatch(t), isFalse, reason: '$p 유니코드 첨자 금지: "$t"');
            expect('\$'.allMatches(t).length.isEven, isTrue, reason: '$p \$ 짝: "$t"');
          }
          if (inst.choices != null) {
            checkChoiceLogic(inst, '$p');
            n++;
            continue;
          }
          n++;
          checkNumericLogic(inst, '$p');
          final opts = buildOptions(inst);
          expect(opts.length, 5, reason: '$p');
          expect(opts.toSet().length, 5, reason: '$p 중복 보기');
          expect([...opts]..sort(), opts, reason: '$p 오름차순');
          // 부호 있는 양(산화수 등)은 optMin < 0 으로 범위를 명시한 경우만 허용
          expect(opts.every((o) => inst.optMin < 0 ? o >= inst.optMin : o > 0), isTrue, reason: '$p 양수 보기');
          expect(opts.contains(inst.correct), isTrue, reason: '$p 정답 포함');
          expect(inst.correct, inst.optMin < 0 ? greaterThanOrEqualTo(inst.optMin) : greaterThan(0), reason: '$p');
          expect(inst.solutionSteps, isNotEmpty);
        }
        expect(n, greaterThanOrEqualTo(20), reason: '유효 변형 수 20종 이상');
        // ignore: avoid_print
        print('${u.badge} Step ${si + 1}: 변형 $n개');
      });
    }
  }
}
