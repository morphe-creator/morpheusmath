import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/social/data/progress_ownership.dart';
import 'package:morpheusmath/features/social/data/revised_classroom_progress.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> prefs(Map<String, Object> data) async {
  SharedPreferences.setMockInitialValues(data);
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'revised progress round trips on the same account and preserves older records',
    () async {
      final source = await prefs({
        StorageKeys.progressOwnerUid: 'same',
        StorageKeys.lessonBestStarsV1:
            '{"socialInt1|INT1-08|practice":3,"nonfiction|PH-01|exam":2}',
        'mid_social_v1:ms101:node:step-01': true,
        'elem_social_v1:es01:set1': 7,
        'high_soc_v2:SAC-01:done': 3,
        'mid_sci_v2_u01:done': 5,
        'high_sci_v2:ESYS22-01:done': 2,
        'high_is_c1_u01:concept': true,
        'elem_science_progress_v1': '{"s01:concept":0,"s01:game":2}',
        'informatics_progress_v1/same/INF-01/practicalOne': '4/5',
        'informatics_progress_v1/other/AIB-01/practicalOne': '5/5',
        'unrelated': true,
        'mid_social_v1:ms101:node:step-01__uid_other': true,
      });
      await RevisedClassroomProgress.record(
        source,
        subject: 'social',
        unit: 'WCG-01',
        part: 'ox',
        correct: 0,
        total: 10,
      );
      final packet = RevisedClassroomProgress.export(source);
      expect(packet, hasLength(11));
      expect(packet, isNot(contains('info|AIB-01/practicalOne')));
      expect(packet, isNot(contains('unrelated')));

      final target = await prefs({
        StorageKeys.progressOwnerUid: 'same',
        StorageKeys.lessonBestStarsV1: '{"nonfiction|PH-01|exam":2}',
        'mid_sci_v2_u01:done': 7,
        'informatics_progress_v1/same/INF-01/practicalOne': '3/5',
      });
      // The old school reader can preserve the opaque rows, but separate
      // them in the current app so they don't become a public subject summary.
      final legacy = {
        'social': {
          'INT1-01': {'score': 90},
        },
        RevisedClassroomProgress.section: packet,
      };
      final payload = jsonDecode(jsonEncode(legacy)) as Map<String, dynamic>;
      await RevisedClassroomProgress.restore(
        target,
        payload.remove(RevisedClassroomProgress.section),
      );
      final school = SchoolRecordRepository(target);
      await school.mergeStoredRecords(payload);
      await RevisedClassroomProgress.restore(target, packet);
      expect(school.summary('social').levelsCompleted, 1);
      expect(
        school.exportAll(),
        isNot(contains(RevisedClassroomProgress.section)),
      );
      expect(target.getBool('mid_social_v1:ms101:node:step-01'), isTrue);
      expect(target.getInt('high_soc_v2:SAC-01:done'), 3);
      expect(target.getInt('elem_social_v1:es01:set1'), 7);
      expect(target.getInt('mid_sci_v2_u01:done'), 7);
      expect(target.getInt('high_sci_v2:ESYS22-01:done'), 2);
      expect(target.getBool('high_is_c1_u01:concept'), isTrue);
      expect(target.getInt('classroom_result_v1:social:WCG-01:ox'), 0);
      expect(
        target.getString('informatics_progress_v1/same/INF-01/practicalOne'),
        '4/5',
      );
      expect(
        target.containsKey('informatics_progress_v1/same/AIB-01/practicalOne'),
        isFalse,
      );
      expect(jsonDecode(target.getString(StorageKeys.lessonBestStarsV1)!), {
        'nonfiction|PH-01|exam': 2,
        'socialInt1|INT1-08|practice': 3,
      });
      expect(jsonDecode(target.getString('elem_science_progress_v1')!), {
        's01:concept': 0,
        's01:game': 2,
      });
    },
  );

  test(
    'concurrent payload merge keeps the greater result and rejects unrelated input on restore',
    () async {
      final target = await prefs({StorageKeys.progressOwnerUid: 'same'});
      const key = 'classroom_result_v1:social:WCG-01:ox';
      final remote = <String, dynamic>{
        key: {'score': 90, 'value': 90},
        'mastery|nonfiction|PH-01|exam': {'score': 3, 'value': 3},
        StorageKeys.redStars: {'score': 999, 'value': 999},
        'mid_social_v1:ms101:concept': {'score': 2, 'value': 2},
      };
      await RevisedClassroomProgress.restore(
        target,
        RevisedClassroomProgress.mergeRecords(remote, {
          key: {'score': 80, 'value': 80},
        }),
      );
      expect(target.getInt(key), 90);
      expect(target.containsKey(StorageKeys.redStars), isFalse);
      expect(target.containsKey(StorageKeys.lessonBestStarsV1), isFalse);
      expect(target.containsKey('mid_social_v1:ms101:concept'), isFalse);
    },
  );

  test(
    'new social records are isolated when switching accounts and restored when switching back',
    () async {
      final p = await prefs({
        StorageKeys.progressOwnerUid: 'A',
        StorageKeys.lessonBestStarsV1: '{"socialInt2|INT2-01|practice":2}',
        'high_soc_v2:WCG-01:done': 4,
        'mid_social_v1:ms101:node:step': true,
        'informatics_progress_v1/A/INF-01/ox': '9/10',
      });
      final ownership = ProgressOwnership(p);
      await ownership.useServerForAccount('B');
      expect(RevisedClassroomProgress.export(p), isEmpty);
      expect(p.getString(StorageKeys.lessonBestStarsV1), isNull);
      await RevisedClassroomProgress.record(
        p,
        subject: 'social',
        unit: 'WCG-02',
        part: 'ox',
        correct: 6,
        total: 10,
      );
      await ownership.useServerForAccount('A');
      expect(p.getInt('high_soc_v2:WCG-01:done'), 4);
      expect(p.getBool('mid_social_v1:ms101:node:step'), isTrue);
      expect(p.containsKey('classroom_result_v1:social:WCG-02:ox'), isFalse);
      expect(RevisedClassroomProgress.export(p), contains('info|INF-01/ox'));
    },
  );

  test(
    'server save and restore paths transfer revised social without replacing legacy nonfiction',
    () async {
      final firestore = FakeFirebaseFirestore();
      final user = MockUser(uid: 'test-uid', email: 'student@example.com');
      final profile = firestore.collection('users').doc(user.uid);
      await profile.set({'uid': user.uid});
      final private = profile.collection('privateProgress');
      await private.doc('nonfiction').set({
        'stars': {'nonfiction|PH-01|exam': 3},
      });
      await private.doc('school').set({
        'records': {
          'social': {
            'INT1-01': {'score': 80},
          },
        },
      });

      CloudSyncService service(SharedPreferences p) => CloudSyncService(
        prefs: p,
        gamification: GamificationRepository(p),
        scores: TrainingScoreRepository(p),
        wordScores: WordScoreRepository(p),
        grammarScores: GrammarScoreRepository(p),
        firestoreOverride: firestore,
        userOverride: user,
      );

      final deviceA = await prefs({
        StorageKeys.progressOwnerUid: user.uid,
        StorageKeys.lessonBestStarsV1: '{"socialInt2|INT2-01|practice":2}',
        'mid_social_v1:ms101:node:step': true,
      });
      await RevisedClassroomProgress.record(
        deviceA,
        subject: 'social',
        unit: 'WCG-01',
        part: 'ox',
        correct: 8,
        total: 10,
      );
      final sender = service(deviceA);
      addTearDown(sender.dispose);
      expect(await sender.saveProgressEverywhere(), contains('서버 백업 대상'));
      final school =
          (await private.doc('school').get()).data()!['records'] as Map;
      expect(school['social'], contains('INT1-01'));
      final exact = school[RevisedClassroomProgress.section] as Map;
      expect(exact['classroom_result_v1:social:WCG-01:ox']['value'], 80);
      final public = (await profile.get()).data()!;
      expect(
        jsonEncode(public),
        isNot(contains(RevisedClassroomProgress.section)),
      );

      final deviceB = await prefs({StorageKeys.progressOwnerUid: user.uid});
      final receiver = service(deviceB);
      addTearDown(receiver.dispose);
      await receiver.pullAndMergeProgress();
      expect(deviceB.getBool('mid_social_v1:ms101:node:step'), isTrue);
      expect(deviceB.getInt('classroom_result_v1:social:WCG-01:ox'), 80);
      final mastery =
          jsonDecode(deviceB.getString(StorageKeys.lessonBestStarsV1)!) as Map;
      expect(mastery['socialInt2|INT2-01|practice'], 2);
      expect(mastery['nonfiction|PH-01|exam'], 3);
    },
  );
}
