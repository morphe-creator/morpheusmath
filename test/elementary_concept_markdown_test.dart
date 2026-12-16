import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

void main() {
  final file = File('docs/elementary_concepts/g5-mix.md');

  test('초5 혼합 계산 원고가 두 트리의 스텝 수업으로 파싱된다', () {
    expect(file.existsSync(), isTrue);
    final lessons = ElemConceptMarkdown.parseDocument(file.readAsStringSync());
    expect(lessons.map((l) => l.treeId), ['초5-혼합-01', '초5-혼합-02']);
    expect(lessons.every((l) => l.unitId == 'g5-mix'), isTrue);

    final first = lessons.first;
    expect(first.plan, isNotNull);
    expect(first.plan!.steps.map((s) => s.title), [
      '인트로',
      '덧셈·뺄셈만 있을 때',
      '곱셈·나눗셈만 있을 때',
      '괄호가 있으면 괄호 먼저',
      '괄호가 있으면 값이 달라져요',
      '오개념 짚기',
      '빠른 계산 팁',
    ]);
    expect(first.toScreens(), hasLength(7));
    expect(first.toScreens().every((s) => identical(s.lessonPlan, first.plan)), isTrue);

    final intro = first.plan!.steps.first;
    expect(intro.type, 'intro');
    expect(intro.isIntro, isTrue);
    expect(intro.fields['unitTitle'], '자연수의 혼합 계산');
    expect(intro.fields['question'], contains('여러 개가 있는 덧셈과 뺄셈'));
    expect(first.plan!.steps[4].type, 'compare');
    expect(first.plan!.steps[1].type, 'dialogue');

    final step1 = first.plan!.steps[1];
    expect(step1.beats.first.boardExpr, '25 − 12 + 13');
    expect(step1.beats.where((b) => b.prompt != null), hasLength(2));
    expect(step1.beats[1].prompt!.answer, '13');
    expect(step1.beats[2].prompt!.answer, '26');

    final step5 = first.plan!.steps[5];
    expect(step5.beats.single.prompt!.choices, ['27', '3', '12']);
    expect(step5.beats.single.prompt!.answer, '3');
    expect(step5.beats.single.prompt!.reactions['27'], contains('괄호'));

    final second = lessons[1];
    expect(second.plan!.steps, hasLength(7));
    final texts = second.plan!.steps.expand((s) => s.beats).map((b) => b.speech).join(' ');
    expect(texts, contains('한 덩어리'));
    expect(texts, contains('3개들이'));
    expect(second.plan!.steps[5].beats.single.prompt!.choices, contains('32'));
    expect(second.plan!.steps[5].beats.single.prompt!.answer, '32');
  });

  test('페이지 형식: 비워 두면 대화, 모르는 형식·필수 줄 빠짐은 알려 준다', () {
    ElemConceptStep one(String body) => ElemConceptMarkdown.parseDocument('''
# 단원
@unit g5-mix
@tree 초5-혼합-01
@title t
$body''').first.plan!.steps.single;

    expect(one('## Step 1 가\n호롱: 안녕\n').type, 'dialogue');
    expect(one('## Step 1 가\n형식: 일반\n호롱: 안녕\n').type, 'dialogue');
    final intro = one('## 인트로\n질문: 시작해 볼까?\n단원: 내 제목\n');
    expect(intro.type, 'intro');
    expect(intro.fields, {'question': '시작해 볼까?', 'unitTitle': '내 제목'});
    expect(intro.beats.single.speech, '시작해 볼까?');

    expect(() => one('## Step 1 가\n형식: 마법\n호롱: 안녕\n'), throwsFormatException);
    expect(() => one('## 인트로\n'), throwsFormatException);
    expect(() => one('## Step 1 가\n형식: 인포그래픽\n호롱: 안녕\n'), throwsFormatException);
    expect(() => one('## Step 1 가\n질문: 이건 안 써요\n호롱: 안녕\n'), throwsFormatException);
  });

  test('보충 제목은 보충학습 페이지가 되고 본편 steps에 넣지 않는다', () {
    final lesson = ElemConceptMarkdown.parseDocument(r'''
# 단원
@unit g5-factor
@tree 초5-약배-01
@title t
## Step 1 가
호롱: 안녕
## 보충 나
형식: 보충학습
붙임: 1
호롱: 보충이야
''').first;
    expect(lesson.plan!.steps.single.title, '가');
    expect(lesson.plan!.supplements, hasLength(1));
    expect(lesson.plan!.supplements.single.type, 'supplement');
    expect(lesson.plan!.supplements.single.title, '나');
    expect(lesson.plan!.supplementAfter, 1);
    expect(lesson.toScreens(), hasLength(1));
  });

  test('알 수 없는 그림 아이디는 알려 준다', () {
    expect(
      () => ElemConceptMarkdown.parseDocument('''
@unit g5-mix
@tree 초5-혼합-01
## 핵심
- 약속
## 설명
호롱: 안녕.
그림1: no_such_figure
## 오개념
학생: 왜요?
호롱: 때문이야.
'''),
      throwsFormatException,
    );
  });

  test('핵심·설명이 비면 알려 준다', () {
    expect(
      () => ElemConceptMarkdown.parseDocument('''
@unit g5-mix
@tree 초5-혼합-01
## 핵심
## 설명
호롱: 안녕.
## 오개념
학생: 왜요?
호롱: 때문이야.
'''),
      throwsFormatException,
    );
  });

  test('앱의 초5-혼합 트리는 같은 원고 화면을 쓴다', () {
    final book01 = ElemConceptBook.mustScreens('초5-혼합-01');
    final book02 = ElemConceptBook.mustScreens('초5-혼합-02');
    expect(unitG5Mix.trees[0].id, '초5-혼합-01');
    expect(unitG5Mix.trees[1].id, '초5-혼합-02');
    expect(unitG5Mix.trees[0].screens, book01);
    expect(unitG5Mix.trees[1].screens, book02);
    expect(unitG5Mix.trees[0].screens, hasLength(7));
    expect((unitG5Mix.trees[0].screens.first.lessonPlan as ElemLessonPlan).steps, hasLength(7));
    expect(unitG5Mix.applied.id, '초5-혼합-응용');
    expect(unitG5Mix.id, 'g5-mix');
  });

  test('한 원고에 소단원이 이어질 때 각 트리 인트로의 왼쪽 제목은 자기 `# 제목`이다', () {
    final lessons = ElemConceptMarkdown.parseDocument(r'''
# 다각형의 내각과 외각
@unit m1-plane
@tree 중1-평면-01
@title 다각형의 내각과 외각
## 인트로
질문: 육각형의 내각의 합은 얼마일까?

# 원과 부채꼴
@unit m1-plane
@tree 중1-평면-02
@title 원과 부채꼴
## 인트로
질문: 피자 한 조각의 크기는 어떻게 정할까?
''');
    expect(lessons.map((l) => l.treeId), ['중1-평면-01', '중1-평면-02']);
    expect(lessons[0].plan!.steps.first.fields['unitTitle'], '다각형의 내각과 외각');
    expect(lessons[1].plan!.steps.first.fields['unitTitle'], '원과 부채꼴');
  });

  test('중1 평면도형 원고에서 다각형 인트로 왼쪽 제목은 원과 부채꼴이 아니다', () {
    final plane = File('docs/elementary_concepts/m1-plane.md');
    expect(plane.existsSync(), isTrue);
    final lessons = ElemConceptMarkdown.parseDocument(plane.readAsStringSync());
    expect(lessons.map((l) => l.treeId), ['중1-평면-01', '중1-평면-02', '중1-평면-03', '중1-평면-04']);
    expect(lessons[0].plan!.steps.first.fields['unitTitle'], '다각형의 내각과 외각');
    expect(lessons[1].plan!.steps.first.fields['unitTitle'], '원과 부채꼴');
    expect(lessons[2].plan!.steps.first.fields['unitTitle'], '다면체와 회전체');
    expect(lessons[3].plan!.steps.first.fields['unitTitle'], '입체도형의 겉넓이와 부피');
  });
}
