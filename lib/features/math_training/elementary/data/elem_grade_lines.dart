/// 결과 화면 호롱 대사(등급별 칭찬·위로, 아랫단계 권하기). 문구만 고치면 되도록 데이터로 둔다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';

abstract final class ElemGradeLines {
  static const Map<ElemGrade, List<String>> byGrade = {
    ElemGrade.s: [
      '와, 다 맞히고 시간까지 통과했어요! 진짜 최고예요!',
      '완벽해요! 빠르고 정확하게 풀어서 호롱이 깜짝 놀랐어요.',
      '하나도 안 틀리고 시간 안에 끝냈어요. 정말 멋져요!',
      '이 단계는 이제 완전히 내 거예요. 최고 등급 축하해요!',
    ],
    ElemGrade.a: [
      '전부 맞혔어요! 정말 잘했어요.',
      '하나도 안 틀렸어요! 조금만 더 빠르면 S등급이에요.',
      '정확하게 다 풀었네요. 다음엔 시간에도 도전해 봐요!',
      '만점이에요! 꼼꼼하게 잘 풀었어요.',
    ],
    ElemGrade.b: [
      '거의 다 맞혔어요! 아주 잘했어요.',
      '조금만 더 하면 만점이에요. 한 번 더 도전해 볼까요?',
      '실력이 쑥쑥 늘고 있어요. 이대로 계속 가 봐요!',
      '잘했어요! 한 번 더 풀면 만점도 할 수 있어요.',
    ],
    ElemGrade.c: [
      '절반 넘게 맞혔어요. 잘하고 있어요!',
      '조금 헷갈렸죠? 괜찮아요, 한 번 더 하면 훨씬 나아질 거예요.',
      '좋아요, 차근차근 잘하고 있어요. 한 번 더 풀면 더 쉬워질 거예요.',
      '힘내요! 다시 하면 분명 더 잘할 수 있어요.',
    ],
    ElemGrade.d: [
      '이번엔 조금 어려웠죠? 괜찮아요, 누구나 처음엔 그래요.',
      '틀려도 괜찮아요. 틀린 만큼 배우는 거예요!',
      '천천히 다시 해 봐요. 호롱이 옆에서 응원할게요.',
      '어려운 문제였어요. 쉬었다가 한 번 더 해 볼까요?',
    ],
  };

  /// D가 쌓였을 때: `{lower}` 자리에 아랫단계 단원 이름이 들어간다.
  static const List<String> lowerAdvice = [
    '이 단원이 자꾸 어렵게 느껴지죠? 「{lower}」 단원부터 다시 다지면 훨씬 쉬워질 거예요.',
    '조금 더 쉬운 「{lower}」 단원을 먼저 연습해 볼까요? 기초가 튼튼해지면 금방 풀 수 있어요.',
    '괜찮아요, 한 걸음 물러서도 돼요. 「{lower}」 단원으로 몸을 풀고 다시 도전해 봐요!',
  ];

  /// D가 쌓였는데 연결할 아랫단계가 없을 때(첫 단원 등).
  static const List<String> noLowerAdvice = [
    '이 단원이 자꾸 어렵게 느껴지죠? 개념을 한 번 더 보고 첫 단계부터 천천히 다시 해 봐요.',
    '괜찮아요, 개념 정리부터 다시 보면 훨씬 쉬워질 거예요. 호롱이 같이 할게요.',
  ];

  static String pick(ElemGrade grade, Random random) {
    final list = byGrade[grade]!;
    return list[random.nextInt(list.length)];
  }

  static String lower(String lowerTitle, Random random) =>
      lowerAdvice[random.nextInt(lowerAdvice.length)].replaceAll('{lower}', lowerTitle);

  static String noLower(Random random) => noLowerAdvice[random.nextInt(noLowerAdvice.length)];
}
