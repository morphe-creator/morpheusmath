import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/entrance_exam/presentation/entrance_application_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('입학 원서는 학년이 없을 때 최초 한 번만 자동으로 연다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    expect(
      await claimFirstEntranceApplicationPrompt(prefs: prefs, grade: null),
      isTrue,
    );
    expect(prefs.getBool(StorageKeys.entranceApplicationPromptedV1), isTrue);
    expect(
      await claimFirstEntranceApplicationPrompt(prefs: prefs, grade: null),
      isFalse,
    );
  });

  test('이미 학년이 있으면 자동 원서를 열지 않고 확인 완료로 기록한다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    expect(
      await claimFirstEntranceApplicationPrompt(
        prefs: prefs,
        grade: LearnerGradeChoice.e4,
      ),
      isFalse,
    );
    expect(prefs.getBool(StorageKeys.entranceApplicationPromptedV1), isTrue);
  });
}
