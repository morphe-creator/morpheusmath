import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_scroll_widgets.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/kinematics_graphs.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_view.dart';

/// 이야기 본문에서 ‘한 줄 정리’를 떼어 이전·다음 행에 둔다.
class ScienceStorySplit {
  const ScienceStorySplit({required this.body, this.oneLiner});

  final String body;
  final String? oneLiner;
}

final _oneLinerMarker = RegExp(r'한 줄 정리\s*:\s*');

ScienceStorySplit splitScienceStory(String story) {
  final match = _oneLinerMarker.firstMatch(story);
  if (match == null) return ScienceStorySplit(body: story);
  final before = story.substring(0, match.start).trimRight();
  final after = story.substring(match.end);
  final nl = after.indexOf('\n');
  final line = (nl < 0 ? after : after.substring(0, nl)).trim();
  final rest = nl < 0 ? '' : after.substring(nl).trim();
  final body = [before, rest].where((s) => s.isNotEmpty).join('\n');
  return ScienceStorySplit(
    body: body,
    oneLiner: line.isEmpty ? null : line,
  );
}

/// 요점(왼쪽) · 이야기(오른쪽). 풀어 읽기·용어정리 탭은 타이틀과 같은 행.
class ScienceDualPaneView extends StatelessWidget {
  const ScienceDualPaneView({
    super.key,
    required this.page,
    this.pointsLabel = '요점',
    this.storyLabel = '이야기',
    this.onStoryMoreBelow,
  });

  final ScienceDualPage page;
  final String pointsLabel;
  final String storyLabel;

  /// 이야기 칸에 아래로 더 읽을 내용이 남았는지(true)·없는지(false) 알려 준다.
  /// 개념 쪽 아래 「내용이 더 있으니 …」 안내에 쓴다.
  final ValueChanged<bool>? onStoryMoreBelow;

  @override
  Widget build(BuildContext context) {
    final glossaryText = page.glossary?.trim();
    final hasGlossary =
        glossaryText != null && glossaryText.isNotEmpty;
    final additionalText = page.additionalExplanation?.trim();
    final hasAdditional =
        additionalText != null && additionalText.isNotEmpty;
    final refAsset = page.illustAsset;
    final motion = page.motionGraph;

    final rightTabs = <_PaneTab>[
      _PaneTab(
        icon: Icons.menu_book_outlined,
        label: storyLabel,
      ),
    ];
    if (hasGlossary) {
      rightTabs.add(
        const _PaneTab(
          icon: Icons.article_outlined,
          label: '용어정리',
        ),
      );
    }
    if (hasAdditional) {
      rightTabs.add(
        const _PaneTab(
          icon: Icons.forum_outlined,
          label: '쉬운 설명',
        ),
      );
    }
    if (motion != null) {
      rightTabs.add(
        const _PaneTab(
          icon: Icons.show_chart_outlined,
          label: '그래프',
        ),
      );
    } else if (refAsset != null) {
      rightTabs.add(
        _PaneTab(
          icon: scienceRefTabIcon(refAsset),
          label: scienceRefTabLabel(refAsset),
        ),
      );
    }

    final multiRight = rightTabs.length > 1;
    final initialTab = (motion != null || refAsset != null)
        ? rightTabs.length - 1
        : 0;

    // 탭이 타이틀 행에 있으면 본문 블록 라벨은 숨김(중복 방지).
    // 한 줄 정리는 이전·다음 버튼 행으로 옮긴다.
    final storySplit = splitScienceStory(page.story);
    final storyBody = ScienceChalkBlock(
      label: multiRight ? '' : storyLabel,
      body: storySplit.body,
      accent: Colors.white,
      paragraphs: true,
      onMoreBelow: onStoryMoreBelow,
    );
    final glossaryBody = () {
      final g = glossaryText;
      if (g == null || g.isEmpty) return null;
      return ScienceChalkBlock(
        label: multiRight ? '' : '용어정리',
        body: g,
        accent: const Color(0xFF80DEEA),
      );
    }();
    final additionalBody = () {
      final text = additionalText;
      if (text == null || text.isEmpty) return null;
      return ScienceChalkBlock(
        label: multiRight ? '' : '쉬운 설명',
        body: text,
        accent: const Color(0xFF80CBC4),
        paragraphs: true,
      );
    }();

    final tabChildren = <Widget>[storyBody];
    if (glossaryBody != null) tabChildren.add(glossaryBody);
    if (additionalBody != null) tabChildren.add(additionalBody);
    if (motion != null) {
      tabChildren.add(ScienceMotionGraphPane(graph: motion));
    } else if (refAsset != null) {
      tabChildren.add(ScienceRefImage(asset: refAsset));
    }

    final pointsPane = ScienceChalkBlock(
      label: pointsLabel,
      body: page.points,
      accent: const Color(0xFFFFF59D),
      extras: [
        for (final table in page.tables) ScienceChalkTable(table: table),
      ],
    );

    final titleStyle = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w800,
      fontSize: scaledFont(context, 16),
      height: 1.25,
    );

