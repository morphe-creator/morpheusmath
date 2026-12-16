/// 화자별 TTS 목소리 기본값. 이름·속도·음높이는 여기만 바꾸면 된다.
///
/// 목소리 `name`은 관리자 「TTS 목소리 확인」 화면이 `FlutterTts.getVoices`에서
/// 읽어 `setVoice({'name': name, 'locale': locale})`에 넘기는 그 이름이다.
/// 초등 학습소 호롱·학생과 비문학 철학 1~2단계 본문(해설·남자아이·여자아이)이
/// 같이 쓴다.
library;

/// 한 화자의 목소리·속도·음높이. [name]은 flutter_tts setVoice의 name.
class SpeakerVoicePreset {
  const SpeakerVoicePreset({
    required this.name,
    required this.locale,
    required this.rate,
    required this.pitch,
  });

  /// `FlutterTts.setVoice`에 넣는 name.
  final String name;

  /// `FlutterTts.setVoice`에 넣는 locale. 기기 목록의 실제 표기가
  /// `ko-KR` / `ko_KR`이어도 맞출 때는 정규화해서 비교한다.
  final String locale;

  /// `FlutterTts.setSpeechRate` 값.
  final double rate;

  /// `FlutterTts.setPitch` 값.
  final double pitch;

  @override
  bool operator ==(Object other) =>
      other is SpeakerVoicePreset &&
      name == other.name &&
      locale == other.locale &&
      rate == other.rate &&
      pitch == other.pitch;

  @override
  int get hashCode => Object.hash(name, locale, rate, pitch);
}

/// 호롱·해설·여학생·남학생 목소리 기본값.
abstract final class SpeakerVoicePresets {
  static const String localeKo = 'ko-KR';

  /// 호롱이: 관리자 화면에서 고른 `ko-kr-x-koc-network`.
  static const SpeakerVoicePreset hollong = SpeakerVoicePreset(
    name: 'ko-kr-x-koc-network',
    locale: localeKo,
    rate: 0.5,
    pitch: 1.4,
  );

  /// 해설(나레이션). 호롱이와 같은 목소리 이름, 음높이 1.0.
  /// 사용자에게 이 값으로 읽어 준다고 알린 기본값이다.
  static const SpeakerVoicePreset narrator = SpeakerVoicePreset(
    name: 'ko-kr-x-koc-network',
    locale: localeKo,
    rate: 0.5,
    pitch: 1.0,
  );

  /// 여학생·여자아이: 관리자 화면에서 고른 `ko-kr-language`.
  static const SpeakerVoicePreset studentFemale = SpeakerVoicePreset(
    name: 'ko-kr-language',
    locale: localeKo,
    rate: 0.5,
    pitch: 1.2,
  );

  /// 남학생·남자아이: 관리자 화면에서 고른 `ko-kr-kod-local`.
  static const SpeakerVoicePreset studentMale = SpeakerVoicePreset(
    name: 'ko-kr-kod-local',
    locale: localeKo,
    rate: 0.5,
    pitch: 1.4,
  );

  /// 초등 비문학 대사의 어린 남자아이 목소리.
  /// 공용 남학생 목소리는 유지하고, 읽기 대사만 조금 더 높고 가볍게 읽는다.
  static const SpeakerVoicePreset youngBoy = SpeakerVoicePreset(
    name: 'ko-kr-kod-local',
    locale: localeKo,
    rate: 0.52,
    pitch: 1.45,
  );

  /// 기기 목소리 목록에서 원하는 이름을 찾는다. 없으면 null(호출 쪽에서 기본 ko-KR).
  ///
  /// `ko-kr-kod-local`과 `ko-kr-x-kod-local`처럼 `x-`가 있고 없고만 다른
  /// 이름도 같은 목소리로 본다. locale은 `_`와 `-`, 대소문자를 같게 본다.
  static Map<String, String>? matchVoice({
    required List<Map<String, String>> voices,
    required String preferredName,
    required String locale,
  }) {
    final aliases = voiceNameAliases(preferredName);
    final wantLocale = normalizeVoiceKey(locale);
    Map<String, String>? nameOnly;
    for (final alias in aliases) {
      for (final voice in voices) {
        final name = voice['name'];
        if (name == null || normalizeVoiceKey(name) != alias) continue;
        final loc = voice['locale'];
        final map = <String, String>{'name': name, 'locale': loc ?? locale};
        final id = voice['identifier'];
        if (id != null && id.isNotEmpty) map['identifier'] = id;
        if (loc == null || normalizeVoiceKey(loc) == wantLocale) return map;
        nameOnly ??= map;
      }
    }
    return nameOnly;
  }

  /// 비교·검색용으로 목소리 이름·locale을 고른다.
  static String normalizeVoiceKey(String raw) =>
      raw.trim().replaceAll('_', '-').toLowerCase();

  /// 선호 이름과, `x-` 유무만 다른 이름.
  static List<String> voiceNameAliases(String preferredName) {
    final want = normalizeVoiceKey(preferredName);
    if (want.isEmpty) return const [];
    final out = <String>[want];
    final x = RegExp(r'^([a-z]{2}-[a-z]{2})-x-(.+)$').firstMatch(want);
    if (x != null) {
      out.add('${x[1]}-${x[2]}');
    } else {
      final plain = RegExp(r'^([a-z]{2}-[a-z]{2})-(.+)$').firstMatch(want);
      if (plain != null && !plain[2]!.startsWith('x-')) {
        out.add('${plain[1]}-x-${plain[2]}');
      }
    }
    return out;
  }
}
