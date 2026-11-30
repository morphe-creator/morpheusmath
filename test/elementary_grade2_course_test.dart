import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade2_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade2_numbers.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

/// 별책 8 [초등학교 1∼2학년] 성취기준 코드.
const _byeolchaek8Codes = {
  '2수01-01', '2수01-02', '2수01-03', '2수01-04', '2수01-05', '2수01-06', '2수01-07', '2수01-08',
  '2수01-09', '2수01-10', '2수01-11', '2수02-01', '2수02-02', '2수03-01', '2수03-02', '2수03-03',
  '2수03-04', '2수03-05', '2수03-06', '2수03-07', '2수03-08', '2수03-09', '2수03-10', '2수03-11',
  '2수03-12', '2수03-13', '2수04-01', '2수04-02', '2수04-03',
};

void main() {
  final course = ElemCourses.forGrade(2)!;

  test('초2 단원 순서: 경기 2024 1학기 1~6단원, 2학기 1~6단원', () {
    expect(course.unitsForTerm(1).map((u) => u.title).toList(),
        ['세 자리 수', '여러 가지 도형', '덧셈과 뺄셈', '길이 재기', '분류하기', '곱셈']);
    expect(course.unitsForTerm(2).map((u) => u.title).toList(),
        ['네 자리 수', '곱셈구구', '길이 재기', '시각과 시간', '표와 그래프', '규칙 찾기']);
  });

  test('단원 성취기준은 경기 평가계획에 적힌 코드와 같다', () {
    final expected = <String, List<String>>{
      'g2-num3': ['2수01-02', '2수01-03'],
      'g2-shapes': ['2수03-02', '2수03-03', '2수03-04', '2수03-05'],
      'g2-addsub': ['2수01-06', '2수01-07', '2수01-08', '2수01-09'],
      'g2-len1': ['2수03-10'],
      'g2-sort': ['2수04-01'],
      'g2-mul': ['2수01-10'],
      'g2-num4': ['2수01-02', '2수01-03'],
      'g2-gugu': ['2수01-11'],
      'g2-len2': ['2수03-10', '2수03-11', '2수03-12', '2수03-13'],
      'g2-time': ['2수03-07', '2수03-08', '2수03-09'],
      'g2-data': ['2수04-02', '2수04-03'],
      'g2-pattern': ['2수02-01'],
    };
    for (final u in course.units) {
      expect(u.achievementCodes, expected[u.id], reason: u.id);
      for (final t in u.allTrees) {
        for (final c in t.achievementCodes) {
          expect(_byeolchaek8Codes, contains(c), reason: '${t.id} $c');
          expect(u.achievementCodes, contains(c), reason: '${t.id}의 코드는 단원 코드 안에 있어야 한다');
        }
      }
    }
  });

  test('모든 대단원에 1순환 트리와 2순환(응용·심화) 트리가 있다', () {
    for (final u in course.units) {
      expect(u.grade, 2);
      expect(u.trees, isNotEmpty, reason: u.title);
      expect(u.trees.every((t) => t.cycle == ElemCycle.foundation), isTrue);
      expect(u.applied.cycle, ElemCycle.applied);
      expect(u.applied.screens.length, lessThanOrEqualTo(2));
      expect(u.applied.stages.length, 5);
      expect(u.applied.stages.every((s) => s.kind == ElemStageKind.applied), isTrue);
      for (final t in u.trees) {
        expect(t.screens.length, inInclusiveRange(3, 8), reason: t.id);
        expect(t.stages.first.kind, ElemStageKind.compute, reason: t.id);
        expect(t.id.startsWith('초2-'), isTrue);
      }
    }
  });

  test('1·2학년 단계 ID와 유형 ID는 겹치지 않는다', () {
    final stageIds = <String>{};
    final typeIds = <String>{};
    for (final g in [1, 2]) {
      for (final u in ElemCourses.forGrade(g)!.units) {
        for (final t in u.allTrees) {
          for (final s in t.stages) {
            expect(stageIds.add(s.id), isTrue, reason: s.id);
            expect(typeIds.add(s.typeId), isTrue, reason: s.typeId);
          }
        }
      }
    }
  });

  test('초2 모든 단계가 깔끔한 문항 10개를 만든다(여러 시드)', () {
    final bad = RegExp(r'\(는\)|\(를\)|\(가\)|\(이\)|은\(|null|NaN|Instance of|-\d');
    for (var seed = 0; seed < 25; seed++) {
      final r = Random(seed);
      for (final u in course.units) {
        for (final t in u.allTrees) {
          for (final s in t.stages) {
            final set = s.buildSet(r);
            expect(set.length, 10, reason: s.id);
            for (final p in set) {
              expect(bad.hasMatch(p.prompt), isFalse, reason: '${s.id}: ${p.prompt}');
              expect(bad.hasMatch(p.explanation), isFalse, reason: '${s.id}: ${p.explanation}');
              expect(p.explanation.trim(), isNotEmpty);
              if (p.isChoice) {
                expect(p.choices, contains(p.answer), reason: '${s.id}: ${p.prompt}');
                expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id}: ${p.choices}');
                expect(p.choices!.length, inInclusiveRange(2, 4), reason: '${s.id}: ${p.choices}');
              } else {
                final v = int.tryParse(p.answer);
                expect(v, isNotNull, reason: '${s.id}: ${p.answer}');
                expect(v, inInclusiveRange(0, 9999), reason: '${s.id}: ${p.prompt} = ${p.answer}');
                expect(p.answer.length, lessThanOrEqualTo(4), reason: '숫자판은 4자리까지');
              }
              if (s.kind == ElemStageKind.wordText) expect(p.figure, isNull, reason: s.id);
              if (s.kind == ElemStageKind.wordPicture) expect(p.figure, isNotNull, reason: s.id);
            }
          }
        }
      }
    }
  });

  test('곱셈 식 고르기: 정답 a × b 하나, b × a 는 보기에 없다', () {
    for (var seed = 0; seed < 40; seed++) {
      final r = Random(seed);
      final a = rnd(r, 2, 9);
      final b = rnd(r, 2, 9);
      final c = mulExprChoices(r, a, b);
      expect(c, contains(times(a, b)));
      if (a != b) expect(c, isNot(contains(times(b, a))));
      expect(c.toSet().length, c.length);
    }
  });

  test('받아올림·받아내림 도우미', () {
    for (var seed = 0; seed < 60; seed++) {
      final r = Random(seed);
      final (a, b) = carry21(r);
      expect(a % 10 + b, greaterThanOrEqualTo(10));
      expect(a + b, lessThanOrEqualTo(99));
      final (c, d) = carry22(r);
      expect(c % 10 + d % 10, greaterThanOrEqualTo(10));
      expect(c + d, lessThanOrEqualTo(99));
      expect(d, greaterThanOrEqualTo(10));
      final (e, f) = carryHundred(r);
      expect(e + f, inInclusiveRange(100, 198));
      final (g, h) = borrow21(r);
      expect(h, greaterThan(g % 10));
      expect(h, lessThanOrEqualTo(9));
      final (x, y) = borrow22(r);
      expect(x % 10, lessThan(y % 10));
      expect(x - y, greaterThan(0));
      expect(y, greaterThanOrEqualTo(10));
    }
  });

  test('수 읽기', () {
    expect(readKo(352), '삼백오십이');
    expect(readKo(406), '사백육');
    expect(readKo(1000), '천');
    expect(readKo(2538), '이천오백삼십팔');
    expect(readKo(3070), '삼천칠십');
    expect(readKo(111), '백십일');
  });

  test('조사: 이라서/라서', () {
    expect(raseo(12), '12라서');
    expect(raseo(20), '20이라서');
    expect(raseo(16), '16이라서');
  });
}
