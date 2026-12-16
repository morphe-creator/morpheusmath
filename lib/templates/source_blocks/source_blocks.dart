/// 문제 자료 블록(교과 공통 화면 부품): 사상가 목소리 글 · 갑·을 대화 · 세 집합 벤 그림(코드로 그림) · 표.
/// `practice_txt` 의 [PracticeSource] 를 [PracticeSourceView] 하나로 그린다. 그림 파일이 필요 없다.
/// 해설용 은설 · 흑설 말풍선은 쓰지 않는다(화자 이름 칩 + 말 상자).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

/// 세 원의 중심(가로 · 세로 0~1)과 반지름. A 왼쪽 위 · B 오른쪽 위 · C 아래.
const venn3Centers = <String, Offset>{'A': Offset(0.35, 0.38), 'B': Offset(0.65, 0.38), 'C': Offset(0.5, 0.64)};
const venn3Radius = 0.25;

/// 영역 표지를 놓을 자리(그 영역 안의 한 점).
const venn3LabelPositions = <String, Offset>{
  'A': Offset(0.24, 0.30),
  'B': Offset(0.76, 0.30),
  'C': Offset(0.5, 0.80),
  'AB': Offset(0.5, 0.28),
  'AC': Offset(0.35, 0.58),
  'BC': Offset(0.65, 0.58),
  'ABC': Offset(0.5, 0.47),
};

/// 원 이름을 놓을 자리(원 바깥).
const venn3NamePositions = <String, Offset>{'A': Offset(0.16, 0.08), 'B': Offset(0.84, 0.08), 'C': Offset(0.5, 0.95)};

/// 점 [p] 가 들어 있는 원들의 코드(예: 'AB'). 어느 원에도 없으면 ''.
String venn3RegionAt(Offset p) => [
      for (final e in venn3Centers.entries)
        if ((p - e.value).distance < venn3Radius) e.key,
    ].join();

class Venn3Diagram extends StatelessWidget {
  const Venn3Diagram({super.key, required this.labels, required this.regions, this.maxSize = 320});

  /// 원 A · B · C 이름.
  final List<String> labels;

  /// 영역 표지 → 영역 코드(A · B · C · AB · AC · BC · ABC).
  final Map<String, String> regions;
  final double maxSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = [scheme.primary, scheme.tertiary, scheme.secondary];
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxSize, maxHeight: maxSize),
        child: AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(builder: (context, box) {
            final s = box.maxWidth;
            Widget at(Offset o, Widget child) => Positioned(
                  left: o.dx * s - 40,
                  top: o.dy * s - 12,
                  width: 80,
                  height: 24,
                  child: Center(child: child),
                );
            return Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _Venn3Painter(colors))),
              for (var i = 0; i < 3; i++)
                at(
                  venn3NamePositions['ABC'[i]]!,
                  Text(labels[i], key: ValueKey('venn-name-$i'), style: TextStyle(fontWeight: FontWeight.w700, color: colors[i])),
                ),
              for (final e in regions.entries)
                at(
                  venn3LabelPositions[e.value]!,
                  Container(
                    key: ValueKey('venn-region-${e.value}'),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: scheme.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: scheme.outline)),
                    child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
            ]);
          }),
        ),
      ),
    );
  }
}

class _Venn3Painter extends CustomPainter {
  _Venn3Painter(this.colors);
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    var i = 0;
    for (final c in venn3Centers.values) {
      final center = Offset(c.dx * s, c.dy * s);
      canvas.drawCircle(center, venn3Radius * s, Paint()..color = colors[i].withValues(alpha: 0.10));
      canvas.drawCircle(center, venn3Radius * s, Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
      i++;
    }
  }

  @override
  bool shouldRepaint(_Venn3Painter old) => old.colors != colors;
}

/// 사상가 목소리 글: 화자 칩 + 글 상자(따옴표 없이 풀어 쓴 말).
class ThinkerPassageBlock extends StatelessWidget {
  const ThinkerPassageBlock({super.key, required this.speaker, required this.lines});
  final String speaker;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SpeakerChip(speaker),
      const SizedBox(height: 6),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final l in lines) Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(l, style: const TextStyle(height: 1.5))),
        ]),
      ),
    ]);
  }
}

/// 갑·을 대화: 줄마다 화자 칩 + 말 상자.
class DialogueBlock extends StatelessWidget {
  const DialogueBlock({super.key, required this.turns});
  final List<(String, String)> turns;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(children: [
      for (final (who, say) in turns)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _SpeakerChip(who),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
                child: Text(say, style: const TextStyle(height: 1.5)),
              ),
            ),
          ]),
        ),
    ]);
  }
}

class _SpeakerChip extends StatelessWidget {
  const _SpeakerChip(this.name);
  final String name;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
      child: Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer)),
    );
  }
}

/// 문제 자료 하나를 위에서 아래로: 제목 → 사상가 글 또는 본문 → 대화 → 표 → 벤 그림 → 이미지.
class PracticeSourceView extends StatelessWidget {
  const PracticeSourceView({super.key, required this.source});
  final PracticeSource source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final venn = source.venn;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(source.title, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      if (source.speaker case final who?)
        ThinkerPassageBlock(speaker: who, lines: source.body)
      else
        for (final l in source.body) Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(l, style: const TextStyle(height: 1.5))),
      if (source.dialogue.isNotEmpty) DialogueBlock(turns: source.dialogue),
      if (source.rows.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Table(
            border: TableBorder.all(color: theme.colorScheme.outlineVariant),
            children: [
              for (var r = 0; r < source.rows.length; r++)
                TableRow(
                  decoration: r == 0 ? BoxDecoration(color: theme.colorScheme.surfaceContainerHighest) : null,
                  children: [
                    for (final cell in source.rows[r])
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(cell, style: TextStyle(fontWeight: r == 0 ? FontWeight.w700 : FontWeight.w400)),
                      ),
                  ],
                ),
            ],
          ),
        ),
      if (venn != null) Padding(padding: const EdgeInsets.only(top: 8), child: Venn3Diagram(labels: venn.labels, regions: venn.regions)),
      if (source.image case final path?)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Image.asset(path, errorBuilder: (_, _, _) => const SizedBox.shrink()),
        ),
    ]);
  }
}
