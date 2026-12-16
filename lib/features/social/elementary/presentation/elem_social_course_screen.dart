/// 초등 사회 학습소 첫 화면: 초3·초4·초5·초6 학년 탭 + 단원 목록.
///
/// 초등 과학 코스 화면과 같은 학년별 트리 입구다. 1단계에서는 초3·초4가 열려 있고,
/// 초5·초6 탭은 「곧 열려요」 안내를 보여 준다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_progress.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_unit_map_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_screen.dart';

class ElemSocialCourseScreen extends StatefulWidget {
  const ElemSocialCourseScreen({super.key, this.initialGrade = 3});

  final int initialGrade;

  @override
  State<ElemSocialCourseScreen> createState() => _ElemSocialCourseScreenState();
}

class _ElemSocialCourseScreenState extends State<ElemSocialCourseScreen> {
  late int _grade = widget.initialGrade;

  @override
  Widget build(BuildContext context) {
    final course = ElemSocialCourses.byGrade(_grade) ?? ElemSocialCourses.grade3;
    const accent = 0xFF2272B5;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(3),
      title: '초등 사회',
      subtitle: course.title,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        child: Row(
          children: [
            for (final c in ElemSocialCourses.all) ...[
              Expanded(
                child: ElemSocButton(
                  key: ValueKey('elem-soc-grade-${c.grade}'),
                  label: c.isOpen ? '초${c.grade}' : '초${c.grade} 🔒',
                  accent: accent,
                  filled: c.grade == _grade,
                  minHeight: 44,
                  semanticLabel: '초${c.grade} 사회${c.isOpen ? '' : ' 준비 중'}',
                  onTap: () => setState(() => _grade = c.grade),
                ),
              ),
              if (c != ElemSocialCourses.all.last) const SizedBox(width: 6),
            ],
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: StudyScrollPane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElemSocPanel(
                color: ElemSocColors.tint(accent),
                child: ElemSocBody(course.subtitle, size: 15),
              ),
              if (course.isOpen) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 4, children: [
                    WorksheetRangeButton(adapterId: WorksheetAdapterIds.elemSocial, initialCourseId: 'elem_social/g$_grade', compact: true),
                    const SizedBox(width: 8),
                    // 학습지 만들기: 대단원 · 소단원 선택 → 개념 1단 · 문제 2단 학습지
                    WorksheetRangeButton(key: ValueKey('esWorksheet_g$_grade'), adapterId: WorksheetAdapterIds.elemSocial, initialCourseId: 'elem_social/g$_grade', compact: true, worksheet: true),
                    const SizedBox(width: 8),
                    StudyWrongNoteButton(subject: LearningPassSubjects.elemSocial(_grade).id, title: '초$_grade 사회', accent: const Color(0xFF2272B5)),
                    const SizedBox(width: 8),
                    LearningPassChip(
                    key: ValueKey('learning-pass-elemSocial-$_grade'),
                    subject: LearningPassSubjects.elemSocial(_grade),
                    compact: true,
                  ),
                  ]),
                ),
              ],
              const SizedBox(height: 10),
              if (!course.isOpen)
                ElemSocFeedback(
                  key: const ValueKey('elem-soc-locked'),
                  tone: ElemSocFeedbackTone.hint,
                  title: '${course.title} 준비 중',
                  text: course.lockedNote,
                )
              else
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
                    final w = (c.maxWidth - (cols - 1) * 10) / cols;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [for (final u in course.units) SizedBox(width: w, child: _unitCard(u))],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 학습 자유이용권: 맛보기 1단원 · 산 단원 · 전단원 이용권 · 이미 시작한 단원만 연다.
  Future<void> _openUnit(ElemSocialUnit u) async {
    final started = (await ElemSocialProgressStore().load(u)).doneSteps > 0;
    if (!mounted) return;
    final ok = await ensureLearningPassUnit(
      context,
      subject: LearningPassSubjects.elemSocial(_grade),
      unitId: u.id,
      started: started,
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ElemSocialUnitMapScreen(unit: u)));
  }

  Widget _unitCard(ElemSocialUnit u) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: ValueKey('elem-soc-unit-${u.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openUnit(u),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: StudyColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: ElemSocColors.tint(u.accent), borderRadius: BorderRadius.circular(14)),
                child: Text(u.emoji, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${u.number}. ${u.title}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: StudyColors.ink)),
                    const SizedBox(height: 2),
                    Text('마무리: ${elemSocInteractionKindName(u.interaction.kind)}',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ElemSocColors.inkOn(u.accent))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
