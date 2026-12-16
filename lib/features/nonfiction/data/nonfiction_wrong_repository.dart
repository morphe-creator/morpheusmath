import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_cloud_progress.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

class NonfictionWrongRecord {
  const NonfictionWrongRecord({
    required this.unitId,
    required this.layer,
    required this.questionNo,
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    required this.pickedIndex,
    required this.explanation,
    required this.savedAtMs,
    this.displayOrder = const [],
    this.correctStreak = 0,
  });

  final String unitId;
  final String layer;
  final int questionNo;
  final String prompt;
  final List<String> choices;
  final int answerIndex;
  final int pickedIndex;
  final String explanation;
  final int savedAtMs;

  /// 틀렸을 때 화면에 보였던 보기 순서(`[화면 칸] = 원고 보기 번호`).
  /// 예전 기록에는 없으니 비어 있으면 원고 순서로 본다.
  final List<int> displayOrder;
  final int correctStreak;

  String get key => '$unitId|$layer|$questionNo';

  Map<String, Object?> toJson() => {
    'unitId': unitId,
    'layer': layer,
    'questionNo': questionNo,
    'prompt': prompt,
    'choices': choices,
    'answerIndex': answerIndex,
    'pickedIndex': pickedIndex,
    'explanation': explanation,
    'savedAtMs': savedAtMs,
    'correctStreak': correctStreak,
    if (displayOrder.isNotEmpty) 'displayOrder': displayOrder,
  };

  factory NonfictionWrongRecord.fromJson(Map<String, dynamic> json) {
    return NonfictionWrongRecord(
      unitId: json['unitId'] as String? ?? '',
      layer: json['layer'] as String? ?? '',
      questionNo: (json['questionNo'] as num?)?.toInt() ?? 0,
      prompt: json['prompt'] as String? ?? '',
      choices: [
        for (final item in json['choices'] as List? ?? const [])
          item.toString(),
      ],
      answerIndex: (json['answerIndex'] as num?)?.toInt() ?? 0,
      pickedIndex: (json['pickedIndex'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String? ?? '',
      savedAtMs: (json['savedAtMs'] as num?)?.toInt() ?? 0,
      correctStreak: (json['correctStreak'] as num?)?.toInt() ?? 0,
      displayOrder: [
        for (final item in json['displayOrder'] as List? ?? const [])
          if (item is num) item.toInt(),
      ],
    );
  }

  NonfictionWrongRecord copyWith({
    int? pickedIndex,
    int? savedAtMs,
    List<int>? displayOrder,
    int? correctStreak,
  }) {
    return NonfictionWrongRecord(
      unitId: unitId,
      layer: layer,
      questionNo: questionNo,
      prompt: prompt,
      choices: choices,
      answerIndex: answerIndex,
      pickedIndex: pickedIndex ?? this.pickedIndex,
      explanation: explanation,
      savedAtMs: savedAtMs ?? this.savedAtMs,
      displayOrder: displayOrder ?? this.displayOrder,
      correctStreak: correctStreak ?? this.correctStreak,
    );
  }
}

/// 오답 기록을 카탈로그 문항으로 되돌린다. 지문·보기를 그대로 쓰려면 원본 객체를 써야 한다.
NonfictionQuestion? nonfictionQuestionForWrong(NonfictionWrongRecord record) {
  final unit = NonfictionCatalog.byId(record.unitId);
  if (unit == null) return null;
  final source = switch (record.layer) {
    'passage' => unit.passageQuestions,
    'overview' => [...unit.checkQuestions, ...unit.passageQuestions],
    _ => unit.checkQuestions,
  };
  for (final question in source) {
    if (question.no == record.questionNo) return question;
  }
  for (final question in [...unit.checkQuestions, ...unit.passageQuestions]) {
    if (question.prompt == record.prompt) return question;
  }
  return null;
}

NonfictionQuestion nonfictionQuestionFromWrong(NonfictionWrongRecord record) {
  return nonfictionQuestionForWrong(record) ??
      NonfictionQuestion(
        no: record.questionNo,
        prompt: record.prompt,
        choices: record.choices,
        answerIndex: record.answerIndex,
        explanation: record.explanation,
      );
}

final nonfictionWrongRefreshProvider =
    NotifierProvider<NonfictionWrongRefreshNotifier, int>(
      NonfictionWrongRefreshNotifier.new,
    );

class NonfictionWrongRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

class NonfictionWrongRepository {
  NonfictionWrongRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _max = 400;

  List<NonfictionWrongRecord> load() {
    final raw = _prefs.getString(StorageKeys.nonfictionWrongPool);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return [
        for (final item in list)
          if (item is Map)
            NonfictionWrongRecord.fromJson(item.cast<String, dynamic>()),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _write(List<NonfictionWrongRecord> records) async {
    final trimmed = records.length > _max
        ? records.sublist(records.length - _max)
        : records;
    await _prefs.setString(
      StorageKeys.nonfictionWrongPool,
      jsonEncode([for (final record in trimmed) record.toJson()]),
    );
    await _prefs.setString(
      StorageKeys.nonfictionWrongUpdatedAt,
      DateTime.now().toIso8601String(),
    );
    NonfictionCloudProgress.notifyChanged();
  }

  static Future<void> applyCaptured({
    required SharedPreferences prefs,
    required List<NonfictionWrongRecord> captured,
    required void Function() onChanged,
  }) async {
    if (captured.isEmpty) return;
    final repo = NonfictionWrongRepository(prefs);
    final current = [...repo.load()];
    for (final record in captured) {
      current.removeWhere((entry) => entry.key == record.key);
      current.add(record.copyWith(correctStreak: 0));
    }
    await repo._write(current);
    onChanged();
  }

  Future<void> remove(String key) async {
    await _write([
      for (final record in load())
        if (record.key != key) record,
    ]);
  }

  /// 다시 풀기에서 연속 3회 맞으면 빠지고, 다시 틀리면 0회부터 시작한다.
  Future<void> applyRetry({
    required Set<String> correctKeys,
    required Map<String, int> stillWrongPicked,
    Map<String, List<int>> stillWrongOrder = const {},
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final next = <NonfictionWrongRecord>[];
    for (final record in load()) {
      if (correctKeys.contains(record.key)) {
        if (record.correctStreak < 2) {
          next.add(record.copyWith(correctStreak: record.correctStreak + 1));
        }
        continue;
      }
      final picked = stillWrongPicked[record.key];
      next.add(
        picked == null
            ? record
            : record.copyWith(
                pickedIndex: picked,
                correctStreak: 0,
                savedAtMs: now,
                displayOrder: stillWrongOrder[record.key],
              ),
      );
    }
    await _write(next);
  }

  Future<void> clear() async {
    await _prefs.remove(StorageKeys.nonfictionWrongPool);
    await _prefs.setString(
      StorageKeys.nonfictionWrongUpdatedAt,
      DateTime.now().toIso8601String(),
    );
    NonfictionCloudProgress.notifyChanged();
  }
}

final nonfictionWrongRecordsProvider = Provider<List<NonfictionWrongRecord>>((
  ref,
) {
  ref.watch(nonfictionWrongRefreshProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return NonfictionWrongRepository(prefs).load();
});
