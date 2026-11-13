import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';

/// 미분·적분 생성 문항의 표기 회귀 검사.
/// 겹부호, ^1, 남은 중괄호, ASCII 음수, 약분 안 된 분수, 음수 넓이·거리를 막는다.
void main() {
  const levels = [
    'H-DER-01', 'H-DER-02', 'H-DER-03', 'H-DER-04', 'H-DER-05', 'H-DER-06',
    'H-DER-06-H3', 'H-DER-07', 'H-DER-07-H3', 'H-DER-08', 'H-DER-09',
    'H-DER-10', 'H-DER-11', 'H-DER-12', 'H-DER-13', 'H-DER-14', 'H-DER-15',
    'H-DER-16', 'H-DER-17', 'H-DER-18', 'H-DER-19',
    'H-INT-01', 'H-INT-02', 'H-INT-03', 'H-INT-04', 'H-INT-05', 'H-INT-06',
    'H-INT-07', 'H-INT-08', 'H-INT-09', 'H-INT-10', 'H-INT-11', 'H-INT-12',
  ];
  final diagram = RegExp(r'__[A-Z_]+:[^\n]*?__');
  final forbidden = <String, RegExp>{
    '−-': RegExp(r'[−-]\s*-\d'),
    '+-': RegExp(r'\+\s*[-−]'),
    '·-': RegExp(r'[·×]\s*[-−]\d'),
    '^1': RegExp(r'\^1(?![0-9])'),
    'x¹': RegExp(r'[a-z)]¹(?![⁰-⁹])'),
    '^{': RegExp(r'\^\{'),
    '{ 남음': RegExp(r'(?<![_^])\{'),
    'ASCII 음수': RegExp(r"(?<![0-9A-Za-z_'′)\]²³⁴⁵])-\d"),
  };
  final frac = RegExp(r'(?<![\d.⁰-⁹])(\d+)/(\d+)(?![\d.])');

  test('미분·적분 생성 문항에 금지 표기가 없다', () {
    final gen = HighCalculusProblemGenerator();
    final violations = <String>[];
    for (final id in levels) {
      for (var round = 0; round < 4; round++) {
        for (final p in gen.generate(id, 12)) {
          for (final raw in [p.question, p.explanation]) {
            final text = raw.replaceAll(diagram, ' ');
            forbidden.forEach((name, re) {
              final m = re.firstMatch(text);
              if (m != null) {
                final s = (m.start - 12).clamp(0, text.length);
                final e = (m.end + 12).clamp(0, text.length);
                violations.add('$id [$name] …${text.substring(s, e)}…');
              }
            });
            for (final m in frac.allMatches(text)) {
              final n = int.parse(m.group(1)!);
              final d = int.parse(m.group(2)!);
              if (d > 1 && n > 0 && n.gcd(d) > 1) {
                violations.add('$id [약분] ${m.group(0)} in …$text…'
                    .replaceAll('\n', ' '));
                break;
              }
            }
          }
          // 넓이·거리 정답이 음수이면 안 된다.
          if (id.startsWith('H-INT') &&
              (p.question.contains('넓이') || p.question.contains('거리')) &&
              !p.question.contains('변위')) {
            final idx = int.tryParse(p.answer);
            final opts = RegExp(r'^\s*(\d)\.\s*(.+)$', multiLine: true)
                .allMatches(p.question)
                .map((m) => m.group(2)!.trim())
                .toList();
            final ans = (idx != null && idx >= 1 && idx <= opts.length)
                ? opts[idx - 1]
                : p.answer;
            if (RegExp(r'^[−-]\s*\d').hasMatch(ans)) {
              violations.add('$id [음수 넓이] $ans');
            }
          }
        }
      }
    }
    final unique = violations.toSet().toList();
    // ignore: avoid_print
    for (final v in unique.take(60)) print(v);
    expect(unique, isEmpty, reason: '${unique.length} violations');
  });
}
