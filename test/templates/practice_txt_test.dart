// 공용 문제 txt(`lib/templates/practice_txt/`) 테스트.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

const _fixture = '''
@unit TST-01
@concept자료 -

@자료 S1
제목: 갑의 주장
화자: 갑
본문: 사람을 아끼는 마음이 먼저이고 예절은 그 마음을 드러내는 방식이다.

@자료 T1
제목: 갑과 을의 대화
대화: 갑 | 덕으로 이끌어야 백성이 스스로 부끄러움을 안다.
대화: 을 | 분명한 법과 상벌이 있어야 질서가 선다.

@자료 V1
제목: 세 사상가의 공통점과 차이점
벤: 갑 | 을 | 병
영역: ㄱ | A
영역: ㄴ | AB
영역: ㄷ | ABC

@진술 S01
진술: 공자는 인을 예의 바탕으로 보았다.
정답: O
해설: 인이 바탕, 예가 표현이에요.

@진술 S02
진술: 공자는 엄한 형벌을 통치의 중심으로 삼았다.
정답: X
오류구절: 엄한 형벌을
교정: 덕과 예를
해설: 형벌 중심은 법가예요.

@진술 S03
진술: 공자는 정명을 강조했다.
정답: O
해설: 이름에 맞는 역할.

@진술 S04
진술: 공자는 군자를 타고난 신분으로 보았다.
정답: X
오류구절: 타고난 신분으로
교정: 덕을 닦은 사람으로
해설: 덕으로 정해져요.

@진술 E01
진술: 갑은 마음을 예절보다 근본으로 본다.
정답: O
자료: S1
해설: 마음이 먼저라고 했어요.

@진술 F01
진술: 갑은 덕에 의한 감화를 중시한다.
정답: O
단계: 실전2
자료: T1
해설: 덕으로 이끈다고 했어요.

@진술 F02
진술: 을은 형벌 없이 질서가 선다고 본다.
정답: X
단계: 실전2
자료: T1
오류구절: 형벌 없이
교정: 법과 상벌로
해설: 을은 상벌을 중시해요.

@진술 F03
진술: 갑과 을은 사회 질서를 세우려 한다.
정답: O
단계: 실전2
자료: T1
해설: 둘 다 질서를 바라요.

@문항 P01
단계: 실전1
자료: -
질문: 공자의 입장으로 옳은 것만을 〈보기〉에서 고른 것은?
ㄱ: S01
ㄴ: S02
ㄷ: S03
보기: ㄱ
보기: ㄷ
보기: ㄱ, ㄴ
보기: ㄱ, ㄷ
보기: ㄱ, ㄴ, ㄷ
정답: 4
해설: ㄴ은 법가예요.

@문항 F10
단계: 실전2
자료: T1
질문: 갑, 을에 대한 설명으로 옳은 것만을 〈보기〉에서 고른 것은?
ㄱ: F01
ㄴ: F02
ㄷ: F03
보기: ㄱ
보기: ㄴ
보기: ㄱ, ㄴ
보기: ㄱ, ㄷ
보기: ㄴ, ㄷ
정답: 4
해설: ㄴ이 틀려요.

@문항 F11
단계: 실전2
자료: V1
질문: ㄱ~ㄷ에 들어갈 진술로 옳은 것은?
보기: ㄱ: 하나
보기: ㄴ: 둘
보기: ㄷ: 셋
보기: ㄱ: 넷
보기: ㄴ: 다섯
정답: 2
해설: 예시.
''';

