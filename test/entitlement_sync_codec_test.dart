import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/entitlement_sync_codec.dart';

void main() {
  group('bool 이용권 매핑', () {
    test('사회 2개, 세계사, 한국사 2개, 영문법 3개, 국어 어휘 7개, 비문학 1개가 중복 없이 대응한다', () {
      final mapping = EntitlementSyncCodec.boolFieldByStorageKey;
      expect(mapping, hasLength(17));
      expect(mapping.values.toSet(), hasLength(17));
      expect(mapping[StorageKeys.socialInt1TreeOwned], 'socialInt1');
      expect(
        mapping[StorageKeys.koreanGrammarMiddleTreeOwned],
        'koreanGrammarMiddle',
      );
      expect(mapping[StorageKeys.historyWorldTreeOwned], 'historyWorld');
      expect(
        mapping[StorageKeys.historyFoundationTreeOwned],
        'historyFoundation',
      );
      expect(
        mapping[StorageKeys.historyStandardTreeOwned],
        'historyStandard',
      );
      expect(mapping[StorageKeys.nonfictionTreeOwned], 'nonfiction');
      expect(
        mapping[StorageKeys.englishGrammarCoreTreeOwned],
        'englishGrammarCore',
      );
      expect(
        mapping[StorageKeys.koreanVocabTreeElementaryOwned],
        'koreanVocabElementary',
      );
      expect(
        mapping[StorageKeys.koreanVocabTreeHigh3Owned],
        'koreanVocabHigh3',
      );
    });

    test('서버에 기록되지 않은 true 필드만 pending이다', () {
      final pending = EntitlementSyncCodec.pendingBoolFields(
        localOwnedByStorageKey: <String, bool>{
          StorageKeys.englishGrammarCoreTreeOwned: true,
        },
        syncedFields: <String>{},
      );
      expect(pending, <String>{'englishGrammarCore'});
      expect(
        EntitlementSyncCodec.pendingBoolFields(
          localOwnedByStorageKey: <String, bool>{
            StorageKeys.englishGrammarCoreTreeOwned: true,
          },
          syncedFields: <String>{'englishGrammarCore'},
        ),
        isEmpty,
      );
    });
  });

  group('한글 유료 단계', () {
    test('활동별 최댓값을 유지하고 잘못된 값은 무시하거나 제한한다', () {
      final local = EntitlementSyncCodec.normalizeHangulPaid(<String, Object>{
        'concept': 3,
        'foo': 9,
        'dictation': -1,
        'speech': 99,
        'word': '2',
      });
      final merged = EntitlementSyncCodec.mergeHangulPaid(local, <String, int>{
        'concept': 2,
        'word': 1,
      });
      expect(merged, <String, int>{'concept': 3, 'word': 1, 'speech': 3});
    });

    test('서버가 낮아도 로컬 단계와 서버 단계 모두 낮아지지 않는다', () {
      final merged = EntitlementSyncCodec.mergeHangulPaid(
        <String, int>{'concept': 3},
        <String, int>{'concept': 2, 'word': 1},
      );
      expect(merged, <String, int>{'concept': 3, 'word': 1});
      expect(
        EntitlementSyncCodec.pendingHangulPaid(
          local: <String, int>{'concept': 3},
          synced: <String, int>{'concept': 2},
        ),
        <String, int>{'concept': 3},
      );
    });
  });

  group('복원과 직접 해금', () {
    test('서버 이용권을 합집합으로 복원한다', () {
      final plan = EntitlementSyncCodec.restorePlan(
        localOwnedByStorageKey: <String, bool>{},
        localHangulPaid: <String, int>{'concept': 3},
        localDirectUnlocks: <String>{'M-1'},
        serverData: <String, dynamic>{
          'treePasses': <String, dynamic>{
            'englishGrammarModifiers': true,
            'koreanVocabHigh2': true,
            'hangulPaid': <String, dynamic>{'pronounce': 2},
          },
          'directUnlocks': <String>['SCI-3'],
        },
      );
      expect(
        plan.ownedByStorageKey[StorageKeys.englishGrammarModifiersTreeOwned],
        isTrue,
      );
      expect(
        plan.ownedByStorageKey[StorageKeys.koreanVocabTreeHigh2Owned],
        isTrue,
      );
      expect(plan.hangulPaid, <String, int>{'concept': 3, 'pronounce': 2});
      expect(plan.directUnlocks, <String>{'M-1', 'SCI-3'});
    });

    test('directUnlocks는 차집합·합집합이며 빈 id와 중복을 버린다', () {
      expect(
        EntitlementSyncCodec.pendingDirectUnlocks(
          local: <Object?>['a', 'b', 'c', '', 'b'],
          synced: <Object?>['a'],
        ),
        <String>{'b', 'c'},
      );
      expect(
        EntitlementSyncCodec.mergeDirectUnlocks(
          <Object?>['a', 'b', 'c'],
          <Object?>['a', 'z', '', 'z'],
        ),
        <String>{'a', 'b', 'c', 'z'},
      );
    });

    test('실패하면 synced를 바꾸지 않아 pending이고 성공 기록 뒤 비워진다', () {
      const local = <Object?>['W-1'];
      const before = EntitlementSetSyncState();
      expect(
        EntitlementSyncCodec.pendingDirectUnlocks(
          local: local,
          synced: before.directUnlocks,
        ),
        <String>{'W-1'},
      );
      const after = EntitlementSetSyncState(directUnlocks: <String>{'W-1'});
      expect(
        EntitlementSyncCodec.pendingDirectUnlocks(
          local: local,
          synced: after.directUnlocks,
        ),
        isEmpty,
      );
    });

    test('동기화 상태 JSON을 왕복한다', () {
      const state = EntitlementSetSyncState(
        hangulPaid: <String, int>{'concept': 3},
        directUnlocks: <String>{'B', 'A'},
      );
      final decoded = EntitlementSyncCodec.decodeSyncState(
        EntitlementSyncCodec.encodeSyncState(state),
      );
      expect(decoded.hangulPaid, state.hangulPaid);
      expect(decoded.directUnlocks, state.directUnlocks);
    });
  });
}
