// 초등 사회 (3~6학년 각 6단원) → 학습지 어댑터.
// 고정 문항 풀: O/X + 3지선다 + 서술형(단계 물음) — 단원 데이터 개수를 그대로 합산.
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/social_exam_choice_extras.dart' as sx;

import '../model/worksheet_model.dart';
import 'adapter_base.dart';

class ElemSocialAdapter extends WorksheetContentAdapter {
  @override
  String get id => 'elem_social';
  @override
  String get label => '초등 사회 · 3~6학년';

  static final _courses = {
    for (final c in ElemSocialCourses.all) c.grade: WorksheetCourse(id: 'elem_social/g${c.grade}', label: c.title, gradeLabel: '초${c.grade}', themeColor: c.units.first.accent),
  };

  @override
  List<WorksheetCourse> get courses => _courses.values.toList();

  @override
  List<WorksheetUnitSpec> buildUnits() => [
        for (final c in ElemSocialCourses.all)
          for (final u in c.units) _unit(u),
      ];

  WorksheetUnitSpec _unit(ElemSocialUnit u) {
    final summary = <ConceptBlock>[ConceptHeading('개념 · ${u.title}'), ConceptParagraph(u.subtitle)];
    final explanation = <ConceptBlock>[ConceptHeading('개념 · ${u.title}'), ConceptParagraph(u.subtitle)];
    for (var i = 0; i < u.steps.length; i++) {
      final s = u.steps[i];
      summary.add(ConceptHeading('${i + 1}. ${s.title}', level: 2));
      summary.add(ConceptParagraph(s.point));
      if (s.example.isNotEmpty) summary.add(ConceptKeyBox([s.example], title: '쉬운 예'));
      if (s.data != null && s.data!.kind != ElemSocDataKind.none) summary.add(ConceptTable([s.data!.header, ...s.data!.rows], caption: s.data!.title));
      explanation.add(ConceptHeading('${i + 1}. ${s.title}'));
      explanation.add(ConceptDialogue([
        for (final x in s.story) (DialogueSpeaker.student, x),
        (DialogueSpeaker.horong, s.question),
        (DialogueSpeaker.horong, s.point),
        if (s.example.isNotEmpty) (DialogueSpeaker.horong, s.example),
      ]));
      if (s.data != null && s.data!.kind != ElemSocDataKind.none) explanation.add(ConceptTable([s.data!.header, ...s.data!.rows], caption: s.data!.title));
    }
    WorksheetProblem conv(ElemSocialProblem p, WorksheetProblemKind k, String label) {
      final r = sx.examChoicesFor('${u.id}|${p.prompt}', p.choices, p.answer);
      return WorksheetProblem(
          kind: k,
          stem: p.kind == ElemSocKind.ox ? '다음 설명이 맞으면 O, 틀리면 X를 고르세요.  ${p.prompt}' : p.prompt,
          choices: r.choices,
          answerIndex: r.correct,
          explanation: [p.explain],
          sourceLabel: label,
          dedupeKey: p.id,
        );
    }
    final sources = <ProblemSource>[
      FixedProblemSource(kind: WorksheetProblemKind.conceptCheck, label: 'O/X', problems: [for (final p in u.ox) conv(p, WorksheetProblemKind.conceptCheck, 'O/X')]),
      FixedProblemSource(kind: WorksheetProblemKind.practice, label: '골라 보기', problems: [for (final p in u.choice) conv(p, WorksheetProblemKind.practice, '골라 보기')]),
      FixedProblemSource(kind: WorksheetProblemKind.essay, label: '서술형', problems: [
        for (final s in u.steps) WorksheetProblem(kind: WorksheetProblemKind.essay, stem: '${s.question}  (내 생각을 써 보세요.)', answerText: s.point, sourceLabel: '서술형 · ${s.title}', topic: s.title),
      ]),
    ];
    return WorksheetUnitSpec(topics: [for (final s in u.steps) s.title], id: u.id, badge: '초${u.grade}-${u.number}', title: u.title, subtitle: u.subtitle, course: _courses[u.grade]!, summary: summary, explanation: explanation, sources: sources);
  }
}
