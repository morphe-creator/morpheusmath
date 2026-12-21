/// 영문법 호롱이 수업의 왼쪽 「기억할 개념」 보드 + 페이지 형식 등록.
///
/// 공용 스텝 개념 틀(`ElemStepConceptView`)의 페이지 레지스트리에 [kGrammarBoardPage] 를 더해,
/// 오른쪽은 공용 호롱 대화(`c.chat()`)를 그대로 쓰고 왼쪽만 영문법 개념 보드로 바꾼다.
/// 색은 공용 종이 토큰(`PaperTokens`)을 따른다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/english_grammar/data/lessons/grammar_lesson_registry.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_lesson_plan.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/templates/response/paper_tokens.dart';

/// 영어 문법 포인트 색(보라 계열). 보드 강조 · 퀴즈 진행 막대에 쓴다.
const Color kGrammarAccent = Color(0xFF5B3E8F);
const Color _rememberBg = Color(0xFFFFF4D6);
const Color _rememberBorder = Color(0xFFE2B652);
const Color _coreBg = Color(0xFFEDE6F7);

/// 한 번만 등록하면 된다(여러 번 불러도 같은 이름이면 덮어쓴다).
void registerGrammarBoardPage() =>
    ElemPageRegistry.registerExtra(kGrammarBoardPage, buildGrammarBoardPage);

Widget buildGrammarBoardPage(ElemPageContext c) {
  final lesson = grammarLessonFor(c.field('lesson'));
  final index = int.tryParse(c.field('scene')) ?? -1;
  if (lesson == null || index < 0 || index >= lesson.scenes.length) return c.chat();
  final scene = lesson.scenes[index];
  return LayoutBuilder(
    key: ValueKey('grammar-board-page-${lesson.levelId}-$index'),
    builder: (context, bounds) {
      final board = ElemTextScalePane.left(
        child: GrammarConceptBoard(scene: scene, beatIndex: c.beatIndex),
      );
      final chat = ElemTextScalePane.right(child: c.chat());
      if (bounds.maxWidth >= 680) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 11, child: board),
            const SizedBox(width: 10),
            Expanded(flex: 10, child: chat),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 5, child: board),
          const SizedBox(height: 8),
          Expanded(flex: 5, child: chat),
        ],
      );
    },
  );
}

/// 왼쪽 보드. [beatIndex] 번째 대사까지 나온 칸만 보인다.
class GrammarConceptBoard extends StatelessWidget {
  const GrammarConceptBoard({super.key, required this.scene, required this.beatIndex});

  final GrammarLessonScene scene;
  final int beatIndex;

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (final (i, item) in scene.board.indexed)
        if (item.at <= beatIndex) (i, item),
    ];
    return Container(
      key: const ValueKey('grammar-concept-board'),
      decoration: BoxDecoration(
        color: PaperTokens.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PaperTokens.border),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.push_pin_rounded, size: 18, color: kGrammarAccent),
              const SizedBox(width: 6),
              const Text(
                '기억할 개념',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: kGrammarAccent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  scene.title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: PaperTokens.ink),
                ),
              ),
            ],
          ),
          const Divider(height: 18, color: PaperTokens.divider),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, item) in visible)
                    _Appear(
                      key: ValueKey('grammar-board-item-$i'),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _BoardItemView(item: item),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Appear extends StatelessWidget {
  const _Appear({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
        builder: (context, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 8), child: child),
        ),
        child: child,
      );
}

class _BoardItemView extends StatelessWidget {
  const _BoardItemView({required this.item});

  final GrammarBoardItem item;

  @override
  Widget build(BuildContext context) {
    switch (item.kind) {
      case GrammarBoardKind.formula:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: kGrammarAccent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kGrammarAccent.withValues(alpha: 0.45), width: 1.4),
          ),
          child: Text(
            item.text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: kGrammarAccent, height: 1.35),
          ),
        );
      case GrammarBoardKind.example:
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: PaperTokens.subtleSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: PaperTokens.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(children: grammarHighlightSpans(item.text, item.core)),
                style: const TextStyle(fontSize: 18, height: 1.4, color: PaperTokens.ink, fontWeight: FontWeight.w600),
              ),
              if (item.ko.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(item.ko, style: const TextStyle(fontSize: 15, height: 1.35, color: PaperTokens.inkMuted)),
              ],
            ],
          ),
        );
      case GrammarBoardKind.compare:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(item.text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: PaperTokens.inkMuted)),
              ),
            Table(
              border: TableBorder.all(color: PaperTokens.border, borderRadius: BorderRadius.circular(8)),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: PaperTokens.tableHeader),
                  children: [for (final h in item.headers) _cell(h, header: true)],
                ),
                for (final row in item.rows) TableRow(children: [for (final v in row) _cell(v)]),
              ],
            ),
          ],
        );
      case GrammarBoardKind.point:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 3),
              child: Icon(Icons.check_circle_rounded, size: 18, color: kGrammarAccent),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(item.text, style: const TextStyle(fontSize: 16, height: 1.4, color: PaperTokens.ink)),
            ),
          ],
        );
      case GrammarBoardKind.remember:
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: _rememberBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _rememberBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('한 줄 정리', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF8A5A00))),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.text,
                  style: const TextStyle(fontSize: 16, height: 1.4, fontWeight: FontWeight.w800, color: PaperTokens.ink),
                ),
              ),
            ],
          ),
        );
    }
  }

  static Widget _cell(String text, {bool header = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Text(
          text,
          style: TextStyle(
            fontSize: header ? 14 : 15,
            height: 1.3,
            fontWeight: header ? FontWeight.w800 : FontWeight.w500,
            color: PaperTokens.ink,
          ),
        ),
      );
}

/// 예문 [text] 에서 [core] 조각을 굵게 · 밑줄 강조한 글 조각들.
List<TextSpan> grammarHighlightSpans(String text, List<String> core) {
  final marks = <(int, int)>[];
  for (final c in core) {
    if (c.isEmpty) continue;
    var from = 0;
    while (true) {
      final at = text.indexOf(c, from);
      if (at < 0) break;
      final end = at + c.length;
      if (!marks.any((m) => at < m.$2 && end > m.$1)) {
        marks.add((at, end));
        break;
      }
      from = at + 1;
    }
  }
  marks.sort((a, b) => a.$1.compareTo(b.$1));
  final spans = <TextSpan>[];
  var pos = 0;
  for (final (start, end) in marks) {
    if (start > pos) spans.add(TextSpan(text: text.substring(pos, start)));
    spans.add(TextSpan(
      text: text.substring(start, end),
      style: const TextStyle(
        fontWeight: FontWeight.w900,
        color: kGrammarAccent,
        backgroundColor: _coreBg,
        decoration: TextDecoration.underline,
        decorationColor: kGrammarAccent,
      ),
    ));
    pos = end;
  }
  if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
  return spans;
}
