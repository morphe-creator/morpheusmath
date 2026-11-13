import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 주제마다 왼쪽 요점 · 오른쪽 설명. 이전·다음은 주제 제목 오른쪽에 둔다.
class SocialTopicNotes extends StatefulWidget {
  const SocialTopicNotes({
    super.key,
    this.fontScale = socialNotesFontScaleDefault,
    required this.unit,
    required this.practiceOpen,
    required this.onConcept,
    required this.onPractice,
  });

  /// 화면 위 오른쪽 글자 버튼이 정한 배율. 개념 정리 화면이 들고 있다.
  final double fontScale;
  final SocialIntegratedUnit unit;
  final bool practiceOpen;
  final VoidCallback? onConcept;
  final VoidCallback? onPractice;

  @override
  State<SocialTopicNotes> createState() => _SocialTopicNotesState();
}

class _SocialTopicNotesState extends State<SocialTopicNotes> {
  final _pageController = PageController();
  var _index = 0;

  double get _fontScale => widget.fontScale;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_TopicPage> get _pages {
    final unit = widget.unit;
    final pages = [
      for (final section in unit.sections)
        _TopicPage(
          title: section.title,
          leftLabel: '요점',
          left: section.points.trim(),
          rightLabel: '설명',
          right: section.body.trim(),
        ),
    ];
    final summary = unit.oneLineSummary.trim();
    final trap = unit.examTrap.trim();
    if (summary.isNotEmpty ||
        unit.thinkingSteps.isNotEmpty ||
        trap.isNotEmpty) {
      pages.add(
        _TopicPage(
          title: '마무리',
          leftLabel: '한 줄 정리',
          left: summary,
          rightLabel: unit.thinkingSteps.isNotEmpty ? '판단 순서' : '시험 함정',
          right: '',
          steps: unit.thinkingSteps,
          trap: trap,
        ),
      );
    }
    return pages;
  }

  void _go(int index) {
    final next = index.clamp(0, _pages.length - 1);
    if (next == _index || !_pageController.hasClients) return;
    setState(() => _index = next);
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    final index = _index.clamp(0, pages.length - 1);
    final page = pages[index];
    final last = index == pages.length - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final titleText = Text(
                page.title,
                key: const ValueKey('social-notes-topic'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: SocialStudyChrome.ink,
                  fontSize: 18 * _fontScale,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                ),
              );
              final controls = <Widget>[
                TextButton(
                  key: const ValueKey('social-notes-prev'),
                  onPressed: index > 0 ? () => _go(index - 1) : null,
                  style: _navButtonStyle,
                  child: const Text('이전'),
                ),
                Text(
                  '${index + 1} / ${pages.length}',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                TextButton(
                  key: const ValueKey('social-notes-next'),
                  onPressed: last ? null : () => _go(index + 1),
                  style: _navButtonStyle,
                  child: const Text('다음'),
                ),
              ];
              if (constraints.maxWidth < 380) {
                // 좁은 화면: 주제 제목을 위 줄에 두고 버튼을 아래 줄에 모은다.
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    titleText,
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: controls,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: titleText),
                  const SizedBox(width: 8),
                  ...controls,
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: pages.length,
              onPageChanged: (next) {
                if (next == _index) return;
                setState(() => _index = next);
              },
              itemBuilder: (context, pageIndex) {
                return _ReadingPage(
                  page: pages[pageIndex],
                  current: pageIndex == index,
                  fontScale: _fontScale,
                );
              },
            ),
          ),
          if (last && widget.onConcept != null) ...[
            const SizedBox(height: 10),
            FilledButton(
              key: const ValueKey('social-notes-concept'),
              onPressed: widget.onConcept,
              style: FilledButton.styleFrom(
                backgroundColor: SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                '개념문제',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (widget.practiceOpen && widget.onPractice != null) ...[
              const SizedBox(height: 8),
              FilledButton(
                key: const ValueKey('social-notes-practice'),
                onPressed: widget.onPractice,
                style: FilledButton.styleFrom(
                  backgroundColor: SocialStudyChrome.peace,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  '연습문제',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

const socialNotesFontScaleMin = 0.85;
const socialNotesFontScaleMax = 1.6;
const socialNotesFontScaleDefault = 1.0;
const socialNotesFontScaleStep = 0.1;
const _bodyFontBase = 15.0;

/// 개념 정리 글자 +/- 버튼. 화면 위 오른쪽에 둔다.
class SocialFontSizeButtons extends StatelessWidget {
  const SocialFontSizeButtons({
    super.key,
    required this.scale,
    required this.onDecrease,
    required this.onIncrease,
  });

  final double scale;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final percent = (scale * 100).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const ValueKey('social-notes-font-down'),
          tooltip: '글자 축소 $percent%',
          onPressed: onDecrease,
          icon: const Icon(Icons.remove, size: 18),
          color: SocialStudyChrome.ink,
          disabledColor: SocialStudyChrome.inkSoft,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: const Size(28, 28),
          ),
        ),
        IconButton(
          key: const ValueKey('social-notes-font-up'),
          tooltip: '글자 확대 $percent%',
          onPressed: onIncrease,
          icon: const Icon(Icons.add, size: 18),
          color: SocialStudyChrome.ink,
          disabledColor: SocialStudyChrome.inkSoft,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: const Size(28, 28),
          ),
        ),
      ],
    );
  }
}

final _navButtonStyle = ButtonStyle(
  visualDensity: VisualDensity.compact,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  minimumSize: WidgetStatePropertyAll(Size(40, 32)),
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6)),
  foregroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) {
      return SocialStudyChrome.inkSoft;
    }
    return SocialStudyChrome.ink;
  }),
  textStyle: WidgetStatePropertyAll(
    TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
  ),
);

