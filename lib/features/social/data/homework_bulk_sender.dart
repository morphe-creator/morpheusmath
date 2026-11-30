import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/core/services/teacher_paywall.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/homework_send_cost.dart';

/// 일괄 숙제 보내기. 화면 테스트에서는 가짜로 바꾼다.
abstract interface class HomeworkBulkSender {
  /// 성공하면 null, 실패하면 학생에게 보여 줄 문장.
  Future<String?> send(BulkHomeworkPlan plan);

  /// 지금 계정으로 [count]명에게 보낼 수 있는지(미구독 좌석 한도).
  bool canSendTo(int count);

  /// 구독·관리자라 노란별이 빠지지 않는지.
  bool get teacherPaid;

  /// 학생 uid → 이 선생님이 낸 숙제 중 아직 진행 중인 개수.
  Future<Map<String, int>> openHomeworkCounts();
}

final homeworkBulkSenderProvider = Provider<HomeworkBulkSender>(
  LiveHomeworkBulkSender.new,
);

/// 기존 숙제 시트와 같은 순서: 좌석 확인 → 노란별 빼기 → 일괄 쓰기 →
/// 실패하면 별 돌려주기 → 보낸 기록·동기화.
class LiveHomeworkBulkSender implements HomeworkBulkSender {
  LiveHomeworkBulkSender(this._ref);

  final Ref _ref;

  String? _email() =>
      _ref.read(googleAccountProvider)?.email ??
      _ref.read(googleAuthServiceProvider).currentAccount?.email;

  @override
  bool get teacherPaid => TeacherEntitlement.homeworkSendSkipsStars(
    _email(),
    _ref.read(sharedPreferencesProvider),
  );

  @override
  bool canSendTo(int count) => TeacherEntitlement.canSendHomeworkTo(
    _email(),
    _ref.read(sharedPreferencesProvider),
    recipientCount: count,
  );

  @override
  Future<Map<String, int>> openHomeworkCounts() async {
    final list = await _ref.read(assignmentRepositoryProvider).listSentByMe();
    return countOpenHomework(list);
  }

  @override
  Future<String?> send(BulkHomeworkPlan plan) async {
    final count = plan.studentCount;
    if (count == 0) return '학생을 한 명 이상 골라 주세요.';
    if (!canSendTo(count)) return TeacherPaywall.limitHeadline;
    final wallet = _ref.read(gamificationRepositoryProvider);
    var spent = 0;
    var sent = false;
    try {
      spent = await HomeworkStarCharge.spend(
        wallet: wallet,
        teacherPaid: teacherPaid,
        studentCount: count,
      );
      if (spent < 0) {
        final need = HomeworkSendCost.yellowStars(
          studentCount: count,
          teacherPaid: false,
        );
        return '노란별이 모자랍니다. $need개가 필요한데 지금 ${wallet.yellowStars}개 있습니다.';
      }
      final err = await _ref
          .read(assignmentRepositoryProvider)
          .assignHomeworkPlan(plan);
      if (err != null) {
        await HomeworkStarCharge.refund(wallet, spent);
        return err;
      }
      sent = true;
      await PurchaseRecorder(
        _ref.read(sharedPreferencesProvider),
      ).recordHomeworkSend(studentCount: count, starsCharged: spent);
      _ref.read(cloudSyncServiceProvider).flushPushNow(reason: 'homework');
      return null;
    } catch (_) {
      if (!sent) await HomeworkStarCharge.refund(wallet, spent);
      return sent ? null : '숙제를 보내지 못했어요. 잠시 후 다시 해 주세요.';
    }
  }
}

/// 학생별 진행 중(assigned) 숙제 개수.
Map<String, int> countOpenHomework(Iterable<HomeworkAssignment> items) {
  final out = <String, int>{};
  for (final a in items) {
    if (a.status != HomeworkStatus.assigned) continue;
    out[a.studentUid] = (out[a.studentUid] ?? 0) + 1;
  }
  return out;
}
