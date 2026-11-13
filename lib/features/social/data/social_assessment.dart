import 'dart:math';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';

/// 통합사회1·2 트리의 묶음 평가.
enum SocialAssessmentKind {
  midterm,
  finalExam,
  integrated;

  String get id => switch (this) {
    SocialAssessmentKind.midterm => 'midterm',
    SocialAssessmentKind.finalExam => 'final',
    SocialAssessmentKind.integrated => 'integrated',
  };

  String get labelKo => switch (this) {
    SocialAssessmentKind.midterm => '중간평가',
    SocialAssessmentKind.finalExam => '기말평가',
    SocialAssessmentKind.integrated => '통합평가',
  };

  /// 중간·기말은 볼 때마다 하늘별 9개. 통합평가는 0.
  int get blueCost => this == SocialAssessmentKind.integrated
      ? 0
      : StarEconomy.socialAssessmentBlueCost;

  static SocialAssessmentKind? byId(String? id) => switch (id) {
    'midterm' => SocialAssessmentKind.midterm,
    'final' => SocialAssessmentKind.finalExam,
    'integrated' => SocialAssessmentKind.integrated,
    _ => null,
  };
}

/// 평가에서 고르는 문항 수.
const socialAssessmentCounts = <int>[20, 25, 30];

/// 중간평가의 마지막 단원. 버튼은 이 단원과 다음 단원 사이에 있다.
int socialAssessmentMidtermLast(SocialBook book) =>
    book == SocialBook.int1 ? 6 : 10;

/// 기말평가의 첫 단원. 통합사회2의 표시 11단원(INT2-10)은 통합평가에서 고른다.
int socialAssessmentFinalFirst(SocialBook book) =>
    book == SocialBook.int1 ? 7 : 12;

/// 그 평가에서 고를 수 있는 단원.
List<SocialIntegratedUnit> socialAssessmentUnits(
  SocialAssessmentKind kind,
  SocialBook book,
) {
  final units = [for (final area in book.areas) ...area.units];
  return switch (kind) {
    SocialAssessmentKind.midterm => units
        .where((unit) => unit.number <= socialAssessmentMidtermLast(book))
        .toList(),
    SocialAssessmentKind.finalExam => units
        .where((unit) => unit.number >= socialAssessmentFinalFirst(book))
        .toList(),
    SocialAssessmentKind.integrated => units,
  };
}

List<SocialQuestion> socialAssessmentPool(
  List<SocialIntegratedUnit> units,
  SocialProblemLayer layer,
) {
  return [
    for (final unit in units) ...unit.questionsFor(layer),
  ];
}

/// 중복 없이 [count]문항을 뽑는다. 문제 수가 더 적으면 있는 만큼만 돌려준다.
List<SocialQuestion> socialAssessmentDraw(
  List<SocialQuestion> pool,
  int count,
  Random random,
) {
  if (count <= 0 || pool.isEmpty) return const [];
  final copy = [...pool]..shuffle(random);
  if (copy.length <= count) return copy;
  return copy.sublist(0, count);
}

/// 화면에 보일 보기 순서. 값은 원래 choices의 인덱스다.
///
/// OX는 O, X 자리를 유지한다. 그 외에는 순서를 섞는다.
/// 다만 해설이 원문 선지 번호(①~⑤)를 직접 가리키는 문항은 원문 순서를
/// 유지한다. 선지만 섞으면 해설의 선지 번호와 화면 번호가 어긋나기 때문이다.
List<int> socialChoiceOrder(
  SocialQuestion question,
  Random random, {
  int? avoidCorrectDisplay,
}) {
  final order = List<int>.generate(question.choices.length, (index) => index);
  final ox =
      question.choices.length == 2 &&
      question.choices[0] == 'O' &&
      question.choices[1] == 'X';
  final explanationUsesChoiceNumbers = RegExp(
    r'[①②③④⑤]',
  ).hasMatch(question.explanation);
  if (ox || explanationUsesChoiceNumbers) return order;
  order.shuffle(random);
  var tries = 0;
  while (avoidCorrectDisplay != null &&
      order.indexOf(question.answerIndex) == avoidCorrectDisplay &&
      order.length > 2 &&
      tries < 8) {
    order.shuffle(random);
    tries += 1;
  }
  return order;
}
