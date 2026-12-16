/// 「괄호 두 곳 고르기」 입력 칸: 항 4개 식의 여는 괄호 `(` 자리와 닫는 괄호 `)` 자리를 직접 누른다.
///
/// - 여는 자리: 1~3번째 항 앞. 닫는 자리: 여는 자리보다 뒤 항의 뒤(식 전체 · 한 항만 감싸기는 막는다).
/// - 고른 괄호는 식에 바로 씌워 보이고([ElemParenProblem.render]), 「확인」은 연습 화면 아래 줄에서 누른다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_paren_problem.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

class ElemParenPicker extends StatelessWidget {
  const ElemParenPicker({
    super.key,
    required this.problem,
    required this.open,
    required this.close,
    required this.enabled,
    required this.onOpen,
    required this.onClose,
  });

  final ElemParenProblem problem;
  final int? open;
  final int? close;
  final bool enabled;
  final ValueChanged<int> onOpen;
  final ValueChanged<int> onClose;

  static const Color _pick = Color(0xFFD9731A);

  bool _closeAllowed(int i) =>
      open != null && ElemParenProblem.isValidPair(problem.terms.length, open!, i);

  @override
  Widget build(BuildContext context) {
    final n = problem.terms.length;
    final items = <Widget>[];
    for (var i = 0; i < n; i++) {
      if (i > 0) items.add(_op(problem.ops[i - 1]));
      if (i < n - 1) {
        items.add(_slot(
          key: ValueKey('elem-paren-open-$i'),
          text: '(',
          picked: open == i,
          active: enabled,
          onTap: () => onOpen(i),
        ));
      }
      items.add(_term(problem.terms[i], inside: open != null && close != null && i >= open! && i <= close!));
      if (i > 0) {
        items.add(_slot(
          key: ValueKey('elem-paren-close-$i'),
          text: ')',
          picked: close == i,
          active: enabled && _closeAllowed(i),
          onTap: () => onClose(i),
        ));
      }
    }
    final preview = open != null && close != null
        ? problem.submission(open!, close!)
        : open != null
            ? ElemParenProblem.render(problem.terms, problem.ops, null, null)
            : problem.plain;
    return Container(
      key: const ValueKey('elem-paren-picker'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: EyChrome.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EyChrome.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            open == null
                ? '① 여는 괄호 ( 자리를 눌러요.'
                : close == null
                    ? '② 닫는 괄호 ) 자리를 눌러요.'
                    : '괄호를 다 넣었어요. 「확인」을 눌러요.',
            key: const ValueKey('elem-paren-guide'),
            style: const TextStyle(color: EyChrome.inkSoft, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(mainAxisSize: MainAxisSize.min, children: items),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '내 식: $preview = ${problem.target}?',
              key: const ValueKey('elem-paren-preview'),
              style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _op(String op) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(op, style: const TextStyle(color: EyChrome.ink, fontSize: 26, fontWeight: FontWeight.w900)),
      );

  Widget _term(int v, {required bool inside}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: inside ? _pick.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text('$v', style: const TextStyle(color: EyChrome.ink, fontSize: 28, fontWeight: FontWeight.w900)),
      );

  Widget _slot({
    required Key key,
    required String text,
    required bool picked,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Material(
        color: picked ? _pick : (active ? EyChrome.paperCard : Colors.transparent),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: picked ? _pick : (active ? EyChrome.line : const Color(0x22000000)), width: 1.4),
        ),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(8),
          onTap: active ? onTap : null,
          child: SizedBox(
            width: 34,
            height: 48,
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: picked ? Colors.white : (active ? EyChrome.inkSoft : const Color(0x33000000)),
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