    Widget panesRow({required Widget rightChild}) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 4, child: pointsPane),
          SizedBox(width: scaledSpacing(context, 8)),
          Expanded(flex: 6, child: rightChild),
        ],
      );
    }

    if (!multiRight) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (page.figures.isEmpty)
            Text(
              page.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: titleStyle,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) => Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      page.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
                  ),
                  SizedBox(width: scaledSpacing(context, 6)),
                  ScienceFigureButtons(
                    figures: page.figures,
                    maxWidth: constraints.maxWidth * 0.55,
                  ),
                ],
              ),
            ),
          if (page.steps.isNotEmpty) ScienceChalkSteps(steps: page.steps),
          SizedBox(height: scaledSpacing(context, 8)),
          Expanded(child: panesRow(rightChild: storyBody)),
        ],
      );
    }

    return DefaultTabController(
      length: rightTabs.length,
      initialIndex: initialTab.clamp(0, rightTabs.length - 1),
      child: Builder(
        builder: (context) {
          final tab = DefaultTabController.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) => Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        page.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                    ),
                    SizedBox(width: scaledSpacing(context, 6)),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: practiceModeTabBar(
                          context: context,
                          controller: tab,
                          isScrollable: true,
                          tabs: [
                            for (final t in rightTabs)
                              practiceModeTab(
                                context,
                                icon: t.icon,
                                label: t.label,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (page.figures.isNotEmpty) ...[
                      SizedBox(width: scaledSpacing(context, 6)),
                      ScienceFigureButtons(
                        figures: page.figures,
                        maxWidth: constraints.maxWidth * 0.4,
                      ),
                    ],
                  ],
                ),
              ),
              if (page.steps.isNotEmpty) ScienceChalkSteps(steps: page.steps),
              SizedBox(height: scaledSpacing(context, 8)),
              Expanded(
                child: panesRow(
                  rightChild: TabBarView(
                    controller: tab,
                    children: tabChildren,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

String scienceRefTabLabel(String asset) {
  return scienceAssetLooksLikeGraph(asset) ? '그래프' : '그림';
}

IconData scienceRefTabIcon(String asset) {
  return scienceAssetLooksLikeGraph(asset)
      ? Icons.show_chart_outlined
      : Icons.image_outlined;
}

bool scienceAssetLooksLikeGraph(String asset) {
  final n = asset.toLowerCase();
  return n.contains('graph') ||
      n.contains('/st_') ||
      n.contains('/vt_') ||
      n.contains('/vi_') ||
      n.contains('ohm') ||
      n.contains('energy_bars') ||
      n.contains('boyle') ||
      n.contains('charles') ||
      n.contains('_pv') ||
      n.contains('_vt');
}

class _PaneTab {
  const _PaneTab({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

class ScienceMotionGraphPane extends StatelessWidget {
  const ScienceMotionGraphPane({super.key, required this.graph});

  final ScienceMotionGraph graph;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ScienceRefImage.mat,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF8FA3C0), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: KinematicsGraph(
            kind: graph.kind == ScienceMotionGraphKind.xt
                ? KinematicsGraphKind.position
                : KinematicsGraphKind.velocity,
            acceleration: graph.acceleration,
            timeS: graph.timeS,
            maxTimeS: graph.maxTimeS,
            initialVelocity: graph.initialVelocity,
            finished: true,
          ),
        ),
      ),
    );
  }
}

class ScienceRefImage extends StatelessWidget {
  const ScienceRefImage({
    super.key,
    required this.asset,
    this.height,
  });

  final String asset;

  /// 연습 왼쪽처럼 높이를 고정할 때. 없으면 칸을 가득 채운다.
  final double? height;

  /// 흰 도해가 묻히지 않게, 그림 뒤에 깔 바탕.
  static const mat = Color(0xFF2F3A4C);

  @override
  Widget build(BuildContext context) {
    if (height != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth.isFinite && constraints.maxWidth > 1
              ? constraints.maxWidth
              : 400.0;
          return SizedBox(
            height: height,
            width: w,
            child: _frame(context, width: w, height: height!),
          );
        },
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite && constraints.maxWidth > 1
            ? constraints.maxWidth
            : 400.0;
        final h = constraints.maxHeight.isFinite && constraints.maxHeight > 1
            ? constraints.maxHeight
            : 280.0;
        return SizedBox(
          width: w,
          height: h,
          child: _frame(context, width: w, height: h),
        );
      },
    );
  }

  Widget _frame(BuildContext context, {required double width, required double height}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mat,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF8FA3C0), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset(
            asset,
            width: width.isFinite ? width : null,
            height: height,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => Center(
              child: Text(
                '그림을 불러오지 못했다.',
                style: TextStyle(
                  color: const Color(0xFFE3EAF4),
                  fontWeight: FontWeight.w700,
                  fontSize: scaledFont(context, 13),
                ),
              ),
            ),
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) return child;
              return ColoredBox(color: mat, child: child);
            },
          ),
        ),
      ),
    );
  }
}

