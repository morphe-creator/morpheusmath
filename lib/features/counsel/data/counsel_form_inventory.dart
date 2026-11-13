import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final counselFormInventoryProvider = Provider<CounselFormInventory>(
  (ref) => CounselFormInventory(ref.watch(sharedPreferencesProvider)),
);

/// 상담신청서. 기본 3장, 만능별 1개로 1장 구매.
class CounselFormInventory {
  CounselFormInventory(this._prefs) {
    _grantInitialIfNeeded();
  }

  final SharedPreferences _prefs;

  static const initialCount = 3;

  void _grantInitialIfNeeded() {
    if (_prefs.getBool(StorageKeys.counselFormsGranted) == true) return;
    if (!_prefs.containsKey(StorageKeys.counselForms)) {
      _prefs.setInt(StorageKeys.counselForms, initialCount);
    }
    _prefs.setBool(StorageKeys.counselFormsGranted, true);
  }

  int get count => _prefs.getInt(StorageKeys.counselForms) ?? 0;

  Future<void> setCount(int value) async {
    await _prefs.setInt(StorageKeys.counselForms, value.clamp(0, 999));
  }

  Future<bool> spendOne() async {
    final n = count;
    if (n <= 0) return false;
    await setCount(n - 1);
    return true;
  }

  Future<void> refundOne() async {
    await setCount(count + 1);
  }

  /// 만능별 1 → 신청서 1.
  Future<bool> buyOneWithOmni(GamificationRepository stars) async {
    final ok = await stars.spendStars(
      StarKind.red,
      StarEconomy.counselFormOmniCost,
      category: StarLedgerCategory.counselForm,
      labelKo: '상담신청서 구매',
    );
    if (!ok) return false;
    await setCount(count + 1);
    return true;
  }
}
