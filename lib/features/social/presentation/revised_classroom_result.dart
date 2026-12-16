import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/revised_classroom_progress.dart';

SharedPreferences? _classroomPrefs(BuildContext context) {
  try {
    return lessonContainerOf(context)?.read(sharedPreferencesProvider);
  } on UnimplementedError {
    return null; // A standalone preview may not install account storage.
  }
}

String classroomStatus(
  BuildContext context,
  String subject,
  String unit,
  String part,
  String fallback,
) {
  final prefs = _classroomPrefs(context);
  if (prefs == null) return fallback;
  final score = prefs.getInt('classroom_result_v1:$subject:$unit:$part');
  if (score == null) return fallback;
  return part == 'concept' ? '학습 완료' : '최고 $score점';
}

void Function(int, int) classroomResult(
  BuildContext context,
  String subject,
  String unit,
  String part,
) {
  final prefs = _classroomPrefs(context);
  final owner = prefs?.getString(StorageKeys.progressOwnerUid);
  return (correct, total) {
    if (prefs == null ||
        owner != prefs.getString(StorageKeys.progressOwnerUid)) {
      return;
    }
    unawaited(
      RevisedClassroomProgress.record(
        prefs,
        subject: subject,
        unit: unit,
        part: part,
        correct: correct,
        total: total,
      ).catchError((Object error, StackTrace stack) {
        debugPrint('Classroom result could not be saved: $error');
      }),
    );
  };
}
