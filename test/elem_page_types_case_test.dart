import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';

// 페이지 형식 이름 찾기: 키에 대문자가 있는 형식(choiceFigure · inputFigure)도 제 형식으로 찾는다(예전에는 소문자 비교로 dialogue 가 됐다).
void main() {
  test('모든 형식: 키 · 이름 · 다른 이름으로 찾으면 제 키가 나온다(대소문자 무관)', () {
    for (final s in ElemPageTypes.specs) {
      expect(ElemPageTypes.resolve(s.key), s.key, reason: s.key);
      expect(ElemPageTypes.resolve(s.key.toUpperCase()), s.key, reason: '${s.key} 대문자');
      expect(ElemPageTypes.resolve(s.key.toLowerCase()), s.key, reason: '${s.key} 소문자');
      expect(ElemPageTypes.resolve(s.label), s.key, reason: s.label);
      for (final a in s.aliases) {
        expect(ElemPageTypes.resolve(a), s.key, reason: a);
      }
    }
    expect(ElemPageTypes.resolve('choiceFigure'), ElemPageTypes.choiceFigure);
    expect(ElemPageTypes.resolve('inputFigure'), ElemPageTypes.inputFigure);
    expect(ElemPageTypes.resolve('그림 객관식'), ElemPageTypes.choiceFigure);
    expect(ElemPageTypes.resolve('그림주관식'), ElemPageTypes.inputFigure);
    expect(ElemPageTypes.resolve('없는형식'), ElemPageTypes.dialogue);
    expect(ElemPageTypes.resolve(null), ElemPageTypes.dialogue);
  });

  test('문제 틀 형식(ofProblem)은 되찾아도 같은 형식이다', () {
    for (final c in [true, false]) {
      for (final f in [true, false]) {
        final k = ElemPageTypes.ofProblem(isChoice: c, hasFigure: f);
        expect(ElemPageTypes.resolve(k), k);
        expect(ElemPageTypes.specOf(k).key, k);
      }
    }
  });

  test('원고의 「형식: choiceFigure」 · 「형식: 그림 주관식」이 그 형식의 Step 이 된다', () {
    const doc = '''# 시험
@unit m3-test
@tree 시험-01
@title 시험

## 인트로
질문: 시험?

## Step 1 그림 객관식
형식: choiceFigure
호롱: 그림을 보고 골라.
그림: geo:A=0:0,B=4:0,C=0:3,poly=ABC
물음: 빗변은?
보기: AB | BC | CA
정답: BC
힌트: 가장 긴 변.
풀이: BC야.

## Step 2 그림 주관식
형식: 그림 주관식
호롱: 그림을 보고 답해.
그림: geo:A=0:0,B=4:0,C=0:3,poly=ABC
물음: AB의 길이는?
정답: 4
힌트: 4야.
풀이: 4야.
''';
    final lesson = ElemConceptMarkdown.parseDocument(doc).single;
    final steps = (lesson.plan as ElemLessonPlan).steps.where((s) => !s.isIntro).toList();
    expect(steps[0].type, ElemPageTypes.choiceFigure);
    expect(steps[1].type, ElemPageTypes.inputFigure);
  });
}
