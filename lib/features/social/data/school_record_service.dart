import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';

Future<void> recordSchoolLesson(
  WidgetRef ref, {
  required String subject,
  required String stageId,
  required int correct,
  required int total,
}) async {
  if (total <= 0) return;
  final records = SchoolRecordRepository(ref.read(sharedPreferencesProvider));
  final sync = ref.read(cloudSyncServiceProvider);
  final assignments = ref.read(assignmentRepositoryProvider);
  final score = (correct * 100 / total).round();
  try {
    await records.save(subject: subject, stageId: stageId, score: score);
    sync.schedulePush();
    await assignments.checkOpenAssignmentsAndNotify(
      stageId: stageId,
      subject: subject,
      score: score,
    );
  } catch (e) {
    debugPrint('recordSchoolLesson: $e');
  }
}
