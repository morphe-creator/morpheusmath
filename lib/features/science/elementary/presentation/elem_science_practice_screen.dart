/// 연습 문제·단원 확인 평가.
///
/// 문제·보기를 자동으로 읽어 주고, 채점 뒤 짧은 해설을 읽어 준다.
/// 그림의 설명 표시([ElemScienceProblem.mark])는 채점 뒤에만 보여 준다.
///
/// 과목 공용 학습 템플릿([StudyShell])을 쓴다: 위 막대의 설정(⚙️)에서
/// 글씨 크기·음향을 조절하고, 보기 칸은 아래 내용이 있으면 ▼로 알려 준다.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_session.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';

class ElemSciencePracticeScreen extends ConsumerStatefulWidget {
  const ElemSciencePracticeScreen({
    super.key,
    required this.unit,
    required this.tree,
    this.isCheck = false,
    this.wrongNoteSubject,
    this.random,
    this.onFinished,
    this.layout = StudyTemplateLayout.lowerGrades,
  });

  final ElemScienceUnit unit;

  /// 공용 학습 템플릿 배치. 초1·초2는 저학년 배치, 초3부터는
  /// `StudyTemplateLayout.forGrade(grade)`를 넘긴다.
  final StudyTemplateLayout layout;
  final ElemScienceTree tree;
  final bool isCheck;
  final String? wrongNoteSubject;
  final Random? random;

  /// 끝났을 때 별 개수(0~3)를 넘긴다.
  final ValueChanged<int>? onFinished;

  @override
  ConsumerState<ElemSciencePracticeScreen> createState() => _ElemSciencePracticeScreenState();
}

class _ElemSciencePracticeScreenState extends ConsumerState<ElemSciencePracticeScreen> with ElemSciSpeech {
  late List<ElemScienceProblem> _problems;
  var _index = 0;
  int? _picked;
  var _correct = 0;
  var _combo = 0;
  var _sparkle = 0;
  var _done = false;
  var _reported = false;
  final _answerScroll = ScrollController();
  final _wrongFigure = GlobalKey();

