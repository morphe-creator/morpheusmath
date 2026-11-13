import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

/// 미적분 생성 문항의 해설은 비격식 대화체(반말)로 쓴다.
/// 습니다체·해요체·청유 존댓말과 문장 끝 해라체(한다./이다.)를 막는다.
void main() {
  const levels = [
    'H-LIM-01', 'H-LIM-02', 'H-LIM-03', 'H-LIM-04', 'H-LIM-05', 'H-LIM-06',
    'H-LIM-07', 'H-LIM-08', 'H-LIM-09', 'H-LIM-10', 'H-LIM-11', 'H-LIM-12',
    'H-LIM-13', 'H-LIM-14', 'H-LIM-15',
    'H-CONT-01', 'H-CONT-02', 'H-CONT-03', 'H-CONT-04', 'H-CONT-05',
    'H-CONT-06', 'H-CONT-07', 'H-CONT-08', 'H-CONT-09', 'H-CONT-10',
    'H-DER-01', 'H-DER-02', 'H-DER-03', 'H-DER-04', 'H-DER-05', 'H-DER-06',
    'H-DER-06-H3', 'H-DER-07', 'H-DER-07-H3', 'H-DER-08', 'H-DER-09',
    'H-DER-10', 'H-DER-11', 'H-DER-12', 'H-DER-13', 'H-DER-14', 'H-DER-15',
    'H-DER-16', 'H-DER-17', 'H-DER-18', 'H-DER-19',
    'H-INT-01', 'H-INT-02', 'H-INT-03', 'H-INT-04', 'H-INT-05', 'H-INT-06',
    'H-INT-07', 'H-INT-08', 'H-INT-09', 'H-INT-10', 'H-INT-11', 'H-INT-12',
  ];
  final formal = RegExp(
    r'(습니다|입니다|합니다|됩니다|ㅂ니다|봅시다|합시다|해요|돼요|예요|이에요|세요)(?![가-힣])',
  );
  final haera = RegExp(r'[가-힣](한다|이다)\.');
  final diagram = RegExp(r'__[A-Z_]+:[^\n]*?__');

  test('미적분 생성 문항 해설은 반말이다', () {
    final gen = HighCalculusProblemGenerator();
    final bad = <String>{};
    for (final id in levels) {
      for (var round = 0; round < 3; round++) {
        for (final p in gen.generate(id, 12)) {
          final pane = DualPaneText.tryParse(p.explanation);
          final text = (pane == null
                  ? p.explanation
                  : '${pane.left}\n${pane.right}\n${pane.example ?? ''}')
              .replaceAll(diagram, ' ');
          for (final re in [formal, haera]) {
            final m = re.firstMatch(text);
            if (m != null) {
              final s = (m.start - 20).clamp(0, text.length);
              final e = (m.end + 4).clamp(0, text.length);
              bad.add('$id …${text.substring(s, e).replaceAll('\n', ' ')}…');
            }
          }
        }
      }
    }
    expect(bad, isEmpty, reason: bad.take(30).join('\n'));
  });
}
