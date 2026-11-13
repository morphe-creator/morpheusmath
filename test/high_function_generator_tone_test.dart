import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

/// 고등 함수 생성 문항의 해설은 비격식 대화체(반말)로 쓴다.
/// 습니다체·해요체·청유 존댓말과 문장 끝 해라체(한다./이다.)를 막는다.
/// 좌우 대화형으로 개정된 단원(H-FN-12)의 생성 해설은 반말 검사에서 빼고,
/// M-ABS-01과 함께 해요체(합쇼체·반말 금지) 검사를 따로 한다.
const _revisedDialogueLevels = {'H-FN-12'};

/// Word 이식(2026-11-10) 뒤 PracticeBank를 쓰는 단원은 *_function_practice_test가 해설 말투를 본다.
const _practiceBankLevels = {
  'H-FN-23',
  'H-FN-24',
  'H-FN-25',
  'H-FN-26',
  'H-FN-27',
  'H-FN-28',
  'H-FN-29',
  'H-FN-30',
};

void main() {
  final levels = [
    for (var n = 1; n <= 51; n++)
      if (!_revisedDialogueLevels.contains('H-FN-${n.toString().padLeft(2, '0')}') &&
          !_practiceBankLevels.contains('H-FN-${n.toString().padLeft(2, '0')}'))
        'H-FN-${n.toString().padLeft(2, '0')}',
  ];
  final formal = RegExp(
    r'(습니다|입니다|합니다|됩니다|ㅂ니다|봅시다|합시다|해요|돼요|예요|이에요|세요|(?<!필|중)요[.!?])(?![가-힣])',
  );
  final haera = RegExp(r'[가-힣](한다|이다)\.');
  final quoted = RegExp(r'“[^”]*”|‘[^’]*’');
  final diagram = RegExp(r'__[A-Z_]+:[^\n]*?__');

  test('고등 함수 생성 문항 해설은 반말이다', () {
    final bad = <String>{};
    for (var seed = 0; seed < 3; seed++) {
      final gen = HighFunctionProblemGenerator(random: Random(20261025 + seed));
      for (final id in levels) {
        for (final p in gen.generate(id, 12)) {
          final pane = DualPaneText.tryParse(p.explanation);
          final text = (pane == null
                  ? p.explanation
                  : '${pane.left}\n${pane.right}\n${pane.example ?? ''}')
              .replaceAll(diagram, ' ')
              .replaceAll(quoted, ' ');
          for (final re in [formal, haera]) {
            final m = re.firstMatch(text);
            if (m != null) {
              final s = (m.start - 24).clamp(0, text.length);
              bad.add('$id …${text.substring(s, m.end).replaceAll('\n', ' ')}');
            }
          }
        }
      }
    }
    expect(bad, isEmpty, reason: bad.take(40).join('\n'));
  });

  test('H-FN-12·M-ABS-01 생성 문항 해설은 해요체이다', () {
    // 합쇼체(습니다체)·청유 존댓말은 막고, 풀이 문장은 ~요로 끝나야 한다.
    final hapsyo = RegExp(r'(습니다|입니다|합니다|됩니다|ㅂ니다|봅시다|합시다)(?![가-힣])');
    final quotedAny = RegExp(r'"[^"]*"|“[^”]*”|‘[^’]*’');
    // ※ 줄은 고교 공통 보조 메모(high_geometry_explanation)라 이 검사에서 제외한다.
    String clean(String t) => t
        .replaceAll(diagram, ' ')
        .replaceAll('*', '')
        .replaceAll(quotedAny, ' ')
        .replaceAll(RegExp(r'※[^\n]*'), ' ');
    // 한글로 끝나는 문장의 마지막 글자가 '요'가 아니면 어긋난 문장끝(수식으로 끝나는 문장은 건너뜀).
    List<String> badEndings(String text) {
      final out = <String>[];
      for (final sentence in clean(text).split(RegExp(r'(?<=[.?!])\s+|\n'))) {
        final m = RegExp(r'([가-힣])[.?!]$').firstMatch(sentence.trim());
        if (m == null || m.group(1) == '요') continue;
        out.add(sentence.trim());
      }
      return out;
    }

    final bad = <String>{};
    var checked = 0;
    final gen = MathProblemGenerator();
    for (final id in ['H-FN-12', 'M-ABS-01']) {
      for (var seed = 0; seed < 3; seed++) {
        for (final p in gen.generate(id, 24)) {
          final pane = DualPaneText.tryParse(p.explanation);
          final all = pane == null
              ? p.explanation
              : '${pane.left}\n${pane.right}\n${pane.example ?? ''}';
          final solution = pane == null ? p.explanation : pane.right;
          checked++;
          final h = hapsyo.firstMatch(clean('$all\n${p.hint ?? ''}'));
          if (h != null) {
            final text = clean('$all\n${p.hint ?? ''}');
            final s = (h.start - 24).clamp(0, text.length);
            bad.add('$id 합쇼체 …${text.substring(s, h.end).replaceAll('\n', ' ')}');
          }
          for (final x in [...badEndings(solution), ...badEndings(p.hint ?? '')]) {
            bad.add('$id 문장끝 …$x');
          }
        }
      }
    }
    expect(checked, greaterThan(100));
    expect(bad, isEmpty, reason: bad.take(40).join('\n'));
  });
}
