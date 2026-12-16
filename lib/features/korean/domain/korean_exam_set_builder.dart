import 'dart:math';

import 'package:morpheusmath/features/korean/domain/korean_exam_format.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';

/// 수능형 비문학 세트 구성.
/// 연습 모드 전용 유형(순서 배열·문장 삽입)은 실전 세트에 넣지 않는다.
abstract final class KoreanExamSetBuilder {
  KoreanExamSetBuilder._();

  /// 실전 세트에서 빼는 유형.
  static const practiceOnlyTypeIds = {'reorder', 'insertion'};

  /// 수능 독서 세트 순서. 같은 칸에서는 앞에 있는 유형을 먼저 고른다.
  static const examSlots = <List<String>>[
    ['content_match', 'content_mismatch'],
    ['inference', 'gist', 'cause_process'],
    ['viewpoint', 'viewpoint_compare', 'critique'],
    ['context_vocab', 'vocabulary'],
  ];

  /// 6문항일 때 가운데에 더 넣는 유형.
  static const extraExamTypes = [
    'inference',
    'viewpoint_compare',
    'critique',
    'cause_process',
    'structure',
    'blank',
    'gist',
  ];

  /// 부족한 칸을 채울 때 쓰는 보조 유형. 주제는 뒤로 둔다.
  static const fallbackExamTypes = [
    'structure',
    'blank',
    'theme',
  ];

