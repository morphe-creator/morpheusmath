/// 제2외국어관 진도 저장 도우미.
///
/// [RevisedClassroomProgress]의 `second_language` 과목 네임스페이스를 사용한다.
/// 키 형식: `classroom_result_v1:second_language:<unitId>:<part>`
/// 예: `classroom_result_v1:second_language:hira_a:study`, `...:quiz`
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/revised_classroom_progress.dart';
import 'package:morpheusmath/features/social/presentation/revised_classroom_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class SecondLanguageProgress {
  static const subject = 'second_language';
  static const partStudy = 'concept';
  static const partQuiz = 'quiz';

  static String statusOf(
    BuildContext context,
    String unitId,
    String part,
    String fallback,
  ) => classroomStatus(context, subject, unitId, part, fallback);

  static int? scoreOf(BuildContext context, String unitId, String part) {
    try {
      final prefs = lessonContainerOf(context)?.read(sharedPreferencesProvider);
      return prefs == null ? null : bestScore(prefs, unitId, part);
    } on UnimplementedError {
      return null;
    }
  }

  static int bossStars(int? score) => switch (score) {
    null || < 60 => 0,
    < 80 => 1,
    < 100 => 2,
    _ => 3,
  };

  static bool isDone(BuildContext context, String unitId, String part) =>
      statusOf(context, unitId, part, '') != '';

  static void recordFromContext(
    BuildContext context, {
    required String unitId,
    required String part,
    required int correct,
    required int total,
  }) {
    classroomResult(context, subject, unitId, part)(correct, total);
  }

  static Future<void> recordDirect(
    SharedPreferences prefs, {
    required String unitId,
    required String part,
    required int correct,
    required int total,
  }) => RevisedClassroomProgress.record(
    prefs,
    subject: subject,
    unit: unitId,
    part: part,
    correct: correct,
    total: total,
  );

  static int? bestScore(SharedPreferences prefs, String unitId, String part) =>
      prefs.getInt('classroom_result_v1:$subject:$unitId:$part');
}
