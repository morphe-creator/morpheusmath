import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/derivative_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_continuity_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_limit_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p1.dart';

/// 미적분 이론 페이지 본문(LEFT·RIGHT)은 반말로 쓴다.
/// 따옴표 안 인용(“접한다”, ‘존재한다’)은 개념 이름이라 검사에서 뺀다.
void main() {
  String id(String p, int n) => '$p-${n.toString().padLeft(2, '0')}';
  final sources = <String, List<String> Function(String)>{
    for (var n = 1; n <= 15; n++)
      id('H-LIM', n): HighCalculusLimitTheoryPages.pagesFor,
    for (var n = 1; n <= 10; n++)
      id('H-CONT', n): HighCalculusContinuityTheoryPages.pagesFor,
    for (var n = 1; n <= 19; n++)
      id('H-DER', n): HighCalculusDerivativeTheoryPages.pagesFor,
    'H-DER-06-H3': HighCalculusDerivativeTheoryPages.pagesFor,
    'H-DER-07-H3': HighCalculusDerivativeTheoryPages.pagesFor,
    for (var n = 1; n <= 12; n++)
      id('H-INT', n): HighCalculusIntegralTheoryPages.pagesFor,
  };
  final formal = RegExp(
    r'(습니다|입니다|합니다|됩니다|ㅂ니다|봅시다|합시다|해요|돼요|예요|이에요|세요)(?![가-힣])',
  );
  final haera = RegExp(r'[가-힣](한다|이다)\.');
  final quoted = RegExp(r'“[^”]*”|‘[^’]*’|"[^"\n]*"');
  final diagram = RegExp(r'__[A-Z_]+:[^\n]*?__');

  test('미적분 이론 페이지는 반말이다', () {
    final bad = <String>[];
    var checked = 0;
    sources.forEach((level, pagesFor) {
      // 미분 P1 대화형 개념(Word 해요체 이식, 2026-11-12 결정)은 이 반말 검사에서 뺀다.
      if (DerivativeTheoryP1.handles(level)) return;
      // 적분 신판 Word(26단원) 대화형 개념도 해요체 이식이라 뺀다(2026-11-12).
      if (IntegralTheoryP1.handles(level)) return;
      for (final p in pagesFor(level)) {
        if (p.startsWith('__DIAGRAM:')) continue;
        checked++;
        final text = p.replaceAll(diagram, ' ').replaceAll(quoted, ' ');
        for (final re in [formal, haera]) {
          for (final m in re.allMatches(text)) {
            final s = (m.start - 20).clamp(0, text.length);
            bad.add('$level …${text.substring(s, m.end).replaceAll('\n', ' ')}');
          }
        }
      }
    });
    expect(checked, greaterThan(100));
    expect(bad, isEmpty, reason: bad.take(30).join('\n'));
  });
}
