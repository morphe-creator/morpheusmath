import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_speaking_items.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speech_input.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';

class WordSpeakingTestScreen extends StatefulWidget {
  const WordSpeakingTestScreen({
    super.key,
    required this.themeIds,
    required this.count,
    this.sourceWords,
    this.speechInput,
  });

  final List<String> themeIds;
  final int count;
  final List<WordEntry>? sourceWords;
  final WordSpeechInput? speechInput;

  @override
  State<WordSpeakingTestScreen> createState() => _WordSpeakingTestScreenState();
}

class _WordSpeakingTestScreenState extends State<WordSpeakingTestScreen>
    with WidgetsBindingObserver {
  late final WordSpeechInput _speech =
      widget.speechInput ?? DeviceWordSpeechInput();
  List<WordEntry>? _items;
  bool _loadFailed = false;
  bool _working = false;
  bool _readyToStop = false;
  bool _final = false;
  bool? _verdict;
  int _index = 0, _correct = 0, _skipped = 0, _generation = 0;
  bool _armErrors = false;
  String _heard = '';
  String? _notice;
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final words =
          widget.sourceWords ??
          [
            for (final id in widget.themeIds.toSet())
              ...(await wordRepository.themeById(id))?.words ??
                  const <WordEntry>[],
          ];
      if (mounted)
        setState(() {
          _items = buildWordSpeakingItems(words, widget.count);
          _loadFailed = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  bool _active(int generation) => mounted && _generation == generation;

  void _failure(int generation, String message) {
    if (!_active(generation) || !_working) return;
    _timeout?.cancel();
    _generation++;
    _armErrors = false;
    setState(() {
      _working = false;
      _readyToStop = false;
      _final = false;
      _heard = '';
      _notice = message;
    });
    unawaited(_cancel());
  }

  Future<void> _cancel() async {
    try {
      await _speech.cancel();
    } catch (_) {}
  }

  Future<void> _start() async {
    if (_working || _verdict != null) return;
    final generation = ++_generation;
    _armErrors = false;
    setState(() {
      _working = true;
      _readyToStop = false;
      _heard = '';
      _final = false;
      _notice = null;
    });
    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: 15), () {
      _failure(generation, '음성인식이 응답하지 않았어요. 다시 말하거나 건너뛰세요.');
    });
    try {
      final ready = await _speech.prepare((error) {
        if (!_armErrors) return;
        _failure(_generation, switch (error) {
          'error_no_match' ||
          'error_speech_timeout' => '단어를 듣지 못했어요. 다시 말해 주세요.',
          'error_permission' ||
          'error_permission_denied' => '설정에서 마이크·음성인식 권한을 확인해 주세요.',
          _ => '이 기기에서 영어 음성인식을 사용할 수 없어요. 기기의 영어 음성인식 설정을 확인해 주세요.',
        });
      });
      if (!_active(generation)) return;
      if (!ready) {
        _failure(generation, '마이크 권한이나 기기 내 영어 음성인식 지원을 확인해 주세요.');
        return;
      }
      _armErrors = true;
      await _speech.start((text, isFinal) {
        if (!_active(generation) || !_working) return;
        if (isFinal && text.trim().isEmpty) {
          _failure(generation, '단어를 듣지 못했어요. 다시 말해 주세요.');
          return;
        }
        if (isFinal) {
          _timeout?.cancel();
          _armErrors = false;
        }
        setState(() {
          _heard = text;
          _final = isFinal;
          _working = !isFinal;
        });
      });
      if (_active(generation) && _working) setState(() => _readyToStop = true);
    } catch (_) {
      _failure(generation, '음성인식을 시작하지 못했어요. 기기 설정을 확인해 주세요.');
    }
  }

  Future<void> _stop() async {
    final generation = _generation;
    try {
      await _speech.stop();
    } catch (_) {
      _failure(generation, '음성을 처리하지 못했어요. 다시 말해 주세요.');
    }
  }

  void _grade(WordEntry word) {
    if (!_final || _heard.trim().isEmpty || _verdict != null) return;
    final ok = normalizeSpokenWord(_heard) == normalizeSpokenWord(word.en);
    setState(() {
      _verdict = ok;
      if (ok) _correct++;
    });
  }

  void _next({bool skipped = false}) {
    _generation++;
    _armErrors = false;
    _timeout?.cancel();
    if (_working) unawaited(_cancel());
    setState(() {
      if (skipped) _skipped++;
      _index++;
      _verdict = null;
      _heard = '';
      _final = false;
      _working = false;
      _readyToStop = false;
      _notice = null;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _failure(_generation, '음성인식이 중단됐어요. 다시 말해 주세요.');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timeout?.cancel();
    _generation++;
    _armErrors = false;
    if (_working) unawaited(_cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WordNotebook(
    child: Builder(
      builder: (context) => Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('영단어 말하기 시험')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: _buildContent(context),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildContent(BuildContext context) {
    final items = _items;
    if (_loadFailed) {
      return TextButton(
        onPressed: _load,
        child: const Text('단어장을 불러오지 못했어요. 다시 시도'),
      );
    }
    if (items == null) return const CircularProgressIndicator();
    if (items.isEmpty)
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('이 범위에는 말하기로 채점할 수 있는 단어가 없어요. 다른 단어장을 골라 주세요.'),
      );
    if (_index >= items.length)
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('말하기 시험 완료', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(
              '정답 $_correct개 · 오답 ${items.length - _correct - _skipped}개 · 건너뜀 $_skipped개',
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.maybePop(context),
              child: const Text('단어장으로'),
            ),
          ],
        ),
      );
    final word = items[_index];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('${_index + 1} / ${items.length}'),
        const SizedBox(height: 12),
        const Text('뜻을 읽고 영어로 말해 보세요.'),
        const SizedBox(height: 10),
        Text(word.ko, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 22),
        const Text('발음 자체가 아니라 인식된 단어를 확인해 채점해요. 별과 기존 성적에는 반영하지 않아요.'),
        const SizedBox(height: 12),
        if (_heard.isNotEmpty)
          Semantics(liveRegion: _final, child: Text('인식한 답: $_heard')),
        if (_notice case final notice?)
          Semantics(liveRegion: true, child: Text(notice)),
        const SizedBox(height: 12),
        if (_verdict == null) ...[
          FilledButton.icon(
            onPressed: _working ? (_readyToStop ? _stop : null) : _start,
            icon: Icon(_working ? Icons.stop_circle_outlined : Icons.mic_none),
            label: Text(
              _working
                  ? '말하기 끝내기'
                  : _final
                  ? '다시 말하기'
                  : '마이크로 말하기',
            ),
          ),
          if (_final)
            OutlinedButton(
              onPressed: () => _grade(word),
              child: const Text('인식한 답으로 채점'),
            ),
          TextButton(
            onPressed: _working ? null : () => _next(skipped: true),
            child: const Text('채점 없이 건너뛰기'),
          ),
        ] else ...[
          Semantics(
            liveRegion: true,
            child: Text(_verdict! ? '정답이에요!' : '정답은 ${word.en}이에요.'),
          ),
          FilledButton(
            onPressed: _next,
            child: Text(_index + 1 == items.length ? '결과 보기' : '다음 단어'),
          ),
        ],
      ],
    );
  }
}
