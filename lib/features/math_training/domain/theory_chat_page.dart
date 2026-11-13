/// 개념 화면의 "좌우 대화형" 페이지 — 학생 말풍선은 왼쪽, 선생님 말풍선은 오른쪽.
///
/// 한 쪽(page)은 대화 2~3쌍과 요점정리(기억할 것) 카드, 그리고 선택적으로
/// "왜 그럴까?"(눌러서 펼치는 증명 카드)와 그림을 순서대로 담는다.
/// 개념이해 문항(OX·객관식)은 기존 [TheoryMcPage] 쪽으로 따로 이어 붙인다.
///
/// 저장 형식(문자열 한 덩어리, 줄 단위 표지):
/// ```
/// __THEORY_CHAT__
/// <<<TITLE>>>개념 1. 제목
/// <<<S>>>학생 말
/// <<<T>>>선생님 말
/// <<<KEY>>>기억할 것            (이후 줄 = 한 줄에 요점 하나)
/// <<<WHY>>>왜 그럴까? …         (이후 줄 = 증명 본문)
/// <<<FIG>>>asset:assets/…webp   (이후 줄 = 그림 설명, 비어도 됨)
/// ```
/// 텍스트 안의 `**강조**` 는 빨간 굵은 글씨로 보인다.
enum TheoryChatTurnKind { student, teacher, key, why, figure }

class TheoryChatTurn {
  const TheoryChatTurn(this.kind, this.text, {this.title = ''});

  final TheoryChatTurnKind kind;

  /// 말풍선 본문 · 요점/증명 본문(여러 줄) · 그림 설명.
  final String text;

  /// KEY/WHY 카드 제목, FIG 는 그림 참조(`asset:…` 또는 `__DIAGRAM:…__`).
  final String title;

  static TheoryChatTurn student(String text) =>
      TheoryChatTurn(TheoryChatTurnKind.student, text);

  static TheoryChatTurn teacher(String text) =>
      TheoryChatTurn(TheoryChatTurnKind.teacher, text);

  /// 요점정리 카드. [lines] 한 줄이 요점 하나.
  static TheoryChatTurn key(List<String> lines, {String title = '기억할 것'}) =>
      TheoryChatTurn(TheoryChatTurnKind.key, lines.join('\n'), title: title);

  /// 눌러서 펼치는 "왜 그럴까?" 증명 카드.
  static TheoryChatTurn why(String title, List<String> lines) =>
      TheoryChatTurn(TheoryChatTurnKind.why, lines.join('\n'), title: title);

  static TheoryChatTurn figure(String ref, {String caption = ''}) =>
      TheoryChatTurn(TheoryChatTurnKind.figure, caption, title: ref);
}

class TheoryChatPage {
  const TheoryChatPage({required this.title, required this.turns});

  final String title;
  final List<TheoryChatTurn> turns;

  static const String marker = '__THEORY_CHAT__';

  static final RegExp _tag = RegExp(r'^<<<(TITLE|S|T|KEY|WHY|FIG)>>>(.*)$');

  static bool looksLike(String raw) => raw.trimLeft().startsWith(marker);

  static String encode({String title = '', required List<TheoryChatTurn> turns}) {
    final b = StringBuffer(marker)..write('\n');
    if (title.trim().isNotEmpty) {
      b.write('<<<TITLE>>>${title.trim()}\n');
    }
    for (final t in turns) {
      switch (t.kind) {
        case TheoryChatTurnKind.student:
          b.write('<<<S>>>${t.text}\n');
        case TheoryChatTurnKind.teacher:
          b.write('<<<T>>>${t.text}\n');
        case TheoryChatTurnKind.key:
          b.write('<<<KEY>>>${t.title}\n${t.text}\n');
        case TheoryChatTurnKind.why:
          b.write('<<<WHY>>>${t.title}\n${t.text}\n');
        case TheoryChatTurnKind.figure:
          b.write('<<<FIG>>>${t.title}\n${t.text}\n');
      }
    }
    return b.toString().trimRight();
  }

  static TheoryChatPage? tryParse(String raw) {
    if (!looksLike(raw)) return null;
    final lines = raw.trimLeft().split('\n').skip(1);
    var title = '';
    final turns = <TheoryChatTurn>[];
    String? tag;
    String head = '';
    final body = <String>[];

    void flush() {
      if (tag == null) return;
      final text = body.join('\n').trim();
      switch (tag) {
        case 'TITLE':
          title = head.trim();
        case 'S':
          turns.add(TheoryChatTurn.student(_join(head, body)));
        case 'T':
          turns.add(TheoryChatTurn.teacher(_join(head, body)));
        case 'KEY':
          turns.add(
            TheoryChatTurn(
              TheoryChatTurnKind.key,
              text,
              title: head.trim().isEmpty ? '기억할 것' : head.trim(),
            ),
          );
        case 'WHY':
          turns.add(
            TheoryChatTurn(TheoryChatTurnKind.why, text, title: head.trim()),
          );
        case 'FIG':
          turns.add(
            TheoryChatTurn(TheoryChatTurnKind.figure, text, title: head.trim()),
          );
      }
      tag = null;
      head = '';
      body.clear();
    }

    for (final line in lines) {
      final m = _tag.firstMatch(line);
      if (m != null) {
        flush();
        tag = m.group(1);
        head = m.group(2) ?? '';
      } else if (tag != null) {
        body.add(line);
      }
    }
    flush();
    if (turns.isEmpty) return null;
    return TheoryChatPage(title: title, turns: turns);
  }

  static String _join(String head, List<String> body) {
    final all = <String>[head, ...body];
    return all.join('\n').trim();
  }

  /// 시험지(Word) 내보내기·검색용 평문. 말풍선은 "학생:" / "선생님:" 으로 적는다.
  String toPlainText() {
    final out = <String>[];
    if (title.isNotEmpty) out.add('【$title】');
    for (final t in turns) {
      switch (t.kind) {
        case TheoryChatTurnKind.student:
          out.add('학생: ${t.text}');
        case TheoryChatTurnKind.teacher:
          out.add('선생님: ${t.text}');
        case TheoryChatTurnKind.key:
          out.add(t.title);
          out.add(t.text);
        case TheoryChatTurnKind.why:
          out.add(t.title);
          out.add(t.text);
        case TheoryChatTurnKind.figure:
          out.add(t.text.isEmpty ? '(그림은 앱에서)' : '(그림) ${t.text}');
      }
      out.add('');
    }
    return out.join('\n').replaceAll('**', '').trim();
  }
}
