import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('진도 요약에 사회 기록이 들어가고 다시 읽힌다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final records = SchoolRecordRepository(prefs);
    await records.save(subject: 'social', stageId: 'INT1-01', score: 80);
    await records.save(subject: 'social', stageId: 'INT2-03', score: 60);

    final social = records.summary('social');
    expect(social.levelsCompleted, 2);
    expect(social.bestAvgScore, 70);

    final summary = ProgressSummary(social: social);
    expect(summary.subjects['사회'], same(social));
    final restored = ProgressSummary.fromMap(summary.toMap());
    expect(restored.social.levelsCompleted, 2);
    expect(restored.social.bestAvgScore, 70);
    expect(ProgressSummary.fromMap({}).social.levelsCompleted, 0);
  });
}
