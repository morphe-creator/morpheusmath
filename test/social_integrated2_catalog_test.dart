import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit1.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';

void main() {
  test('통합사회2는 다섯 영역, 17단원이다', () {
    final units = socialIntegrated2Units;
    expect(socialIntegrated2Areas, hasLength(5));
    expect(units, hasLength(17));
    expect(
      units.map((unit) => unit.number).toList(),
      List.generate(17, (index) => index + 1),
    );
    expect(
      units.map((unit) => unit.id).toList(),
      [for (var n = 1; n <= 16; n++) ...['INT2-${n.toString().padLeft(2, '0')}', if (n == 7) 'INT2-07B']],
    );
    expect(socialIntegrated2Areas.map((area) => area.units.length).toList(), [
      3,
      3,
      4,
      4,
      3,
    ]);
  });

  test('구역 부제는 1단원부터 17단원까지 겹치지 않고 덮는다', () {
    final pattern = RegExp(r'^(\d+)–(\d+)단원$');
    final covered = <int>{};
    int? previousEnd;
    for (final area in socialIntegrated2Areas) {
      final match = pattern.firstMatch(area.subtitle);
      expect(match, isNotNull, reason: area.id);
      final start = int.parse(match!.group(1)!);
      final end = int.parse(match.group(2)!);
      expect(end, greaterThanOrEqualTo(start), reason: area.subtitle);
      if (previousEnd != null) {
        expect(start, previousEnd + 1, reason: area.subtitle);
      }
      for (var n = start; n <= end; n++) {
        expect(covered.contains(n), isFalse, reason: '${area.subtitle} $n');
        covered.add(n);
      }
      expect(
        area.units.map((unit) => unit.number).toList(),
        [for (var n = start; n <= end; n++) n],
        reason: area.id,
      );
      previousEnd = end;
    }
    expect(covered, {for (var n = 1; n <= 17; n++) n});
    expect(socialIntegrated2Areas.last.subtitle, '15–17단원');
    expect(socialIntegrated2Areas[3].subtitle, '11–14단원');
  });

  test('6단원 보충의 요점은 설명과 같은 글이 아니다', () {
    final unit = socialIntegrated2ById('INT2-06')!;
    final supplements = unit.sections
        .where((section) => section.title.startsWith('보충 PART'))
        .toList();
    expect(supplements.length, greaterThanOrEqualTo(2));
    String fold(String text) => text.replaceAll(RegExp(r'\s+'), '');
    for (final section in supplements) {
      expect(
        fold(section.points),
        isNot(fold(section.body)),
        reason: section.title,
      );
      expect(
        section.points.length,
        lessThan(section.body.length),
        reason: section.title,
      );
      expect(section.points.trim(), isNotEmpty, reason: section.title);
    }
  });

  test('1단원부터 17단원까지 개념·연습·실전이 채워져 있다', () {
    final units = socialIntegrated2Units;
    final filled = units.where((unit) => unit.hasQuestions).toList();
    expect(filled.map((unit) => unit.id).toList(), [
      'INT2-01',
      'INT2-02',
      'INT2-03',
      'INT2-04',
      'INT2-05',
      'INT2-06',
      'INT2-07',
      'INT2-07B',
      'INT2-08',
      'INT2-09',
      'INT2-10',
      'INT2-11',
      'INT2-12',
      'INT2-13',
      'INT2-14',
      'INT2-15',
      'INT2-16',
    ]);

    final first = socialIntegratedUnit1;
    expect(first.title, '인권의 의미와 특징');
    expect(first.areaTitle, '인권 보장과 헌법');
    expect(first.curriculumTitle, first.title);
    expect(first.conceptQuestions, hasLength(9));
    expect(first.practiceQuestions, hasLength(98));
    expect(first.examQuestions, hasLength(23));
    expect(first.hasNotes, isTrue);
    expect(first.glossary, hasLength(10));

    final second = filled[1];
    expect(second.id, 'INT2-02');
    expect(second.title, '인권 보장의 역사적 전개');
    expect(second.areaTitle, '인권 보장과 헌법');
    expect(second.curriculumTitle, second.title);
    expect(second.conceptQuestions, hasLength(13));
    expect(second.practiceQuestions, hasLength(100));
    expect(second.examQuestions, hasLength(24));
    expect(second.glossary, hasLength(14));
    expect(second.hasNotes, isTrue);

    final third = filled[2];
    expect(third.id, 'INT2-03');
    expect(third.title, '헌법과 기본권');
    expect(third.areaTitle, '인권 보장과 헌법');
    expect(third.curriculumTitle, third.title);
    expect(third.conceptQuestions, hasLength(23));
    expect(third.practiceQuestions, hasLength(78));
    expect(third.examQuestions, hasLength(64));
    expect(third.glossary, hasLength(10));
    expect(third.hasNotes, isTrue);

    final fourth = filled[3];
    expect(fourth.id, 'INT2-04');
    expect(fourth.title, '기본권의 종류');
    expect(fourth.areaTitle, '사회정의와 불평등');
    expect(fourth.curriculumTitle, fourth.title);
    expect(fourth.conceptQuestions, hasLength(21));
    expect(fourth.practiceQuestions, hasLength(112));
    expect(fourth.examQuestions, hasLength(26));
    expect(fourth.glossary, hasLength(12));
    expect(fourth.hasNotes, isTrue);

    final fifth = filled[4];
    expect(fifth.id, 'INT2-05');
    expect(fifth.title, '기본권 제한과 충돌');
    expect(fifth.areaTitle, '사회정의와 불평등');
    expect(fifth.curriculumTitle, fifth.title);
    expect(fifth.conceptQuestions, hasLength(11));
    expect(fifth.practiceQuestions, hasLength(100));
    expect(fifth.examQuestions, hasLength(24));
    expect(fifth.glossary, hasLength(12));
    expect(fifth.hasNotes, isTrue);

    final sixth = filled[5];
    expect(sixth.id, 'INT2-06');
    expect(sixth.title, '인권 침해와 권리 구제');
    expect(sixth.areaTitle, '사회정의와 불평등');
    expect(sixth.curriculumTitle, sixth.title);
    expect(sixth.conceptQuestions, hasLength(22));
    expect(sixth.practiceQuestions, hasLength(110));
    expect(sixth.examQuestions, hasLength(29));
    expect(sixth.glossary, hasLength(9));
    expect(sixth.hasNotes, isTrue);

    final seventh = filled[6];
    expect(seventh.id, 'INT2-07');
    expect(seventh.title, '사회 정의와 불평등');
    expect(seventh.areaTitle, '시장경제와 지속가능발전');
    expect(seventh.curriculumTitle, seventh.title);
    expect(seventh.conceptQuestions, hasLength(22));
    expect(seventh.practiceQuestions, hasLength(110));
    expect(seventh.examQuestions, hasLength(29));
    expect(seventh.glossary, hasLength(15));
    expect(seventh.hasNotes, isTrue);

    final eighth = filled[8];
    expect(eighth.id, 'INT2-08');
    expect(eighth.title, '합리적 선택과 경제 주체');
    expect(eighth.areaTitle, '시장경제와 지속가능발전');
    expect(eighth.curriculumTitle, '합리적 선택과 경제 주체의 역할');
    expect(eighth.conceptQuestions, hasLength(27));
    expect(eighth.practiceQuestions, hasLength(128));
    expect(eighth.examQuestions, hasLength(35));
    expect(eighth.glossary, hasLength(21));
    expect(eighth.hasNotes, isTrue);

    final ninth = filled[9];
    expect(ninth.id, 'INT2-09');
    expect(ninth.title, '금융 생활과 자산 관리');
    expect(ninth.areaTitle, '시장경제와 지속가능발전');
    expect(ninth.curriculumTitle, '자산 관리와 금융 생활 설계');
    expect(ninth.conceptQuestions, hasLength(23));
    expect(ninth.practiceQuestions, hasLength(111));
    expect(ninth.examQuestions, hasLength(29));
    expect(ninth.glossary, hasLength(25));
    expect(ninth.hasNotes, isTrue);

    final tenth = filled[10];
    expect(tenth.id, 'INT2-10');
    expect(tenth.title, '국제 분업과 무역');
    expect(tenth.areaTitle, '세계화와 평화');
    expect(tenth.curriculumTitle, tenth.title);
    expect(tenth.conceptQuestions, hasLength(23));
    expect(tenth.practiceQuestions, hasLength(111));
    expect(tenth.examQuestions, hasLength(32));
    expect(tenth.glossary, hasLength(18));
    expect(tenth.hasNotes, isTrue);

    final eleventh = filled[11];
    expect(eleventh.id, 'INT2-11');
    expect(eleventh.title, '세계화와 지역 변화');
    expect(eleventh.areaTitle, '세계화와 평화');
    expect(eleventh.curriculumTitle, '세계화의 다양한 양상과 문제');
    expect(eleventh.conceptQuestions, hasLength(24));
    expect(eleventh.practiceQuestions, hasLength(103));
    expect(eleventh.examQuestions, hasLength(27));
    expect(eleventh.glossary, hasLength(15));
    expect(eleventh.hasNotes, isTrue);

    final twelfth = filled[12];
    expect(twelfth.id, 'INT2-12');
    expect(twelfth.title, '국제 분쟁과 평화');
    expect(twelfth.areaTitle, '세계화와 평화');
    expect(twelfth.curriculumTitle, '평화 실현을 위한 국제 사회 행위 주체의 역할');
    expect(twelfth.conceptQuestions, hasLength(24));
    expect(twelfth.practiceQuestions, hasLength(103));
    expect(twelfth.examQuestions, hasLength(28));
    expect(twelfth.glossary, hasLength(21));
    expect(twelfth.hasNotes, isTrue);

    final thirteenth = filled[13];
    expect(thirteenth.id, 'INT2-13');
    expect(thirteenth.title, '한반도·동아시아와 세계 평화');
    expect(thirteenth.areaTitle, '세계화와 평화');
    expect(thirteenth.curriculumTitle, '세계 평화 실현을 위한 우리의 노력');
    expect(thirteenth.conceptQuestions, hasLength(23));
    expect(thirteenth.practiceQuestions, hasLength(109));
    expect(thirteenth.examQuestions, hasLength(29));
    expect(thirteenth.glossary, hasLength(24));
    expect(thirteenth.hasNotes, isTrue);

    final fourteenth = filled[14];
    expect(fourteenth.id, 'INT2-14');
    expect(fourteenth.title, '세계시민과 국제 협력');
    expect(fourteenth.areaTitle, '미래와 지속가능한 삶');
    expect(fourteenth.curriculumTitle, fourteenth.title);
    expect(fourteenth.conceptQuestions, hasLength(23));
    expect(fourteenth.practiceQuestions, hasLength(103));
    expect(fourteenth.examQuestions, hasLength(28));
    expect(fourteenth.glossary, hasLength(19));
    expect(fourteenth.hasNotes, isTrue);

    final fifteenth = filled[15];
    expect(fifteenth.id, 'INT2-15');
    expect(fifteenth.title, '인구 문제와 미래 사회');
    expect(fifteenth.areaTitle, '미래와 지속가능한 삶');
    expect(fifteenth.curriculumTitle, fifteenth.title);
    expect(fifteenth.conceptQuestions, hasLength(22));
    expect(fifteenth.practiceQuestions, hasLength(104));
    expect(fifteenth.examQuestions, hasLength(30));
    expect(fifteenth.glossary, hasLength(25));
    expect(fifteenth.hasNotes, isTrue);

    final sixteenth = filled.last;
    expect(sixteenth.id, 'INT2-16');
    expect(sixteenth.title, '자원 위기와 지속가능한 미래');
    expect(sixteenth.areaTitle, '미래와 지속가능한 삶');
    expect(sixteenth.curriculumTitle, '지속가능한 발전과 미래 사회');
    expect(sixteenth.conceptQuestions, hasLength(23));
    expect(sixteenth.practiceQuestions, hasLength(105));
    expect(sixteenth.examQuestions, hasLength(31));
    expect(sixteenth.glossary, hasLength(22));
    expect(sixteenth.hasNotes, isTrue);

    for (final other in units) {
      if (other.id == 'INT2-01' ||
          other.id == 'INT2-02' ||
          other.id == 'INT2-03' ||
          other.id == 'INT2-04' ||
          other.id == 'INT2-05' ||
          other.id == 'INT2-06' ||
          other.id == 'INT2-07' ||
          other.id == 'INT2-07B' ||
          other.id == 'INT2-08' ||
          other.id == 'INT2-09' ||
          other.id == 'INT2-10' ||
          other.id == 'INT2-11' ||
          other.id == 'INT2-12' ||
          other.id == 'INT2-13' ||
          other.id == 'INT2-14' ||
          other.id == 'INT2-15' ||
          other.id == 'INT2-16') {
        continue;
      }
      expect(other.conceptQuestions, isEmpty, reason: other.id);
      expect(other.practiceQuestions, isEmpty, reason: other.id);
      expect(other.examQuestions, isEmpty, reason: other.id);
      expect(other.hasQuestions, isFalse, reason: other.id);
      expect(other.curriculumTitle, other.title, reason: other.id);
    }
  });

  test('채운 단원의 보기와 정답 번호가 맞다', () {
    final ids = <String>{};
    for (final unit in [
      socialIntegratedUnit1,
      socialIntegrated2ById('INT2-02')!,
      socialIntegrated2ById('INT2-03')!,
      socialIntegrated2ById('INT2-04')!,
      socialIntegrated2ById('INT2-05')!,
      socialIntegrated2ById('INT2-06')!,
      socialIntegrated2ById('INT2-07')!,
      socialIntegrated2ById('INT2-08')!,
      socialIntegrated2ById('INT2-09')!,
      socialIntegrated2ById('INT2-10')!,
      socialIntegrated2ById('INT2-11')!,
      socialIntegrated2ById('INT2-12')!,
      socialIntegrated2ById('INT2-13')!,
      socialIntegrated2ById('INT2-14')!,
      socialIntegrated2ById('INT2-15')!,
      socialIntegrated2ById('INT2-16')!,
    ]) {
      for (final layer in SocialProblemLayer.values) {
        for (final question in unit.questionsFor(layer)) {
          expect(ids.add(question.id), isTrue, reason: question.id);
          expect(question.choices, isNotEmpty, reason: question.id);
          expect(question.prompt.trim(), isNotEmpty, reason: question.id);
          expect(question.explanation.trim(), isNotEmpty, reason: question.id);
          expect(
            question.explanation.contains('Word 원고'),
            isFalse,
            reason: question.id,
          );
          expect(
            question.answerIndex,
            inInclusiveRange(0, question.choices.length - 1),
            reason: question.id,
          );
        }
      }
    }

    final first = socialIntegratedUnit1;
    expect(first.conceptQuestions.take(8).map((q) => q.answerIndex).toList(), [
      1,
      0,
      1,
      0,
      1,
      0,
      1,
      0,
    ]);
    expect(first.conceptQuestions.last.answerIndex, 2);
    expect(first.conceptQuestions.last.choices, hasLength(5));
    expect(first.practiceQuestions.take(6).map((q) => q.answerIndex).toList(), [
      1,
      0,
      1,
      0,
      1,
      0,
    ]);
    expect(first.practiceQuestions[71].answerIndex, 0);
    expect(
      first.practiceQuestions.skip(72).take(8).map((q) => q.answerIndex).toList(),
      [0, 1, 2, 3, 4, 0, 1, 2],
    );
    expect(first.examQuestions.take(16).map((q) => q.answerIndex).toList(), [
      0,
      1,
      2,
      3,
      4,
      1,
      2,
      3,
      4,
      0,
      2,
      3,
      4,
      0,
      1,
      3,
    ]);
    expect(first.examQuestions.take(16).every((q) => q.choices.length == 5), isTrue);

    final second = socialIntegrated2ById('INT2-02')!;
    expect(
      second.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [1, 0, 1, 0, 1, 0, 0, 1, 1, 0],
    );
    expect(
      second.conceptQuestions.skip(10).take(3).map((q) => q.answerIndex).toList(),
      [1, 2, 2],
    );
    expect(
      second.conceptQuestions.skip(10).take(3).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      second.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      second.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [0, 1, 2, 3, 4, 1, 2, 3, 4, 0],
    );
    expect(second.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(second.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      0,
      1,
      2,
      3,
      4,
      1,
      2,
      3,
      4,
      0,
      2,
      3,
      4,
      0,
      1,
      3,
      4,
      0,
    ]);

    final third = socialIntegrated2ById('INT2-03')!;
    expect(third.conceptQuestions.take(19).map((q) => q.answerIndex).toList(), [
      1,
      0,
      1,
      0,
      0,
      0,
      1,
      1,
      1,
      1,
      0,
      0,
      0,
      1,
      1,
      0,
      1,
      0,
      0,
    ]);
    expect(third.conceptQuestions.skip(19).take(4).map((q) => q.answerIndex).toList(), [
      2,
      2,
      2,
      3,
    ]);
    expect(
      third.conceptQuestions.skip(19).take(4).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      third.practiceQuestions.take(60).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(third.practiceQuestions.take(60).map((q) => q.answerIndex).toList(), [
      0, 1, 0, 1, 0, 0, // 자료 1 OXOXOO
      0, 1, 0, 1, 0, 1, // 자료 2 OXOXOX
      0, 1, 0, 0, 0, 1, // 자료 3 OXOOOX
      0, 1, 0, 1, 1, 0, // 자료 4 OXOXXO
      0, 1, 0, 1, 0, 1, // 자료 5 OXOXOX
      0, 1, 0, 1, 0, 1, // 자료 6 OXOXOX
      0, 1, 0, 0, 1, 0, // 자료 7 OXOOXO
      0, 0, 1, 0, 0, 1, // 자료 8 OOXOOX
      0, 1, 0, 0, 1, 0, // 자료 9 OXOOXO
      0, 1, 0, 1, 0, 0, // 자료 10 OXOXOO
    ]);
    expect(
      third.examQuestions.take(50).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(third.examQuestions.take(50).map((q) => q.answerIndex).toList(), [
      0, 1, 0, 1, 0, // 사례 1 OXOXO
      0, 0, 1, 0, 0, // 사례 2 OOXOO
      0, 0, 1, 0, 1, // 사례 3 OOXOX
      0, 1, 0, 1, 1, // 사례 4 OXOXX
      1, 0, 1, 0, 1, // 사례 5 XOXOX
      0, 1, 0, 1, 0, // 사례 6 OXOXO
      0, 0, 1, 0, 1, // 사례 7 OOXOX
      0, 0, 1, 1, 0, // 사례 8 OOXXO
      0, 1, 1, 0, 1, // 사례 9 OXXOX
      0, 1, 0, 1, 0, // 사례 10 OXOXO
    ]);
    expect(third.examQuestions.skip(50).take(8).map((q) => q.answerIndex).toList(), [
      0,
      1,
      2,
      3,
      4,
      0,
      1,
      2,
    ]);
    expect(
      third.examQuestions.skip(50).take(8).every((q) => q.choices.length == 5),
      isTrue,
    );

    final fourth = socialIntegrated2ById('INT2-04')!;
    expect(
      fourth.conceptQuestions.take(12).map((q) => q.answerIndex).toList(),
      [0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0],
    );
    expect(
      fourth.conceptQuestions.skip(12).take(2).map((q) => q.answerIndex).toList(),
      [1, 0],
    );
    expect(
      fourth.conceptQuestions.skip(12).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      fourth.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      fourth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 0, 0, 1, 1, 0, // 사례 1 OOOXXO
        0, 1, 0, 1, 0, 0, // 사례 2 OXOXOO
        0, 1, 0, 1, 0, 1, // 사례 3 OXOXOX
        0, 0, 1, 0, 0, 1, // 사례 4 OOXOOX
        0, 0, 1, 1, 0, 0, // 사례 5 OOXXOO
        0, 0, 1, 0, 1, 0, // 사례 6 OOXOXO
        0, 1, 0, 1, 0, 1, // 사례 7 OXOXOX
        0, 0, 1, 1, 0, 1, // 사례 8 OOXXOX
        0, 0, 1, 0, 1, 0, // 사례 9 OOXOXO
        0, 0, 1, 0, 0, 1, // 사례 10 OOXOOX
        0, 1, 0, 1, 0, 0, // 사례 11 OXOXOO
        0, 0, 0, 1, 0, 1, // 사례 12 OOOXOX
      ],
    );
    expect(
      fourth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [0, 1, 2, 3, 4, 1, 2, 3, 4, 4],
    );
    expect(
      fourth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(fourth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(fourth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      0,
      1,
      2,
      3,
      4,
      1,
      2,
      3,
      4,
      0,
      2,
      3,
      4,
      0,
      1,
      3,
      4,
      0,
    ]);

    final fifth = socialIntegrated2ById('INT2-05')!;
    expect(fifth.conceptQuestions.take(8).map((q) => q.answerIndex).toList(), [
      1,
      0,
      1,
      0,
      0,
      1,
      0,
      0,
    ]);
    expect(fifth.conceptQuestions.skip(8).take(2).map((q) => q.answerIndex).toList(), [
      1,
      2,
    ]);
    expect(
      fifth.conceptQuestions.skip(8).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      fifth.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      fifth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 0, 1, 0, // 사례 1 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 2 OXOOXO
        0, 1, 0, 0, 0, 1, // 사례 3 OXOOOX
        0, 1, 0, 0, 1, 0, // 사례 4 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 5 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 6 OXOOXO
        0, 0, 1, 0, 0, 1, // 사례 7 OOXOOX
        0, 1, 0, 0, 1, 0, // 사례 8 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 9 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 10 OXOOXO
        0, 0, 1, 0, 1, 0, // 사례 11 OOXOXO
        0, 1, 0, 1, 0, 0, // 사례 12 OXOXOO
      ],
    );
    expect(
      fifth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [0, 1, 2, 3, 4, 1, 2, 3, 4, 0],
    );
    expect(
      fifth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(fifth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(fifth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      0,
      1,
      2,
      3,
      4,
      1,
      2,
      3,
      4,
      0,
      2,
      3,
      4,
      0,
      1,
      3,
      4,
      0,
    ]);

    final sixth = socialIntegrated2ById('INT2-06')!;
    expect(sixth.conceptQuestions.take(8).map((q) => q.answerIndex).toList(), [
      1,
      0,
      0,
      1,
      0,
      0,
      0,
      1,
    ]);
    expect(sixth.conceptQuestions.skip(8).take(2).map((q) => q.answerIndex).toList(), [
      1,
      1,
    ]);
    expect(
      sixth.conceptQuestions.skip(8).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      sixth.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      sixth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 1, 0, 0, // 사례 1 OXOXOO
        0, 0, 1, 0, 1, 0, // 사례 2 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 3 OOXOXO
        0, 0, 1, 0, 0, 0, // 사례 4 OOXOOO
        0, 0, 1, 0, 1, 0, // 사례 5 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 6 OOXOXO
        0, 0, 0, 1, 0, 0, // 사례 7 OOOXOO
        0, 0, 0, 1, 0, 1, // 사례 8 OOOXOX
        0, 0, 0, 1, 0, 0, // 사례 9 OOOXOO
        0, 0, 0, 1, 1, 0, // 사례 10 OOOXXO
        0, 0, 1, 0, 1, 0, // 사례 11 OOXOXO
        0, 0, 1, 0, 0, 1, // 사례 12 OOXOOX
      ],
    );
    expect(
      sixth.practiceQuestions.skip(72).take(8).map((q) => q.answerIndex).toList(),
      [1, 3, 0, 4, 2, 0, 3, 2],
    );
    expect(
      sixth.practiceQuestions.skip(72).take(8).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(sixth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(sixth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      1,
      3,
      0,
      4,
      2,
      0,
      2,
      4,
      1,
      3,
      4,
      1,
      3,
      0,
      2,
      3,
      0,
      4,
    ]);

    final seventh = socialIntegrated2ById('INT2-07')!;
    expect(
      seventh.conceptQuestions.take(8).map((q) => q.answerIndex).toList(),
      [0, 0, 1, 0, 1, 0, 1, 0],
    );
    expect(
      seventh.conceptQuestions.skip(8).take(2).map((q) => q.answerIndex).toList(),
      [1, 0],
    );
    expect(
      seventh.conceptQuestions.skip(8).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      seventh.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      seventh.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 0, 0, 1, 0, 1, // 사례 1 OOXOXO
        0, 1, 0, 0, 1, 0, // 사례 2 OXOOXO
        0, 0, 1, 0, 1, 0, // 사례 3 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 4 OOXOXO
        0, 1, 0, 1, 0, 0, // 사례 5 OXOXOO
        0, 0, 1, 0, 1, 0, // 사례 6 OOXOXO
        0, 1, 0, 0, 1, 0, // 사례 7 OXOOXO
        0, 1, 0, 1, 0, 0, // 사례 8 OXOXOO
        0, 0, 1, 0, 0, 0, // 사례 9 OOXOOO
        0, 0, 1, 0, 1, 0, // 사례 10 OOXOXO
        0, 0, 0, 1, 0, 0, // 사례 11 OOOXOO
        0, 0, 1, 0, 1, 0, // 사례 12 OOXOXO
      ],
    );
    expect(
      seventh.practiceQuestions.skip(72).take(8).map((q) => q.answerIndex).toList(),
      [1, 3, 0, 4, 2, 0, 3, 2],
    );
    expect(
      seventh.practiceQuestions.skip(72).take(8).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(seventh.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(seventh.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      1,
      3,
      0,
      4,
      2,
      0,
      2,
      4,
      1,
      3,
      4,
      1,
      3,
      0,
      2,
      3,
      0,
      4,
    ]);

    final eighth = socialIntegrated2ById('INT2-08')!;
    expect(
      eighth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [1, 0, 0, 1, 1, 0, 0, 1, 0, 0],
    );
    expect(
      eighth.conceptQuestions.skip(10).take(3).map((q) => q.answerIndex).toList(),
      [2, 1, 3],
    );
    expect(
      eighth.conceptQuestions.skip(10).take(3).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      eighth.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      eighth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 0, 1, 0, // 사례 1 OXOOXO
        0, 0, 1, 0, 1, 0, // 사례 2 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 3 OOXOXO
        0, 0, 1, 0, 0, 1, // 사례 4 OOXOOX
        0, 0, 1, 0, 1, 0, // 사례 5 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 6 OOXOXO
        0, 0, 1, 1, 0, 0, // 사례 7 OOXXOO
        0, 0, 1, 0, 1, 0, // 사례 8 OOXOXO
        0, 1, 0, 1, 0, 0, // 사례 9 OXOXOO
        0, 1, 0, 1, 0, 0, // 사례 10 OXOXOO
        0, 0, 1, 0, 1, 0, // 사례 11 OOXOXO
        0, 0, 1, 0, 0, 1, // 사례 12 OOXOOX
      ],
    );
    expect(
      eighth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [1, 3, 0, 4, 2, 0, 3, 1, 4, 2],
    );
    expect(
      eighth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(eighth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(eighth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      1,
      3,
      0,
      4,
      2,
      0,
      2,
      4,
      1,
      3,
      4,
      1,
      3,
      0,
      2,
      3,
      0,
      4,
    ]);

    final ninth = socialIntegrated2ById('INT2-09')!;
    expect(ninth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(), [
      1,
      0,
      0,
      1,
      0,
      1,
      0,
      1,
      0,
      1,
    ]);
    expect(ninth.conceptQuestions.skip(10).take(3).map((q) => q.answerIndex).toList(), [
      1,
      2,
      1,
    ]);
    expect(
      ninth.conceptQuestions.skip(10).take(3).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      ninth.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      ninth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 0, 1, 0, // 사례 1 OXOOXO
        0, 1, 0, 1, 0, 1, // 사례 2 OXOXOX
        0, 0, 0, 1, 0, 1, // 사례 3 OOOXOX
        0, 1, 0, 0, 1, 0, // 사례 4 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 5 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 6 OXOOXO
        0, 0, 1, 0, 1, 0, // 사례 7 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 8 OOXOXO
        0, 0, 1, 1, 0, 0, // 사례 9 OOXXOO
        0, 0, 1, 0, 1, 0, // 사례 10 OOXOXO
        0, 1, 0, 0, 0, 1, // 사례 11 OXOOOX
        0, 0, 1, 0, 0, 1, // 사례 12 OOXOOX
      ],
    );
    expect(
      ninth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [1, 3, 0, 4, 2, 0, 3, 1, 4, 2],
    );
    expect(
      ninth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(ninth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(ninth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      1,
      3,
      0,
      4,
      2,
      0,
      2,
      4,
      1,
      3,
      4,
      1,
      3,
      0,
      2,
      3,
      0,
      4,
    ]);

    final tenth = socialIntegrated2ById('INT2-10')!;
    expect(tenth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(), [
      0,
      0,
      1,
      0,
      1,
      0,
      0,
      1,
      0,
      1,
    ]);
    expect(tenth.conceptQuestions.skip(10).take(2).map((q) => q.answerIndex).toList(), [
      1,
      1,
    ]);
    expect(
      tenth.conceptQuestions.skip(10).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      tenth.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      tenth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 1, 0, 0, // 사례 1 OXOXOO
        0, 0, 1, 0, 0, 1, // 사례 2 OOXOOX
        0, 0, 1, 0, 1, 0, // 사례 3 OOXOXO
        0, 1, 0, 1, 0, 1, // 사례 4 OXOXOX
        0, 0, 1, 0, 0, 1, // 사례 5 OOXOOX
        0, 0, 0, 1, 0, 1, // 사례 6 OOOXOX
        0, 0, 1, 0, 1, 0, // 사례 7 OOXOXO
        0, 1, 0, 0, 1, 0, // 사례 8 OXOOXO
        0, 0, 0, 1, 0, 1, // 사례 9 OOOXOX
        0, 0, 0, 1, 0, 1, // 사례 10 OOOXOX
        0, 0, 1, 0, 1, 0, // 사례 11 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 12 OOXOXO
      ],
    );
    expect(
      tenth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [1, 3, 0, 4, 2, 0, 3, 1, 4, 2],
    );
    expect(
      tenth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(tenth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(tenth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      1,
      3,
      0,
      4,
      2,
      0,
      2,
      4,
      1,
      3,
      4,
      1,
      3,
      0,
      2,
      3,
      0,
      4,
    ]);

    final eleventh = socialIntegrated2ById('INT2-11')!;
    expect(
      eleventh.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [0, 0, 1, 1, 0, 0, 0, 1, 0, 0],
    );
    expect(
      eleventh.conceptQuestions.skip(10).take(2).map((q) => q.answerIndex).toList(),
      [1, 1],
    );
    expect(
      eleventh.conceptQuestions.skip(10).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      eleventh.practiceQuestions
          .take(72)
          .every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      eleventh.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 0, 1, 0, 1, 0, // 사례 1 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 2 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 3 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 4 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 5 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 6 OOXOXO
        0, 0, 0, 1, 0, 0, // 사례 7 OOOXOO
        0, 0, 0, 1, 1, 0, // 사례 8 OOOXXO
        1, 0, 0, 1, 0, 0, // 사례 9 XOOXOO
        0, 0, 0, 1, 0, 1, // 사례 10 OOOXOX
        0, 1, 0, 0, 1, 0, // 사례 11 OXOOXO
        0, 0, 1, 0, 1, 0, // 사례 12 OOXOXO
      ],
    );
    expect(
      eleventh.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [1, 3, 0, 4, 2, 0, 3, 1, 4, 2],
    );
    expect(
      eleventh.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(eleventh.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(eleventh.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      1,
      3,
      0,
      4,
      2,
      0,
      3,
      1,
      4,
      2,
      3,
      0,
      4,
      1,
      2,
      4,
      1,
      3,
    ]);

    final twelfth = socialIntegrated2ById('INT2-12')!;
    expect(
      twelfth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [0, 1, 1, 0, 0, 1, 0, 1, 0, 0],
    );
    expect(
      twelfth.conceptQuestions.skip(10).take(2).map((q) => q.answerIndex).toList(),
      [1, 0],
    );
    expect(
      twelfth.conceptQuestions.skip(10).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      twelfth.practiceQuestions.take(72).every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      twelfth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 0, 1, 0, 1, 0, // 사례 1 OOXOXO
        0, 1, 0, 0, 1, 0, // 사례 2 OXOOXO
        0, 1, 0, 0, 1, 0, // 사례 3 OXOOXO
        0, 0, 0, 1, 0, 1, // 사례 4 OOOXOX
        0, 0, 1, 0, 0, 0, // 사례 5 OOXOOO
        0, 0, 1, 0, 1, 0, // 사례 6 OOXOXO
        0, 0, 0, 1, 0, 1, // 사례 7 OOOXOX
        0, 0, 1, 0, 0, 1, // 사례 8 OOXOOX
        0, 0, 1, 0, 0, 1, // 사례 9 OOXOOX
        0, 0, 1, 0, 1, 0, // 사례 10 OOXOXO
        0, 0, 1, 0, 0, 1, // 사례 11 OOXOOX
        0, 0, 0, 1, 0, 1, // 사례 12 OOOXOX
      ],
    );
    expect(
      twelfth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [2, 0, 4, 1, 3, 1, 4, 0, 3, 2],
    );
    expect(
      twelfth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(twelfth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(twelfth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      2,
      0,
      4,
      1,
      3,
      1,
      4,
      0,
      3,
      2,
      0,
      3,
      1,
      4,
      2,
      3,
      1,
      0,
    ]);

    final thirteenth = socialIntegrated2ById('INT2-13')!;
    expect(
      thirteenth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [0, 1, 0, 1, 0, 0, 1, 0, 0, 0],
    );
    expect(
      thirteenth.conceptQuestions.skip(10).take(1).map((q) => q.answerIndex).toList(),
      [1],
    );
    expect(
      thirteenth.conceptQuestions.skip(10).take(1).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      thirteenth.practiceQuestions
          .take(72)
          .every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      thirteenth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 1, 0, 0, // 사례 1 OXOXOO
        0, 0, 0, 1, 1, 0, // 사례 2 OOOXXO
        0, 1, 0, 0, 1, 0, // 사례 3 OXOOXO
        0, 1, 0, 0, 0, 1, // 사례 4 OXOOOX
        0, 1, 0, 0, 1, 0, // 사례 5 OXOOXO
        0, 0, 1, 0, 0, 1, // 사례 6 OOXOOX
        0, 0, 0, 1, 0, 1, // 사례 7 OOOXOX
        0, 0, 1, 0, 1, 0, // 사례 8 OOXOXO
        0, 0, 0, 1, 0, 1, // 사례 9 OOOXOX
        0, 1, 0, 0, 1, 0, // 사례 10 OXOOXO
        0, 0, 1, 0, 1, 0, // 사례 11 OOXOXO
        0, 0, 0, 1, 0, 1, // 사례 12 OOOXOX
      ],
    );
    expect(
      thirteenth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [3, 1, 4, 0, 2, 2, 0, 3, 1, 4],
    );
    expect(
      thirteenth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      thirteenth.examQuestions.take(18).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(thirteenth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      3,
      1,
      4,
      0,
      2,
      2,
      0,
      3,
      1,
      4,
      1,
      4,
      2,
      0,
      3,
      0,
      2,
      1,
    ]);

    final fourteenth = socialIntegrated2ById('INT2-14')!;
    expect(
      fourteenth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [0, 0, 1, 1, 0, 1, 0, 0, 0, 1],
    );
    expect(
      fourteenth.conceptQuestions.skip(10).take(1).map((q) => q.answerIndex).toList(),
      [1],
    );
    expect(
      fourteenth.conceptQuestions.skip(10).take(1).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      fourteenth.practiceQuestions
          .take(72)
          .every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      fourteenth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 0, 1, 1, // 사례 1 OXOOXX
        0, 1, 0, 1, 0, 1, // 사례 2 OXOXOX
        0, 0, 0, 1, 0, 1, // 사례 3 OOOXOX
        0, 0, 1, 0, 0, 1, // 사례 4 OOXOOX
        0, 0, 0, 1, 0, 1, // 사례 5 OOOXOX
        0, 0, 1, 0, 1, 0, // 사례 6 OOXOXO
        0, 0, 1, 0, 0, 1, // 사례 7 OOXOOX
        0, 1, 0, 0, 1, 0, // 사례 8 OXOOXO
        0, 0, 1, 0, 1, 0, // 사례 9 OOXOXO
        0, 1, 0, 0, 1, 0, // 사례 10 OXOOXO
        0, 0, 0, 1, 0, 1, // 사례 11 OOOXOX
        0, 0, 0, 1, 1, 0, // 사례 12 OOOXXO
      ],
    );
    expect(
      fourteenth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [1, 4, 2, 0, 3, 3, 1, 4, 0, 2],
    );
    expect(
      fourteenth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      fourteenth.examQuestions.take(18).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(fourteenth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      1,
      4,
      2,
      0,
      3,
      3,
      1,
      4,
      0,
      2,
      2,
      0,
      3,
      1,
      4,
      4,
      2,
      0,
    ]);

    final fifteenth = socialIntegrated2ById('INT2-15')!;
    expect(
      fifteenth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [0, 1, 0, 1, 0, 1, 0, 0, 0, 0],
    );
    expect(
      fifteenth.conceptQuestions.skip(10).take(1).map((q) => q.answerIndex).toList(),
      [1],
    );
    expect(
      fifteenth.conceptQuestions[10].choices[1],
      '여러 사회·경제 조건의 상호작용을 본다.',
    );
    expect(
      fifteenth.conceptQuestions.skip(10).take(1).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      fifteenth.practiceQuestions
          .take(72)
          .every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      fifteenth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 0, 1, 0, // 사례 1 OXOOXO
        0, 0, 1, 0, 0, 0, // 사례 2 OOXOOO
        0, 0, 0, 1, 1, 0, // 사례 3 OOOXXO
        0, 0, 1, 0, 0, 1, // 사례 4 OOXOOX
        0, 0, 1, 0, 1, 0, // 사례 5 OOXOXO
        0, 1, 0, 0, 0, 1, // 사례 6 OXOOOX
        0, 0, 1, 0, 0, 1, // 사례 7 OOXOOX
        0, 0, 0, 1, 0, 1, // 사례 8 OOOXOX
        0, 0, 0, 0, 1, 0, // 사례 9 OOOOXO
        0, 0, 1, 0, 1, 0, // 사례 10 OOXOXO
        0, 0, 1, 0, 1, 0, // 사례 11 OOXOXO
        0, 0, 1, 0, 0, 0, // 사례 12 OOXOOO
      ],
    );
    expect(
      fifteenth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [4, 1, 3, 0, 2, 1, 3, 0, 4, 2],
    );
    expect(
      fifteenth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(fifteenth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(fifteenth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      4,
      1,
      3,
      0,
      2,
      1,
      3,
      0,
      4,
      2,
      0,
      4,
      1,
      3,
      2,
      2,
      0,
      4,
    ]);

    final sixteenth = socialIntegrated2ById('INT2-16')!;
    expect(
      sixteenth.conceptQuestions.take(10).map((q) => q.answerIndex).toList(),
      [0, 1, 0, 0, 0, 1, 0, 1, 0, 0],
    );
    expect(
      sixteenth.conceptQuestions.skip(10).take(2).map((q) => q.answerIndex).toList(),
      [0, 0],
    );
    expect(
      sixteenth.conceptQuestions[10].choices[0],
      '기술·가격·매장량·생산량에 따라 달라질 수 있다.',
    );
    expect(
      sixteenth.conceptQuestions[11].choices[0],
      '자원 투입과 폐기물을 줄이는 순환적 이용을 실천한다.',
    );
    expect(
      sixteenth.conceptQuestions.skip(10).take(2).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(
      sixteenth.practiceQuestions
          .take(72)
          .every((q) => q.choices.join() == 'OX'),
      isTrue,
    );
    expect(
      sixteenth.practiceQuestions.take(72).map((q) => q.answerIndex).toList(),
      [
        0, 1, 0, 1, 0, 1, // 사례 1 OXOXOX
        0, 1, 0, 0, 0, 1, // 사례 2 OXOOOX
        0, 0, 0, 1, 0, 1, // 사례 3 OOOXOX
        0, 0, 1, 0, 1, 0, // 사례 4 OOXOXO
        0, 1, 0, 0, 1, 0, // 사례 5 OXOOXO
        0, 0, 0, 1, 0, 1, // 사례 6 OOOXOX
        0, 1, 0, 0, 1, 0, // 사례 7 OXOOXO
        0, 0, 0, 1, 0, 1, // 사례 8 OOOXOX
        0, 0, 1, 0, 1, 0, // 사례 9 OOXOXO
        0, 0, 1, 0, 0, 1, // 사례 10 OOXOOX
        0, 0, 0, 1, 0, 0, // 사례 11 OOOXOO
        0, 0, 1, 0, 0, 1, // 사례 12 OOXOOX
      ],
    );
    expect(
      sixteenth.practiceQuestions.skip(72).take(10).map((q) => q.answerIndex).toList(),
      [0, 3, 1, 4, 2, 4, 1, 3, 0, 2],
    );
    expect(
      sixteenth.practiceQuestions.skip(72).take(10).every((q) => q.choices.length == 5),
      isTrue,
    );
    expect(sixteenth.examQuestions.take(18).every((q) => q.choices.length == 5), isTrue);
    expect(sixteenth.examQuestions.take(18).map((q) => q.answerIndex).toList(), [
      0,
      3,
      1,
      4,
      2,
      4,
      1,
      3,
      0,
      2,
      2,
      0,
      4,
      1,
      3,
      3,
      4,
      1,
    ]);
    expect(sixteenth.examQuestions[13].answerIndex, 1);
    expect(
      sixteenth.examQuestions[13].choices[0],
      '석탄 사용을 늘리고 단열을 악화하는 조합이라고 볼 수 있다.',
    );
    expect(sixteenth.examQuestions[13].choices[1], '재생에너지·효율·전력망·저장장치·전기화 확대');
    expect(sixteenth.examQuestions[13].choices[3], '에너지 소비만 늘리는 조합이라고 볼 수 있다.');
    expect(
      sixteenth.examQuestions[13].choices[4],
      '모든 교통수단을 금지하는 조합이라고 볼 수 있다.',
    );
  });

  test('P2 핵심 보강 개념이 앱 단원에 연결되어 있다', () {
    final eighth = socialIntegrated2ById('INT2-08')!;
    expect(
      eighth.sections.map((section) => section.title),
      contains(
        '보충 PART E. 시장 실패 3유형 — 공공재·외부 효과·독과점',
      ),
    );
    expect(eighth.glossary.map((item) => item.term), contains('노동 3권'));
    expect(eighth.glossary.map((item) => item.term), contains('소비자 주권'));

    final fifteenth = socialIntegrated2ById('INT2-15')!;
    expect(
      fifteenth.sections.map((section) => section.title),
      contains('PART 14. 인구 지표는 무엇을 분모로 할까?'),
    );
    expect(
      fifteenth.sections.map((section) => section.title),
      contains('PART 15. 인구는 왜 늘고, 왜 움직일까?'),
    );
    expect(fifteenth.glossary.map((item) => item.term), contains('노령화 지수'));
    expect(fifteenth.glossary.map((item) => item.term), contains('인구 변천 모형'));

    final sixteenth = socialIntegrated2ById('INT2-16')!;
    expect(
      sixteenth.sections.map((section) => section.title),
      contains('PART 14. 신·재생 에너지와 자원 갈등은 어떻게 볼까?'),
    );
    expect(
      sixteenth.sections.map((section) => section.title),
      contains('PART 15. 기후 변화에 국제 사회는 어떻게 대응할까?'),
    );
    expect(sixteenth.glossary.map((item) => item.term), contains('파리 협정'));
    expect(
      sixteenth.glossary.map((item) => item.term),
      contains('탄소 배출권 거래제'),
    );
  });
}
