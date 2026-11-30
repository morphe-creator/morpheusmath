/// 연산 연습 화면: 단원의 기초 연산만 빠르게 되풀이한다.
///
/// 디자인은 초등 학습소 종이 틀([ElemPageScaffold])을 그대로 쓴다.
/// 맞히면 바로 다음 문제로 넘어가고(정수 답은 마지막 자리를 치는 순간 자동 확인),
/// 틀리면 정답을 잠깐 보여 준 뒤 넘어간다. 문제마다 시간을 재서
/// 평균 시간과 분당 맞힌 개수를 보여 주고, 최고 기록은 `elem_course_v1:drill:<id>` 에 남긴다.
/// 통과·별·총괄평가 잠금에는 영향을 주지 않는다.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_drill_source.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

class ElemDrillScreen extends ConsumerStatefulWidget {
  const ElemDrillScreen({
    super.key,
    required this.recordId,
    required this.title,
    required this.levelIds,
    this.store,
    this.enableSound = true,
    this.questionCount,
    this.random,
    this.wrongPause = const Duration(milliseconds: 900),
    this.presetProblems,
  });

  /// 최고 기록 저장 id(소단원 트리 id 또는 대단원 id).
  final String recordId;
  final String title;

  /// 기존 연산학습소 레벨 id들.
  final List<String> levelIds;
  final ElemProgressStore? store;
  final bool enableSound;

  /// 한 회 문항 수(10·20·30). 없으면 저장된 값, 그것도 없으면 10.
  final int? questionCount;
  final Random? random;

  /// 틀렸을 때 정답을 보여 주는 시간.
  final Duration wrongPause;

  /// 테스트용: 주면 생성기 대신 이 문항을 그대로 쓴다.
  final List<ElemProblem>? presetProblems;

  @override
  ConsumerState<ElemDrillScreen> createState() => _ElemDrillScreenState();
}

class _ElemDrillScreenState extends ConsumerState<ElemDrillScreen> {
  late final Random _random = widget.random ?? Random();
  ElemProgressStore? _store;
  late List<ElemProblem> _problems;
  var _index = 0;
  var _input = '';
  var _showingWrong = false;
  final List<bool> _results = [];
  final List<double> _times = [];
  final List<(ElemProblem, String)> _wrongs = [];
  final Stopwatch _watch = Stopwatch();
  Timer? _pause;
  var _finished = false;
  ElemDrillRecord? _previous;
  var _newBest = false;
  late int _count;

  ElemProblem get _problem => _problems[_index];

  @override
  void initState() {
    super.initState();
    _store = widget.store;
    _count = widget.questionCount ?? _store?.questionCount ?? 10;
    if (_store == null) {
      ElemProgressStore.open().then((s) {
        if (mounted) _store = s;
      });
    }
    _start();
  }

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  void _start() {
    _problems = widget.presetProblems ?? ElemDrillSource.build(widget.levelIds, _random, _count);
    _index = 0;
    _input = '';
    _showingWrong = false;
    _results.clear();
    _times.clear();
    _wrongs.clear();
    _finished = false;
    _newBest = false;
    _previous = _store?.drill(widget.recordId);
    _watch
      ..reset()
      ..start();
  }

  void _sound(bool ok) {
    if (!widget.enableSound) return;
    try {
      if (!ref.read(soundEffectsEnabledProvider)) return;
      final s = ref.read(quizSoundServiceProvider);
      unawaited(ok ? s.playCorrect() : s.playWrong());
    } catch (_) {
      // 효과음이 없어도 연습은 이어간다.
    }
  }

  void _submit(String value) {
    if (_showingWrong || value.isEmpty || _finished) return;
    _watch.stop();
    final ok = _problem.isCorrect(value);
    _results.add(ok);
    _times.add(_watch.elapsedMilliseconds / 1000);
    _sound(ok);
    if (ok) {
      _next();
      return;
    }
    _wrongs.add((_problem, value));
    setState(() => _showingWrong = true);
    _pause = Timer(widget.wrongPause, _next);
  }