class _TopicPage {
  const _TopicPage({
    required this.title,
    required this.leftLabel,
    required this.left,
    required this.rightLabel,
    required this.right,
    this.steps = const [],
    this.trap = '',
  });

  final String title;
  final String leftLabel;
  final String left;
  final String rightLabel;
  final String right;
  final List<String> steps;
  final String trap;
}

class _ReadingPage extends StatefulWidget {
  const _ReadingPage({
    required this.page,
    required this.current,
    required this.fontScale,
  });

  final _TopicPage page;
  final bool current;
  final double fontScale;

  @override
  State<_ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<_ReadingPage> {
  final _left = ScrollController(keepScrollOffset: false);
  final _right = ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    if (widget.current) _scheduleTop();
  }

  @override
  void didUpdateWidget(covariant _ReadingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.current && !oldWidget.current) _scheduleTop();
  }

  void _scheduleTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.current) return;
      for (final controller in [_left, _right]) {
        if (controller.hasClients && controller.offset > 0) {
          controller.jumpTo(0);
        }
      }
    });
  }

  @override
  void dispose() {
    _left.dispose();
    _right.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.page;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: _Pane(
            key: const ValueKey('social-notes-points'),
            label: shown.leftLabel,
            labelColor: SocialStudyChrome.seal,
            body: shown.left,
            fontScale: widget.fontScale,
            controller: _left,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: _Pane(
            key: const ValueKey('social-notes-story'),
            label: shown.rightLabel,
            labelColor: SocialStudyChrome.seal,
            body: shown.right,
            steps: shown.steps,
            trap: shown.trap,
            fontScale: widget.fontScale,
            controller: _right,
          ),
        ),
      ],
    );
  }
}

class _Pane extends StatelessWidget {
  const _Pane({
    super.key,
    required this.label,
    required this.labelColor,
    required this.body,
    required this.fontScale,
    this.controller,
    this.steps = const [],
    this.trap = '',
  });

  final String label;
  final Color labelColor;
  final String body;
  final double fontScale;
  final ScrollController? controller;
  final List<String> steps;
  final String trap;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = TextStyle(
      color: SocialStudyChrome.ink,
      height: 1.5,
      fontSize: _bodyFontBase * fontScale,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (body.isNotEmpty) Text(body, style: bodyStyle),
        if (steps.isNotEmpty) ...[
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 && body.isEmpty ? 0 : 6),
              child: Text('${i + 1}. ${steps[i]}', style: bodyStyle),
            ),
        ],
        if (trap.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            '시험 함정',
            style: TextStyle(
              color: SocialStudyChrome.justice,
              fontWeight: FontWeight.w900,
              height: 1.35,
              fontSize: 13 * fontScale,
            ),
          ),
          const SizedBox(height: 6),
          Text(trap, style: bodyStyle),
        ],
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SocialStudyChrome.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontWeight: FontWeight.w900,
                fontSize: 13 * fontScale,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                controller: controller,
                child: content,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
