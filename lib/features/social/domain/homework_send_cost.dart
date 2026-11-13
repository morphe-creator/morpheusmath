import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// 숙제 전송 별 계산. 학생 1명당 노란별 1개. 선생님 구독·관리자는 0개.
abstract final class HomeworkSendCost {
  static const yellowPerStudent = 1;

  static int yellowStars({
    required int studentCount,
    required bool teacherPaid,
  }) {
    if (teacherPaid || studentCount <= 0) return 0;
    return studentCount * yellowPerStudent;
  }

  static String previewKo({
    required int studentCount,
    required bool teacherPaid,
  }) {
    if (teacherPaid) {
      return '선생님 구독 중이라 숙제를 보내도 노란별이 빠지지 않습니다.';
    }
    if (studentCount <= 0) {
      return '학생 1명당 노란별 1개가 필요합니다.';
    }
    final cost = yellowStars(studentCount: studentCount, teacherPaid: false);
    return '학생 $studentCount명에게 보내면 노란별 $cost개가 빠집니다.';
  }
}

/// 보내기 직전에 노란별을 빼고, 전송이 실패하면 되돌린다.
abstract final class HomeworkStarCharge {
  /// 뺀 개수. 구독이면 0. 잔액이 모자라면 -1.
  static Future<int> spend({
    required GamificationRepository wallet,
    required bool teacherPaid,
    required int studentCount,
  }) async {
    final cost = HomeworkSendCost.yellowStars(
      studentCount: studentCount,
      teacherPaid: teacherPaid,
    );
    if (cost <= 0) return 0;
    final ok = await wallet.spendStars(
      StarKind.yellow,
      cost,
      category: StarLedgerCategory.other,
      labelKo: '숙제 보내기',
      contentId: 'homework-send',
    );
    if (!ok) return -1;
    return cost;
  }

  static Future<void> refund(GamificationRepository wallet, int spent) async {
    if (spent <= 0) return;
    await wallet.addStars(
      StarKind.yellow,
      spent,
      category: StarLedgerCategory.refund,
      labelKo: '숙제 보내기 취소',
      contentId: 'homework-send',
    );
  }
}
