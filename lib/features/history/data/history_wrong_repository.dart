import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum HistoryWrongClassroom {
  foundation,
  standard,
  world;

  String get titleKo => switch (this) {
        foundation => '중등한국사',
        standard => '고등한국사',
        world => '세계사',
      };

  static HistoryWrongClassroom parse(String? raw) {
    return HistoryWrongClassroom.values.firstWhere(
      (value) => value.name == raw,
      orElse: () => HistoryWrongClassroom.foundation,
    );
  }

  static HistoryWrongClassroom? ofLevelId(String levelId) {
    if (levelId.startsWith('HST2')) return foundation;
    if (levelId.startsWith('HST1')) return standard;
    return null;
  }
}

class HistoryWrongLabels {
  const HistoryWrongLabels({
    required this.topicId,
    required this.topicTitleKo,
    required this.zoneId,
    required this.zoneTitleKo,
  });

  final String topicId;
  final String topicTitleKo;
  final String zoneId;
  final String zoneTitleKo;
}

class HistoryWrongRecord {
  const HistoryWrongRecord({
    required this.itemId,
    required this.classroom,
    required this.topicId,
    required this.topicTitleKo,
    required this.zoneId,
    required this.zoneTitleKo,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    required this.lastPickedIndex,
    required this.wrongCount,
    required this.lastWrongAt,
    this.correctStreak = 0,
  });

  final String itemId;
  final HistoryWrongClassroom classroom;
  final String topicId;
  final String topicTitleKo;
  final String zoneId;
  final String zoneTitleKo;
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final int lastPickedIndex;
  final int wrongCount;
  final DateTime lastWrongAt;
  final int correctStreak;

  SciencePredictItem toItem() => SciencePredictItem(
        id: itemId,
        question: question,
        choices: List<String>.of(choices),
        correctIndex: correctIndex,
        why: explanation,
        keepChoiceOrder: true,
      );

  HistoryWrongRecord copyWith({
    int? lastPickedIndex,
    int? wrongCount,
    DateTime? lastWrongAt,
    int? correctStreak,
  }) =>
      HistoryWrongRecord(
        itemId: itemId,
        classroom: classroom,
        topicId: topicId,
        topicTitleKo: topicTitleKo,
        zoneId: zoneId,
        zoneTitleKo: zoneTitleKo,
        question: question,
        choices: choices,
        correctIndex: correctIndex,
        explanation: explanation,
        lastPickedIndex: lastPickedIndex ?? this.lastPickedIndex,
        wrongCount: wrongCount ?? this.wrongCount,
        lastWrongAt: lastWrongAt ?? this.lastWrongAt,
        correctStreak: correctStreak ?? this.correctStreak,
      );

  Map<String, Object?> toJson() => {
        'itemId': itemId,
        'classroom': classroom.name,
        'topicId': topicId,
        'topicTitleKo': topicTitleKo,
        'zoneId': zoneId,
        'zoneTitleKo': zoneTitleKo,
        'question': question,
        'choices': choices,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'lastPickedIndex': lastPickedIndex,
        'wrongCount': wrongCount,
        'lastWrongAt': lastWrongAt.toUtc().toIso8601String(),
        'correctStreak': correctStreak,
      };

