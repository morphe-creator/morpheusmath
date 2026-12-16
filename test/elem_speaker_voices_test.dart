import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speaker_voices.dart';

void main() {
  group('화자 목소리 기본값', () {
    test('호롱·여학생·남학생 이름·속도·음높이가 정해 둔 값이다', () {
      expect(ElemSpeakerVoices.hollong.name, 'ko-kr-x-koc-network');
      expect(ElemSpeakerVoices.hollong.locale, 'ko-KR');
      expect(ElemSpeakerVoices.hollong.rate, 0.5);
      expect(ElemSpeakerVoices.hollong.pitch, 1.4);

      expect(ElemSpeakerVoices.studentFemale.name, 'ko-kr-language');
      expect(ElemSpeakerVoices.studentFemale.locale, 'ko-KR');
      expect(ElemSpeakerVoices.studentFemale.rate, 0.5);
      expect(ElemSpeakerVoices.studentFemale.pitch, 1.2);

      expect(ElemSpeakerVoices.studentMale.name, 'ko-kr-kod-local');
      expect(ElemSpeakerVoices.studentMale.locale, 'ko-KR');
      expect(ElemSpeakerVoices.studentMale.rate, 0.5);
      expect(ElemSpeakerVoices.studentMale.pitch, 1.4);
    });

    test('화자·성별로 알맞은 프리셋을 고른다', () {
      expect(
        ElemSpeakerVoices.of(ElemSpeaker.hollong, ElemStudentVoiceGender.female),
        ElemSpeakerVoices.hollong,
      );
      expect(
        ElemSpeakerVoices.of(ElemSpeaker.student, ElemStudentVoiceGender.female),
        ElemSpeakerVoices.studentFemale,
      );
      expect(
        ElemSpeakerVoices.of(ElemSpeaker.student, ElemStudentVoiceGender.male),
        ElemSpeakerVoices.studentMale,
      );
    });

    test('초1~3만 화자별 목소리를 쓰고, 학년을 모르면 쓰지 않는다', () {
      expect(ElemSpeakerVoices.usesSpeakerVoices(1), isTrue);
      expect(ElemSpeakerVoices.usesSpeakerVoices(3), isTrue);
      expect(ElemSpeakerVoices.usesSpeakerVoices(4), isFalse);
      expect(ElemSpeakerVoices.usesSpeakerVoices(7), isFalse);
      expect(ElemSpeakerVoices.usesSpeakerVoices(null), isFalse);
    });
  });

  group('프로필 캐릭터로 학생 목소리 성별', () {
    test('girl·female 이 있으면 여학생', () {
      expect(ElemSpeakerVoices.genderFromCharacterId('ordinary_girl'), ElemStudentVoiceGender.female);
      expect(ElemSpeakerVoices.genderFromCharacterId('pretty_girl'), ElemStudentVoiceGender.female);
      expect(ElemSpeakerVoices.genderFromCharacterId('teacher_female_soft'), ElemStudentVoiceGender.female);
    });

    test('boy이거나 남자 선생이면 남학생', () {
      expect(ElemSpeakerVoices.genderFromCharacterId('ordinary_boy'), ElemStudentVoiceGender.male);
      expect(ElemSpeakerVoices.genderFromCharacterId('bookworm_boy'), ElemStudentVoiceGender.male);
      expect(ElemSpeakerVoices.genderFromCharacterId('teacher_male_suit'), ElemStudentVoiceGender.male);
    });

    test('없거나 성별을 모르는 캐릭터는 여학생이 아니라 남학생(기본 캐릭터가 ordinary_boy)', () {
      expect(ElemSpeakerVoices.genderFromCharacterId(null), ElemStudentVoiceGender.male);
      expect(ElemSpeakerVoices.genderFromCharacterId(''), ElemStudentVoiceGender.male);
      expect(ElemSpeakerVoices.genderFromCharacterId('hamster'), ElemStudentVoiceGender.male);
      expect(ElemSpeakerVoices.genderFromCharacterId('rabbit_student'), ElemStudentVoiceGender.male);
      expect(ElemSpeakerVoices.genderFromCharacterId('fox_student'), ElemStudentVoiceGender.male);
    });
  });

  group('기기 목소리 이름 맞추기', () {
    test('관리자 화면과 같은 name·locale로 setVoice 맵을 만든다', () {
      final voices = [
        {'name': 'ko-kr-language', 'locale': 'ko-KR'},
        {'name': 'ko-kr-x-koc-network', 'locale': 'ko-KR'},
        {'name': 'ko-kr-kod-local', 'locale': 'ko-KR'},
      ];
      expect(
        ElemSpeakerVoices.matchVoice(
          voices: voices,
          preferredName: 'ko-kr-language',
          locale: 'ko-KR',
        ),
        {'name': 'ko-kr-language', 'locale': 'ko-KR'},
      );
      expect(
        ElemSpeakerVoices.matchVoice(
          voices: voices,
          preferredName: 'ko-kr-x-koc-network',
          locale: 'ko-KR',
        ),
        {'name': 'ko-kr-x-koc-network', 'locale': 'ko-KR'},
      );
    });

    test('locale의 _와 대소문자, x- 유무만 달라도 찾는다', () {
      final voices = [
        {'name': 'ko-kr-x-kod-local', 'locale': 'ko_KR'},
      ];
      final match = ElemSpeakerVoices.matchVoice(
        voices: voices,
        preferredName: 'ko-kr-kod-local',
        locale: 'ko-KR',
      );
      expect(match?['name'], 'ko-kr-x-kod-local');
      expect(match?['locale'], 'ko_KR');
    });

    test('목록에 없으면 null을 돌려 기본 ko-KR로 넘어가게 한다', () {
      expect(
        ElemSpeakerVoices.matchVoice(
          voices: [
            {'name': 'en-us-x-sfg-local', 'locale': 'en-US'},
          ],
          preferredName: 'ko-kr-x-koc-network',
          locale: 'ko-KR',
        ),
        isNull,
      );
    });
  });

  group('개념 장면의 읽어 줄 대사', () {
    test('인트로는 질문을 호롱 대사로 읽는다', () {
      final lines = elemConceptSpokenLines(
        isIntro: true,
        introQuestion: '몇 개일까요?',
        student: false,
        speech: '다른 말',
      );
      expect(lines, hasLength(1));
      expect(lines.single.student, isFalse);
      expect(lines.single.text, '몇 개일까요?');
      expect(lines.single.speaker, ElemSpeaker.hollong);
    });

    test('대화는 학생 여부에 따라 화자를 나눈다', () {
      final hollong = elemConceptSpokenLines(
        isIntro: false,
        introQuestion: '',
        student: false,
        speech: '이렇게 세어 보자.',
      );
      final student = elemConceptSpokenLines(
        isIntro: false,
        introQuestion: '',
        student: true,
        speech: '3개요!',
      );
      expect(hollong.single.speaker, ElemSpeaker.hollong);
      expect(student.single.speaker, ElemSpeaker.student);
      expect(student.single.text, '3개요!');
    });

    test('빈 대사는 읽지 않는다', () {
      expect(
        elemConceptSpokenLines(isIntro: false, introQuestion: '', student: false, speech: '  '),
        isEmpty,
      );
    });
  });
}
