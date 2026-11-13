import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

/// 개념정리 칠판에 끼워 넣는 객관식(개념예제·마무리예제).
class TheoryMcPage {
  const TheoryMcPage({
    required this.badge,
    required this.stem,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.diagram,
    this.leftDiagram,
    this.splitView = false,
  });

  static const marker = '__THEORY_MC__';
  static const badgeMarker = '<<<BADGE>>>';
  static const stemMarker = '<<<STEM>>>';
  static const optsMarker = '<<<OPTS>>>';
  static const ansMarker = '<<<ANS>>>';
  static const diagramMarker = '<<<DIAGRAM>>>';
  static const splitViewMarker = '<<<SPLIT_VIEW>>>';
  static const optSep = '\n---\n';

  final String badge;
  final String stem;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? diagram;
  final String? leftDiagram;

  /// 객관식 보기를 오른쪽 패널에 두고, 오답이면 해설 탭으로 전환한다.
  final bool splitView;

  static bool looksLike(String raw) => raw.trimLeft().startsWith(marker);

  static String encode({
    required String badge,
    required String stem,
    required List<String> options,
    required int correctIndex,
    required String left,
    required String right,
    String? diagram,
    String? leftDiagram,
    bool splitView = false,
    bool? polish,
  }) {
    assert(options.length == 2 || options.length == 4 || options.length == 5);
    assert(correctIndex >= 0 && correctIndex < options.length);
    final buf = StringBuffer()
      ..writeln(marker)
      ..writeln(badgeMarker)
      ..writeln(badge.trim())
      ..writeln(stemMarker)
      ..writeln(stem.trim())
      ..writeln(optsMarker)
      ..writeln(options.map((o) => o.trim()).join(optSep))
      ..writeln(ansMarker)
      ..writeln('$correctIndex');
    if (diagram != null && diagram.trim().isNotEmpty) {
      buf
        ..writeln(diagramMarker)
        ..writeln(diagram.trim());
    }
    if (leftDiagram != null && leftDiagram.trim().isNotEmpty) {
      buf
        ..writeln('<<<LEFT_DIAGRAM>>>')
        ..writeln(leftDiagram.trim());
    }
    if (splitView) buf.writeln(splitViewMarker);
    buf.write(DualPaneText.encode(left, right, polish: polish));
    return buf.toString();
  }

  static TheoryMcPage? tryParse(String raw) {
    final t = raw.trim();
    if (!t.startsWith(marker)) return null;
    String slice(String start, String end) {
      final i = t.indexOf(start);
      if (i < 0) return '';
      final from = i + start.length;
      final j = t.indexOf(end, from);
      final body = j < 0 ? t.substring(from) : t.substring(from, j);
      return body.trim();
    }

    final badge = slice(badgeMarker, stemMarker);
    final stem = slice(stemMarker, optsMarker);
    final optsRaw = slice(optsMarker, ansMarker);
    final afterAns = t.indexOf(ansMarker);
    if (stem.isEmpty || optsRaw.isEmpty || afterAns < 0) return null;
    final rest = t.substring(afterAns + ansMarker.length);
    final lines = rest.trimLeft().split('\n');
    final correct = int.tryParse(lines.first.trim()) ?? 0;
    // SPLIT_VIEW와 LEFT_DIAGRAM은 그림 표식 바로 뒤에 붙는다.
    // 여기서 끊지 않으면 표식이 `__DIAGRAM:hfn_model_grid__\n<<<SPLIT_VIEW>>>`가 되어
    // 칠판이 그래프 준비 중으로 떨어진다.
    String cut(String body) {
      var end = body.length;
      for (final stop in [
        DualPaneText.leftMarker,
        splitViewMarker,
        '<<<LEFT_DIAGRAM>>>',
      ]) {
        final i = body.indexOf(stop);
        if (i >= 0 && i < end) end = i;
      }
      return body.substring(0, end).trim();
    }

    var diagram = '';
    final di = rest.indexOf(diagramMarker);
    if (di >= 0) {
      diagram = cut(rest.substring(di + diagramMarker.length));
    }
    var leftDiagram = '';
    const leftDiagramMarker = '<<<LEFT_DIAGRAM>>>';
    final ldi = rest.indexOf(leftDiagramMarker);
    if (ldi >= 0) {
      leftDiagram = cut(rest.substring(ldi + leftDiagramMarker.length));
    }
    final splitView = t.contains(splitViewMarker);
    final dual = DualPaneText.tryParse(t);
    final options = optsRaw
        .split(RegExp(r'\n---\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (options.length != 2 && options.length != 4 && options.length != 5) {
      return null;
    }
    return TheoryMcPage(
      badge: badge.isEmpty ? '개념예제' : badge,
      stem: stem,
      options: options,
      correctIndex: correct.clamp(0, options.length - 1),
      explanation: dual == null
          ? DualPaneText.encode('정답 ${correct + 1}번', rest.trim())
          : DualPaneText.encode(dual.left, dual.right),
      diagram: diagram.isEmpty ? null : diagram,
      leftDiagram: leftDiagram.isEmpty ? null : leftDiagram,
      splitView: splitView,
    );
  }
}
