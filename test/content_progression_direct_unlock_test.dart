import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('직접 해금 id는 저장 후 다시 읽을 수 있다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.directContentUnlocksV1: <String>['level-1'],
    });
    final prefs = await SharedPreferences.getInstance();

    expect(ContentProgression.isDirectlyUnlocked(prefs, 'level-1'), isTrue);
    expect(ContentProgression.isDirectlyUnlocked(prefs, 'level-2'), isFalse);

    await ContentProgression.addDirectUnlock(prefs, 'level-2');
    expect(ContentProgression.directUnlockIds(prefs), {'level-1', 'level-2'});
  });

  test('개별 해금가는 전체 트리의 단계당 몫의 약 2배로 올림한다', () {
    expect(
      ContentProgression.directUnlockCost(
        wholeTreeCost: 1500,
        activeContentCount: 100,
      ),
      30,
    );
    expect(
      ContentProgression.directUnlockCost(
        wholeTreeCost: 1500,
        activeContentCount: 7,
      ),
      429,
    );
  });
}