class ScienceChalkSteps extends StatelessWidget {
  const ScienceChalkSteps({super.key, required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final gap = scaledSpacing(context, 6);
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: gap + 4,
                vertical: gap,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF00695C).withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF80CBC4).withValues(alpha: 0.7),
                ),
              ),
              child: Text(
                '${i + 1}  ${steps[i]}',
                style: TextStyle(
                  color: const Color(0xFFE0F2F1),
                  fontWeight: FontWeight.w700,
                  fontSize: scaledFont(context, 12),
                ),
              ),
            ),
            if (i < steps.length - 1)
              Icon(
                Icons.arrow_forward,
                size: scaledFont(context, 16),
                color: const Color(0xFFFFF59D).withValues(alpha: 0.85),
              ),
          ],
        ],
      ),
    );
  }
}

class ScienceChalkTable extends StatelessWidget {
  const ScienceChalkTable({super.key, required this.table});

  final ScienceTheoryTable table;

  int get _colCount {
    var n = table.headers.length;
    for (final row in table.rows) {
      if (row.length > n) n = row.length;
    }
    return n < 1 ? 1 : n;
  }

  /// [ScienceTheoryTable.columnFlex]가 있으면 그 비율, 없으면 1.
  int _flexOf(int column) {
    final flex = table.columnFlex;
    if (flex == null || column >= flex.length || flex[column] < 1) return 1;
    return flex[column];
  }

  static List<String> _paddedRow(List<String> row, int cols) {
    if (row.length >= cols) return row.sublist(0, cols);
    return [...row, for (var i = row.length; i < cols; i++) ''];
  }

  @override
  Widget build(BuildContext context) {
    final gap = scaledSpacing(context, 6);
    final colCount = _colCount;
    return Padding(
      padding: EdgeInsets.only(top: scaledSpacing(context, 10)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF0E3A3A).withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF80CBC4).withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (table.caption.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(gap + 2, gap, gap + 2, 4),
                child: Text(
                  table.caption,
                  style: TextStyle(
                    color: const Color(0xFFB2DFDB),
                    fontWeight: FontWeight.w700,
                    fontSize: scaledFont(context, 12),
                  ),
                ),
              ),
            Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.top,
              columnWidths: {
                for (var i = 0; i < colCount; i++)
                  i: FlexColumnWidth(_flexOf(i).toDouble()),
              },
              children: [
                if (table.headers.isNotEmpty)
                  TableRow(
                    decoration: BoxDecoration(
                      color: const Color(0xFF004D40).withValues(alpha: 0.65),
                    ),
                    children: [
                      for (final header in _paddedRow(table.headers, colCount))
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: gap + 2,
                            vertical: gap,
                          ),
                          child: Text(
                            header,
                            softWrap: true,
                            style: TextStyle(
                              color: const Color(0xFFFFF59D),
                              fontWeight: FontWeight.w800,
                              fontSize: scaledFont(context, 11),
                              height: 1.3,
                            ),
                          ),
                        ),
                    ],
                  ),
                for (var r = 0; r < table.rows.length; r++)
                  TableRow(
                    decoration: BoxDecoration(
                      color: r.isOdd
                          ? Colors.white.withValues(alpha: 0.04)
                          : Colors.transparent,
                    ),
                    children: [
                      for (final cell in _paddedRow(table.rows[r], colCount))
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: gap + 2,
                            vertical: gap,
                          ),
                          child: Text(
                            cell,
                            softWrap: true,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.94),
                              fontSize: scaledFont(context, 11.5),
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ScienceChalkBlock extends StatelessWidget {
  const ScienceChalkBlock({
    super.key,
    required this.label,
    required this.body,
    required this.accent,
    this.extras = const [],
    this.paragraphs = false,
    this.onMoreBelow,
    this.controller,
  });

  final String label;
  final String body;
  final Color accent;
  final List<Widget> extras;

  /// 주어지면 이 칸의 세로 스크롤에 아래로 더 읽을 내용이 남았는지 알려 준다.
  final ValueChanged<bool>? onMoreBelow;

  /// 주어지면 이 칸의 스크롤을 직접 다룬다(맨 위로 되돌리기 등).
  final ScrollController? controller;

  /// true면 본문을 빈 줄 기준 문단으로 나눠 문단 사이를 띄우고(줄 간격 넉넉히),
  /// 「· 」로 시작하는 줄은 들여 쓴 목록으로, 「…」로 시작하는 문단은 상자로 보여 준다.
  final bool paragraphs;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: EdgeInsets.all(scaledSpacing(context, 8)),
        child: _wrapReporter(SingleChildScrollView(
          controller: controller,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label.trim().isNotEmpty) ...[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w800,
                    fontSize: scaledFont(context, 11),
                  ),
                ),
                SizedBox(height: scaledSpacing(context, 4)),
              ],
              if (body.trim().isNotEmpty && paragraphs)
                ScienceParagraphs(body: body)
              else if (body.trim().isNotEmpty)
                Text(
                  body,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.94),
                    fontSize: scaledFont(context, 14),
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ...extras,
            ],
          ),
        )),
      ),
    );
  }

  Widget _wrapReporter(Widget scroll) {
    final cb = onMoreBelow;
    if (cb == null) return scroll;
    return ScienceMoreBelowReporter(onChanged: cb, child: scroll);
  }
}

