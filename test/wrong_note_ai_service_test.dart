import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/wrong_note_ai_service.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';

void main() {
  group('normalizeWrongNoteAnswer / answersMatch', () {
    test('공백·등호·달러 기호를 같게 본다', () {
      expect(
        WrongNoteAiService.normalizeWrongNoteAnswer('  x = 3  '),
        'x=3',
      );
      expect(
        WrongNoteAiService.normalizeWrongNoteAnswer('\$12\$'),
        '12',
      );
      expect(
        WrongNoteAiService.normalizeWrongNoteAnswer('x＝3'),
        'x=3',
      );
      expect(WrongNoteAiService.answersMatch('x = 3', 'x=3'), isTrue);
      expect(WrongNoteAiService.answersMatch('12', '\$12\$'), isTrue);
      expect(WrongNoteAiService.answersMatch('  3/4  ', '3/4'), isTrue);
      expect(WrongNoteAiService.answersMatch('12', '13'), isFalse);
      expect(WrongNoteAiService.answersMatch(null, '12'), isFalse);
      expect(WrongNoteAiService.answersMatch('', '12'), isFalse);
    });
  });

  group('parseResponse', () {
    test('추가 키 finalAnswer를 읽고 기존 필드도 유지한다', () {
      const raw = '''
{"title":"닮음으로 이차식","summary":"도형의 닮음을 이용해서\\n0. 문제의 요지\\n1. x에 대한 식을 생성","detail":"0. 닮은 삼각형에서 대응변 비\\n1. x/4 = 3/6\\n2. 2x=4\\n정답: x=2","suggestedDifficulty":"상","suggestedCause":"개념부족","finalAnswer":"x=2"}
''';
      final r = WrongNoteAiService.parseResponse(raw);
      expect(r.title, '닮음으로 이차식');
      expect(r.summary, contains('문제의 요지'));
      expect(r.detail, contains('대응변'));
      expect(r.suggestedDifficulty, WrongNoteDifficulty.high);
      expect(r.suggestedCause, WrongNoteCause.concept);
      expect(r.finalAnswer, 'x=2');
    });

    test('finalAnswer가 없어도 파싱되고 숫자 정답도 받는다', () {
      const without = '''
{"title":"절댓값 거리","summary":"절댓값의 뜻","detail":"1. |x|=3","suggestedDifficulty":"하","suggestedCause":"공식미흡"}
''';
      final a = WrongNoteAiService.parseResponse(without);
      expect(a.finalAnswer, isNull);
      expect(a.suggestedDifficulty, WrongNoteDifficulty.low);

      const numeric = '''
{"title":"간단한 덧셈","summary":"덧셈","detail":"1+2=3","suggestedDifficulty":"하","suggestedCause":"연산실수","finalAnswer":12}
''';
      final b = WrongNoteAiService.parseResponse(numeric);
      expect(b.finalAnswer, '12');
    });

    test('finalAnswer가 없으면 detail 마지막 정답 줄을 비교에 쓴다', () {
      const r = WrongNoteAiResult(
        title: 't',
        summary: 's',
        detail: '1. 식\n2. 계산\n정답: x = 3',
      );
      expect(WrongNoteAiService.comparableAnswer(r), 'x = 3');
      expect(
        WrongNoteAiService.answersMatch(
          WrongNoteAiService.comparableAnswer(r),
          'x=3',
        ),
        isTrue,
      );
    });

    test('한 줄로 이어 쓴 단계는 줄바꿈으로 나눈다', () {
      final s = WrongNoteAiService.restoreSolutionLineBreaks(
        r'0. 요지 1. 식을 세움 2. 계산 (a) 공식 (b) 대입',
      );
      expect(s.split('\n'), [
        '0. 요지',
        '1. 식을 세움',
        '2. 계산',
        '(a) 공식',
        '(b) 대입',
      ]);
    });

    test('detail 배열과 두괄식 정답을 맨 앞에 둔다', () {
      const raw = '''
{"title":"절댓값 거리","summary":["절댓값의 뜻","1. 정의"],"detail":["1. |x|=3","2. x=3 또는 x=-3","정답: x=±3"],"suggestedDifficulty":"하","suggestedCause":"공식미흡","finalAnswer":"x=±3"}
''';
      final r = WrongNoteAiService.parseResponse(raw);
      expect(r.summary, contains('절댓값의 뜻'));
      expect(r.summary.split('\n').length, greaterThanOrEqualTo(2));
      expect(r.detail.startsWith('정답: x=±3'), isTrue);
      expect(r.detail.contains('\n\n'), isTrue);
      expect(r.detail.indexOf('정답:'), equals(0));
      expect(r.detail.split('\n').where((e) => e.startsWith('정답')).length, 1);
    });
  });
}