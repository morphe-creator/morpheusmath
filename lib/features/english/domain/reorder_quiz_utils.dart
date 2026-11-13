import 'dart:math';

import 'package:morpheusmath/features/english/domain/english_models.dart';

/// 문장 순서배열 — 수능형 5지선다(①~④ 라벨 순서 선택) 생성 유틸.
/// 문제 블록 앞뒤로 지문의 이웃 문장 1개씩을 맥락으로 제시한다.
class ReorderQuizUtils {
  ReorderQuizUtils._();

  static const sentenceLabels = ['①', '②', '③', '④'];
  static const choiceCount = 5;
  static const blockSize = 4;

  static String sequenceToOption(List<String> labelSeq) => labelSeq.join(' → ');

  static String _composeDisplayPassage({
    required List<String> labeledLines,
    String? beforeContext,
    String? afterContext,
  }) {
    final parts = <String>[];
    final before = beforeContext?.trim();
    final after = afterContext?.trim();

    if (before != null && before.isNotEmpty) {
      parts.add(before);
      parts.add('');
    }
    parts.addAll(labeledLines);
    if (after != null && after.isNotEmpty) {
      parts.add('');
      parts.add(after);
    }
    return parts.join('\n');
  }

  /// [all] 지문에서 [start]~(start+blockSize-1) 문장을 문제로, 앞뒤 1문장씩 맥락 제시.
  static Map<String, dynamic> buildMcQuestionAt(
    List<String> all,
    int start, {
    int blockSize = ReorderQuizUtils.blockSize,
    Random? random,
    String question = '①~④ 문장의 올바른 순서는?',
  }) {
    assert(start >= 0 && start + blockSize <= all.length);
    final slice = all.sublist(start, start + blockSize);
    final before = start > 0 ? all[start - 1] : null;
    final after = start + blockSize < all.length ? all[start + blockSize] : null;
    return buildMcQuestion(
      slice,
      beforeContext: before,
      afterContext: after,
      random: random,
      question: question,
    );
  }

  /// 4문장 슬라이스 → 5지선다 1문항 데이터.
  static Map<String, dynamic> buildMcQuestion(
    List<String> correctSlice, {
    String? beforeContext,
    String? afterContext,
    Random? random,
    String question = '①~④ 문장의 올바른 순서는?',
  }) {
    assert(correctSlice.length == blockSize);
    final rnd = random ?? Random();

    final display = List<String>.from(correctSlice)..shuffle(rnd);
    final labelOf = <String, String>{};
    final labeledLines = <String>[];
    for (var j = 0; j < display.length; j++) {
      labelOf[display[j]] = sentenceLabels[j];
      labeledLines.add('${sentenceLabels[j]} ${display[j]}');
    }

    final correctSeq = correctSlice.map((s) => labelOf[s]!).toList();
    final correctStr = sequenceToOption(correctSeq);

    final options = <String>{correctStr};
    var guard = 0;
    while (options.length < choiceCount && guard < 200) {
      guard++;
      final perm = List<String>.from(sentenceLabels)..shuffle(rnd);
      final candidate = sequenceToOption(perm);
      if (candidate != correctStr) options.add(candidate);
    }

    final optionList = options.toList()..shuffle(rnd);
    final correctIndex = optionList.indexOf(correctStr);

    return {
      'displayPassage': _composeDisplayPassage(
        labeledLines: labeledLines,
        beforeContext: beforeContext,
        afterContext: afterContext,
      ),
      'question': question,
      'options': optionList,
      'correctIndex': correctIndex,
      'explanation': '정답 순서: $correctStr\n지문 흐름에 맞게 ①~④ 문장을 배열했습니다.',
      'correctSequence': correctStr,
      if (beforeContext != null) 'beforeContext': beforeContext,
      if (afterContext != null) 'afterContext': afterContext,
    };
  }

  static ReorderQuizItem itemAt(List<String> all, int start, {Random? random}) {
    final mc = buildMcQuestionAt(all, start, random: random);
    return ReorderQuizItem(
      sentencesInCorrectOrder: all.sublist(start, start + blockSize),
      displayPassage: mc['displayPassage'] as String,
      question: mc['question'] as String,
      options: (mc['options'] as List).cast<String>(),
      correctIndex: mc['correctIndex'] as int,
      explanation: mc['explanation'] as String,
      correctSequence: mc['correctSequence'] as String,
    );
  }

  static ReorderQuizItem itemFromSentences(List<String> slice, {Random? random}) {
    final mc = buildMcQuestion(slice, random: random);
    return ReorderQuizItem(
      sentencesInCorrectOrder: slice,
      displayPassage: mc['displayPassage'] as String,
      question: mc['question'] as String,
      options: (mc['options'] as List).cast<String>(),
      correctIndex: mc['correctIndex'] as int,
      explanation: mc['explanation'] as String,
      correctSequence: mc['correctSequence'] as String,
    );
  }

  /// 앞뒤 맥락을 둘 수 있는 시작 위치 우선.
  static Iterable<int> _startPositions(int sentenceCount) sync* {
    if (sentenceCount < blockSize) return;

    final withBoth = <int>[];
    final partial = <int>[];
    for (var start = 0; start <= sentenceCount - blockSize; start++) {
      final hasBefore = start > 0;
      final hasAfter = start + blockSize < sentenceCount;
      if (hasBefore && hasAfter) {
        withBoth.add(start);
      } else {
        partial.add(start);
      }
    }

    for (final s in withBoth) yield s;
    for (final s in partial) yield s;
  }

  /// 지문 전체에서 연속 4문장 슬라이스로 [count]개 5지선다 문항 생성.
  static List<ReorderQuizItem> generateItems(List<String> all, int count) {
    final items = <ReorderQuizItem>[];
    final starts = _startPositions(all.length).toList();
    if (starts.isEmpty) return items;

    var cursor = 0;
    while (items.length < count) {
      final start = starts[cursor % starts.length];
      items.add(itemAt(all, start));
      cursor++;
      if (cursor >= starts.length * 4) break;
    }

    return items.take(count).toList();
  }

  /// 종합 출제·AI 화면용 Map 리스트 (5지선다).
  static List<Map<String, dynamic>> generateCompositeMaps(
    List<String> all, {
    int maxCount = 4,
    Random? random,
  }) {
    if (all.length < blockSize) return [];
    final rnd = random ?? Random();
    final questions = <Map<String, dynamic>>[];
    final starts = _startPositions(all.length).toList();
    if (starts.isEmpty) return [];

    for (var i = 0; i < starts.length && questions.length < maxCount; i++) {
      final start = starts[i % starts.length];
      final mc = buildMcQuestionAt(all, start, random: rnd);
      questions.add({
        '_compositeType': 'reorder',
        '_typeLabel': '문장순서배열',
        '_reorderStart': start,
        ...mc,
      });
    }

    return questions;
  }
}