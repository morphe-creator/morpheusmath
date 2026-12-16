import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

ElemLessonPlan plan(String unitId, String treeId) =>
    ElemConceptMarkdown.parseDocument(elemConceptSources[unitId]!)
        .map((source) => source.plan!)
        .singleWhere((plan) => plan.treeId == treeId);

void main() {
  test('합성에서 호롱의 다른 수치 예제가 한 장면씩 먼저 나타난다', () {
    final step = plan(
      'h1-fn',
      '고1-함수-02',
    ).steps.singleWhere((s) => s.title == '함수를 이어 붙이기');
    final first = step.beats.indexWhere(
      (b) => b.speech.contains('f(4) = 4 − 1 = 3'),
    );
    final second = step.beats.indexWhere(
      (b) => b.speech.contains('g(3) = 3 × 3 = 9'),
    );
    final asked = step.beats.indexWhere((b) => b.prompt != null);
    expect(first, greaterThanOrEqualTo(0));
    expect(second, greaterThan(first));
    expect(asked, greaterThan(second));
    expect(step.beats[asked].prompt!.question, contains('(g∘f)(3)'));
    expect(step.beats[asked].prompt!.answer, '8');
  });

  test('유리함수 새 식에서는 점근선과 절편을 각각 찾고 그래프는 답변 뒤에 나타난다', () {
    final steps = plan('h1-fn', '고1-함수-10').steps;
    final worked = steps.singleWhere((s) => s.title == '식을 바꾸지 않고 점근선과 y절편 잡기');
    final branch = steps.singleWhere((s) => s.title == '새 식에서 어느 갈래를 지나는지 찾기');
    final checks = worked.beats.map((b) => b.prompt).nonNulls.toList();
    expect(checks.map((p) => p.answer), ['−2', '3', '1']);
    expect(checks.first.accepts('-2'), isTrue);
    expect(
      worked.beats.any((b) => b.speech.contains('y = {2x + 1/x − 1}')),
      isTrue,
    );
    expect(checks.last.question, contains('y = {3x + 2/x + 2}'));
    expect(
      branch.beats.where((b) => b.prompt != null).single.prompt!.answer,
      '오른쪽 아래',
    );
    expect(
      branch.beats.indexWhere((b) => b.figure != null),
      greaterThan(branch.beats.indexWhere((b) => b.prompt != null)),
    );
  });

  test('무리함수 역함수의 새 정의역은 원래 함수의 새 치역에 맞게 묻는다', () {
    final step = plan(
      'h1-fn',
      '고1-함수-15',
    ).steps.singleWhere((s) => s.title == '함정 짚기: 역함수의 정의역');
    final worked = step.beats.indexWhere(
      (b) => b.speech.contains('y = (x − 2)² + 1 (x ≥ 2)'),
    );
    final asked = step.beats.indexWhere((b) => b.prompt != null);
    expect(worked, greaterThanOrEqualTo(0));
    expect(asked, greaterThan(worked));
    final prompt = step.beats[asked].prompt!;
    expect(prompt.question, contains('√{x + 2} − 1'));
    expect(prompt.answer, 'y = (x + 1)² − 2 (x ≥ −1)');
    expect(prompt.choices.where(prompt.accepts), [prompt.answer]);
    expect(prompt.reactions.keys.toSet(), prompt.choices.toSet());
  });
}
