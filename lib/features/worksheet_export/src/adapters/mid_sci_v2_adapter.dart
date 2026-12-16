// 중등 과학 v2 (23단원 · mid_sci_v2_uNN) → 학습지 어댑터.
import 'package:morpheusmath/features/science/mid_sci_v2/exam_choice_extras.dart' as ex;
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart' as qb;
import 'package:morpheusmath/features/science/mid_sci_v2/template/materials.dart' as mt show MaterialCard;
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart' as sc show buildOptions;
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart' as t;
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart' as cat;

import '../figure_rasterizer.dart' show assetFigure;
import '../figures/lab_snapshot.dart';
import '../model/worksheet_model.dart';
import 'adapter_base.dart';

class MidSciV2Adapter extends WorksheetContentAdapter {
  @override
  String get id => 'mid_sci_v2';
  @override
  String get label => '중등 과학 v2 · 과학 1 · 2 · 3 (23단원)';

  static final _courses = {
    for (final g in [1, 2, 3]) g: WorksheetCourse(id: 'mid_sci_v2/g$g', label: '중등 과학 $g', gradeLabel: '중$g', themeColor: const [0xFF2F6FDE, 0xFF229B64, 0xFF7B4FD1][g - 1]),
  };

  @override
  List<WorksheetCourse> get courses => _courses.values.toList();

  @override
  List<WorksheetUnitSpec> buildUnits() => [for (var i = 0; i < cat.allUnits.length; i++) _unit(i, cat.allUnits[i])];

