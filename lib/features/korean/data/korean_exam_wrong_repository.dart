import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english/domain/retry_question_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

final koreanExamWrongRepositoryProvider = Provider<KoreanExamWrongRepository>(
  (ref) => KoreanExamWrongRepository(ref.watch(sharedPreferencesProvider)),
);

/// 국어 비문학 문제제작 오답 풀 갱신 (리스트·배지).
final koreanWrongRefreshProvider =
    NotifierProvider<KoreanWrongRefreshNotifier, int>(
  KoreanWrongRefreshNotifier.new,
);

class KoreanWrongRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

/// 국어 종합·유형 풀이에서 틀린 문항 (영어 실전 오답 풀과 분리).
class KoreanExamWrongRecord {
  const KoreanExamWrongRecord({
    required this.id,
    required this.examQuestionId,
    required this.passageId,
    required this.passageTitle,
    required this.question,
    required this.userSelectedIndex,
    this.timestamp,
  });

  final String id;
  final String examQuestionId;
  final String passageId;
  final String passageTitle;
  final Map<String, dynamic> question;
  final int userSelectedIndex;
  final DateTime? timestamp;

  String get key => examQuestionId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'examQuestionId': examQuestionId,
        'passageId': passageId,
        'passageTitle': passageTitle,
        'question': question,
        'userSelectedIndex': userSelectedIndex,
        'timestamp': timestamp?.toIso8601String(),
      };

  static KoreanExamWrongRecord? fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final eqId = json['examQuestionId'] as String?;
    final pid = json['passageId'] as String?;
    final title = json['passageTitle'] as String?;
    final q = json['question'];
    final sel = json['userSelectedIndex'];
    if (id == null || eqId == null || pid == null || title == null || q is! Map) {
      return null;
    }
    return KoreanExamWrongRecord(
      id: id,
      examQuestionId: eqId,
      passageId: pid,
      passageTitle: title,
      question: Map<String, dynamic>.from(q),
      userSelectedIndex: (sel as num?)?.toInt() ?? 0,
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()),
    );
  }
}

class KoreanExamWrongRepository {
  KoreanExamWrongRepository(this._prefs);

  final SharedPreferences _prefs;
  static const maxRecords = 200;

  List<KoreanExamWrongRecord> loadAll() {
    final raw = _prefs.getString(StorageKeys.koreanExamWrongPool);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list
          .map((e) => KoreanExamWrongRecord.fromJson(e as Map<String, dynamic>))
          .whereType<KoreanExamWrongRecord>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAll(List<KoreanExamWrongRecord> items) async {
    await _prefs.setString(
      StorageKeys.koreanExamWrongPool,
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

    final record = KoreanExamWrongRecord(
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

  List<Map<String, dynamic>> questionsForRetry() {
    final records = loadAll();
    return RetryQuestionUtils.prepareForRetry(
      records.map((r) => r.question),
    );
  }

  bool containsExamQuestion(String examQuestionId) {
    if (examQuestionId.isEmpty) return false;
    return loadAll().any((r) => r.examQuestionId == examQuestionId);
  }

  List<KoreanExamWrongRecord> loadForPassage(String passageId) {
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

  Future<void> clearForPassage(String passageId) async {
    if (passageId.isEmpty) return;
    final current = loadAll()..removeWhere((r) => r.passageId == passageId);
    await _saveAll(current);
  }

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.koreanExamWrongPool);
  }
}

void notifyKoreanWrongPoolChanged(WidgetRef ref) {
  ref.read(koreanWrongRefreshProvider.notifier).refresh();
}
