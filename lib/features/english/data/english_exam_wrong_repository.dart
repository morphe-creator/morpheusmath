import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english/data/english_wrong_repository.dart';
import 'package:morpheusmath/features/english/domain/retry_question_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

final englishExamWrongRepositoryProvider = Provider<EnglishExamWrongRepository>(
  (ref) => EnglishExamWrongRepository(ref.watch(sharedPreferencesProvider)),
);

/// 실전 종합 시험·종합 유형에서 틀린 문항.
class EnglishExamWrongRecord {
  const EnglishExamWrongRecord({
    required this.id,
    required this.examQuestionId,
    required this.passageId,
    required this.passageTitle,
    required this.question,
    required this.userSelectedIndex,
    this.timestamp,
    this.correctStreak = 0,
  });

  final String id;
  final String examQuestionId;
  final String passageId;
  final String passageTitle;
  final Map<String, dynamic> question;
  final int userSelectedIndex;
  final DateTime? timestamp;
  final int correctStreak;

  String get key => examQuestionId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'examQuestionId': examQuestionId,
        'passageId': passageId,
        'passageTitle': passageTitle,
        'question': question,
        'userSelectedIndex': userSelectedIndex,
        'timestamp': timestamp?.toIso8601String(),
        'correctStreak': correctStreak,
      };

  static EnglishExamWrongRecord? fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final eqId = json['examQuestionId'] as String?;
    final pid = json['passageId'] as String?;
    final title = json['passageTitle'] as String?;
    final q = json['question'];
    final sel = json['userSelectedIndex'];
    if (id == null || eqId == null || pid == null || title == null || q is! Map) {
      return null;
    }
    return EnglishExamWrongRecord(
      id: id,
      examQuestionId: eqId,
      passageId: pid,
      passageTitle: title,
      question: Map<String, dynamic>.from(q),
      userSelectedIndex: (sel as num?)?.toInt() ?? 0,
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()),
      correctStreak: (json['correctStreak'] as num?)?.toInt() ?? 0,
    );
  }
}

class EnglishExamWrongRepository {
  EnglishExamWrongRepository(this._prefs);

  final SharedPreferences _prefs;
  static const maxRecords = 200;

  List<EnglishExamWrongRecord> loadAll() {
    final raw = _prefs.getString(StorageKeys.englishExamWrongPool);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list
          .map((e) => EnglishExamWrongRecord.fromJson(e as Map<String, dynamic>))
          .whereType<EnglishExamWrongRecord>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAll(List<EnglishExamWrongRecord> items) async {
    await _prefs.setString(
      StorageKeys.englishExamWrongPool,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addWrong({
    required Map<String, dynamic> question,
    required int userSelectedIndex,
  }) async {
    final examQuestionId = (question['_examQuestionId'] ?? '').toString();
    if (examQuestionId.isEmpty) return;

    final passageId = (question['_passageId'] ?? '').toString();
    final passageTitle = (question['_passageTitle'] ?? '').toString();
    if (passageId.isEmpty) return;

    final record = EnglishExamWrongRecord(
      id: '${DateTime.now().millisecondsSinceEpoch}_$examQuestionId',
      examQuestionId: examQuestionId,
      passageId: passageId,
      passageTitle: passageTitle,
      question: Map<String, dynamic>.from(question),
      userSelectedIndex: userSelectedIndex,
      timestamp: DateTime.now(),
    );

    final current = loadAll();
    current.removeWhere((r) => r.examQuestionId == examQuestionId);
    current.add(record);
    if (current.length > maxRecords) {
      current.removeRange(0, current.length - maxRecords);
    }
    await _saveAll(current);
  }

  Future<void> recordRetryCorrect(String questionId) async {
    final records = loadAll();
    final index = records.indexWhere((record) => record.examQuestionId == questionId);
    if (index < 0) return;
    final previous = records[index];
    if (previous.correctStreak >= 2) {
      records.removeAt(index);
    } else {
      records[index] = EnglishExamWrongRecord(
        id: previous.id,
        examQuestionId: previous.examQuestionId,
        passageId: previous.passageId,
        passageTitle: previous.passageTitle,
        question: previous.question,
        userSelectedIndex: previous.userSelectedIndex,
        timestamp: previous.timestamp,
        correctStreak: previous.correctStreak + 1,
      );
    }
    await _saveAll(records);
  }

  List<Map<String, dynamic>> questionsForRetry() {
    final records = loadAll();
    return RetryQuestionUtils.prepareForRetry(
      records.map((r) => r.question),
    );
  }

  /// Specific-passage wrongs only.
  List<EnglishExamWrongRecord> loadForPassage(String passageId) {
    if (passageId.isEmpty) return [];
    return loadAll().where((r) => r.passageId == passageId).toList();
  }

  List<Map<String, dynamic>> questionsForRetryForPassage(String passageId) {
    final records = loadForPassage(passageId);
    return RetryQuestionUtils.prepareForRetry(
      records.map((r) => r.question),
    );
  }

  Future<void> remove(String id) async {
    final current = loadAll()..removeWhere((r) => r.id == id);
    await _saveAll(current);
  }

  /// Clear wrongs for one passage only (independent of clearAll).
  Future<void> clearForPassage(String passageId) async {
    if (passageId.isEmpty) return;
    final current = loadAll()..removeWhere((r) => r.passageId == passageId);
    await _saveAll(current);
  }

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.englishExamWrongPool);
  }
}

/// 오답 풀 갱신 시 리스트 화면 배지 등에 사용.
void notifyEnglishWrongPoolChanged(WidgetRef ref) {
  ref.read(englishWrongRefreshProvider.notifier).refresh();
}