  WorksheetUnitSpec _unit(int index, t.UnitSpec u) {
    final notes = <String>[];
    final summary = <ConceptBlock>[];
    final explanation = <ConceptBlock>[];
    final allTerms = <String>[];
    summary.add(ConceptHeading('개념 · ${u.title}'));
    explanation.add(ConceptHeading('개념 · ${u.title}'));
    for (final s in u.study) {
      summary.add(ConceptHeading(s.headline, level: 2));
      summary.add(ConceptBullets(s.steps, numbered: false));
      allTerms.addAll(s.terms);
      // 개념 그림(앱 WebP) + 호롱이 설명을 한 장면으로
      explanation.add(ConceptScene(
        figure: s.image.asset.isEmpty ? null : assetFigure(s.image.asset, caption: s.image.caption.isEmpty ? null : s.image.caption),
        turns: [(DialogueSpeaker.horong, s.headline), for (final x in s.steps) (DialogueSpeaker.horong, x)],
      ));
    }
    if (allTerms.isNotEmpty) summary.add(ConceptKeyBox([allTerms.toSet().join('  ·  ')], title: '핵심 용어'));
    // 개념대화
    explanation.add(const ConceptHeading('개념대화 · 호롱이와 확인하기'));
    // 호롱이 질문 → 학생 선택 → 반응 = 확인 물음 (학생용은 답 칸, 정답 포함이면 정답 · 호롱이 반응)
    for (final d in u.dialogue) {
      explanation.add(ConceptQuestion(d.ask, choices: d.choices, answerIndex: d.correct, reaction: [d.right]));
    }
    // Step
    for (var i = 0; i < u.steps.length; i++) {
      final st = u.steps[i];
      summary.add(ConceptHeading('Step ${i + 1} · ${st.title}'));
      explanation.add(ConceptHeading('Step ${i + 1} · ${st.title}'));
      summary.add(ConceptParagraph(st.hint));
      final keys = [for (final d in st.talks) if (d.keyPoint != null) d.keyPoint!];
      if (keys.isNotEmpty) summary.add(ConceptKeyBox(keys, title: '자료 읽기 핵심'));
      for (final d in st.talks) {
        // 자료(그래프)는 호롱이의 자료 읽기 안내와 한 장면으로, 이어서 확인 물음
        final figs = <ProblemMaterial>[];
        for (final m in d.materials) {
          final cb = _conceptMaterial(m);
          if (cb is ConceptFigure) {
            figs.add(cb.figure);
          } else if (cb != null) {
            explanation.add(cb);
          }
        }
        final lead = d.lead;
        if (figs.isNotEmpty || lead != null) {
          explanation.add(ConceptScene(figure: figs.isEmpty ? null : figs.first, turns: [if (lead != null) (DialogueSpeaker.horong, lead)]));
        }
        for (final f in figs.skip(1)) {
          explanation.add(ConceptFigure(f));
        }
        explanation.add(ConceptQuestion(d.ask, choices: d.choices, answerIndex: d.correct, reaction: [d.explain]));
      }
    }
    // 실험 · 조작 (앱 애니메이션 → 인쇄용 진행 단계 컷)
    final labs = <ConceptBlock>[];
    for (final it in u.interactions) {
      labs.addAll(interactionBlocks(it));
    }
    if (labs.isNotEmpty) {
      explanation.add(const ConceptHeading('실험 · 직접 해 보기'));
      explanation.addAll(labs);
    }
    // 심화 (고등 맛보기)
    if (u.deep.isNotEmpty) {
      summary.add(ConceptHeading('심화 · ${u.deepTitle}'));
      explanation.add(ConceptHeading('심화 · ${u.deepTitle}'));
      for (final d in u.deep) {
        summary.add(ConceptTable([
          ['개념', '설명'],
          for (final (a, b) in d.cards) [a, b],
        ], caption: d.headline, colFlex: const [3, 8]));
        explanation.add(ConceptDialogue([(DialogueSpeaker.horong, d.headline), for (final (a, b) in d.cards) (DialogueSpeaker.horong, '**$a** — $b')]));
        final ask = d.ask;
        if (ask != null && d.choices.isNotEmpty) {
          explanation.add(ConceptQuestion(ask, choices: d.choices, answerIndex: d.correct, reaction: [if (d.answerNote.isNotEmpty) d.answerNote]));
        }
      }
    }

    final sources = <ProblemSource>[];
    // 개념 확인: 개념대화 질문 + 심화 확인 질문
    final cc = <WorksheetProblem>[
      for (final d in u.dialogue)
        _five(index, d.ask, d.choices, d.correct, (c, a) => WorksheetProblem(kind: WorksheetProblemKind.conceptCheck, stem: d.ask, choices: c, answerIndex: a, explanation: [d.right], sourceLabel: '개념대화')),
      for (final d in u.deep)
        if (d.ask != null && d.choices.isNotEmpty)
          _five(index, d.ask!, d.choices, d.correct, (c, a) => WorksheetProblem(kind: WorksheetProblemKind.conceptCheck, stem: d.ask!, choices: c, answerIndex: a, explanation: [if (d.answerNote.isNotEmpty) d.answerNote], sourceLabel: '심화 확인')),
    ];
    if (cc.isNotEmpty) sources.add(FixedProblemSource(kind: WorksheetProblemKind.conceptCheck, label: '개념 확인', problems: cc));
    // 실전: 자료 소통 문항(고정) + Step 수치 변형(생성기)
    final talks = <WorksheetProblem>[];
    for (var i = 0; i < u.steps.length; i++) {
      final st = u.steps[i];
      final ready = <(t.DataTalk, List<ProblemMaterial>)>[];
      for (final d in st.talks) {
        final mats = _problemMaterials(d.materials);
        if (mats != null) ready.add((d, mats));
      }
      final gid = ready.length >= 2 ? 'msci:${qb.sciUnitId(index)}:step$i' : null;
      for (var ti = 0; ti < ready.length; ti++) {
        final d = ready[ti].$1;
        final lead = ti == 0;
        talks.add(_five(index, d.ask, d.choices, d.correct, (c, a) => WorksheetProblem(
              kind: WorksheetProblemKind.practice,
              stem: ex.examStemFor(d.ask),
              materials: gid == null ? ready[ti].$2 : (lead ? ready.first.$2 : const []),
              choices: c,
              answerIndex: a,
              explanation: [d.explain],
              sourceLabel: 'Step ${i + 1} · 자료 소통',
              topic: st.title,
              groupId: gid,
              groupLead: (gid != null && lead) ? '다음 자료를 보고 물음에 답하시오.' : null,
            )));
      }
    }
    if (talks.isNotEmpty) sources.add(FixedProblemSource(kind: WorksheetProblemKind.practice, label: '자료 소통', problems: talks));
    for (var i = 0; i < u.steps.length; i++) {
      final st = u.steps[i];
      final all = st.rule.all();
      final printable = <Map<String, int>>[];
      for (final c in all) {
        if (_practice(st, i, c) != null) printable.add(c);
        if (printable.length >= kMaxVariantsPerSource) break;
      }
      if (printable.isEmpty) {
        notes.add('Step ${i + 1} 「${st.title}」: 그래프 자료 문항이라 인쇄 대상에서 제외 (그림 파이프라인 연결 후 포함)');
        continue;
      }
      sources.add(GeneratedProblemSource(
        kind: WorksheetProblemKind.practice,
        label: 'Step ${i + 1} · ${st.rule.typeLabel} (수치 변형)',
        variantCount: printable.length,
        build: (idx, seed) => _practice(st, i, printable[idx])!,
        topic: st.title,
      ));
    }
    // 서술형: 개념 화면의 물음 + 자료 소통 물음(자료 인쇄 가능할 때)
    final essays = <WorksheetProblem>[
      for (final s in u.study)
        if (s.headline.contains('?') && s.steps.isNotEmpty)
          WorksheetProblem(
            kind: WorksheetProblemKind.essay,
            stem: essayStem(s.headline),
            answerText: s.steps.join(' '),
            sourceLabel: '서술형 · 개념',
          ),
      for (var i = 0; i < u.steps.length; i++)
        for (final d in u.steps[i].talks)
          if (d.lead != null && _problemMaterials(d.materials) != null)
            WorksheetProblem(
              kind: WorksheetProblemKind.essay,
              stem: essayStem(d.ask),
              materials: _problemMaterials(d.materials)!,
              answerText: '${d.choices[d.correct]}. ${stripPraise(d.explain)}',
              sourceLabel: '서술형 · 자료 해석',
              topic: u.steps[i].title,
              dedupeKey: 'essay:${d.ask}',
            ),
    ];
    if (essays.isNotEmpty) sources.add(FixedProblemSource(kind: WorksheetProblemKind.essay, label: '서술형', problems: essays));

    final grade = qb.sciGradeOfUnit(index);
    return WorksheetUnitSpec(
      id: qb.sciUnitId(index),
      badge: _badge(u.badge),
      title: u.title,
      subtitle: '${u.book} · ${u.standards.join(' · ')}',
      course: _courses[grade]!,
      summary: summary,
      explanation: explanation,
      topics: [for (final st in u.steps) st.title],
      sources: sources,
      notes: notes,
    );
  }

