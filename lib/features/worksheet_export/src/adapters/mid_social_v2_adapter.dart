// 중등 사회 v2 (사회① · 사회② 각 10단원) → 학습지 어댑터.
// 고정 문항 풀: 개념 5단계 확인 5 + O/X 16 + 5지선다 16 + 서술형(단계 물음) 5 = 단원당 42문항 → 상한 42.
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/social_exam_choice_extras.dart' as sx;

import '../model/worksheet_model.dart';
import 'adapter_base.dart';

class MidSocialV2Adapter extends WorksheetContentAdapter {
  @override
  String get id => 'mid_social_v2';
  @override
  String get label => '중등 사회 v2 · 사회① · 사회②';

  static final _courses = {
    for (final c in MidSocialCourses.all) c.course: WorksheetCourse(id: 'mid_social_v2/soc${c.course}', label: c.title, gradeLabel: '중${c.grade}', themeColor: c.units.first.accent),
  };

  @override
  List<WorksheetCourse> get courses => _courses.values.toList();

  @override
  List<WorksheetUnitSpec> buildUnits() => [
        for (final c in MidSocialCourses.all)
          for (final u in c.units) _unit(u),
      ];

  WorksheetUnitSpec _unit(MidSocialUnit u) {
    final summary = <ConceptBlock>[ConceptHeading('개념 · ${u.title}'), ConceptParagraph(u.subtitle)];
    final explanation = <ConceptBlock>[ConceptHeading('개념 · ${u.title}'), ConceptParagraph(u.subtitle)];
    for (var i = 0; i < u.steps.length; i++) {
      final s = u.steps[i];
      summary.add(ConceptHeading('${i + 1}. ${s.title}', level: 2));
      summary.add(ConceptParagraph(s.point));
      if (s.example.isNotEmpty) summary.add(ConceptKeyBox([s.example], title: '쉬운 예'));
      if (s.data != null && s.data!.kind != MidSocDataKind.none) summary.add(ConceptTable([s.data!.header, ...s.data!.rows], caption: s.data!.title));

      explanation.add(ConceptHeading('${i + 1}. ${s.title}', level: 1));
      explanation.add(ConceptDialogue([
        for (final x in s.story) (DialogueSpeaker.student, x),
        (DialogueSpeaker.horong, s.question),
        (DialogueSpeaker.horong, s.point),
        if (s.example.isNotEmpty) (DialogueSpeaker.horong, s.example),
      ]));
      if (s.data != null && s.data!.kind != MidSocDataKind.none) explanation.add(ConceptTable([s.data!.header, ...s.data!.rows], caption: s.data!.title));
    }

    WorksheetProblem conv(MidSocialProblem p, WorksheetProblemKind k, String label) {
      final r = sx.examChoicesFor('${u.code}|${p.prompt}', p.choices, p.answer);
      return WorksheetProblem(
          kind: k,
          stem: p.kind == MidSocKind.ox ? '다음 설명이 옳으면 O, 틀리면 X를 고르시오.  ${p.prompt}' : p.prompt,
          choices: r.choices,
          answerIndex: r.correct,
          explanation: [p.explain],
          sourceLabel: label,
          dedupeKey: p.id,
        );
    }

    final checks = [
      for (final s in u.steps)
        if (s.check != null)
          () { final r = sx.examChoicesFor('${u.code}|${s.check!.ask}', s.check!.choices, s.check!.answer); return WorksheetProblem(kind: WorksheetProblemKind.conceptCheck, stem: s.check!.ask, choices: r.choices, answerIndex: r.correct, explanation: [s.check!.hint], sourceLabel: '개념 확인 · ${s.title}', topic: s.title); }(),
    ];
    final sources = <ProblemSource>[
      if (checks.isNotEmpty) FixedProblemSource(kind: WorksheetProblemKind.conceptCheck, label: '개념 확인', problems: checks),
      FixedProblemSource(kind: WorksheetProblemKind.conceptCheck, label: 'O/X', problems: [for (final p in u.ox) conv(p, WorksheetProblemKind.conceptCheck, 'O/X')]),
      FixedProblemSource(kind: WorksheetProblemKind.practice, label: '5지선다', problems: [for (final p in u.choice) conv(p, WorksheetProblemKind.practice, '5지선다')]),
      FixedProblemSource(kind: WorksheetProblemKind.essay, label: '서술형', problems: [
        for (final s in u.steps) WorksheetProblem(kind: WorksheetProblemKind.essay, stem: essayStem(s.question), answerText: s.point, sourceLabel: '서술형 · ${s.title}', topic: s.title),
      ]),
    ];
    return WorksheetUnitSpec(topics: [for (final s in u.steps) s.title], id: u.code, badge: u.code, title: u.title, subtitle: u.subtitle, course: _courses[u.course]!, summary: summary, explanation: explanation, sources: sources);
  }
}
