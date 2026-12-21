/// 대사와 버튼 문구만 읽습니다. 이동과 보상은 화면의 게임 상태가 처리합니다.
enum CastawaySpeech { automatic, bubble, dialogue }

class CastawayLine {
  const CastawayLine(
    this.speaker,
    this.text, [
    this.speech = CastawaySpeech.automatic,
    this.cutIn,
  ]);
  final String speaker;
  final String text;
  final CastawaySpeech speech;
  final String? cutIn;

  bool get usesBubble =>
      speaker != '묘사' &&
      switch (speech) {
        CastawaySpeech.bubble => true,
        CastawaySpeech.dialogue => false,
        CastawaySpeech.automatic => text.runes.length <= 27,
      };
}

class CastawayScene {
  CastawayScene(
    this.title,
    List<CastawayLine> lines,
    Map<String, String> choices,
  ) : lines = List.unmodifiable(lines),
      choices = Map.unmodifiable(choices);
  final String title;
  final List<CastawayLine> lines;
  final Map<String, String> choices;
}

class CastawayScript {
  static const choiceKeys = <String, Set<String>>{
    'storm': {'A', 'B'},
    'beach': {'A'},
    'bag': {'A', 'B'},
    'drank': {'A'},
    'shared': {'A'},
    'names': {'A'},
    'creek': {'A'},
    'apple': {'A', 'B'},
    'owl_apple': {'A'},
    'stick_apple': {'A'},
    'snatch': {'A'},
    'rest': {'A'},
  };
  static const saltChoiceKeys = <String, Set<String>>{
    'first_fish': {'A', 'B'},
    'fish_wait': {'A'},
    'fish_watch': {'A'},
    'fish_dinner': {'A'},
    'salt_predict': {'A', 'B'},
    'salt_rethink': {'A'},
    'salt_setup': {'A'},
    'salt_later': {'A'},
    'salt_crystals': {'A'},
    'salt_equal': {'A'},
    'salt_finish': {'A'},
  };
  static final _header = RegExp(r'^\[([a-z][a-z0-9_]*)\]$');
  static const _speakers = {'엘리아', '호롱이', '묘사'};
  static const cutIds = {
    'apple_offer',
    'apple_snatch',
    'apple_return',
    'wood_reaction',
  };
  static final _cutTag = RegExp(r'^(엘리아|호롱이|묘사)\(컷=([a-z_]+)\)$');
  static final _speechTag = RegExp(r'^(엘리아|호롱이)\((말풍선|대화)\)$');

  static Map<String, CastawayScene> parse(
    String source, {
    Map<String, Set<String>> requiredScenes = choiceKeys,
  }) {
    final scenes = <String, CastawayScene>{};
    String? id;
    var title = '';
    var lines = <CastawayLine>[];
    var choices = <String, String>{};
    void close(int n) {
      final key = id;
      if (key == null) return;
      final required = requiredScenes[key]!;
      if (title.isEmpty ||
          lines.isEmpty ||
          choices.length != required.length ||
          !choices.keys.every(required.contains)) {
        throw FormatException('$n줄: [$key]의 제목·대사 또는 선택 키를 확인해 주세요.');
      }
      scenes[key] = CastawayScene(title, lines, choices);
    }

    final rows = source.replaceFirst('\ufeff', '').split(RegExp(r'\r?\n'));
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i].trim();
      if (row.isEmpty || row.startsWith('#')) continue;
      final n = i + 1;
      final head = _header.firstMatch(row);
      if (head != null) {
        close(n);
        id = head[1]!;
        if (!requiredScenes.containsKey(id) || scenes.containsKey(id)) {
          throw FormatException('$n줄: 알 수 없거나 중복된 장면 [$id]');
        }
        title = '';
        lines = [];
        choices = {};
        continue;
      }
      final colon = row.indexOf(':');
      if (id == null || colon <= 0) throw FormatException('$n줄: 표기를 확인해 주세요.');
      final key = row.substring(0, colon).trim();
      final value = row.substring(colon + 1).trim();
      if (value.isEmpty) throw FormatException('$n줄: 문구가 비어 있어요.');
      if (key == '제목' && title.isEmpty) {
        title = value;
      } else if (_speakers.contains(key)) {
        lines.add(CastawayLine(key, value));
      } else if (_cutTag.hasMatch(key)) {
        final tag = _cutTag.firstMatch(key)!;
        final art = tag[2]!;
        if (!cutIds.contains(art)) throw FormatException('$n줄: 알 수 없는 삽화 $art');
        lines.add(CastawayLine(tag[1]!, value, CastawaySpeech.dialogue, art));
      } else if (_speechTag.hasMatch(key)) {
        final tag = _speechTag.firstMatch(key)!;
        lines.add(
          CastawayLine(
            tag[1]!,
            value,
            tag[2] == '말풍선' ? CastawaySpeech.bubble : CastawaySpeech.dialogue,
          ),
        );
      } else if ((key == 'A' || key == 'B') && !choices.containsKey(key)) {
        choices[key] = value;
      } else {
        throw FormatException('$n줄: 알 수 없거나 중복된 표기 $key');
      }
    }
    close(rows.length);
    final missing = requiredScenes.keys
        .where((k) => !scenes.containsKey(k))
        .toList();
    if (missing.isNotEmpty) {
      throw FormatException('빠진 장면: ${missing.join(", ")}');
    }
    return Map.unmodifiable(scenes);
  }
}
