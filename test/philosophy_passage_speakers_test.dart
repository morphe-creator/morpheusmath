import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/tts/speaker_voice_presets.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';

void main() {
  group('해설 목소리 기본값', () {
    test('해설은 호롱이와 같은 이름, 속도 0.5, 음높이 1.0이다', () {
      expect(SpeakerVoicePresets.narrator.name, 'ko-kr-x-koc-network');
      expect(SpeakerVoicePresets.narrator.locale, 'ko-KR');
      expect(SpeakerVoicePresets.narrator.rate, 0.5);
      expect(SpeakerVoicePresets.narrator.pitch, 1.0);
      expect(SpeakerVoicePresets.studentMale.name, 'ko-kr-kod-local');
      expect(SpeakerVoicePresets.studentMale.rate, 0.5);
      expect(SpeakerVoicePresets.studentMale.pitch, 1.4);
      expect(SpeakerVoicePresets.youngBoy.name, 'ko-kr-kod-local');
      expect(SpeakerVoicePresets.youngBoy.rate, 0.52);
      expect(SpeakerVoicePresets.youngBoy.pitch, 1.45);
      expect(SpeakerVoicePresets.studentFemale.name, 'ko-kr-language');
      expect(SpeakerVoicePresets.studentFemale.rate, 0.5);
      expect(SpeakerVoicePresets.studentFemale.pitch, 1.2);
    });
  });

  group('적용 범위', () {
    test('철학 1~3단계 일반 단원만 화자별 읽어주기를 쓴다', () {
      final s1 = StagedReadingCatalog.byId('SR-philosophy-S1-01')!;
      final s2 = StagedReadingCatalog.byId('SR-philosophy-S2-01')!;
      final s3 = StagedReadingCatalog.byId('SR-philosophy-S3-01')!;
      final exam = StagedReadingCatalog.allUnits
          .where((unit) => unit.isExam)
          .first;
      expect(usesPhilosophyPassageSpeech(s1), isTrue);
      expect(usesPhilosophyPassageSpeech(s2), isTrue);
      expect(usesPhilosophyPassageSpeech(s3), isTrue);
      expect(usesPhilosophyPassageSpeech(exam), isFalse);
    });
  });

  group('본문 화자 나누기', () {
    test('따옴표와 말하기 표현으로 남자아이·여자아이 목소리를 고른다', () {
      final unit = _unit(
        story: const [
          '운동장에서 생긴 일',
          '민수는 그림을 보더니 웃었어요.',
          '“강아지 귀가 정말 크다!”',
          '민수는 지우에게 말했어요.',
          '“내가 놀려서 미안해.”',
          '서아가 먼저 “우리 같이 갈래?”라고 말했어요.',
        ],
      );
      final spans = philosophySpokenSpans(unit);
      expect(_firstVoice(spans, '강아지 귀가 정말 크다!'), PhilosophySpeakerVoice.boy);
      expect(_firstName(spans, '강아지 귀가 정말 크다!'), '민수');
      expect(
        spans.firstWhere((span) => span.speakText == '강아지 귀가 정말 크다!').preset,
        SpeakerVoicePresets.youngBoy,
      );
      expect(_firstVoice(spans, '내가 놀려서 미안해.'), PhilosophySpeakerVoice.boy);
      expect(_firstVoice(spans, '우리 같이 갈래?'), PhilosophySpeakerVoice.girl);
      expect(_firstName(spans, '우리 같이 갈래?'), '서아');
    });

    test('약속·별명 따옴표와 성별을 모르는 말은 해설 목소리로 둔다', () {
      final unit = _unit(
        story: const [
          '학교 도서관에는 “읽은 책은 제자리에 놓아요.”라는 약속이 있었어요.',
          '준호는 친구 하린이를 “느림보”라고 불렀어요.',
          '그런데 동생이 놀란 얼굴로 “일부러 그런 게 아니야.”라고 했어요.',
          '지민이는 민아에게 다가가 “걸을 수 있니?”라고 물었어요.',
          '선생님이 “준비가 달라졌구나.”라고 말했어요.',
        ],
      );
      final spans = philosophySpokenSpans(unit);
      expect(
        spans.any(
          (span) =>
              span.speakText.contains('읽은 책은 제자리에 놓아요') &&
              span.voice == PhilosophySpeakerVoice.narrator,
        ),
        isTrue,
      );
      expect(
        spans.any(
          (span) =>
              span.speakText.contains('느림보') &&
              span.voice == PhilosophySpeakerVoice.narrator,
        ),
        isTrue,
      );
      expect(
        _firstVoice(spans, '일부러 그런 게 아니야.'),
        PhilosophySpeakerVoice.narrator,
      );
      expect(_firstName(spans, '일부러 그런 게 아니야.'), '동생');
      expect(_firstVoice(spans, '걸을 수 있니?'), PhilosophySpeakerVoice.narrator);
      expect(_firstName(spans, '걸을 수 있니?'), '지민');
      expect(_firstVoice(spans, '준비가 달라졌구나.'), PhilosophySpeakerVoice.narrator);
    });

    test('한 문단에 두 사람의 대사가 있으면 각각 다른 목소리로 나눈다', () {
      final unit = _unit(
        story: const [
          '준호는 “친해지고 싶어서요.”라고 말했고, 하린이는 “친구들 앞에서 그렇게 부르면 창피해요.”라고 대답했어요.',
        ],
      );
      final spans = philosophySpokenSpans(unit);
      expect(_firstVoice(spans, '친해지고 싶어서요.'), PhilosophySpeakerVoice.boy);
      expect(_firstName(spans, '친해지고 싶어서요.'), '준호');
      expect(
        _firstVoice(spans, '친구들 앞에서 그렇게 부르면 창피해요.'),
        PhilosophySpeakerVoice.girl,
      );
      expect(_firstName(spans, '친구들 앞에서 그렇게 부르면 창피해요.'), '하린');
    });

    test('문장 한가운데 따옴표 뒤에도 글이 이어지면 앞 말하기의 화자를 따른다', () {
      final unit = _unit(
        story: const [
          '준호는 잠시 숨을 고르고 말했어요. “나도 소리쳐서 미안해.” 세아는 함께 탑을 다시 쌓자고 했어요.',
          '세아는 깜짝 놀라 멈춰 섰어요. “미안해. 일부러 그런 게 아니야.” 세아의 얼굴을 보자 준호는 깨달았어요.',
        ],
      );
      final spans = philosophySpokenSpans(unit);
      expect(_firstVoice(spans, '나도 소리쳐서 미안해.'), PhilosophySpeakerVoice.boy);
      expect(
        _firstVoice(spans, '미안해. 일부러 그런 게 아니야.'),
        PhilosophySpeakerVoice.girl,
      );
    });

    test('본문 글자는 그대로 두고, 강조 범위는 원문 위치와 같다', () {
      const para = '다은이는 “어제와 똑같지 않네!” 하고 웃었어요.';
      final unit = _unit(story: const [para]);
      final spans = philosophySpokenSpans(unit);
      final quote = spans.firstWhere((span) => span.speakText == '어제와 똑같지 않네!');
      expect(quote.voice, PhilosophySpeakerVoice.girl);
      expect(para.substring(quote.start, quote.end), '“어제와 똑같지 않네!”');
      expect(para, '다은이는 “어제와 똑같지 않네!” 하고 웃었어요.');
    });

    test('해설 문단은 모두 해설 목소리로 읽는다', () {
      final unit = _unit(
        story: const ['민수는 “안녕!”라고 말했어요.'],
        explain: const ['민수가 친구에게 말을 걸었어요.', '서아가 “같이 가자.”라고 했어요.'],
      );
      final explain = philosophySpokenSpans(
        unit,
      ).where((span) => span.source == 'explain').toList();
      expect(explain, isNotEmpty);
      expect(
        explain.every((span) => span.voice == PhilosophySpeakerVoice.narrator),
        isTrue,
      );
    });
  });

  group('철학 1~2단계 실제 본문', () {
    test('본문 글자를 바꾸지 않고, 확신할 수 없는 대사만 해설로 남긴다', () {
      const leftoverQuotes = {
        '일부러 그런 게 아니야.',
        '걸을 수 있니?',
        '누나는 다음 주에 색연필이 필요하다고 했잖아.',
        '이번에는 준비 방법이 여러 가지로 달라졌구나.',
        '복도에 종이가 많이 떨어졌더라.',
        '늘 하던 방법대로 찾으면 되잖아요.',
      };
      var leftover = 0;
      var storyNarrator = 0;
      var explainNarrator = 0;
      var boy = 0;
      var girl = 0;
      for (final stage in [1, 2]) {
        for (final unit in StagedReadingCatalog.regularUnits(
          'philosophy',
          stage,
        )) {
          expect(usesPhilosophyPassageSpeech(unit), isTrue);
          final spans = philosophySpokenSpans(unit);
          for (final span in spans) {
            final para = span.source == 'story'
                ? unit.storyParagraphs[span.paragraphIndex]
                : unit.explainParagraphs[span.paragraphIndex];
            expect(para.substring(span.start, span.end).isNotEmpty, isTrue);
            if (span.source == 'explain') {
              expect(span.voice, PhilosophySpeakerVoice.narrator);
              explainNarrator++;
            } else if (span.voice == PhilosophySpeakerVoice.boy) {
              boy++;
            } else if (span.voice == PhilosophySpeakerVoice.girl) {
              girl++;
            } else {
              storyNarrator++;
            }
          }
          leftover += spans
              .where(
                (span) =>
                    span.source == 'story' &&
                    span.voice == PhilosophySpeakerVoice.narrator &&
                    leftoverQuotes.contains(span.speakText),
              )
              .length;
        }
      }
      expect(boy, greaterThan(0));
      expect(girl, greaterThan(0));
      expect(explainNarrator, greaterThan(0));
      expect(leftover, leftoverQuotes.length);
      expect(storyNarrator, greaterThan(leftover));
    });
  });
}

StagedReadingUnit _unit({
  required List<String> story,
  List<String> explain = const [],
}) {
  return StagedReadingUnit(
    id: 'SR-philosophy-test',
    field: StagedReadingField.philosophy.id,
    fieldLabelKo: '철학',
    stage: 1,
    number: 1,
    kind: StagedReadingUnitKind.unit,
    title: '시험용',
    storyParagraphs: story,
    explainParagraphs: explain,
    questions: const [],
    introPlacement: StagedReadingIntroPlacement.afterStory,
  );
}

PhilosophySpeakerVoice _firstVoice(
  List<PhilosophySpokenSpan> spans,
  String speakText,
) {
  return spans.firstWhere((span) => span.speakText == speakText).voice;
}

String? _firstName(List<PhilosophySpokenSpan> spans, String speakText) {
  return spans.firstWhere((span) => span.speakText == speakText).characterName;
}
