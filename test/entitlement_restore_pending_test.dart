import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<CloudSyncService> _service(
  SharedPreferences prefs,
  FakeFirebaseFirestore firestore,
) async {
  final service = CloudSyncService(
    prefs: prefs,
    gamification: GamificationRepository(prefs),
    scores: TrainingScoreRepository(prefs),
    wordScores: WordScoreRepository(prefs),
    grammarScores: GrammarScoreRepository(prefs),
    firestoreOverride: firestore,
    userOverride: MockUser(uid: 'user-a', email: 'a@example.com'),
  );
  addTearDown(service.dispose);
  return service;
}

void main() {
  const serverDoc = <String, dynamic>{
    'treePasses': <String, dynamic>{
      'englishGrammarCore': true,
      'koreanVocabHigh2': true,
      'hangulPaid': <String, dynamic>{'concept': 2, 'pronounce': 1},
    },
    'directUnlocks': <String>['E-TEST-1', 'E-TEST-2'],
  };

  test('서버 이용권을 복원하면 올릴 것이 남지 않는다(hasPendingTreePasses == false)', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('user-a').set(serverDoc);
    final service = await _service(prefs, firestore);

    await service.pullAndMergeStars();

    expect(prefs.getBool(StorageKeys.englishGrammarCoreTreeOwned), isTrue);
    expect(prefs.getBool(StorageKeys.koreanVocabTreeHigh2Owned), isTrue);
    expect(service.hasPendingTreePasses, isFalse);

    // 올릴 것이 없으니 서버 문서는 그대로다.
    expect(await service.pushTreePasses(), isTrue);
    final after = await firestore.collection('users').doc('user-a').get();
    expect(after.data()?['directUnlocks'], <String>['E-TEST-1', 'E-TEST-2']);
  });

  test('기기에서 먼저 산 이용권이 서버에도 있으면 복원 뒤 pending이 아니다', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.englishGrammarCoreTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('user-a').set(serverDoc);
    final service = await _service(prefs, firestore);
    expect(service.hasPendingTreePasses, isTrue);

    await service.pullAndMergeStars();

    expect(service.hasPendingTreePasses, isFalse);
  });

  test('서버에 없는 로컬 이용권은 복원 뒤에도 pending으로 남는다', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.koreanVocabTreeHigh3Owned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('user-a').set(serverDoc);
    final service = await _service(prefs, firestore);

    await service.pullAndMergeStars();

    expect(service.hasPendingTreePasses, isTrue);
    expect(await service.pushTreePasses(), isTrue);
    expect(service.hasPendingTreePasses, isFalse);
  });
}
