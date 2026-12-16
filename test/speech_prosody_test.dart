import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/tts/speech_prosody.dart';
import 'package:morpheusmath/core/tts/speaker_voice_presets.dart';

void main() {
  const baseRate = 0.5;
  const basePitch = 1.0;

  List<SpeechProsodyClause> split(String text) => SpeechProsody.split(
        text: text,
        baseRate: baseRate,
        basePitch: basePitch,
      );

  group('마디 분할', () {
    test('단독 감탄사를 한 마디로 나눈다', () {
      final clauses = split('우와! 저건 정말 크다.');
      expect(clauses, hasLength(2));
      expect(clauses[0].text, '우와!');
      expect(clauses[0].kind, SpeechProsodyKind.particle);
      expect(clauses[1].kind, SpeechProsodyKind.narrative);
      expect(clauses[1].text, '저건 정말 크다.');
    });

    test('앗, 어?!, 와!, 야호!, 헉!, 진짜?! 도 단독 감탄사다', () {
      expect(split('앗!')[0].kind, SpeechProsodyKind.particle);
      expect(split('어?!')[0].kind, SpeechProsodyKind.particle);
      expect(split('와!')[0].kind, SpeechProsodyKind.particle);
      expect(split('야호!')[0].kind, SpeechProsodyKind.particle);
      expect(split('헉!')[0].kind, SpeechProsodyKind.particle);
      expect(split('진짜?!')[0].kind, SpeechProsodyKind.particle);
    });

    test('일반 감탄문은 문장 전체를 감탄으로 본다', () {
      final clauses = split('정말 크다!');
      expect(clauses, hasLength(1));
      expect(clauses[0].kind, SpeechProsodyKind.exclamation);
      expect(clauses[0].text, '정말 크다!');
    });

    test('의문문을 한 마디로 나눈다', () {
      final clauses = split('이게 뭘까?');
      expect(clauses, hasLength(1));
      expect(clauses[0].kind, SpeechProsodyKind.question);
      expect(clauses[0].text, '이게 뭘까?');
    });

    test('말줄임과 고민 감탄사를 나눈다', () {
      final dotted = split('음… 잘 모르겠어.');
      expect(dotted, hasLength(2));
      expect(dotted[0].kind, SpeechProsodyKind.hesitation);
      expect(dotted[0].text, '음…');
      expect(dotted[1].kind, SpeechProsodyKind.narrative);

      final ascii = split('글쎄... 그건 어려워.');
      expect(ascii[0].kind, SpeechProsodyKind.hesitation);
      expect(ascii[0].text, '글쎄...');
      expect(ascii[1].kind, SpeechProsodyKind.narrative);

      expect(split('휴…')[0].kind, SpeechProsodyKind.hesitation);
      expect(split('어라…')[0].kind, SpeechProsodyKind.hesitation);
    });

    test('일반 서술문은 기본 억양이다', () {
      final clauses = split('하늘이 참 맑아요.');
      expect(clauses, hasLength(1));
      expect(clauses[0].kind, SpeechProsodyKind.narrative);
      expect(clauses[0].rate, baseRate);
      expect(clauses[0].pitch, basePitch);
      expect(clauses[0].pauseAfterMs, SpeechProsody.narrativePauseMs);
    });

    test('혼합 대사를 감탄·의문·말줄임·서술로 나눈다', () {
      final clauses = split('우와! 정말? 음… 글쎄, 한번 해보자.');
      expect(clauses.map((c) => c.kind).toList(), [
        SpeechProsodyKind.particle,
        SpeechProsodyKind.question,
        SpeechProsodyKind.hesitation,
        SpeechProsodyKind.hesitation,
        SpeechProsodyKind.narrative,
      ]);
      expect(clauses[0].text, '우와!');
      expect(clauses[1].text, '정말?');
      expect(clauses[2].text, '음…');
      expect(clauses[3].text, '글쎄,');
      expect(clauses[4].text, '한번 해보자.');
    });

    test('빈 마디와 기호만 있는 마디는 건너뛴다', () {
      expect(split('   '), isEmpty);
      expect(split('“ ”'), isEmpty);
      expect(split('!'), isEmpty);
      expect(split('...?'), isEmpty);
    });

    test('따옴표를 걷어 내고 감탄사는 남긴다', () {
      final clauses = split('\u201C우와!\u201D 그게 정말일까?');
      expect(clauses, hasLength(2));
      expect(clauses[0].text, '우와!');
      expect(clauses[0].kind, SpeechProsodyKind.particle);
      expect(clauses[1].text, '그게 정말일까?');
      expect(clauses[1].kind, SpeechProsodyKind.question);
    });

    test('소수점은 문장 끝으로 나누지 않는다', () {
      final clauses = split('길이는 3.14와 같아요.');
      expect(clauses, hasLength(1));
      expect(clauses[0].kind, SpeechProsodyKind.narrative);
      expect(clauses[0].text, '길이는 3.14와 같아요.');
    });
  });

  group('높낮이·속도 오프셋과 안전 범위', () {
    test('단독 감탄사는 높낮이 +0.12, 속도 +0.04, 쉼 180ms이다', () {
      final clause = split('우와!').single;
      expect(clause.pitch, closeTo(basePitch + 0.12, 0.0001));
      expect(clause.rate, closeTo(baseRate + 0.04, 0.0001));
      expect(clause.pauseAfterMs, 180);
    });

    test('일반 감탄문은 높낮이 +0.09, 속도 +0.03, 쉼 180ms이다', () {
      final clause = split('정말 크다!').single;
      expect(clause.pitch, closeTo(basePitch + 0.09, 0.0001));
      expect(clause.rate, closeTo(baseRate + 0.03, 0.0001));
      expect(clause.pauseAfterMs, 180);
    });

    test('고민·한숨은 높낮이 -0.08, 속도 -0.04, 쉼 220ms이다', () {
      final clause = split('음…').single;
      expect(clause.pitch, closeTo(basePitch - 0.08, 0.0001));
      expect(clause.rate, closeTo(baseRate - 0.04, 0.0001));
      expect(clause.pauseAfterMs, 220);
    });

    test('의문문은 높낮이 +0.05, 속도는 그대로, 쉼 120ms이다', () {
      final clause = split('이게 뭘까?').single;
      expect(clause.pitch, closeTo(basePitch + 0.05, 0.0001));
      expect(clause.rate, closeTo(baseRate, 0.0001));
      expect(clause.pauseAfterMs, 120);
    });

    test('높은 기본 음높이에 감탄 오프셋을 더해도 1.45를 넘지 않는다', () {
      final clauses = SpeechProsody.split(
        text: '우와!',
        baseRate: SpeakerVoicePresets.studentMale.rate,
        basePitch: SpeakerVoicePresets.studentMale.pitch,
      );
      expect(SpeakerVoicePresets.studentMale.pitch, 1.4);
      expect(clauses.single.pitch, SpeechProsody.pitchMax);
      expect(clauses.single.pitch, lessThanOrEqualTo(1.45));
    });

    test('속도는 0.30~0.65, 음높이는 0.75~1.45로 가둔다', () {
      final high = SpeechProsody.split(
        text: '우와!',
        baseRate: 0.64,
        basePitch: 1.4,
      ).single;
      expect(high.rate, 0.65);
      expect(high.pitch, 1.45);

      final low = SpeechProsody.split(
        text: '휴…',
        baseRate: 0.32,
        basePitch: 0.80,
      ).single;
      expect(low.rate, 0.30);
      expect(low.pitch, 0.75);

      expect(SpeechProsody.clampPitch(2.0), 1.45);
      expect(SpeechProsody.clampPitch(0.1), 0.75);
      expect(SpeechProsody.clampRate(0.9), 0.65);
      expect(SpeechProsody.clampRate(0.1), 0.30);
    });

    test('화자 기본 속도·음높이 위에 오프셋만 얹는다', () {
      final girl = SpeechProsody.split(
        text: '이게 뭘까?',
        baseRate: SpeakerVoicePresets.studentFemale.rate,
        basePitch: SpeakerVoicePresets.studentFemale.pitch,
      ).single;
      expect(girl.rate, SpeakerVoicePresets.studentFemale.rate);
      expect(
        girl.pitch,
        closeTo(SpeakerVoicePresets.studentFemale.pitch + 0.05, 0.0001),
      );

      final narrator = SpeechProsody.split(
        text: '하늘이 맑아요.',
        baseRate: SpeakerVoicePresets.narrator.rate,
        basePitch: SpeakerVoicePresets.narrator.pitch,
      ).single;
      expect(narrator.rate, SpeakerVoicePresets.narrator.rate);
      expect(narrator.pitch, SpeakerVoicePresets.narrator.pitch);
    });
  });

  group('중단 토큰', () {
    test('쉼 도중 cancel 하면 즉시 끝나고 세션이 바뀐다', () async {
      final gate = SpeechProsodyPause();
      final id = gate.begin();
      final watch = Stopwatch()..start();
      final waiting = gate.wait(2000, id);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      gate.cancel();
      await waiting;
      watch.stop();
      expect(watch.elapsedMilliseconds, lessThan(500));
      expect(gate.isCurrent(id), isFalse);
    });

    test('이전 세션 번호로는 더 이상 쉬지 않는다', () async {
      final gate = SpeechProsodyPause();
      final oldId = gate.begin();
      final nextId = gate.begin();
      final watch = Stopwatch()..start();
      await gate.wait(800, oldId);
      watch.stop();
      expect(watch.elapsedMilliseconds, lessThan(200));
      expect(gate.isCurrent(nextId), isTrue);
      expect(nextId, isNot(oldId));
    });

    test('cancel 뒤 begin 한 새 세션만 현재로 본다', () {
      final gate = SpeechProsodyPause();
      expect(gate.sessionId, 0);
      final first = gate.begin();
      expect(first, isNot(0));
      expect(gate.isCurrent(first), isTrue);
      gate.cancel();
      expect(gate.isCurrent(first), isFalse);
      final second = gate.begin();
      expect(gate.isCurrent(second), isTrue);
      expect(gate.isCurrent(first), isFalse);
    });
  });
}
