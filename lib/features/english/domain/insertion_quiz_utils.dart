import 'dart:math';

import 'package:morpheusmath/features/english/domain/english_models.dart';

/// 문장삽입형 — 보기 문장 제시 + 지문 내 (1)~(5) 삽입 위치 선택 유틸.
class InsertionQuizUtils {
  InsertionQuizUtils._();

  static const positionLabels = ['(1)', '(2)', '(3)', '(4)', '(5)'];
  static const defaultQuestion = '다음 글의 (1)~(5) 중 주어진 문장이 들어가기에 가장 적절한 곳은?';

  /// 남은 지문 문장 사이에 (1)~(5) 삽입 위치 표시.
  static String formatPassageWithPositions(List<String> baseSentences) {
    final lines = <String>['(1)'];
    for (var i = 0; i < baseSentences.length; i++) {
      lines.add(baseSentences[i]);
      lines.add('(${i + 2})');
    }
    return lines.join('\n');
  }

  /// 연속 5문장 블록에서 1개를 빼고 삽입 위치 5지선다 1문항 생성.
  static InsertionQuizItem buildFromBlock(
    List<String> block, {
    required int removeIndex,
    String question = defaultQuestion,
  }) {
    assert(block.length >= 5);
    assert(removeIndex >= 1 && removeIndex <= 4);

    final insertSentence = block[removeIndex];
    final baseSentences = [
      ...block.sublist(0, removeIndex),
      ...block.sublist(removeIndex + 1),
    ];

    return InsertionQuizItem(
      insertSentence: insertSentence,
      displayPassage: formatPassageWithPositions(baseSentences),
      question: question,
      options: List<String>.from(positionLabels),
      correctIndex: removeIndex,
      explanation:
          '주어진 문장은 ${positionLabels[removeIndex]} 위치에 삽입할 때 전후 문맥과 가장 자연스럽게 이어집니다.',
      correctPositionLabel: positionLabels[removeIndex],
    );
  }

  /// 지문에서 연속 5문장 슬라이스로 [count]개 문항 생성.
  static List<InsertionQuizItem> generateItems(List<String> all, int count) {
    if (all.length < 5) return [];

    final items = <InsertionQuizItem>[];
    final n = all.length;
    var start = 0;

    while (items.length < count && start + 5 <= n) {
      final removeIndex = 1 + (items.length % 4);
      items.add(buildFromBlock(all.sublist(start, start + 5), removeIndex: removeIndex));
      start += 2;
    }

    while (items.length < count && n >= 5) {
      final idx = items.length % (n - 4);
      final removeIndex = 1 + (items.length % 4);
      items.add(buildFromBlock(all.sublist(idx, idx + 5), removeIndex: removeIndex));
    }

    return items.take(count).toList();
  }

  /// 종합 출제·AI 화면용 Map 리스트.
  static List<Map<String, dynamic>> generateCompositeMaps(
    List<String> all, {
    int maxCount = 4,
    Random? random,
  }) {
    if (all.length < 5) return [];

    final rnd = random ?? Random();
    final questions = <Map<String, dynamic>>[];
    final slots = min(maxCount, (all.length - 4) ~/ 2 + 1);

    // 정답 위치를 한 바퀴씩 섞어 소진 — (2)(3)(4)에만 몰리지 않게 한다.
    final removeOrder = <int>[];
    while (removeOrder.length < slots) {
      removeOrder.addAll([1, 2, 3, 4]..shuffle(rnd));
    }

    for (var i = 0; i < slots && questions.length < maxCount; i++) {
      final start = (i * 2) % (all.length - 4);
      final removeIndex = removeOrder[i];
      final item = buildFromBlock(all.sublist(start, start + 5), removeIndex: removeIndex);
      questions.add({
        '_compositeType': 'insertion',
        '_typeLabel': '문장삽입형',
        'insertSentence': item.insertSentence,
        'displayPassage': item.displayPassage,
        'question': item.question,
        'options': item.options,
        'correctIndex': item.correctIndex,
        'explanation': item.explanation,
        'correctPositionLabel': item.correctPositionLabel,
      });
    }

    return questions;
  }
}