/// 초등 학습소 1~3학년 개념 대사 읽어주기용 목소리 값.
///
/// 속도·음높이·목소리 이름은 공용 [SpeakerVoicePresets]에 있고, 여기만
/// 바꾸면 초등 개념 읽어주기도 같이 바뀐다. 화면에 쓰는 글은
/// [elemSpeechText]로 읽기 좋게 만든 뒤, [WordTtsService]가 이 값으로 재생한다.
///
/// 목소리 `name`은 관리자 「TTS 목소리 확인」 화면이 `FlutterTts.getVoices`에서
/// 읽어 `setVoice({'name': name, 'locale': locale})`에 넘기는 그 이름이다.
library;

import 'package:morpheusmath/core/tts/speaker_voice_presets.dart';

export 'package:morpheusmath/core/tts/speaker_voice_presets.dart'
    show SpeakerVoicePreset, SpeakerVoicePresets;

/// 개념 대사 한 줄의 화자.
enum ElemSpeaker { hollong, student }

/// 학생 프로필로 고른 목소리(여학생 / 남학생).
enum ElemStudentVoiceGender { female, male }

/// 한 화자의 목소리·속도·음높이. [name]은 flutter_tts setVoice의 name.
typedef ElemVoicePreset = SpeakerVoicePreset;

/// 호롱·학생(여/남) 목소리 기본값.
abstract final class ElemSpeakerVoices {
  static const String localeKo = SpeakerVoicePresets.localeKo;

  /// 호롱이: 관리자 화면에서 고른 `ko-kr-x-koc-network`.
  static const ElemVoicePreset hollong = SpeakerVoicePresets.hollong;

  /// 여학생: 관리자 화면에서 고른 `ko-kr-language`.
  static const ElemVoicePreset studentFemale = SpeakerVoicePresets.studentFemale;

  /// 남학생: 관리자 화면에서 고른 `ko-kr-kod-local`.
  static const ElemVoicePreset studentMale = SpeakerVoicePresets.studentMale;

  static ElemVoicePreset of(ElemSpeaker speaker, ElemStudentVoiceGender gender) {
    if (speaker == ElemSpeaker.hollong) return hollong;
    return gender == ElemStudentVoiceGender.female ? studentFemale : studentMale;
  }

  /// 초1~3 개념 화면에서만 화자별 목소리를 쓴다. 학년을 모르면 쓰지 않는다.
  static bool usesSpeakerVoices(int? grade) =>
      grade != null && grade >= 1 && grade <= 3;

  /// 프로필 캐릭터 id로 학생 목소리를 고른다.
  ///
  /// - id에 `girl` 또는 `female`이 있으면 여학생
  /// - id에 `boy`가 있거나, 남자 선생(`teacher_male` 등)이면 남학생
  /// - 비었거나 햄스터·토끼학생·여우학생처럼 성별을 알 수 없으면 남학생
  ///
  /// 앱 기본 캐릭터가 `ordinary_boy`이고, 모를 때 여학생 목소리로 두지 않기 위해서다.
  static ElemStudentVoiceGender genderFromCharacterId(String? characterId) {
    final raw = (characterId ?? '').trim().toLowerCase();
    if (raw.isEmpty) return ElemStudentVoiceGender.male;
    if (raw.contains('girl') || raw.contains('female')) {
      return ElemStudentVoiceGender.female;
    }
    if (raw.contains('boy') || RegExp(r'(^|_)male($|_)').hasMatch(raw)) {
      return ElemStudentVoiceGender.male;
    }
    return ElemStudentVoiceGender.male;
  }

  /// 기기 목소리 목록에서 원하는 이름을 찾는다. 없으면 null(호출 쪽에서 기본 ko-KR).
  ///
  /// `ko-kr-kod-local`과 `ko-kr-x-kod-local`처럼 `x-`가 있고 없고만 다른
  /// 이름도 같은 목소리로 본다. locale은 `_`와 `-`, 대소문자를 같게 본다.
  static Map<String, String>? matchVoice({
    required List<Map<String, String>> voices,
    required String preferredName,
    required String locale,
  }) {
    return SpeakerVoicePresets.matchVoice(
      voices: voices,
      preferredName: preferredName,
      locale: locale,
    );
  }

  /// 비교·검색용으로 목소리 이름·locale을 고른다.
  static String normalizeVoiceKey(String raw) =>
      SpeakerVoicePresets.normalizeVoiceKey(raw);

  /// 선호 이름과, `x-` 유무만 다른 이름.
  static List<String> voiceNameAliases(String preferredName) =>
      SpeakerVoicePresets.voiceNameAliases(preferredName);
}

/// 개념 화면에서 지금 보이는 대사 한 줄.
class ElemSpokenLine {
  const ElemSpokenLine({required this.student, required this.text});

  final bool student;
  final String text;

  ElemSpeaker get speaker => student ? ElemSpeaker.student : ElemSpeaker.hollong;
}

/// 인트로·대화 등 한 장면의 읽어 줄 대사. 입력 칸 질문은 넣지 않는다.
List<ElemSpokenLine> elemConceptSpokenLines({
  required bool isIntro,
  required String introQuestion,
  required bool student,
  required String speech,
}) {
  if (isIntro) {
    final text = introQuestion.trim().isNotEmpty ? introQuestion.trim() : speech.trim();
    if (text.isEmpty) return const [];
    return [ElemSpokenLine(student: false, text: text)];
  }
  final text = speech.trim();
  if (text.isEmpty) return const [];
  return [ElemSpokenLine(student: student, text: text)];
}