  /// 시험용 객관식은 보기 5개 — 등록된 오답 보기를 더해 만든다 (exam_choice_extras.dart).
  WorksheetProblem _five(int unitIndex, String ask, List<String> choices, int correct, WorksheetProblem Function(List<String>, int) make) {
    final r = ex.examChoicesFor(unitIndex + 1, ask, choices, correct);
    return make(r.choices, r.correct);
  }

  ConceptBlock? _conceptMaterial(t.MaterialSpec m) {
    if (m is t.TableSpec) return ConceptTable(m.rows, caption: m.caption);
    if (m is t.BarSpec) return ConceptTable(barRows(m.yTitle, [for (final b in m.bars) (b.label, b.value)], ''), caption: m.caption);
    if (m is t.GraphSpec) return ConceptFigure(_figure(m));
    return null;
  }

  /// "중과 (3)" → "중과-03" (파일 이름 · 머리 상자용)
  static String _badge(String b) {
    final m = RegExp(r'^(\S+)\s*\((\d+)\)$').firstMatch(b.trim());
    return m == null ? b : '${m[1]}-${m[2]!.padLeft(2, '0')}';
  }

  static int _figSeq = 0;
  MaterialFigure _figure(t.MaterialSpec m) => MaterialFigure('mid_sci_v2#${_figSeq++}', () => mt.MaterialCard(m), aspect: 5 / 4);

  List<ProblemMaterial>? _problemMaterials(List<t.MaterialSpec> ms) {
    final out = <ProblemMaterial>[];
    for (final m in ms) {
      if (m is t.TableSpec) {
        out.add(MaterialTable(m.rows, caption: m.caption));
      } else if (m is t.BarSpec) {
        out.add(MaterialTable(barRows(m.yTitle, [for (final b in m.bars) (b.label, b.value)], ''), caption: m.caption));
      } else if (m is t.GraphSpec) {
        out.add(_figure(m));
      } else {
        return null;
      }
    }
    return out;
  }

  static String _fmt(num x) => x == x.roundToDouble() ? x.toInt().toString() : x.toString();

  WorksheetProblem? _practice(t.StepSpec st, int i, Map<String, int> params) {
    final t.PracticeInstance inst;
    try {
      inst = st.rule.build(params);
    } catch (_) {
      return null;
    }
    final mats = _problemMaterials(inst.questionMaterials);
    if (mats == null) return null;
    final opts = sc.buildOptions(inst);
    final idx = opts.indexOf(inst.correct);
    if (idx < 0) return null;
    final labels = [for (final o in opts) inst.unit.isEmpty ? _fmt(o) : '${_fmt(o)} ${inst.unit}'];
    return WorksheetProblem(
      kind: WorksheetProblemKind.practice,
      stem: inst.stem,
      materials: mats,
      choices: labels,
      answerIndex: idx,
      explanation: [for (var k = 0; k < inst.solution.length; k++) '${k + 1}) ${inst.solution[k].text}'],
      trap: inst.trap.isEmpty ? null : '**실수 주의**  ${inst.trap}',
      sourceLabel: 'Step ${i + 1} · 수치 변형',
      dedupeKey: '${inst.stem}|${labels.join('/')}|${materialsKey(mats)}',
    );
  }
}
