import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_final_shard_rewards.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const stage = '중1-정수-01/final';
  test(
    'only completed final S at the same or higher grade consumes a roll',
    () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.learnerSchoolGrade: 'm1',
      });
      final prefs = await SharedPreferences.getInstance();
      final rolled = <String>[];
      Future<int?> claim({
        int grade = 7,
        String id = stage,
        bool s = true,
        int submitted = 10,
        int count = 10,
      }) => ElemFinalShardRewards.claim(
        prefs: prefs,
        contentGrade: grade,
        stageId: id,
        isS: s,
        submitted: submitted,
        questionCount: count,
        roll: (key) async {
          rolled.add(key);
          return 0;
        },
      );

      expect(await claim(grade: 6), isNull);
      expect(await claim(id: '중1-정수-01/adv3'), isNull);
      expect(await claim(s: false), isNull);
      expect(await claim(submitted: 9), isNull);
      expect(await claim(submitted: 0, count: 0), isNull);
      expect(
        ElemFinalShardRewards.mapNote(prefs, 7, stage),
        ElemFinalShardRewards.availableNote,
      );
      expect(rolled, isEmpty);

      expect(await claim(), 0);
      await prefs.reload();
      expect(
        ElemFinalShardRewards.mapNote(prefs, 7, stage),
        ElemFinalShardRewards.consumedNote,
      );
      expect(await claim(), isNull);
      expect(rolled, ['elem-final-shard::$stage']);

      final next = await claim(grade: 8, id: '중2-연립-01/final');
      expect(next, 0);
      expect(rolled.length, 2);
    },
  );

  test(
    'one payout even if the same assessment calls finish concurrently',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var calls = 0;
      Future<int?> claim() => ElemFinalShardRewards.claim(
        prefs: prefs,
        contentGrade: 7,
        stageId: stage,
        isS: true,
        submitted: 10,
        questionCount: 10,
        roll: (_) async {
          calls++;
          return 2;
        },
      );
      final results = await Future.wait([claim(), claim()]);
      expect(results.whereType<int>(), [2]);
      expect(calls, 1);
    },
  );
}
