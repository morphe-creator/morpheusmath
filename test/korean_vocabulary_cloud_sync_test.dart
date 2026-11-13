import 'dart:convert';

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

CloudSyncService _service(
  SharedPreferences prefs,
  FakeFirebaseFirestore firestore,
) {
  return CloudSyncService(
    prefs: prefs,
    gamification: GamificationRepository(prefs),
    scores: TrainingScoreRepository(prefs),
    wordScores: WordScoreRepository(prefs),
    grammarScores: GrammarScoreRepository(prefs),
    firestoreOverride: firestore,
    userOverride: MockUser(uid: 'vocab-user', email: 'vocab@example.com'),
  );
}

void main() {
  test('일반 국어 어휘 학습 기록을 전용 서버 문서로 전송한다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabStars: jsonEncode({'elementary-01': 3}),
      StorageKeys.koreanVocabLearned: jsonEncode(['word-1']),
      StorageKeys.koreanVocabWrong: jsonEncode([
        {'id': 'word-2', 'streak': 0},
      ]),
      StorageKeys.koreanVocabFavorites: jsonEncode(['word-3']),
    });
    final prefs = await SharedPreferences.getInstance();
    final firestore = FakeFirebaseFirestore();
    final service = _service(prefs, firestore);
    addTearDown(service.dispose);

    service.markKoreanVocabularyChanged();
    await service.flushPushNow(reason: 'lifecycle-paused');

    final private = await firestore
        .collection('users')
        .doc('vocab-user')
        .collection('privateProgress')
        .doc('koreanVocab')
        .get();
    expect(private.exists, isTrue);
    expect(private.data()?['stars'], {'elementary-01': 3});
    expect(private.data()?['learnedIds'], ['word-1']);
    expect(private.data()?['favoriteIds'], ['word-3']);
    expect(service.hasPendingKoreanVocabularyPush, isFalse);

    final profile = await firestore.collection('users').doc('vocab-user').get();
    final progress = Map<String, dynamic>.from(
      profile.data()?['progress'] as Map,
    );
    final koreanVocab = Map<String, dynamic>.from(
      progress['koreanVocab'] as Map,
    );
    expect(koreanVocab['levelsCompleted'], 1);
  });

  test('로그인·재설치 시 국어 어휘 전용 서버 문서를 복원한다', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('users').doc('vocab-user').set({
      'progress': <String, dynamic>{},
    });
    await firestore
        .collection('users')
        .doc('vocab-user')
        .collection('privateProgress')
        .doc('koreanVocab')
        .set({
          'stars': {'middle-01': 2},
          'learnedIds': ['restored-word'],
          'wrongItems': <Object>[],
          'favoriteIds': ['restored-favorite'],
          'updatedAt': '2026-11-05T00:00:00Z',
        });
    final service = _service(prefs, firestore);
    addTearDown(service.dispose);

    await service.pullAndMergeProgress();

    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabStars)!), {
      'middle-01': 2,
    });
    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabLearned)!), [
      'restored-word',
    ]);
    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabFavorites)!), [
      'restored-favorite',
    ]);
  });
}