  ElemScienceProblem get _p => _problems[_index];
  Color get _accent => Color(widget.unit.accent);
  bool get _answered => _picked != null;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _problems = ElemScienceSession.build(widget.tree, random: widget.random);
    _index = 0;
    _picked = null;
    _correct = 0;
    _combo = 0;
    _done = false;
    _reported = false;
    sayAfterFrame(_promptSpeech(_p));
  }

  @override
  void dispose() {
    _answerScroll.dispose();
    disposeSpeech();
    super.dispose();
  }

  Future<void> _saveWrong(ElemScienceProblem p) async {
    final subject = widget.wrongNoteSubject!;
    final unit = widget.unit;
    try {
      final material = p.art == null && !_hasReviewedWebp(p) ? null : await studyWrongMaterial(_wrongFigure);
      final store = await StudyWrongNoteStore.open();
      await store.wrong(subject, {
        'id': '${unit.id}|${p.id}', 'unit': unit.title,
        'prompt': [p.prompt, if (p.item case final item?) item].join('\n'),
        'options': p.choices, 'answer': p.answer, 'explanation': p.explain,
        'needsMaterial': p.art != null, 'material': material,
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
      );
    }
  }

  String _promptSpeech(ElemScienceProblem p) {
    final n = _index + 1;
    switch (p.kind) {
      case ElemSciKind.ox:
        return '$n번 문제. ${p.prompt} 맞으면 오, 틀리면 엑스를 골라요.';
      case ElemSciKind.sort:
        return '$n번 문제. ${p.prompt} ${p.choices[0]}, 아니면 ${p.choices[1]}.';
      case ElemSciKind.choice:
        final opts = [for (var i = 0; i < p.choices.length; i++) '${i + 1}번, ${p.choices[i]}.'].join(' ');
        return '$n번 문제. ${p.prompt} $opts';
    }
  }

  void _pick(int i) {
    if (_answered || _done) return;
    final ok = i == _p.answer;
    if (!ok && widget.wrongNoteSubject != null) unawaited(_saveWrong(_p));
    stopSpeech();
    setState(() {
      _picked = i;
      if (ok) {
        _correct++;
        _combo++;
        _sparkle++;
      } else {
        _combo = 0;
      }
    });
    // 해설 카드가 보기 아래에 새로 생기면 오른쪽 칸을 끝까지 내려 바로 보이게 한다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_answerScroll.hasClients) return;
      final end = _answerScroll.position.maxScrollExtent;
      if (end > _answerScroll.offset + 1) {
        unawaited(_answerScroll.animateTo(end, duration: const Duration(milliseconds: 300), curve: Curves.easeOut));
      }
    });
    final answerText = _p.isOx ? (_p.oxTrue! ? '오' : '엑스') : _p.correctText;
    final head = ok ? elemSciPraise(_index + _correct) : '아쉬워요. 정답은 $answerText 이에요.';
    unawaited(say('$head ${_p.explain}', voice: ElemSciVoice.narrator));
  }

  void _next() {
    stopSpeech();
    if (_index + 1 >= _problems.length) {
      setState(() => _done = true);
      final stars = ElemScienceSession.starsFor(_correct, _problems.length);
      if (!_reported) {
        _reported = true;
        widget.onFinished?.call(stars);
      }
      sayAfterFrame('다 풀었어요! ${_problems.length}문제 중에 $_correct문제를 맞혔어요.', voice: ElemSciVoice.narrator);
      return;
    }
    setState(() {
      _index++;
      _picked = null;
    });
    sayAfterFrame(_promptSpeech(_p));
  }

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    return StudyShell(
      layout: widget.layout,
      background: ElemSciColors.paper,
      title: widget.isCheck ? '${widget.unit.number}단원 확인 평가' : widget.tree.title,
      subtitle: widget.unit.title,
      accent: _accent,
      // 과학 크롬의 고대비 단추 규칙(elemSciButtonFill/elemSciOnFill)을 그대로 쓴다.
      replayFill: elemSciButtonFill(_accent),
      backKey: const ValueKey('elem-sci-back'),
      replayKey: const ValueKey('elem-sci-replay'),
      onReplay: _done
          ? null
          : () => unawaited(
                say(
                  _answered ? _p.explain : _promptSpeech(_p),
                  force: true,
                  voice: _answered ? ElemSciVoice.narrator : ElemSciVoice.guide,
                ),
              ),
      header: _done ? null : _progress(),
      body: _done ? _result() : _question(),
    );
  }

  Widget _progress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          Text(
            '${_index + 1} / ${_problems.length}',
            key: const ValueKey('elem-sci-practice-count'),
            style: TextStyle(color: _accent, fontWeight: FontWeight.w900, fontSize: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_index + (_answered ? 1 : 0)) / _problems.length,
                minHeight: 12,
                color: _accent,
                backgroundColor: const Color(0xFFEDE7DC),
              ),
            ),
          ),
          if (_combo >= 2) ...[
            const SizedBox(width: 10),
            ElemSciPop(
              key: ValueKey('combo-$_combo'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFE0B2), borderRadius: BorderRadius.circular(12)),
                child: Text('🔥 $_combo연속 정답!', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFBF360C))),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _kindLabel(ElemScienceProblem p) {
    switch (p.kind) {
      case ElemSciKind.ox:
        return '⭕❌ O/X';
      case ElemSciKind.sort:
        return '🧺 나누기';
      case ElemSciKind.choice:
        return '🔎 고르기';
    }
  }

  /// 가로 화면: 왼쪽 = 번호·유형 배지 + 발문 + 그림/상황 카드,
  /// 오른쪽 = 보기 + 해설 카드 + 다음(결과) 단추.
  Widget _question() {
    final p = _p;
    final ok = _picked == p.answer;
    final art = _hasReviewedWebp(p)
        ? _reviewedProblemArt(p)
        : p.art != null
        ? RepaintBoundary(key: _wrongFigure, child: ElemSciArtView(key: ValueKey('art-${p.id}'), art: p.art!, mark: _answered ? p.mark : null))
        : _itemCard(p);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
          child: StudySplit(
            key: ValueKey('q-${p.id}'),
            left: _questionSide(p, art),
            right: _answerSide(p, ok),
          ),
        ),
        Positioned.fill(child: ElemSciSparkle(trigger: _sparkle)),
      ],
    );
  }

  Widget _questionSide(ElemScienceProblem p, Widget art) {
    return LayoutBuilder(
      builder: (context, c) {
        // 설정에서 글씨를 키우면 발문이 길어지므로, 그림을 고정 높이로 두고 칸 전체를 스크롤한다.
        final enlarged = StudyTextPane.scaleOf(context, StudyTextSide.left) > 1.0 + 1e-9;
        final head = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ElemSciBadge(key: const ValueKey('elem-sci-q-number'), label: '${_index + 1}번', color: _accent),
                const SizedBox(width: 8),
                ElemSciBadge(key: const ValueKey('elem-sci-q-kind'), label: _kindLabel(p), color: ElemSciColors.inkSoft),
              ],
            ),
            const SizedBox(height: 10),
            StudyTextPane.left(
              child: Text(
                p.prompt,
                key: const ValueKey('elem-sci-prompt'),
                style: const TextStyle(color: ElemSciColors.ink, fontSize: 24, height: 1.4, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
        // 칸이 너무 낮으면(작은 화면) 그림을 고정 높이로 두고 왼쪽 칸 전체를 스크롤한다.
        if (c.maxHeight < 380 || enlarged) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [head, SizedBox(height: 220, child: art)],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [head, Expanded(child: art)],
        );
      },
    );
  }

  Widget _answerSide(ElemScienceProblem p, bool ok) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            // 설정의 글씨 크기는 보기·해설 칸에 적용한다.
            builder: (context, c) => StudyTextPane.right(
              child: StudyScrollPane(
                controller: _answerScroll,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: max(0.0, c.maxHeight - 18)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _choices(p),
                      if (_answered) ...[
                        const SizedBox(height: 12),
                        _feedback(p, ok),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_answered) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: ElemSciBigButton(
              key: const ValueKey('elem-sci-next'),
              label: _index + 1 >= _problems.length ? '결과 보기' : '다음 문제',
              icon: Icons.arrow_forward_rounded,
              color: _accent,
              onPressed: _next,
            ),
          ),
        ],
      ],
    );
  }

  // Only an exact reviewed problem slot may replace a scene. Keep items with
  // classification labels on their existing path until their labels are verified.
  bool _hasReviewedWebp(ElemScienceProblem p) =>
      p.item == null && elemSciWebpFor(p.id) != null;

  Widget _reviewedProblemArt(ElemScienceProblem p) {
    final mark = _answered ? p.mark : null;
    final fallback = p.art != null
        ? ElemSciArtView(art: p.art!)
        : _itemCard(p);
    return RepaintBoundary(
      key: _wrongFigure,
      child: ElemSciWebpOr(
        key: ValueKey('art-${p.id}'),
        slotId: p.id,
        fit: BoxFit.contain,
        blurBackground: false,
        fallback: fallback,
        overlay: mark == null ? null : Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Container(
              key: const ValueKey('elem-sci-art-mark'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF59D),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF9A825), width: 2),
              ),
              child: Text('💡 $mark', style: const TextStyle(
                color: Color(0xFF4E342E), fontWeight: FontWeight.w900, fontSize: 16)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemCard(ElemScienceProblem p) {
    final item = p.item;
    final emoji = item == null ? widget.unit.emoji : item.split(' ').first;
    final name = item?.substring(item.indexOf(' ') + 1);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_accent.withValues(alpha: 0.10), _accent.withValues(alpha: 0.22)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      alignment: Alignment.center,
      child: ElemSciPop(
        key: ValueKey('item-${p.id}'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElemSciEmoji(emoji, size: 96),
            if (name != null)
              Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
          ],
        ),
      ),
    );
  }

  Widget _choices(ElemScienceProblem p) {
    if (p.isOx) {
      return Row(
        children: [
          for (var i = 0; i < 2; i++) ...[
            if (i == 1) const SizedBox(width: 14),
            Expanded(child: _choiceTile(p, i, big: true)),
          ],
        ],
      );
    }
    if (p.kind == ElemSciKind.sort) {
      return Row(
        children: [
          for (var i = 0; i < p.choices.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: _choiceTile(p, i, basket: true)),
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < p.choices.length; i++)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: _choiceTile(p, i)),
      ],
    );
  }

  Widget _choiceTile(ElemScienceProblem p, int i, {bool big = false, bool basket = false}) {
    final isAnswer = i == p.answer;
    final isPicked = i == _picked;
    Color fill = Colors.white;
    Color border = const Color(0xFFE0D7C6);
    if (_answered && isAnswer) {
      fill = ElemSciColors.goodFill;
      border = ElemSciColors.good;
    } else if (_answered && isPicked) {
      fill = ElemSciColors.softFill;
      border = ElemSciColors.soft;
    }
    final label = p.choices[i];
    Widget content;
    if (big) {
      content = Text(
        label == 'O' ? '⭕' : '❌',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 54, height: 1.2),
      );
    } else if (basket) {
      content = Column(
        children: [
          const Text('🧺', style: TextStyle(fontSize: 40)),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ElemSciColors.ink)),
        ],
      );
    } else {
      content = Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _accent.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Text('${i + 1}', style: TextStyle(color: _accent, fontWeight: FontWeight.w900, fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ElemSciColors.ink)),
          ),
          if (_answered && isAnswer) const Icon(Icons.check_circle_rounded, color: ElemSciColors.good, size: 28),
        ],
      );
    }
    return AnimatedScale(
      scale: _answered && isAnswer ? 1.04 : 1.0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          key: ValueKey('elem-sci-choice-$i'),
          borderRadius: BorderRadius.circular(20),
          onTap: _answered ? null : () => _pick(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border, width: 3),
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _feedback(ElemScienceProblem p, bool ok) {
    return ElemSciPop(
      key: ValueKey('fb-${p.id}'),
      child: Container(
        key: const ValueKey('elem-sci-feedback'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: ok ? ElemSciColors.goodFill : ElemSciColors.softFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ok ? ElemSciColors.good : ElemSciColors.soft, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ok ? '🎉 ${elemSciPraise(_index + _correct)}' : '🤗 아쉬워요! 정답을 같이 볼까요?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ok ? ElemSciColors.good : ElemSciColors.soft),
            ),
            const SizedBox(height: 6),
            Text(
              p.explain,
              key: const ValueKey('elem-sci-explain'),
              style: const TextStyle(fontSize: 19, height: 1.4, fontWeight: FontWeight.w700, color: ElemSciColors.ink),
            ),
          ],
        ),
      ),
    );
  }

  /// 결과: 왼쪽 = 별 도장·점수, 오른쪽 = 칭찬 한마디 + 다시 풀기/단원으로 돌아가기.
  Widget _result() {
    final stars = ElemScienceSession.starsFor(_correct, _problems.length);
    final left = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_accent.withValues(alpha: 0.10), _accent.withValues(alpha: 0.22)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          key: const ValueKey('elem-sci-practice-result'),
          mainAxisSize: MainAxisSize.min,
          children: [
            ElemSciStarStamp(stars: stars, size: 76),
            const SizedBox(height: 14),
            Text(
              '${_problems.length}문제 중 $_correct문제 맞혔어요!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ElemSciColors.ink),
            ),
          ],
        ),
      ),
    );
    final right = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              stars >= 3 ? '와, 최고의 꼬마 과학자예요!' : '잘했어요! 한 번 더 하면 별을 더 모을 수 있어요.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ElemSciColors.inkSoft, height: 1.4),
            ),
            const SizedBox(height: 22),
            ElemSciBigButton(
              key: const ValueKey('elem-sci-retry'),
              label: '다시 풀기',
              icon: Icons.refresh_rounded,
              color: const Color(0xFF8D8A94),
              onPressed: () => setState(_start),
            ),
            const SizedBox(height: 12),
            ElemSciBigButton(
              key: const ValueKey('elem-sci-done'),
              label: '단원으로 돌아가기',
              icon: Icons.check_rounded,
              color: _accent,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: StudySplit(left: left, right: right),
    );
  }
}
