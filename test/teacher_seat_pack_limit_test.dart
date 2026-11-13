import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const email = 'teacher@example.com';

  test('좌석 팩은 최대 1개, 좌석은 최대 20명', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.teacherSubActive: true,
      StorageKeys.teacherSeatPacks: 3, // 예전 누적값이 남아 있어도
    });
    final prefs = await SharedPreferences.getInstance();
    expect(TeacherEntitlement.extraSeatPacks(prefs), 1);
    expect(TeacherEntitlement.seatLimit(email, prefs), 20);
    expect(TeacherEntitlement.canBuySeatPack(prefs), isFalse);
    expect(IapConfig.teacherMaxSeatCount, 20);
  });

  test('팩 없으면 10명, 구매 가능, 반복 구매해도 1개', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.teacherSubActive: true,
    });
    final prefs = await SharedPreferences.getInstance();
    expect(TeacherEntitlement.seatLimit(email, prefs), 10);
    expect(TeacherEntitlement.canBuySeatPack(prefs), isTrue);
    await TeacherEntitlement.incrementSeatPacks(prefs);
    await TeacherEntitlement.incrementSeatPacks(prefs);
    expect(prefs.getInt(StorageKeys.teacherSeatPacks), 1);
    expect(TeacherEntitlement.seatLimit(email, prefs), 20);
  });

  test('월 구독 대체 가격은 6,900원', () {
    expect(IapConfig.teacherMonthlyFallbackPriceLabel, '월 6,900원');
  });
}
