import 'package:flutter/material.dart';

import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 칠판 줄이 이 말로 시작하면 조립제법 표로 그린다(2026-12-30).
/// 꼴: `조립제법표: 왼쪽 수 | 계수 줄 | 곱한 수 줄 | 합 줄`
/// 칸은 쉼표로 나누고, 아직 구하지 않은 칸은 비워 둔다. 예) `조립제법표: 2 | 1, −3, 5, −1 | , 2 | 1, −1`
const String kElemSyntheticBoardPrefix = '조립제법표:';

class ElemSyntheticBoardTable extends StatelessWidget {
  const ElemSyntheticBoardTable({
    super.key,
    required this.spec,
    required this.mark,
    required this.compact,
  });

  final String spec;
  final String mark;
  final bool compact;

  static List<String> _cells(String part) =>
      part.split(',').map((c) => c.trim()).toList();

  @override
  Widget build(BuildContext context) {
    final parts = spec
        .substring(kElemSyntheticBoardPrefix.length)
        .split('|')
        .map((p) => p.trim())
        .toList();
    while (parts.length < 4) {
      parts.add('');
    }
    final left = parts[0];
    final coef = parts[1].isEmpty ? <String>[] : _cells(parts[1]);
    final prod = parts[2].isEmpty ? <String>[] : _cells(parts[2]);
    final sum = parts[3].isEmpty ? <String>[] : _cells(parts[3]);
    final n = coef.length;
    final ink = EyChrome.ink;
    final size = compact ? 13.0 : 17.0;
    final style = TextStyle(
      color: ink,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.2,
    );
    final labelStyle = style.copyWith(
      fontSize: compact ? 11 : 13,
      color: EyChrome.inkSoft,
      fontWeight: FontWeight.w700,
    );
    Widget cell(String t, {bool strong = false, Color? color}) => Container(
      constraints: BoxConstraints(
        minWidth: compact ? 30 : 40,
        minHeight: compact ? 20 : 26,
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: elemMathText(
        t,
        style: style.copyWith(
          color: color ?? ink,
          fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    );
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(right: 6, left: 2),
      child: Text(t, style: labelStyle, textAlign: TextAlign.right),
    );
    String at(List<String> row, int i) => i < row.length ? row[i] : '';
    final done = n > 1 && sum.length >= n && sum[n - 1].isNotEmpty;
    Widget leftCell(String t) => Container(
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: ink, width: 1.6)),
      ),
      child: cell(t, strong: true, color: EyChrome.seal),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mark.isNotEmpty) Text('$mark ', style: style),
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: const IntrinsicColumnWidth(),
                  children: [
                    TableRow(
                      children: [
                        label('계수'),
                        leftCell(left),
                        for (var i = 0; i < n; i++) cell(at(coef, i)),
                      ],
                    ),
                    TableRow(
                      children: [
                        label('곱한 수'),
                        leftCell(''),
                        for (var i = 0; i < n; i++) cell(at(prod, i)),
                      ],
                    ),
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: ink, width: 1.6)),
                      ),
                      children: [
                        label('합'),
                        leftCell(''),
                        for (var i = 0; i < n; i++)
                          Container(
                            decoration: i == n - 1 && n > 1
                                ? BoxDecoration(
                                    border: Border(
                                      left: BorderSide(color: ink, width: 1.2),
                                    ),
                                  )
                                : null,
                            child: cell(at(sum, i), strong: true),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (done)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              '합의 줄: 마지막 칸은 나머지, 그 앞 칸들은 몫의 계수예요.',
              style: labelStyle,
            ),
          ),
      ],
    );
  }
}

/// 글 앞에 붙은 칠판 번호(① 등)를 떼고 조립제법 표 줄인지 본다.
final RegExp _syntheticMark = RegExp(r'^[①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳]\s*');

String elemStripBoardMark(String line) => line.trim().replaceFirst(_syntheticMark, '');

bool elemIsSyntheticBoardLine(String line) =>
    elemStripBoardMark(line).startsWith(kElemSyntheticBoardPrefix);

/// 해설처럼 여러 줄 글 안에 「조립제법표:」 줄이 섞여 있으면, 글과 표를 차례대로 나눠 그린다.
/// 표 줄이 없으면 [text]를 그대로 [elemMathText]로 그린다.
class ElemExplanationText extends StatelessWidget {
  const ElemExplanationText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    if (!text.contains(kElemSyntheticBoardPrefix)) {
      return elemMathText(text, style: style, textAlign: textAlign);
    }
    final children = <Widget>[];
    final buffer = <String>[];
    void flush() {
      final t = buffer.join('\n').trim();
      buffer.clear();
      if (t.isEmpty) return;
      children.add(elemMathText(t, style: style, textAlign: textAlign));
    }

    for (final line in text.split('\n')) {
      if (elemIsSyntheticBoardLine(line)) {
        flush();
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ElemSyntheticBoardTable(
              spec: elemStripBoardMark(line),
              mark: '',
              compact: true,
            ),
          ),
        );
      } else {
        buffer.add(line);
      }
    }
    flush();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}
