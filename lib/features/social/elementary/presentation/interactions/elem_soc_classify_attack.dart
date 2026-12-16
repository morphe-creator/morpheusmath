/// ③ 분류·매칭 타임어택 (재사용 표준 모듈).
///
/// 제한 시간 안에 카드를 알맞은 바구니(옛날/오늘날, 촌락/도시, 사회 변화 3종 등)로 분류한다.
/// - [ElemSocClassifySpec.balanceAnswers]: 바구니마다 정답 수를 고르게, 같은 바구니가 3번 이어지지 않게 뽑는다.
/// - 오답은 감점 없이 「다시 골라 봐요」만 보여 주고 다시 고르게 한다.
/// - 정답 연출(약 0.5초) 동안은 시계를 멈춘다. 모든 타이머는 `dispose()`에서 취소한다.
/// - 끝낸 시간으로 S/A/B 등급과 별(3/2/1)을 준다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_common.dart';

/// 한 판에 낼 카드를 뽑는다.
///
/// [ElemSocClassifySpec.balanceAnswers]가 켜져 있으면 바구니마다 `roundsPerPlay ~/ bins` 장씩
/// (나머지는 앞 바구니부터 1장씩) 뽑고, 같은 바구니가 3번 연속 나오지 않게 섞는다.
List<ElemSocClassifyItem> elemSocPickClassifyRounds(ElemSocClassifySpec spec, math.Random rng) {
  final n = math.min(spec.roundsPerPlay, spec.items.length);
  if (!spec.balanceAnswers) {
    final all = [...spec.items]..shuffle(rng);
    return all.take(n).toList();
  }
  final bins = spec.bins.length;
  final byBin = [for (var b = 0; b < bins; b++) [...spec.items.where((i) => i.bin == b)]..shuffle(rng)];
  final picked = <ElemSocClassifyItem>[];
  for (var b = 0; b < bins; b++) {
    final quota = n ~/ bins + (b < n % bins ? 1 : 0);
    picked.addAll(byBin[b].take(quota));
  }
  // 같은 바구니가 3번 이어지지 않게 섞기(여러 번 시도 후 탐욕 배치).
  for (var attempt = 0; attempt < 60; attempt++) {
    picked.shuffle(rng);
    if (!_hasTriple(picked)) return picked;
  }
  final pool = [...picked];
  final out = <ElemSocClassifyItem>[];
  while (pool.isNotEmpty) {
    final counts = <int, int>{};
    for (final p in pool) {
      counts[p.bin] = (counts[p.bin] ?? 0) + 1;
    }
    final order = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    var placed = false;
    for (final bin in order) {
      final blocked = out.length >= 2 && out[out.length - 1].bin == bin && out[out.length - 2].bin == bin;
      if (blocked) continue;
      final idx = pool.indexWhere((p) => p.bin == bin);
      out.add(pool.removeAt(idx));
      placed = true;
      break;
    }
    if (!placed) out.add(pool.removeAt(0));
  }
  return out;
}

bool _hasTriple(List<ElemSocClassifyItem> xs) {
  for (var i = 2; i < xs.length; i++) {
    if (xs[i].bin == xs[i - 1].bin && xs[i].bin == xs[i - 2].bin) return true;
  }
  return false;
}

enum ElemSocCaPhase { ready, playing, done, timeout }

class ElemSocClassifyAttackBoard extends StatefulWidget {
  const ElemSocClassifyAttackBoard({
    super.key,
    required this.spec,
    required this.accent,
    this.onFinished,
    this.onExit,
    this.seed,
    this.tickMs = 100,
    this.flashMs = 500,
    this.onSpeak,
  });

  final ElemSocClassifySpec spec;
  final int accent;
  final ElemSocFinished? onFinished;
  final VoidCallback? onExit;

  /// 시험용 고정 씨앗(없으면 매번 다르게 섞는다).
  final int? seed;
  final int tickMs;
  final int flashMs;
  final ElemSocSpeak? onSpeak;

