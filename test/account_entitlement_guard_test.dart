import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/account_entitlement_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _synced = 'cloud_tree_passes_synced_v1';

Future<SharedPreferences> _prefs([Map<String, Object> init = const {}]) async {
  SharedPreferences.setMockInitialValues(init);
  return SharedPreferences.getInstance();
}

void main() {
  test('로그아웃하면 이용권이 지워져 다음 사용자에게 남지 않는다', () async {
    final prefs = await _prefs({
      StorageKeys.socialInt1TreeOwned: true,
      StorageKeys.historyWorldTreeOwned: true,
      StorageKeys.historyFoundationTreeOwned: true,
      StorageKeys.historyStandardTreeOwned: true,
      StorageKeys.teacherSubActive: true,
      _synced: 'socialInt1',
    });
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A');

    expect(prefs.getBool(StorageKeys.socialInt1TreeOwned), isNull);
    expect(prefs.getBool(StorageKeys.historyWorldTreeOwned), isNull);
    expect(prefs.getBool(StorageKeys.historyFoundationTreeOwned), isNull);
    expect(prefs.getBool(StorageKeys.historyStandardTreeOwned), isNull);
    expect(prefs.getBool(StorageKeys.teacherSubActive), isNull);
    expect(prefs.getString(_synced), isNull);
    expect(AccountEntitlementGuard.ownerUid(prefs), isNull);
  });

  test('다른 계정이 로그인해도 A의 이용권은 B에게 보이지 않고 A가 돌아오면 되살아난다', () async {
    final prefs = await _prefs({StorageKeys.socialInt2TreeOwned: true});
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A');

    await AccountEntitlementGuard.bindTo(prefs, 'B');
    expect(prefs.getBool(StorageKeys.socialInt2TreeOwned), isNull);
    await prefs.setBool(StorageKeys.englishGrammarCoreTreeOwned, true);

    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'B');
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    expect(prefs.getBool(StorageKeys.socialInt2TreeOwned), isTrue);
    expect(prefs.getBool(StorageKeys.englishGrammarCoreTreeOwned), isNull);
  });

  test('로그아웃 없이 계정이 바뀌어도 이전 계정 이용권을 격리한다', () async {
    final prefs = await _prefs({StorageKeys.socialInt1TreeOwned: true});
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.bindTo(prefs, 'B');
    expect(prefs.getBool(StorageKeys.socialInt1TreeOwned), isNull);
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    expect(prefs.getBool(StorageKeys.socialInt1TreeOwned), isTrue);
  });

  test('오프라인에서 산 미전송 이용권은 로그아웃 뒤에도 구매자 계정에서 미전송으로 남는다', () async {
    // 구매했지만 서버에 못 올린 상태(synced 표시 없음).
    final prefs = await _prefs({StorageKeys.historyWorldTreeOwned: true});
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A');
    await AccountEntitlementGuard.bindTo(prefs, 'A');

    expect(prefs.getBool(StorageKeys.historyWorldTreeOwned), isTrue);
    expect(prefs.getString(_synced), isNull);
  });

  test('계정 삭제는 보관분까지 버린다', () async {
    final prefs = await _prefs({StorageKeys.socialInt1TreeOwned: true});
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A', discard: true);
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    expect(prefs.getBool(StorageKeys.socialInt1TreeOwned), isNull);
  });

  test('직접 해금 목록은 계정별로 격리되고 각 계정으로 돌아오면 복원된다', () async {
    final prefs = await _prefs({
      StorageKeys.directContentUnlocksV1: <String>['M-1', 'SCI-3'],
    });
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A');
    expect(prefs.getStringList(StorageKeys.directContentUnlocksV1), isNull);

    await AccountEntitlementGuard.bindTo(prefs, 'B');
    expect(prefs.getStringList(StorageKeys.directContentUnlocksV1), isNull);
    await prefs.setStringList(StorageKeys.directContentUnlocksV1, <String>[
      'W-1',
    ]);
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'B');

    await AccountEntitlementGuard.bindTo(prefs, 'A');
    expect(prefs.getStringList(StorageKeys.directContentUnlocksV1), <String>[
      'M-1',
      'SCI-3',
    ]);
  });

  test('계정 삭제는 직접 해금 보관분도 버린다', () async {
    final prefs = await _prefs({
      StorageKeys.directContentUnlocksV1: <String>['M-1'],
    });
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A', discard: true);
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    expect(prefs.getStringList(StorageKeys.directContentUnlocksV1), isNull);
  });

  test('집합 동기화 기록과 한글 유료 단계도 계정별로 격리한다', () async {
    final prefs = await _prefs({
      StorageKeys.cloudEntitlementSetsSyncedV1:
          '{"hangulPaid":{"concept":3},"directUnlocks":["M-1"]}',
      StorageKeys.hangulPaidLevelUnlock: '{"concept":3}',
    });
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A');
    expect(prefs.getString(StorageKeys.cloudEntitlementSetsSyncedV1), isNull);
    expect(prefs.getString(StorageKeys.hangulPaidLevelUnlock), isNull);

    await AccountEntitlementGuard.bindTo(prefs, 'B');
    expect(prefs.getString(StorageKeys.cloudEntitlementSetsSyncedV1), isNull);
    expect(prefs.getString(StorageKeys.hangulPaidLevelUnlock), isNull);
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'B');

    await AccountEntitlementGuard.bindTo(prefs, 'A');
    expect(
      prefs.getString(StorageKeys.cloudEntitlementSetsSyncedV1),
      contains('concept'),
    );
    expect(prefs.getString(StorageKeys.hangulPaidLevelUnlock), '{"concept":3}');
  });

  test('기기 설치 ID는 이용권 가드가 지우거나 계정별로 옮기지 않는다', () async {
    final prefs = await _prefs({StorageKeys.deviceInstallId: 'device-1'});
    await AccountEntitlementGuard.bindTo(prefs, 'A');
    await AccountEntitlementGuard.releaseOnSignOut(prefs, 'A');
    await AccountEntitlementGuard.bindTo(prefs, 'B');
    expect(prefs.getString(StorageKeys.deviceInstallId), 'device-1');
    expect(
      AccountEntitlementGuard.keys,
      isNot(contains(StorageKeys.deviceInstallId)),
    );
  });
}