  void _next() {
    _pause?.cancel();
    if (!mounted) return;
    if (_index >= _problems.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _index += 1;
      _input = '';
      _showingWrong = false;
    });
    _watch
      ..reset()
      ..start();
  }

  int get _correct => _results.where((v) => v).length;
  double get _total => _times.fold(0.0, (a, b) => a + b);
  double get _avg => _times.isEmpty ? 0 : _total / _times.length;

  void _finish() {
    final run = ElemDrillRecord(
      count: _results.length,
      correct: _correct,
      averageSeconds: _avg,
      totalSeconds: _total,
    );
    setState(() {
      _finished = true;
      _showingWrong = false;
      _newBest = run.isBetterThan(_previous);
    });
    unawaited(_store?.saveDrill(widget.recordId, run));
  }

  void _tapKey(String k) {
    if (_showingWrong) return;
    final p = _problem;
    final next = elemTypeKey(_input, k);
    setState(() => _input = next);
    // 정수 답은 마지막 자리를 치는 순간 맞으면 바로 넘어간다.
    if (p.extraKeys.isEmpty && next == p.answer) _submit(next);
  }

  @override
  Widget build(BuildContext context) {
    final title = '연산 연습 · ${widget.title}';
    if (_problems.isEmpty) {
      return ElemPageScaffold(
        title: title,
        body: const Center(
          child: Text('이 단원은 연산 연습 문제가 아직 없어요.', style: TextStyle(color: EyChrome.ink, fontSize: 20)),
        ),
      );
    }
    if (_finished) {
      return ElemPageScaffold(
        title: title,
        right: '결과',
        body: _resultBody(),
        bottom: _resultButtons(),
      );
    }
    return ElemPageScaffold(
      title: title,
      right: '${_index + 1} / ${_problems.length}',
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 60, child: _questionCard()),
          const SizedBox(width: 10),
          Expanded(flex: 40, child: _speedPanel()),
        ],
      ),
      bottom: _keypad(),
    );
  }

  Widget _questionCard() {
    final p = _problem;
    return EyPaperCard(
      key: ValueKey('elem-drill-question-$_index'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElemPaneLabel('연산 연습'),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                p.prompt,
                key: const ValueKey('elem-drill-prompt'),
                style: const TextStyle(color: EyChrome.ink, fontSize: 34, height: 1.35, fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('elem-drill-answer-box'),
            constraints: const BoxConstraints(minWidth: 140),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: BoxDecoration(
              color: _showingWrong ? EyChrome.choiceWrong : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _showingWrong ? EyChrome.wrongInk : EyChrome.seal, width: 2.5),
            ),
            child: Text(
              _showingWrong ? '정답 ${p.answer}' : (_input.isEmpty ? '?' : _input),
              key: const ValueKey('elem-drill-answer-text'),
              style: TextStyle(
                color: _showingWrong ? EyChrome.wrongInk : EyChrome.ink,
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _speedPanel() {
    final best = _previous;
    return EyPaperCard(
      key: const ValueKey('elem-drill-speed'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ElemPaneLabel('속도'),
          const SizedBox(height: 10),
          _stat('맞힌 문제', '$_correct / ${_results.length}'),
          _stat('한 문제 평균', _results.isEmpty ? '-' : '${_avg.toStringAsFixed(1)}초'),
          const Divider(color: EyChrome.line),
          Text(
            best == null
                ? '첫 기록을 만들어 봐요.'
                : '최고 기록: ${best.correct}/${best.count}개 · 평균 ${best.averageSeconds.toStringAsFixed(1)}초',
            key: const ValueKey('elem-drill-best'),
            style: const TextStyle(color: EyChrome.inkSoft, fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(color: EyChrome.inkSoft, fontSize: 17, fontWeight: FontWeight.w700))),
            Text(value, style: const TextStyle(color: EyChrome.ink, fontSize: 24, fontWeight: FontWeight.w900)),
          ],
        ),
      );

  Widget _keypad() {
    final p = _problem;
    final keys = [for (var d = 1; d <= 10; d++) '${d % 10}', ...p.extraKeys];
    return Row(
      children: [
        for (final (i, k) in keys.indexed) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: OutlinedButton(
              key: ValueKey('elem-key-${k == '.' ? 'dot' : k == '/' ? 'slash' : k}'),
              style: elemOutlined().copyWith(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: const WidgetStatePropertyAll(Size(40, 50)),
              ),
              onPressed: _showingWrong || _input.length >= p.inputLimit ? null : () => _tapKey(k),
              child: Text(k, style: const TextStyle(fontSize: 22)),
            ),
          ),
        ],
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey('elem-key-del'),
          style: elemOutlined().copyWith(minimumSize: const WidgetStatePropertyAll(Size(64, 50))),
          onPressed: _showingWrong || _input.isEmpty
              ? null
              : () => setState(() => _input = _input.substring(0, _input.length - 1)),
          child: const Text('지우기'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('elem-key-ok'),
          style: elemFilled().copyWith(minimumSize: const WidgetStatePropertyAll(Size(72, 50))),
          onPressed: _showingWrong || _input.isEmpty ? null : () => _submit(_input),
          child: const Text('확인'),
        ),
      ],
    );
  }

  Widget _resultBody() {
    final total = _total;
    final perMin = total <= 0 ? 0.0 : _correct * 60 / total;
    return Center(
      child: SingleChildScrollView(
        child: EyPaperCard(
          key: const ValueKey('elem-drill-result'),
          padding: const EdgeInsets.fromLTRB(28, 18, 28, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${_results.length}문제 중 $_correct개 맞았어요',
                style: const TextStyle(color: EyChrome.ink, fontSize: 26, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                '한 문제 평균 ${_avg.toStringAsFixed(1)}초 · 모두 ${total.toStringAsFixed(1)}초',
                key: const ValueKey('elem-drill-time'),
                style: const TextStyle(color: EyChrome.ink, fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                '1분에 ${perMin.toStringAsFixed(1)}문제 속도예요',
                key: const ValueKey('elem-drill-speed-result'),
                style: const TextStyle(color: EyChrome.inkSoft, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                _newBest ? '새 최고 기록이에요!' : '최고 기록: ${_previous == null ? '-' : '${_previous!.correct}/${_previous!.count}개 · 평균 ${_previous!.averageSeconds.toStringAsFixed(1)}초'}',
                key: ValueKey(_newBest ? 'elem-drill-newbest' : 'elem-drill-nobest'),
                style: TextStyle(
                  color: _newBest ? EyChrome.correctInk : EyChrome.inkSoft,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (_wrongs.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final (p, mine) in _wrongs.take(4))
                  Text(
                    '${p.prompt}  정답 ${p.answer}  (내 답 $mine)',
                    style: const TextStyle(color: EyChrome.wrongInk, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
              ],
              const SizedBox(height: 12),
              ElemCountPicker(
                label: '다음 회 문제 수',
                value: _count,
                onChanged: (n) {
                  setState(() => _count = n);
                  _store?.setQuestionCount(n);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultButtons() => Row(
        children: [
          const Spacer(),
          OutlinedButton(
            key: const ValueKey('elem-drill-close'),
            style: elemOutlined(),
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('닫기'),
          ),
          const SizedBox(width: 10),
          FilledButton(
            key: const ValueKey('elem-drill-again'),
            style: elemFilled(),
            onPressed: () => setState(_start),
            child: const Text('다시 하기'),
          ),
        ],
      );
}