void main() {
  test('사회 확장 문법(화자 · 대화 · 벤 · 진술 · 〈보기〉)을 읽는다', () {
    final bank = parsePracticeTxt(_fixture);
    expect(bank.unitId, 'TST-01');
    expect(bank.sources['S1']!.speaker, '갑');
    expect(bank.sources['T1']!.dialogue.length, 2);
    expect(bank.sources['V1']!.venn!.regions, {'ㄱ': 'A', 'ㄴ': 'AB', 'ㄷ': 'ABC'});
    expect(bank.statementPool(PracticeStage.ox).length, 4);
    expect(bank.statementPool(PracticeStage.evidence).single.id, 'E01');
    expect(bank.statementPool(PracticeStage.practicalTwo).length, 3);
    final p = bank.pool(PracticeStage.practicalOne).single;
    expect(bank.trueLabels(p), {'ㄱ', 'ㄷ'});
    expect(p.answerIndex, 3);
  });

  test('〈보기〉 정답이 진술 O/X 와 다르면 오류', () {
    final bad = _fixture.replaceFirst('보기: ㄱ, ㄴ, ㄷ\n정답: 4', '보기: ㄱ, ㄴ, ㄷ\n정답: 3');
    expect(() => parsePracticeTxt(bad), throwsA(isA<FormatException>().having((e) => e.message, 'm', contains('정답 4번'))));
  });

  test('X 진술은 오류구절 · 교정이 필요하다', () {
    final bad = _fixture.replaceFirst('오류구절: 엄한 형벌을\n', '');
    expect(() => parsePracticeTxt(bad), throwsFormatException);
  });

  test('실전2 자료를 앞 단계에서 쓰면 오류', () {
    final bad = _fixture.replaceFirst('정답: O\n자료: S1', '정답: O\n자료: T1');
    expect(() => parsePracticeTxt(bad), throwsFormatException);
  });

  test('벤 자료의 보기 표지가 영역에 없으면 오류', () {
    final bad = _fixture.replaceFirst('보기: ㄴ: 다섯', '보기: ㅁ: 다섯');
    expect(() => parsePracticeTxt(bad), throwsFormatException);
  });

  test('은행 뽑기: O · X 반씩, 회차마다 다른 묶음', () {
    final bank = parsePracticeTxt(_fixture);
    final a = bank.draw(PracticeStage.ox, 2, round: 0);
    final b = bank.draw(PracticeStage.ox, 2, round: 1);
    expect(a.where((s) => s.truth).length, 1);
    expect(a.where((s) => !s.truth).length, 1);
    expect(a.map((s) => s.id).toSet(), isNot(b.map((s) => s.id).toSet()));
  });

  test('공용 OX: 5:5와 회전 추출을 유지하되 정답을 번갈아 내지 않는다', () {
    final statements = {
      for (final truth in [true, false])
        for (var i = 0; i < 15; i++)
          '${truth ? 'O' : 'X'}$i': PracticeStatement(
            id: '${truth ? 'O' : 'X'}$i',
            stage: PracticeStage.ox,
            text: '진술 $i',
            truth: truth,
            explanation: '검증용 해설',
          ),
    };
    final bank = PracticeBank('SAC-02', {}, {}, statements, []);
    final sets = <Set<String>>[];
    final orders = <String>{};
    for (var round = 0; round < 30; round++) {
      final a = bank.draw(PracticeStage.ox, 10, round: round);
      expect(a.length, 10);
      expect(a.where((s) => s.truth).length, 5);
      expect(a.map((s) => s.id).toSet().length, 10);
      final pattern = a.map((s) => s.truth ? 'O' : 'X').join();
      expect(pattern, isNot(anyOf('OXOXOXOXOX', 'XOXOXOXOXO')));
      expect(RegExp('OOOO|XXXX').hasMatch(pattern), isFalse);
      expect(
        a.map((s) => s.id),
        orderedEquals(bank.draw(PracticeStage.ox, 10, round: round).map((s) => s.id)),
      );
      orders.add(pattern);
      if (round < 3) sets.add(a.map((s) => s.id).toSet());
    }
    expect(orders.length, greaterThan(2));
    expect(sets.expand((ids) => ids).toSet().length, 30);
    expect(bank.draw(PracticeStage.ox, 40).length, 30);
  });


  test('품질 점검: X 진술의 극단어를 찾는다', () {
    final bank = parsePracticeTxt(_fixture.replaceFirst('공자는 엄한 형벌을', '공자는 항상 엄한 형벌을'));
    expect(reviewPracticeBank(bank).any((w) => w.contains('극단어')), isTrue);
  });

  test('정보 INF-01.practice.txt 도 같은 문법으로 읽힌다', () {
    final f = File('docs/informatics_pilot/INF-01.practice.txt');
    if (!f.existsSync()) return;
    final bank = parsePracticeTxt(f.readAsStringSync(), expectedUnit: 'INF-01');
    expect(bank.pool(PracticeStage.ox), isNotEmpty);
    expect(bank.pool(PracticeStage.practicalTwo), isNotEmpty);
  });

  test('윤리와 사상 초안(THT-xx.practice.txt)이 모두 검사를 통과한다', () {
    final dir = Directory('docs/social_concept_drafts');
    if (!dir.existsSync()) return;
    for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.practice.txt'))) {
      final id = f.uri.pathSegments.last.split('.').first;
      final bank = parsePracticeTxt(f.readAsStringSync(), expectedUnit: id);
      expect(reviewPracticeBank(bank), isEmpty, reason: id);
    }
  });
}
