import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_cloud_push.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_letter_copy.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_story_episode1_screen.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/horong_owl_badge.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 과목 진단을 끝낸 뒤 호롱이 보내는 짧은 편지.
class EntranceLetterScreen extends ConsumerStatefulWidget {
  const EntranceLetterScreen({
    super.key,
    required this.subject,
    required this.result,
    required this.grade,
    this.studentName = '',
    this.showStoryUnlock = false,
  });

  final EntranceSubject subject;
  final EntranceSubjectResult result;
  final LearnerGradeChoice grade;
  final String studentName;
  final bool showStoryUnlock;

  @override
  ConsumerState<EntranceLetterScreen> createState() =>
      _EntranceLetterScreenState();
}

class _EntranceLetterScreenState extends ConsumerState<EntranceLetterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(entranceExamControllerProvider.notifier)
          .markLetterRead(widget.subject);
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = entranceHorongLetterBody(
      subject: widget.subject,
      result: widget.result,
      studentName: widget.studentName,
    );
    final unlock = widget.showStoryUnlock;
    return MathDiagnosticPaperScaffold(
      title: '호롱의 편지',
      bottom: Row(
        children: [
          if (unlock) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EntranceStoryEpisode1Screen(),
                    ),
                  );
                },
                child: const Text('이야기 1화'),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('통지표로'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        children: [
          MathDiagnosticPaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    HorongOwlBadge(size: 64),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '창가의 부엉이 호롱',
                        style: TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  body,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    height: 1.55,
                    fontSize: 15,
                  ),
                ),
                if (unlock) ...[
                  const SizedBox(height: 14),
                  Text(
                    entranceHorongStoryUnlockLine(),
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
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
}


String entranceStudentDisplayName(WidgetRef ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  final custom = prefs.getString(StorageKeys.customDisplayName)?.trim() ?? '';
  if (custom.isNotEmpty) return custom;
  if (!FamilyAccessPolicy.onlineAllowed) return '';
  return prefs.getString(StorageKeys.googleUserDisplayName)?.trim() ?? '';
}

/// 통지표 편지 카드를 눌렀을 때. 이미 읽은 편지도 다시 연다.
void showEntranceLetter({
  required BuildContext context,
  required WidgetRef ref,
  required EntranceSubject subject,
  required EntranceSubjectResult result,
  required LearnerGradeChoice grade,
  String studentName = '',
}) {
  final state = ref.read(entranceExamControllerProvider);
  final unlockedSubjects = state.unlockedDailySubjects;
  final justUnlocked = state.storyEpisode1Unlocked &&
      unlockedSubjects.length == 1 &&
      unlockedSubjects.first == subject;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => EntranceLetterScreen(
        subject: subject,
        result: result,
        grade: grade,
        studentName: studentName,
        showStoryUnlock: justUnlocked,
      ),
    ),
  );
}

/// 통지표에 처음 들어올 때, 아직 안 읽은 편지가 있으면 연다.
void maybeShowEntranceLetter({
  required BuildContext context,
  required WidgetRef ref,
  required EntranceSubject subject,
  required EntranceSubjectResult result,
  required LearnerGradeChoice grade,
  String studentName = '',
}) {
  final state = ref.read(entranceExamControllerProvider);
  if (!state.unreadLetters.contains(subject)) return;
  final unlockedSubjects = state.unlockedDailySubjects;
  final justUnlocked = state.storyEpisode1Unlocked &&
      unlockedSubjects.length == 1 &&
      unlockedSubjects.first == subject;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EntranceLetterScreen(
          subject: subject,
          result: result,
          grade: grade,
          studentName: studentName,
          showStoryUnlock: justUnlocked,
        ),
      ),
    );
  });
}


/// 통지표에 심어 두면, 안 읽은 편지를 한 번 연다.
class EntranceLetterAutoOpener extends ConsumerStatefulWidget {
  const EntranceLetterAutoOpener({
    super.key,
    required this.subject,
    required this.result,
    required this.grade,
    this.studentName = '',
  });

  final EntranceSubject subject;
  final EntranceSubjectResult result;
  final LearnerGradeChoice grade;
  final String studentName;

  @override
  ConsumerState<EntranceLetterAutoOpener> createState() =>
      _EntranceLetterAutoOpenerState();
}

class _EntranceLetterAutoOpenerState
    extends ConsumerState<EntranceLetterAutoOpener> {
  var _opened = false;

  @override
  Widget build(BuildContext context) {
    if (!_opened) {
      _opened = true;
      scheduleEntranceExamCloudPush(ref);
      maybeShowEntranceLetter(
        context: context,
        ref: ref,
        subject: widget.subject,
        result: widget.result,
        grade: widget.grade,
        studentName: widget.studentName,
      );
    }
    return const SizedBox.shrink();
  }
}