/// 이야기 칸 본문. 빈 줄로 나뉜 문단마다 따로 그려 문단 사이를 띄운다.
/// - 줄이 「· 」로 시작하면 들여 쓴 목록 줄(줄이 길어져도 글자 아래로 감기지 않는다).
/// - 「…」로 시작하고 첫 줄이 」로 끝나는 문단(예: 「이걸 더 알고 싶다면」)은 상자로 보여 준다.
class ScienceParagraphs extends StatelessWidget {
  const ScienceParagraphs({super.key, required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final paras = body
        .split(RegExp(r'\n\s*\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final gap = scaledSpacing(context, 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < paras.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          _paragraph(context, paras[i]),
        ],
      ],
    );
  }

  static const _white = Colors.white;

  TextStyle _style(BuildContext context,
      {double size = 14, double alpha = 0.94}) {
    return TextStyle(
      color: _white.withValues(alpha: alpha),
      fontSize: scaledFont(context, size),
      height: 1.6,
      fontWeight: FontWeight.w500,
    );
  }

  Widget _paragraph(BuildContext context, String para) {
    final lines = para.split('\n');
    final isBox = lines.first.startsWith('「') && lines.first.endsWith('」');
    final children = _lines(context, isBox ? lines.sublist(1) : lines,
        size: isBox ? 13 : 14, alpha: isBox ? 0.86 : 0.94);
    if (!isBox) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: EdgeInsets.all(scaledSpacing(context, 8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              lines.first,
              style: _style(context, size: 13, alpha: 1).copyWith(
                fontWeight: FontWeight.w800,
                color: const Color(0xFFB2DFDB),
              ),
            ),
            SizedBox(height: scaledSpacing(context, 4)),
            ...children,
          ],
        ),
      ),
    );
  }

  /// 이어지는 일반 줄은 한 덩어리로, 「· 」 줄은 줄마다 목록 모양으로.
  List<Widget> _lines(BuildContext context, List<String> lines,
      {required double size, required double alpha}) {
    final out = <Widget>[];
    final buf = <String>[];
    void flush() {
      if (buf.isEmpty) return;
      out.add(Text(buf.join('\n'),
          style: _style(context, size: size, alpha: alpha)));
      buf.clear();
    }

    final gap = scaledSpacing(context, 4);
    for (final line in lines) {
      if (line.startsWith('· ')) {
        flush();
        if (out.isNotEmpty) out.add(SizedBox(height: gap));
        out.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: scaledFont(context, size) * 0.9,
                child:
                    Text('·', style: _style(context, size: size, alpha: alpha)),
              ),
              Expanded(
                child: Text(
                  line.substring(2),
                  style: _style(context, size: size, alpha: alpha),
                ),
              ),
            ],
          ),
        );
      } else {
        if (buf.isEmpty && out.isNotEmpty) out.add(SizedBox(height: gap));
        buf.add(line);
      }
    }
    flush();
    return out;
  }
}