  static KoreanExamSetPlan build({
    required Map<String, List<Map<String, dynamic>>> banks,
    required String passageText,
    KoreanQuizSessionMode mode = KoreanQuizSessionMode.exam,
    String? domain,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final charCount = KoreanExamFormat.charCount(passageText);
    final hasGaNa = KoreanExamFormat.hasGaNa(passageText);
    final target = KoreanExamFormat.recommendedQuestionCount(
      charCount: charCount,
      hasGaNa: hasGaNa,
    );

    final available = <String, List<Map<String, dynamic>>>{};
    for (final entry in banks.entries) {
      if (mode == KoreanQuizSessionMode.exam &&
          practiceOnlyTypeIds.contains(entry.key)) {
        continue;
      }
      final copies = entry.value
          .map((q) => Map<String, dynamic>.from(q))
          .toList();
      if (copies.isNotEmpty) available[entry.key] = copies;
    }

    final picked = <Map<String, dynamic>>[];
    if (mode == KoreanQuizSessionMode.exam) {
      picked.addAll(_pickExamSet(available, target, rnd, hasGaNa: hasGaNa));
    } else {
      picked.addAll(_pickPracticeMix(available, target, rnd));
    }

    _applySharedMarks(picked, passageText);

    final stems = [
      for (final q in picked) (q['question'] ?? '').toString(),
    ];
    final warnings = <String>[];
    if (picked.length < 4) {
      warnings.add('문항이 4개보다 적습니다.');
    }
    if (KoreanExamFormat.lengthClass(charCount) ==
            KoreanPassageLengthClass.short &&
        target <= 4) {
      warnings.add('단문이므로 4문항 세트를 권장합니다.');
    }
    if (KoreanExamFormat.hasNegativeStemBalanceWarning(stems)) {
      warnings.add('「적절하지 않은 것은?」류 발문이 세트의 절반보다 적습니다.');
    }
    if (mode == KoreanQuizSessionMode.exam &&
        picked.any((q) => practiceOnlyTypeIds.contains(_typeIdOf(q)))) {
      warnings.add('실전 세트에 연습 전용 유형이 들어 있습니다.');
    }

    return KoreanExamSetPlan(
      questions: picked,
      header: KoreanExamFormat.setHeader(end: picked.isEmpty ? 1 : picked.length),
      charCount: charCount,
      lengthClass: KoreanExamFormat.lengthClass(charCount),
      hasGaNa: hasGaNa,
      domain: domain,
      warnings: warnings,
      mode: mode,
    );
  }

  static List<Map<String, dynamic>> _pickExamSet(
    Map<String, List<Map<String, dynamic>>> banks,
    int target,
    Random rnd, {
    required bool hasGaNa,
  }) {
    final usedTypes = <String>{};
    final picked = <Map<String, dynamic>>[];

    Map<String, dynamic>? take(String typeId) {
      final pool = banks[typeId];
      if (pool == null || pool.isEmpty) return null;
      final q = Map<String, dynamic>.from(pool.removeAt(rnd.nextInt(pool.length)));
      q['_compositeType'] = q['_compositeType'] ?? typeId;
      q['_typeLabel'] =
          q['_typeLabel'] ?? KoreanExamProblemCatalog.byId(typeId)?.labelKo;
      usedTypes.add(typeId);
      return q;
    }

    Map<String, dynamic>? takeFirst(Iterable<String> typeIds) {
      for (final id in typeIds) {
        final q = take(id);
        if (q != null) return q;
      }
      return null;
    }

    for (final slot in examSlots) {
      final q = takeFirst(slot);
      if (q != null) picked.add(q);
    }

    if (hasGaNa) {
      final compare = take('viewpoint_compare');
      if (compare != null) {
        // 내용 일치 다음, 어휘 앞에 비교 문항을 둔다.
        final insertAt = picked.length >= 2 ? picked.length - 1 : picked.length;
        picked.insert(insertAt, compare);
      }
    }

    final extraIds = [
      ...extraExamTypes,
      ...fallbackExamTypes,
    ].where((id) => !usedTypes.contains(id));
    for (final id in extraIds) {
      if (picked.length >= target) break;
      final q = take(id);
      if (q != null) picked.add(q);
    }

    // 같은 유형을 한 번 더 써서라도 목표 문항 수에 가까이 맞춘다.
    if (picked.length < target) {
      final refill = banks.keys.toList()..shuffle(rnd);
      for (final id in refill) {
        if (picked.length >= target) break;
        final q = take(id);
        if (q != null) picked.add(q);
      }
    }

    if (picked.length > target) {
      // 문맥 어휘는 맨 뒤를 유지하고 중간부터 자른다.
      final last = picked.last;
      final isVocab = _typeIdOf(last) == 'context_vocab' ||
          _typeIdOf(last) == 'vocabulary';
      if (isVocab) {
        final head = picked.sublist(0, picked.length - 1);
        picked
          ..clear()
          ..addAll(head.take(target - 1))
          ..add(last);
      } else {
        final kept = picked.take(target).toList();
        picked
          ..clear()
          ..addAll(kept);
      }
    }

    _ensureVocabLast(picked);
    return picked;
  }

  static List<Map<String, dynamic>> _pickPracticeMix(
    Map<String, List<Map<String, dynamic>>> banks,
    int target,
    Random rnd,
  ) {
    final picked = <Map<String, dynamic>>[];
    final ids = banks.keys.toList()..shuffle(rnd);
    for (final id in ids) {
      if (picked.length >= target) break;
      final pool = banks[id];
      if (pool == null || pool.isEmpty) continue;
      final q = Map<String, dynamic>.from(pool.removeAt(rnd.nextInt(pool.length)));
      q['_compositeType'] = q['_compositeType'] ?? id;
      q['_typeLabel'] =
          q['_typeLabel'] ?? KoreanExamProblemCatalog.byId(id)?.labelKo;
      picked.add(q);
    }
    return picked;
  }

  static void _ensureVocabLast(List<Map<String, dynamic>> picked) {
    final index = picked.indexWhere((q) {
      final id = _typeIdOf(q);
      return id == 'context_vocab' || id == 'vocabulary';
    });
    if (index >= 0 && index != picked.length - 1) {
      final vocab = picked.removeAt(index);
      picked.add(vocab);
    }
  }

  static String _typeIdOf(Map<String, dynamic> question) =>
      (question['_compositeType'] ?? '').toString();

  static void _applySharedMarks(
    List<Map<String, dynamic>> questions,
    String passageText,
  ) {
    final words = <String>[];
    for (final q in questions) {
      final word = (q['targetWord'] ?? q['underlineWord'] ?? '').toString().trim();
      if (word.isNotEmpty && !words.contains(word)) words.add(word);
    }
    if (words.isEmpty) return;
    final marked = KoreanSharedPassageMarks.apply(
      passage: passageText,
      words: words,
    );
    if (marked == passageText) return;
    for (final q in questions) {
      final snapshot = q['_passageSnapshot'];
      if (snapshot is Map) {
        final copy = Map<String, dynamic>.from(snapshot);
        copy['text'] = marked;
        q['_passageSnapshot'] = copy;
      } else {
        q['_passageSnapshot'] = {'text': marked};
      }
    }
  }
}

class KoreanExamSetPlan {
  const KoreanExamSetPlan({
    required this.questions,
    required this.header,
    required this.charCount,
    required this.lengthClass,
    required this.hasGaNa,
    required this.warnings,
    required this.mode,
    this.domain,
  });

  final List<Map<String, dynamic>> questions;
  final String header;
  final int charCount;
  final KoreanPassageLengthClass lengthClass;
  final bool hasGaNa;
  final List<String> warnings;
  final KoreanQuizSessionMode mode;
  final String? domain;

  int get startNumber => 1;
  int get endNumber => questions.isEmpty ? 1 : questions.length;
}
