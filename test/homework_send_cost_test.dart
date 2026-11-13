import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/domain/homework_send_cost.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('구독이면 0개, 아니면 학생 수만큼 노란별', () {
    expect(
      HomeworkSendCost.yellowStars(studentCount: 4, teacherPaid: true),
      0,
    );
    expect(
      HomeworkSendCost.yellowStars(studentCount: 0, teacherPaid: false),
      0,
    );
    expect(
      HomeworkSendCost.yellowStars(studentCount: 3, teacherPaid: false),
      3,
    );
  });

  test('잔액이 모자라면 빼지 않고, 전송 실패면 되돌린다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.starsUnifiedMigrated: true,
      StorageKeys.starsTriColorMigrated: true,
      StorageKeys.starsStarterPackV2: true,
      StorageKeys.yellowStars: 2,
    });
    final prefs = await SharedPreferences.getInstance();
    final wallet = GamificationRepository(prefs);

    final short = await HomeworkStarCharge.spend(
      wallet: wallet,
      teacherPaid: false,
      studentCount: 3,
    );
    expect(short, -1);
    expect(wallet.yellowStars, 2);

    final spent = await HomeworkStarCharge.spend(
      wallet: wallet,
      teacherPaid: false,
      studentCount: 2,
    );
    expect(spent, 2);
    expect(wallet.yellowStars, 0);

    await HomeworkStarCharge.refund(wallet, spent);
    expect(wallet.yellowStars, 2);

    final free = await HomeworkStarCharge.spend(
      wallet: wallet,
      teacherPaid: true,
      studentCount: 8,
    );
    expect(free, 0);
    expect(wallet.yellowStars, 2);
  });
}
