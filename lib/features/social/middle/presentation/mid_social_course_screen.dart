/// 중등 사회 학습소 첫 화면: 사회① · 사회② 과목 탭 + 단원 목록.
///
/// 2단계: 사회①(10단원)·사회②(10단원) 모두 열려 있다. 잠긴 과목이 생기면 탭에 🔒와 「준비 중」 안내를 보여 준다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_progress.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_unit_map_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';
import 'package:morpheusmath/features/social/presentation/social_course_tree.dart';

class MidSocialCourseScreen extends StatefulWidget {
  const MidSocialCourseScreen({
    super.key,
    this.initialCourse = 1,
    this.entryGrade,
  });

  final int initialCourse;
  final int? entryGrade;

  @override
  State<MidSocialCourseScreen> createState() => _MidSocialCourseScreenState();
}

class _MidSocialCourseScreenState extends State<MidSocialCourseScreen> {
  late int _course = widget.initialCourse;
  static const _accent = 0xFF2272B5;

  @override
  Widget build(BuildContext context) {
    final course = MidSocialCourses.byCourse(_course) ?? MidSocialCourses.soc1;
    const accent = _accent;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(7),
      title: widget.entryGrade == null ? '중등 사회' : '중${widget.entryGrade} 사회',
      subtitle: course.title,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        child: Row(
          children: [
            for (final c in MidSocialCourses.all) ...[
              Expanded(
                child: MidSocButton(
                  key: ValueKey('mid-soc-course-${c.course}'),
                  label: c.isOpen ? c.title : '${c.title} 🔒',
                  accent: accent,
                  filled: c.course == _course,
                  minHeight: 44,
                  semanticLabel: '중등 ${c.title}${c.isOpen ? '' : ' 준비 중'}',
                  onTap: () => setState(() => _course = c.course),
                ),
              ),
              if (c != MidSocialCourses.all.last) const SizedBox(width: 6),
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
              if (widget.entryGrade != null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: MidSocBody('학교 진도에 맞는 교재를 사회①·②에서 골라요.', size: 14),
                ),
              MidSocPanel(
                color: MidSocColors.tint(accent),
                child: MidSocBody(course.subtitle, size: 15),
              ),
              if (course.isOpen) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      WorksheetRangeButton(
                        adapterId: WorksheetAdapterIds.midSocialV2,
                        initialCourseId: 'mid_social_v2/soc$_course',
                        accent: const Color(accent),
                        compact: true,
                      ),
                      // 학습지 만들기: 대단원 · 소단원 선택 → 개념 1단 · 문제 2단 학습지
                      WorksheetRangeButton(
                        key: ValueKey('msocWorksheet_$_course'),
                        adapterId: WorksheetAdapterIds.midSocialV2,
                        initialCourseId: 'mid_social_v2/soc$_course',
                        accent: const Color(accent),
                        compact: true,
                        worksheet: true,
                      ),
                      StudyWrongNoteButton(subject: LearningPassSubjects.midSocial(_course).id, title: course.title, accent: Color(_accent)),
                      LearningPassChip(
                        key: ValueKey('learning-pass-midSocial-$_course'),
                        subject: LearningPassSubjects.midSocial(_course),
                        accent: Color(_accent),
                        compact: true,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (!course.isOpen)
                MidSocFeedback(
                  key: const ValueKey('mid-soc-locked'),
                  tone: MidSocFeedbackTone.hint,
                  title: '${course.title} 준비 중',
                  text: course.lockedNote,
                )
              else ...[
                SocialCourseSection(course.title),
                for (final (index, unit) in course.units.indexed)
                  _unitRow(unit, index + 1),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 학습 자유이용권: 맛보기 1단원 · 산 단원 · 전단원 이용권 · 이미 시작한 단원만 연다.
  Future<void> _openUnit(MidSocialUnit u) async {
    // 탭 전환 도중에도 선택했던 단원의 이용권을 확인한다.
    final course = u.course;
    final started = (await MidSocialProgressStore().load(u)).doneSteps > 0;
    if (!mounted) return;
    final ok = await ensureLearningPassUnit(
      context,
      subject: LearningPassSubjects.midSocial(course),
      unitId: u.id,
      started: started,
      accent: const Color(_accent),
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MidSocialUnitMapScreen(unit: u)),
    );
  }

  Widget _unitRow(MidSocialUnit unit, int index) => SocialCourseTreeRow(
    keyPrefix: 'mid-soc-unit',
    id: unit.id,
    index: index,
    title: unit.title,
    open: () => _openUnit(unit),
    stages: [
      SocialCourseStage(
        ValueKey('mid-soc-entry-${unit.id}'),
        '단원 학습',
        () => _openUnit(unit),
        status: '개념 · 문제 · 활동',
      ),
    ],
  );
}
