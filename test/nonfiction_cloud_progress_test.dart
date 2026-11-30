import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_cloud_progress.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('비문학 별만 내보내고 다른 과목 별은 그대로 둔다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.lessonBestStarsV1: jsonEncode({
        'nonfiction|PH-AN-01|concept': 2,
        'socialInt1|INT1-01|practice': 3,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final data = NonfictionCloudProgress.export(prefs);
    expect(data['stars'], {'nonfiction|PH-AN-01|concept': 2});

    await NonfictionCloudProgress.mergeRemote(prefs, {
      'stars': {
        'nonfiction|PH-AN-01|concept': 1,
        'nonfiction|PH-AN-01|practice': 3,
      },
    });
    final all = jsonDecode(prefs.getString(StorageKeys.lessonBestStarsV1)!);
    expect(all['nonfiction|PH-AN-01|concept'], 2);
    expect(all['nonfiction|PH-AN-01|practice'], 3);
    expect(all['socialInt1|INT1-01|practice'], 3);
  });

  test('오답은 더 최근 시각을 쓰고, 맞은 다시 풀기는 목록에서 뺀다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionWrongPool: jsonEncode([
        {
          'unitId': 'PH-AN-01',
          'layer': 'check',
          'questionNo': 1,
          'prompt': 'p',
          'choices': ['a', 'b'],
          'answerIndex': 0,
          'pickedIndex': 1,
          'explanation': 'e',
          'savedAtMs': 1,
        },
        {
          'unitId': 'PH-AN-01',
          'layer': 'check',
          'questionNo': 2,
          'prompt': 'q',
          'choices': ['a', 'b'],
          'answerIndex': 1,
          'pickedIndex': 0,
          'explanation': 'e',
          'savedAtMs': 1,
        },
      ]),
      StorageKeys.nonfictionWrongUpdatedAt: '2026-11-15T01:00:00.000Z',
    });
    final prefs = await SharedPreferences.getInstance();

    await NonfictionCloudProgress.mergeRemote(prefs, {
      'wrongItems': [
        {
          'unitId': 'PH-AN-02',
          'layer': 'check',
          'questionNo': 1,
          'prompt': 'r',
          'choices': ['a'],
          'answerIndex': 0,
          'pickedIndex': 0,
          'explanation': 'e',
          'savedAtMs': 2,
        },
      ],
      'wrongUpdatedAt': '2026-11-15T00:00:00.000Z',
    });
    // 로컬이 더 최근이므로 원격 추가분을 넣지 않는다.
    expect(NonfictionWrongRepository(prefs).load(), hasLength(2));

    await NonfictionWrongRepository(prefs).applyRetry(
      correctKeys: {'PH-AN-01|check|1'},
      stillWrongPicked: {'PH-AN-01|check|2': 1},
    );
    final left = NonfictionWrongRepository(prefs).load();
    expect(left, hasLength(1));
    expect(left.single.key, 'PH-AN-01|check|2');
    expect(left.single.pickedIndex, 1);
  });
}
