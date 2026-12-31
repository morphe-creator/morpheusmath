import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_subject_select_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_owl_badge.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 앱 전체에서 자동 입학 원서를 단 한 번만 열도록 표시 권한을 선점한다.
Future<bool> claimFirstEntranceApplicationPrompt({
  required SharedPreferences prefs,
  required LearnerGradeChoice? grade,
}) async {
  if (prefs.getBool(StorageKeys.entranceApplicationPromptedV1) == true) {
    return false;
  }
  await prefs.setBool(StorageKeys.entranceApplicationPromptedV1, true);
  return grade == null || grade == LearnerGradeChoice.none;
}

/// 입학 원서 — 학년 칸에 도장을 찍는다. 제출하면 과목 선택으로 이어진다.
class EntranceApplicationScreen extends ConsumerStatefulWidget {
  const EntranceApplicationScreen({
    super.key,
    this.firstVisit = false,
    this.openSubjectSelectOnSubmit = true,
  });

  /// 처음 학년을 물을 때. [나중에]로 닫으면 학년은 비워 둔다.
  final bool firstVisit;

  final bool openSubjectSelectOnSubmit;

  static Route<LearnerGradeChoice?> route({
    bool firstVisit = false,
    bool openSubjectSelectOnSubmit = true,
  }) => MaterialPageRoute<LearnerGradeChoice?>(
    builder: (_) => EntranceApplicationScreen(
      firstVisit: firstVisit,
      openSubjectSelectOnSubmit: openSubjectSelectOnSubmit,
    ),
  );

  @override
  ConsumerState<EntranceApplicationScreen> createState() =>
      _EntranceApplicationScreenState();
}

class _EntranceApplicationScreenState
    extends ConsumerState<EntranceApplicationScreen> {
  LearnerGradeChoice? _picked;
  var _submitted = false;

  static const _stampRed = Color(0xFFB23A2E);

  static const _elementary = [
    LearnerGradeChoice.e1,
    LearnerGradeChoice.e2,
    LearnerGradeChoice.e3,
    LearnerGradeChoice.e4,
    LearnerGradeChoice.e5,
    LearnerGradeChoice.e6,
  ];
  static const _middle = [
    LearnerGradeChoice.m1,
    LearnerGradeChoice.m2,
    LearnerGradeChoice.m3,
  ];
  static const _high = [
    LearnerGradeChoice.h1,
    LearnerGradeChoice.h2,
    LearnerGradeChoice.h3,
  ];

  @override
  void initState() {
    super.initState();
    _picked = ref.read(learnerGradeRepositoryProvider).load();
    if (_picked == LearnerGradeChoice.none) _picked = null;
    _submitted = !widget.firstVisit && _picked != null;
  }

  String get _studentName {
    final prefs = ref.read(sharedPreferencesProvider);
    final custom = prefs.getString(StorageKeys.customDisplayName)?.trim() ?? '';
    if (custom.isNotEmpty) return custom;
    if (!FamilyAccessPolicy.onlineAllowed) return '';
    final google =
        prefs.getString(StorageKeys.googleUserDisplayName)?.trim() ?? '';
    return google;
  }

  String get _dateLabel {
    final now = DateTime.now();
    return '${now.month}월 ${now.day}일';
  }

  String _bubbleText() {
    final picked = _picked;
    if (_submitted && picked != null) {
      return '좋아, ${picked.labelKo}이구나.\n내일부터 편지 보내 줄게!';
    }
    return '있잖아, 처음 보는 얼굴이네.\n이 원서에 학년 도장 하나만 찍어 줄래?';
  }

  Future<void> _submit() async {
    final picked = _picked;
    if (picked == null) return;
    await ref.read(learnerGradeRepositoryProvider).save(picked);
    if (!mounted) return;
    setState(() => _submitted = true);
  }

  Future<void> _goToExam() async {
    if (!mounted) return;
    if (!widget.openSubjectSelectOnSubmit) {
      Navigator.of(context).maybePop(_picked);
      return;
    }
    await Navigator.of(
      context,
    ).pushReplacement(EntranceSubjectSelectScreen.route());
  }

  void _deferApplication() {
    Navigator.of(context).maybePop(LearnerGradeChoice.none);
  }

  @override
  Widget build(BuildContext context) {
    final name = _studentName;
    final canSubmit = _picked != null && !_submitted;
    return MathDiagnosticPaperScaffold(
      title: '모페스쿨 입학 원서',
      bottom: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                if (_submitted) {
                  setState(() => _submitted = false);
                  return;
                }
                if (widget.firstVisit) {
                  _deferApplication();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
              child: Text(
                _submitted ? '다시 쓰기' : (widget.firstVisit ? '나중에' : '닫기'),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: _submitted
                  ? () => _goToExam()
                  : (canSubmit ? () => _submit() : null),
              child: Text(_submitted ? '입학 진단 시작' : '제출하기'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HorongOwlBadge(size: 68),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF6EA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: SocialStudyChrome.line),
                  ),
                  child: Text(
                    _bubbleText(),
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    '모페스쿨 입학 원서',
                    style: TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                ),
                const Center(
                  child: Text(
                    '— 창가의 부엉이 호롱 접수 —',
                    style: TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text(
                      '이 름',
                      style: TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        name.isEmpty ? '—' : name,
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Text(
                      '접수일',
                      style: TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _dateLabel,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  '학 년  — 해당 칸에 도장을 꾹 눌러 주세요',
                  style: TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                _gradeRow('초등', _elementary),
                const SizedBox(height: 6),
                _gradeRow('중학', _middle),
                const SizedBox(height: 6),
                _gradeRow('고등', _high),
                if (_submitted && _picked != null) ...[
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Transform.rotate(
                      angle: -0.18,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: _stampRed, width: 2.4),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          '입학 허가',
                          style: TextStyle(
                            color: Color(0xFFB23A2E),
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradeRow(String band, List<LearnerGradeChoice> grades) {
    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            band,
            style: const TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        for (final g in grades)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => setState(() {
                    _picked = g;
                    _submitted = false;
                  }),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _picked == g
                            ? _stampRed
                            : SocialStudyChrome.line,
                        width: _picked == g ? 2 : 1,
                      ),
                      color: _picked == g
                          ? const Color(0x22B23A2E)
                          : const Color(0x00FFFFFF),
                    ),
                    child: Text(
                      g.labelKo.replaceFirst(RegExp(r'^(초등|중학|고등)\s*'), ''),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _picked == g ? _stampRed : SocialStudyChrome.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (grades.length < 6)
          for (var i = grades.length; i < 6; i++)
            const Expanded(child: SizedBox()),
      ],
    );
  }
}

/// 로비 호롱에서 입학시험으로 들어간다.
void openEntranceExamEntry(BuildContext context, {LearnerGradeChoice? grade}) {
  if (grade == null || grade == LearnerGradeChoice.none) {
    Navigator.of(
      context,
    ).push(EntranceApplicationScreen.route(firstVisit: true));
    return;
  }
  Navigator.of(context).push(EntranceSubjectSelectScreen.route());
}
