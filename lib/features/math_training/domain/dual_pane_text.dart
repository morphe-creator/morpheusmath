import 'package:morpheusmath/features/math_training/domain/kind_explanation_style.dart';

/// 개념정리·해설용 좌(요약) / 우(설명) 2단 텍스트.
///
/// 인코딩: LEFT/RIGHT 마커 블록(요점 · 설명).
/// 해설 대안: 요약/풀이 제목 블록.
class DualPaneText {
  const DualPaneText({
    required this.left,
    required this.right,
    this.example,
  });

  final String left;
  final String right;
  final String? example;

  static const leftMarker = '<<<LEFT>>>';
  static const rightMarker = '<<<RIGHT>>>';
  static const exampleMarker = '<<<EXAMPLE>>>';

  /// 페이지/해설 문자열을 2단으로 인코딩.
  /// 기본은 말투를 바꾸지 않는다(비격식 대화체 유지, 표지·빈 줄만 정리).
  /// [polish]가 참이면 오른쪽을 습니다체로 바꾼다(옵트인).
  /// [polish]를 거짓으로 주면 정리도 하지 않고 trim만 한다(기존 동작).
  static String encode(
    String left,
    String right, {
    bool? polish,
    String? example,
  }) {
    final body = switch (polish) {
      true => KindExplanationStyle.polishRight(right),
      false => right.trim(),
      null => KindExplanationStyle.tidyRight(right),
    };
    final exampleBody = example?.trim();
    return '$leftMarker\n${left.trim()}\n$rightMarker\n$body'
        '${exampleBody == null || exampleBody.isEmpty ? '' : '\n$exampleMarker\n$exampleBody'}';
  }

  /// 해설용: 【요약】/【풀이】 또는 `<<<LEFT>>>`/`<<<RIGHT>>>` 파싱.
  static DualPaneText? tryParse(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return null;

    if (t.contains(leftMarker) && t.contains(rightMarker)) {
      final iL = t.indexOf(leftMarker);
      final iR = t.indexOf(rightMarker);
      if (iL < 0 || iR < 0 || iR <= iL) return null;
      final left = t.substring(iL + leftMarker.length, iR).trim();
      final rightBody = t.substring(iR + rightMarker.length).trim();
      final exampleIndex = rightBody.indexOf(exampleMarker);
      final right = exampleIndex < 0
          ? rightBody
          : rightBody.substring(0, exampleIndex).trim();
      final example = exampleIndex < 0
          ? null
          : rightBody.substring(exampleIndex + exampleMarker.length).trim();
      if (left.isEmpty && right.isEmpty) return null;
      return DualPaneText(
        left: left.isEmpty ? '—' : left,
        right: right.isEmpty ? left : right,
        example: example?.isEmpty == true ? null : example,
      );
    }

    // 【요약】 … 【풀이】 …
    final sumIdx = t.indexOf('【요약】');
    final detIdx = t.indexOf('【풀이】');
    if (sumIdx >= 0 && detIdx > sumIdx) {
      final left = t.substring(sumIdx + '【요약】'.length, detIdx).trim();
      final right = t.substring(detIdx + '【풀이】'.length).trim();
      if (left.isNotEmpty || right.isNotEmpty) {
        return DualPaneText(
          left: left.isEmpty ? '—' : left,
          right: right.isEmpty ? left : right,
        );
      }
    }

    return null;
  }

  /// 파싱 실패 시 전체를 오른쪽 풀이로, 왼쪽은 첫 줄 요약 추정.
  static DualPaneText coerce(String raw) {
    final parsed = tryParse(raw);
    if (parsed != null) return parsed;
    final t = raw.trim();
    if (t.isEmpty) {
      return const DualPaneText(left: '—', right: '');
    }
    final lines = t.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.length <= 1) {
      return DualPaneText(left: t, right: t);
    }
    // 첫 1~2줄을 요점으로
    final head = lines.take(2).join('\n');
    return DualPaneText(left: head, right: t);
  }
}

/// 오른쪽 설명에 묻힌 `__DIAGRAM:id__` 토큰.
class TheoryDiagramMarker {
  TheoryDiagramMarker._();

  static final pattern = RegExp(r'__DIAGRAM:([a-zA-Z0-9_]+)__');

  static ({String prose, String? marker}) extract(String raw) {
    final m = pattern.firstMatch(raw);
    if (m == null) {
      return (prose: raw.trim(), marker: null);
    }
    final marker = m.group(0)!;
    final prose = raw.replaceAll(pattern, '').trim();
    return (prose: prose, marker: marker);
  }

  static bool isSubstantialProse(String prose) {
    final t = prose.trim();
    if (t.isEmpty) return false;
    final lines = t.split('\n').where((l) => l.trim().isNotEmpty).toList();
    return lines.length >= 2 || t.length >= 24;
  }
}