  static HistoryWrongRecord? fromJson(Map<String, dynamic> json) {
    final itemId = json['itemId'] as String?;
    final question = json['question'] as String?;
    final choicesRaw = json['choices'];
    if (itemId == null ||
        itemId.isEmpty ||
        question == null ||
        choicesRaw is! List) {
      return null;
    }
    final choices = [
      for (final choice in choicesRaw)
        if (choice is String) choice,
    ];
    if (choices.isEmpty) return null;
    final parsedAt = DateTime.tryParse(json['lastWrongAt'] as String? ?? '');
    return HistoryWrongRecord(
      itemId: itemId,
      classroom: HistoryWrongClassroom.parse(json['classroom'] as String?),
      topicId: (json['topicId'] as String?) ?? '',
      topicTitleKo: (json['topicTitleKo'] as String?) ?? '',
      zoneId: (json['zoneId'] as String?) ?? '',
      zoneTitleKo: (json['zoneTitleKo'] as String?) ?? '',
      question: question,
      choices: choices,
      correctIndex: (json['correctIndex'] as num?)?.toInt() ?? 0,
      explanation: (json['explanation'] as String?) ?? '',
      lastPickedIndex: (json['lastPickedIndex'] as num?)?.toInt() ?? -1,
      wrongCount: (json['wrongCount'] as num?)?.toInt() ?? 1,
      correctStreak: (json['correctStreak'] as num?)?.toInt() ?? 0,
      lastWrongAt: parsedAt?.toUtc() ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

final historyWrongRefreshProvider =
    NotifierProvider<HistoryWrongRefreshNotifier, int>(
  HistoryWrongRefreshNotifier.new,
);

class HistoryWrongRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

final historyWrongRepositoryProvider = Provider<HistoryWrongRepository>((ref) {
  HistoryWrongRepository.globalListener = () {
    ref.read(historyWrongRefreshProvider.notifier).refresh();
  };
  return HistoryWrongRepository(
    ref.watch(sharedPreferencesProvider),
    onChanged: HistoryWrongRepository.globalListener,
  );
});

class HistoryWrongRepository {
  HistoryWrongRepository(this._prefs, {this.onChanged});

  final SharedPreferences _prefs;
  final void Function()? onChanged;

  static void Function()? globalListener;

  static final _topicIdPattern = RegExp(r'^(HST[12]-\d{3}-\d{2})');


  static Future<void> applyCaptured({
    required HistoryWrongClassroom classroom,
    required SciencePredictItem item,
    required int? pickedIndex,
    required bool correct,
    HistoryWrongLabels? labels,
    String? levelId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final repo = HistoryWrongRepository(
      prefs,
      onChanged: globalListener,
    );
    await repo.applyOne(
      classroom: classroom,
      item: item,
      pickedIndex: pickedIndex,
      correct: correct,
      levelId: levelId,
      labels: labels,
    );
  }
  static Future<void> applyExam({
    required HistoryWrongClassroom classroom,
    required List<SciencePredictItem> items,
    required List<int?> answers,
    bool review = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final repo = HistoryWrongRepository(
      prefs,
      onChanged: globalListener,
    );
    await repo.applyAnswers(
      classroom: classroom,
      items: items,
      answers: answers,
      review: review,
    );
  }

  static HistoryWrongLabels labelsFor({
    String? levelId,
    required String itemId,
    HistoryWrongClassroom classroom = HistoryWrongClassroom.foundation,
  }) {
    if (classroom == HistoryWrongClassroom.world) {
      return const HistoryWrongLabels(
        topicId: 'world',
        topicTitleKo: '세계사',
        zoneId: 'world',
        zoneTitleKo: '세계사',
      );
    }
    final match = _topicIdPattern.firstMatch(itemId);
    final topicId = HistoryForest.topicIdOf(
      levelId ?? match?.group(1) ?? itemId,
    );
    final level = HistoryForest.byId(topicId) ??
        (levelId != null ? HistoryForest.byId(levelId) : null);
    var zoneId = '';
    var zoneTitle = level?.unitTitleKo ?? '';
    final tree = classroom == HistoryWrongClassroom.standard
        ? HistoryTree.standard
        : HistoryTree.foundation;
    for (final zone in HistoryExam.zonesOf(tree)) {
      if (zone.levels.any((item) => item.id == topicId || item.id == levelId)) {
        zoneId = zone.id;
        zoneTitle = zone.titleKo;
        break;
      }
    }
    return HistoryWrongLabels(
      topicId: topicId,
      topicTitleKo: level?.titleKo ?? topicId,
      zoneId: zoneId,
      zoneTitleKo: zoneTitle.isNotEmpty ? zoneTitle : '역사',
    );
  }

  List<HistoryWrongRecord> loadAll() {
    final raw = _prefs.getString(StorageKeys.historyWrongPool);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final out = <HistoryWrongRecord>[];
      for (final entry in decoded) {
        if (entry is! Map) continue;
        final record = HistoryWrongRecord.fromJson(
          Map<String, dynamic>.from(entry),
        );
        if (record != null) out.add(record);
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  List<HistoryWrongRecord> listFor(HistoryWrongClassroom classroom) {
    final items = loadAll()
        .where((item) => item.classroom == classroom)
        .toList();
    items.sort((a, b) {
      final zone = a.zoneTitleKo.compareTo(b.zoneTitleKo);
      if (zone != 0) return zone;
      final topic = a.topicTitleKo.compareTo(b.topicTitleKo);
      if (topic != 0) return topic;
      return b.lastWrongAt.compareTo(a.lastWrongAt);
    });
    return items;
  }

  int countFor(HistoryWrongClassroom classroom) =>
      loadAll().where((item) => item.classroom == classroom).length;

  Future<void> applyAnswers({
    required HistoryWrongClassroom classroom,
    required List<SciencePredictItem> items,
    required List<int?> answers,
    String? levelId,
    bool review = false,
  }) async {
    final limit = items.length < answers.length ? items.length : answers.length;
    for (var i = 0; i < limit; i++) {
      final item = items[i];
      final picked = answers[i];
      if (picked == null) continue;
      final correct = picked == item.correctIndex;
      await applyOne(
        classroom: classroom,
        item: item,
        pickedIndex: picked,
        correct: correct,
        levelId: levelId,
        review: review,
        notify: false,
      );
    }
    await _flush();
  }

  Future<void> applyOne({
    required HistoryWrongClassroom classroom,
    required SciencePredictItem item,
    required int? pickedIndex,
    required bool correct,
    String? levelId,
    HistoryWrongLabels? labels,
    bool notify = true,
    bool review = false,
  }) async {
    if (pickedIndex == null || (correct && !review)) return;
    final all = List<HistoryWrongRecord>.of(loadAll());
    final index = all.indexWhere(
      (record) => record.classroom == classroom && record.itemId == item.id,
    );
    if (correct) {
      if (index < 0) return;
      final streak = all[index].correctStreak + 1;
      if (streak >= 3) {
        all.removeAt(index);
      } else {
        all[index] = all[index].copyWith(correctStreak: streak);
      }
      await _save(all, notify: notify);
      return;
    }
    final now = DateTime.now().toUtc();
    final picked = pickedIndex;
    if (index >= 0) {
      all[index] = all[index].copyWith(
        lastPickedIndex: picked,
        wrongCount: all[index].wrongCount + 1,
        correctStreak: 0,
        lastWrongAt: now,
      );
    } else {
      final found = labels ??
          labelsFor(
            levelId: levelId,
            itemId: item.id,
            classroom: classroom,
          );
      final explanation = item.why.isNotEmpty
          ? item.why
          : (item.whyPoints ?? '');
      all.add(
        HistoryWrongRecord(
          itemId: item.id,
          classroom: classroom,
          topicId: found.topicId,
          topicTitleKo: found.topicTitleKo,
          zoneId: found.zoneId,
          zoneTitleKo: found.zoneTitleKo,
          question: item.question,
          choices: List<String>.of(item.choices),
          correctIndex: item.correctIndex,
          explanation: explanation,
          lastPickedIndex: picked,
          wrongCount: 1,
          lastWrongAt: now,
        ),
      );
    }
    await _save(all, notify: notify);
  }

  Future<void> remove({
    required HistoryWrongClassroom classroom,
    required String itemId,
    bool notify = true,
  }) async {
    final next = loadAll()
        .where(
          (record) =>
              !(record.classroom == classroom && record.itemId == itemId),
        )
        .toList();
    await _save(next, notify: notify);
  }

  Future<void> _flush() async {
    onChanged?.call();
  }

  Future<void> _save(
    List<HistoryWrongRecord> items, {
    bool notify = true,
  }) async {
    if (items.isEmpty) {
      await _prefs.remove(StorageKeys.historyWrongPool);
    } else {
      await _prefs.setString(
        StorageKeys.historyWrongPool,
        jsonEncode([for (final item in items) item.toJson()]),
      );
    }
    if (notify) onChanged?.call();
  }
}