  @override
  State<ElemSocClassifyAttackBoard> createState() => _ElemSocClassifyAttackBoardState();
}

class _ElemSocClassifyAttackBoardState extends State<ElemSocClassifyAttackBoard> {
  var _phase = ElemSocCaPhase.ready;
  var _items = <ElemSocClassifyItem>[];
  var _i = 0;
  var _elapsed = 0;
  var _flashing = false;
  int? _wrongBin;
  String? _lastWhy;
  Timer? _tick;
  Timer? _flash;
  var _plays = 0;

  ElemSocClassifySpec get _spec => widget.spec;


  void _say(String text, {bool narrator = false}) =>
      widget.onSpeak?.call(text, narrator: narrator);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say('${_spec.title}. ${_spec.intro}');
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _flash?.cancel();
    super.dispose();
  }

  void _start() {
    _tick?.cancel();
    _flash?.cancel();
    final rng = math.Random(widget.seed != null ? widget.seed! + _plays : DateTime.now().microsecondsSinceEpoch);
    _plays++;
    setState(() {
      _items = elemSocPickClassifyRounds(_spec, rng);
      _i = 0;
      _elapsed = 0;
      _flashing = false;
      _wrongBin = null;
      _lastWhy = null;
      _phase = ElemSocCaPhase.playing;
    });
    _tick = Timer.periodic(Duration(milliseconds: widget.tickMs), (_) {
      if (!mounted || _phase != ElemSocCaPhase.playing || _flashing) return;
      var timedOut = false;
      setState(() {
        _elapsed += widget.tickMs;
        if (_elapsed >= _spec.limitMs) {
          _elapsed = _spec.limitMs;
          _phase = ElemSocCaPhase.timeout;
          _tick?.cancel();
          timedOut = true;
        }
      });
      if (timedOut) {
        _say('시간이 다 됐어요. 괜찮아요. 카드를 한 번 봤으니 다음에는 더 빨리 분류할 수 있어요.', narrator: true);
      }
    });
  }

  void _pick(int bin) {
    if (_phase != ElemSocCaPhase.playing || _flashing) return;
    final item = _items[_i];
    if (item.bin != bin) {
      setState(() => _wrongBin = bin);
      return;
    }
    setState(() {
      _wrongBin = null;
      _flashing = true;
      _lastWhy = item.why;
    });
    _flash = Timer(Duration(milliseconds: widget.flashMs), () {
      if (!mounted) return;
      setState(() {
        _flashing = false;
        if (_i + 1 >= _items.length) {
          _phase = ElemSocCaPhase.done;
          _tick?.cancel();
          final g = _spec.gradeFor(_elapsed) ?? _spec.grades.last;
          widget.onFinished?.call(g.stars);
          _say('${(_elapsed / 1000).toStringAsFixed(1)}초 만에 모두 분류했어요! ${g.title}. ${_spec.wrapUp}', narrator: true);
        } else {
          _i++;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return StudySplit(
      left: ElemSocActBackdrop(
        slotId: _spec.slotId,
        accent: widget.accent,
        child: StudyTextPane.left(child: _stage()),
      ),
      right: StudyTextPane.right(child: StudyScrollPane(child: _panel())),
    );
  }

  Widget _stage() {
    if (_phase == ElemSocCaPhase.ready) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⏱️', style: TextStyle(fontSize: 54)),
              const SizedBox(height: 6),
              ElemSocBody('제한 시간 ${_spec.limitMs ~/ 1000}초 · ${math.min(_spec.roundsPerPlay, _spec.items.length)}장', bold: true),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) return const SizedBox.shrink();
    final item = _items[math.min(_i, _items.length - 1)];
    return Center(
      child: SingleChildScrollView(
        child: AnimatedScale(
          scale: _flashing ? 1.06 : 1,
          duration: const Duration(milliseconds: 150),
          child: ElemSocPanel(
            key: const ValueKey('elem-soc-ca-item'),
            color: _flashing ? ElemSocColors.goodBg : Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 52)),
                const SizedBox(height: 6),
                Text(item.text,
                    key: const ValueKey('elem-soc-ca-item-text'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: StudyColors.ink, height: 1.3)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel() {
    final spec = _spec;
    final children = <Widget>[ElemSocMission(title: spec.title, text: spec.intro, accent: widget.accent), const SizedBox(height: 10)];
    switch (_phase) {
      case ElemSocCaPhase.ready:
        children.addAll([
          ElemSocPanel(
            key: const ValueKey('elem-soc-ca-grade-guide'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final g in spec.grades)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: ElemSocBody('${g.letter}등급 ${g.title}: ${(g.maxMs / 1000).toStringAsFixed(0)}초 안', size: 15),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ElemSocButton(key: const ValueKey('elem-soc-ca-start'), label: '시작!', leading: '▶', accent: widget.accent, onTap: _start),
        ]);
      case ElemSocCaPhase.playing:
        final left = ((spec.limitMs - _elapsed) / 1000).ceil();
        children.addAll([
          Row(
            children: [
              Expanded(
                child: Text('남은 시간 $left초',
                    key: const ValueKey('elem-soc-ca-time'),
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: left <= 10 ? ElemSocColors.badInk : StudyColors.ink)),
              ),
              Text('${_i + 1} / ${_items.length}',
                  key: const ValueKey('elem-soc-ca-progress'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: StudyColors.inkSoft)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: 1 - _elapsed / spec.limitMs,
              minHeight: 8,
              color: ElemSocColors.fill(widget.accent),
              backgroundColor: StudyColors.line,
            ),
          ),
          const SizedBox(height: 10),
          for (var b = 0; b < spec.bins.length; b++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ElemSocButton(
                key: ValueKey('elem-soc-ca-bin-$b'),
                label: spec.bins[b],
                leading: '🧺',
                accent: widget.accent,
                filled: _wrongBin != b,
                background: _wrongBin == b ? ElemSocColors.badBg : null,
                foreground: _wrongBin == b ? ElemSocColors.badInk : null,
                minHeight: 56,
                onTap: () => _pick(b),
              ),
            ),
          if (_wrongBin != null)
            const ElemSocFeedback(
              key: ValueKey('elem-soc-ca-wrong'),
              tone: ElemSocFeedbackTone.hint,
              text: '다시 골라 봐요. 카드의 모습을 한 번 더 떠올려 봐요.',
            )
          else if (_flashing && _lastWhy != null)
            ElemSocFeedback(key: const ValueKey('elem-soc-ca-good'), tone: ElemSocFeedbackTone.good, text: _lastWhy!),
        ]);
      case ElemSocCaPhase.done:
        final g = spec.gradeFor(_elapsed) ?? spec.grades.last;
        children.add(ElemSocResultPanel(
          badge: '${g.letter}등급',
          title: '${(_elapsed / 1000).toStringAsFixed(1)}초 만에 모두 분류했어요! ${g.title}',
          message: spec.wrapUp,
          stars: g.stars,
          accent: widget.accent,
          onRetry: _start,
          onDone: widget.onExit ?? () => Navigator.of(context).maybePop(),
        ));
      case ElemSocCaPhase.timeout:
        children.addAll([
          const ElemSocFeedback(
            key: ValueKey('elem-soc-ca-timeout'),
            tone: ElemSocFeedbackTone.hint,
            title: '시간이 다 됐어요',
            text: '괜찮아요. 카드를 한 번 봤으니 다음에는 더 빨리 분류할 수 있어요.',
          ),
          const SizedBox(height: 10),
          ElemSocButton(key: const ValueKey('elem-soc-retry'), label: '다시 도전', leading: '↻', accent: widget.accent, onTap: _start),
        ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
