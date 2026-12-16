import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
void main(){
  test('공통수학1 첫 단원 TXT의 세 소단원과 개념 질문 11개를 읽는다', (){
    final source = File('docs/math/공통수학1_01_다항식의연산_호롱이_개념정리.txt').readAsStringSync();
    final lessons = ElemConceptMarkdown.parseDocument(source);
    expect(lessons, hasLength(3));
    expect(lessons.map((l) => l.unitId).toSet(), {'h1-polynomial'});
    var prompts = 0;
    for (final lesson in lessons) {
      for (final step in lesson.plan!.steps) {
        prompts += step.beats.where((beat) => beat.prompt != null).length;
      }
    }
    expect(prompts, 11);
  });
}
