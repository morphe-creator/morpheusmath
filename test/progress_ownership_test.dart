import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/social/data/private_progress_uploader.dart';
import 'package:morpheusmath/features/social/data/progress_ownership.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _mathA = '{"m1":{"score":90}}';
const _mathB = '{"m1":{"score":10}}';

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('ProgressOwnership', () {
    test('기존 기기는 한 번만 소유자를 지정하고 원본 키를 지우지 않는다', () async {
      final prefs = await _prefs({
        StorageKeys.mathBestScores: _mathA,
        'grammar_theory_done_ids': <String>['t1', 't2'],
      });
      final own = ProgressOwnership(prefs);

      expect(await own.claimOrCheck('A'), ProgressOwnerStatus.claimed);
      expect(own.ownerUid, 'A');
      expect(own.migrated, isTrue);
      expect(prefs.getString(StorageKeys.mathBestScores), _mathA);
      expect(
        prefs.getString(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'A')),
        _mathA,
      );
      expect(
        prefs.getStringList(
          ProgressOwnership.backupKey('grammar_theory_done_ids', 'A'),
        ),
        ['t1', 't2'],
      );

      // 이후 로컬이 바뀌어도 재호출은 아무것도 다시 복사하지 않는다(멱등).
      await prefs.setString(StorageKeys.mathBestScores, _mathB);
      expect(await own.claimOrCheck('A'), ProgressOwnerStatus.match);
      expect(
        prefs.getString(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'A')),
        _mathA,
      );
      expect(prefs.getString(StorageKeys.mathBestScores), _mathB);
    });

    test('다른 계정은 충돌로 판정하고 자동으로 아무것도 바꾸지 않는다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _mathA});
      final own = ProgressOwnership(prefs);
      await own.claimOrCheck('A');

      expect(own.hasConflict('B'), isTrue);
      expect(own.hasConflict('A'), isFalse);
      expect(own.hasConflict(null), isFalse);
      expect(await own.claimOrCheck('B'), ProgressOwnerStatus.conflict);
      expect(own.ownerUid, 'A');
      expect(prefs.getString(StorageKeys.mathBestScores), _mathA);
    });

    test('서버 진도 선택: A는 백업되고 B는 비워진 뒤, A로 돌아오면 복원된다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _mathA});
      final own = ProgressOwnership(prefs);
      await own.claimOrCheck('A');

      await own.useServerForAccount('B');
      expect(own.ownerUid, 'B');
      expect(prefs.containsKey(StorageKeys.mathBestScores), isFalse);
      expect(
        prefs.getString(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'A')),
        _mathA,
      );

      await prefs.setString(StorageKeys.mathBestScores, _mathB);
      expect(await own.claimOrCheck('A'), ProgressOwnerStatus.conflict);
      await own.useServerForAccount('A');
      expect(own.ownerUid, 'A');
      expect(prefs.getString(StorageKeys.mathBestScores), _mathA);
      expect(
        prefs.getString(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'B')),
        _mathB,
      );
    });

    test('기기 진도 유지 선택: 진도는 그대로 새 계정 것이 되고 이전 계정은 백업된다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _mathA});
      final own = ProgressOwnership(prefs);
      await own.claimOrCheck('A');

      await own.keepForNewAccount('B');
      expect(own.ownerUid, 'B');
      expect(prefs.getString(StorageKeys.mathBestScores), _mathA);
      expect(
        prefs.getString(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'A')),
        _mathA,
      );
      expect(await own.claimOrCheck('B'), ProgressOwnerStatus.match);
    });
  });

  group('PrivateProgressUploader', () {
    const uploader = PrivateProgressUploader(
      writeTimeout: Duration(milliseconds: 50),
    );

    test('성공하면 과목별 크기를 돌려준다', () async {
      final written = <String>[];
      final sizes = await uploader.upload(
        docs: {
          'math': {'records': {'a': 1}},
          'word': {'records': <String, dynamic>{}},
        },
        write: (subject, data) async => written.add(subject),
      );
      expect(written, ['math', 'word']);
      expect(sizes.keys, ['math', 'word']);
      expect(sizes['math']! > 0, isTrue);
    });

    test('쓰기 오류는 성공으로 삼키지 않고 예외로 올린다', () async {
      expect(
        () => uploader.upload(
          docs: {'math': {'records': <String, dynamic>{}}},
          write: (_, _) async => throw StateError('permission-denied'),
        ),
        throwsA(isA<ProgressSaveException>()),
      );
    });

    test('응답이 없으면(오프라인) 오프라인 예외로 알린다', () async {
      expect(
        () => uploader.upload(
          docs: {'math': {'records': <String, dynamic>{}}},
          write: (_, _) => Completer<void>().future,
        ),
        throwsA(isA<ProgressOfflineException>()),
      );
    });

    test('900KB를 넘으면 아무것도 쓰지 않고 크기 예외를 낸다', () async {
      var writes = 0;
      final big = 'x' * (PrivateProgressUploader.maxDocBytes + 10);
      await expectLater(
        uploader.upload(
          docs: {
            'math': {'records': <String, dynamic>{}},
            'word': {'records': {'k': big}},
          },
          write: (_, _) async => writes++,
        ),
        throwsA(
          isA<ProgressTooLargeException>().having((e) => e.subject, 'subject', 'word'),
        ),
      );
      expect(writes, 0);
    });
  });

  group('서버 연결 게이트', () {
    test('오프라인이면 저장 동작을 시작하지 않고 오프라인 예외를 낸다', () async {
      var ran = false;
      await expectLater(
        runProgressSaveGuarded<int>(
          isReachable: () async => false,
          action: () async {
            ran = true;
            return 1;
          },
        ),
        throwsA(isA<ProgressOfflineException>()),
      );
      expect(ran, isFalse);
    });

    test('연결되면 동작 결과를 그대로 돌려준다', () async {
      final v = await runProgressSaveGuarded<int>(
        isReachable: () async => true,
        action: () async => 7,
      );
      expect(v, 7);
    });

    test('끝나지 않는 동작은 제한 시간 뒤 오프라인 예외로 끝난다(저장 중에 갇히지 않음)', () async {
      await expectLater(
        runProgressSaveGuarded<int>(
          isReachable: () async => true,
          action: () => Completer<int>().future,
          overall: const Duration(milliseconds: 50),
        ),
        throwsA(isA<ProgressOfflineException>()),
      );
    });

    test('연결 확인이 끝나지 않아도 제한 시간 뒤 끝난다', () async {
      await expectLater(
        runProgressSaveGuarded<int>(
          isReachable: () => Completer<bool>().future,
          action: () async => 1,
          overall: const Duration(milliseconds: 50),
        ),
        throwsA(isA<ProgressOfflineException>()),
      );
    });

    test('용량 초과 같은 다른 저장 예외는 오프라인으로 바뀌지 않는다', () async {
      await expectLater(
        runProgressSaveGuarded<int>(
          isReachable: () async => true,
          action: () async => throw ProgressTooLargeException('math', 2048 * 1024),
        ),
        throwsA(isA<ProgressTooLargeException>()),
      );
    });

    test('서버 진도 불러오기: 오프라인이면 전역 진도와 소유자를 전혀 바꾸지 않는다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _mathA});
      final own = ProgressOwnership(prefs);
      await own.claimOrCheck('A');

      await expectLater(
        own.useServerIfReachable('B', () async => false),
        throwsA(isA<ProgressOfflineException>()),
      );

      expect(own.ownerUid, 'A');
      expect(prefs.getString(StorageKeys.mathBestScores), _mathA);
      expect(prefs.containsKey(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'B')), isFalse);
      expect(own.hasConflict('B'), isTrue);
    });

    test('서버 진도 불러오기: 연결되면 이전 계정은 백업되고 새 계정 진도는 비워진다', () async {
      final prefs = await _prefs({StorageKeys.mathBestScores: _mathA});
      final own = ProgressOwnership(prefs);
      await own.claimOrCheck('A');

      await own.useServerIfReachable('B', () async => true);

      expect(own.ownerUid, 'B');
      expect(prefs.getString(StorageKeys.mathBestScores), isNull);
      expect(prefs.getString(ProgressOwnership.backupKey(StorageKeys.mathBestScores, 'A')), _mathA);
    });
  });}