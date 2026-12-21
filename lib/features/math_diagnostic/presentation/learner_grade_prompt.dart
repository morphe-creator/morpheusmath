import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/math_diagnostic_paper.dart';
import 'package:morpheusmath/features/profile/data/user_profile_role_repository.dart';
import 'package:morpheusmath/features/social/presentation/progress_friends_tabs.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

Future<LearnerGradeChoice?> showLearnerGradePrompt(
  BuildContext context, {
  required Future<void> Function(LearnerGradeChoice choice) onSave,
  LearnerGradeChoice? current,
}) {
  return showDialog<LearnerGradeChoice>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return KoreanChildDialog(
        title: '학년을 알려 주세요',
        content: const Text(
          '진단을 맞추려면 학년을 고르세요. 보호자나 일반 학습자는 「학년 없음」을 고르면 진단을 건너뛰어요. 나중에 프로필에서 다시 바꿀 수 있어요.',
        ),
        actions: [
          for (final choice in LearnerGradeChoice.values)
            TextButton(
              style: choice == LearnerGradeChoice.none
                  ? KoreanChildDialog.outlinedButtonStyle()
                  : KoreanChildDialog.textButtonStyle(),
              onPressed: () async {
                await onSave(choice);
                if (ctx.mounted) Navigator.pop(ctx, choice);
              },
              child: Text(
                choice == current
                    ? '${choice.labelKo} (지금)'
                    : choice.labelKo,
              ),
            ),
        ],
      );
    },
  );
}

/// 프로필에서 학생 학년 / 부모(보호자) / 선생님 역할을 선택하는 화면(7일 쿨다운 적용).
class LearnerGradeSettingsScreen extends ConsumerStatefulWidget {
  const LearnerGradeSettingsScreen({super.key, this.clock});

  /// 테스트용 기준 시각.
  final DateTime? clock;

  @override
  ConsumerState<LearnerGradeSettingsScreen> createState() =>
      _LearnerGradeSettingsScreenState();
}

class _LearnerGradeSettingsScreenState
    extends ConsumerState<LearnerGradeSettingsScreen> {
  late UserProfileRole _role;
  late LearnerGradeChoice _grade;
  bool _saving = false;

  DateTime get _now => widget.clock ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    final roleRepo = ref.read(userProfileRoleRepositoryProvider);
    final gradeRepo = ref.read(learnerGradeRepositoryProvider);
    _role = roleRepo.loadRole();
    final savedGrade = gradeRepo.load();
    _grade = (savedGrade == null || savedGrade == LearnerGradeChoice.none)
        ? LearnerGradeChoice.m1
        : savedGrade;
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}.${dt.month.toString().padLeft(2, '0')}.${dt.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final repo = ref.read(userProfileRoleRepositoryProvider);
    final res = await repo.applySelection(
      role: _role,
      studentGrade: _role == UserProfileRole.student ? _grade : null,
      now: _now,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (res.blockedByCooldown) {
      final days = (res.remainingCooldown.inHours / 24.0).ceil().clamp(1, 7);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('변경 후 7일 동안 다시 바꿀 수 없어요 (약 $days일 남음).'),
        ),
      );
      return;
    }

    ref.invalidate(userProfileRoleRepositoryProvider);
    ref.invalidate(learnerGradeRepositoryProvider);

    final msg = res.syncedDiagnostics
        ? '새 학년(${_grade.labelKo})으로 저장했어요. 진단평가도 새 학년에 맞춰 다시 볼 수 있어요.'
        : '역할·학년 설정을 저장했어요.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    Navigator.pop(context, _role == UserProfileRole.student ? _grade : LearnerGradeChoice.none);
  }

  @override
  Widget build(BuildContext context) {
    final roleRepo = ref.watch(userProfileRoleRepositoryProvider);
    final canChange = roleRepo.canChange(now: _now);
    final remaining = roleRepo.remainingCooldown(now: _now);
    final nextAt = roleRepo.nextAllowedAt();
    final remainingDays = (remaining.inHours / 24.0).ceil().clamp(1, 7);
    final isTeacherUnlocked = ref.watch(teacherToolsUnlockedProvider);

    return MathDiagnosticPaperScaffold(
      title: '역할 · 학년 설정',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const Text(
            '처음 설정한 학년을 정정하거나 부모·선생님 역할을 고를 수 있어요.\n'
            '한 번 변경하면 7일 동안은 다시 변경할 수 없습니다.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          if (!canChange && nextAt != null) ...[
            Container(
              key: const ValueKey('profile-role-cooldown-banner'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0A800)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_clock_rounded, color: Color(0xFFB45309)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '7일 변경 제한 적용 중 · $remainingDays일 남음 (다음 변경 가능: ${_formatDate(nextAt)})',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5C3D0E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          for (final r in UserProfileRole.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MathDiagnosticPaperCard(
                onTap: canChange ? () => setState(() => _role = r) : null,
                child: Row(
                  children: [
                    Icon(
                      _role == r ? Icons.check_circle : Icons.circle_outlined,
                      color: _role == r
                          ? KoreanChildDialog.primary
                          : SocialStudyChrome.line,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.labelKo,
                            key: ValueKey('profile-role-option-${r.id}'),
                            style: const TextStyle(
                              color: SocialStudyChrome.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            r.descriptionKo,
                            style: const TextStyle(
                              color: SocialStudyChrome.inkSoft,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_role == UserProfileRole.student) ...[
            const SizedBox(height: 10),
            const Text(
              '학생 학년 선택',
              style: TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in KoreanAcademicYear.schoolOrder)
                  ChoiceChip(
                    key: ValueKey('profile-grade-chip-${g.id}'),
                    label: Text(g.labelKo),
                    selected: _grade == g,
                    onSelected: canChange
                        ? (_) => setState(() => _grade = g)
                        : null,
                  ),
              ],
            ),
          ],
          if (_role == UserProfileRole.guardian) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      '부모 역할로 저장하면 생활기록부에서 보호자 리포트로 바로 이동해 자녀(최대 3명)의 성적표를 확인할 수 있어요.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF1E3A8A)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => context.push(AppRoutes.guardianReport),
                    child: const Text('리포트 열기'),
                  ),
                ],
              ),
            ),
          ],
          if (_role == UserProfileRole.teacher) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isTeacherUnlocked
                          ? '선생님 권한이 확인되었어요. 「학생관리」에서 학생 기록과 숙제를 관리할 수 있어요.'
                          : '선생님 기능(학생관리)은 개발자 또는 선생님 등록(구독) 계정에서 사용할 수 있어요. 매점의 선생님 등록에서 활성화해 주세요.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF166534),
                      ),
                    ),
                  ),
                  if (isTeacherUnlocked) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => context.push(
                        ProgressFriendsTabs.path(ProgressFriendsTabs.students),
                      ),
                      child: const Text('학생관리'),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            key: const ValueKey('profile-role-save-btn'),
            onPressed: (canChange && !_saving) ? _save : null,
            icon: const Icon(Icons.check_rounded),
            label: Text(
              canChange ? (_saving ? '저장 중…' : '역할 · 학년 저장') : '7일 후 변경 가능',
            ),
          ),
        ],
      ),
    );
  }
}
