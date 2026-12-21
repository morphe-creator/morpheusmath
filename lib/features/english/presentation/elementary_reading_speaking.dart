import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/word_speaking_items.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speech_input.dart';

/// Explicitly opt-in, on-device recognition; neither retries nor choosing the
/// written alternative count as an error.
class ElementaryReadingSpeaking extends StatefulWidget {
  const ElementaryReadingSpeaking({
    super.key,
    required this.prompt,
    required this.accepted,
    required this.onCorrect,
    required this.onClose,
    this.speechInput,
  });

  final String prompt;
  final List<String> accepted;
  final VoidCallback onCorrect, onClose;
  final WordSpeechInput? speechInput;

  @override
  State<ElementaryReadingSpeaking> createState() =>
      _ElementaryReadingSpeakingState();
}

class _ElementaryReadingSpeakingState extends State<ElementaryReadingSpeaking>
    with WidgetsBindingObserver {
  late final WordSpeechInput _speech =
      widget.speechInput ?? DeviceWordSpeechInput();
  Timer? _deadline;
  int _generation = 0;
  String _heard = '';
  String? _notice;
  bool _active = false, _canStop = false, _final = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _interrupt() {
    if (_active) unawaited(_cancel());
    _generation++;
    _deadline?.cancel();
  }

  Future<void> _cancel() async {
    try {
      await _speech.cancel();
    } catch (_) {
      // The recognition service can disappear when the app backgrounds.
    }
  }

  @override
  void dispose() {
    _interrupt();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _active) {
      _showFallback('말하기가 중단됐어요. 다시 말하거나 보기로 답해요.');
    }
  }

  void _showFallback(String notice) {
    _interrupt();
    setState(() {
      _active = false;
      _canStop = false;
      _heard = '';
      _final = false;
      _notice = notice;
    });
  }

  Future<void> _start() async {
    if (_active) return;
    final generation = ++_generation;
    bool current() => mounted && generation == _generation && _active;
    setState(() {
      _active = true;
      _canStop = false;
      _heard = '';
      _final = false;
      _notice = null;
    });
    _deadline?.cancel();
    _deadline = Timer(const Duration(seconds: 15), () {
      if (current()) _showFallback('음성인식이 응답하지 않았어요. 보기로 답할 수 있어요.');
    });
    bool armed = false;
    try {
      final ready = await _speech.prepare((error) {
        if (!current() || !armed) return;
        _showFallback(switch (error) {
          'error_no_match' ||
          'error_speech_timeout' => '잘 듣지 못했어요. 조용한 곳에서 다시 말하거나 보기로 답해요.',
          _ => '마이크를 쓸 수 없어요. 보기로 답할 수 있어요.',
        });
      });
      if (!current()) return;
      if (!ready) {
        _showFallback('이 기기에서는 영어 음성인식을 쓸 수 없어요. 보기로 답해요.');
        return;
      }
      armed = true;
      await _speech.start((text, finalResult) {
        if (!current()) return;
        if (finalResult && text.trim().isEmpty) {
          _showFallback('잘 듣지 못했어요. 다시 말하거나 보기로 답해요.');
          return;
        }
        if (finalResult) _deadline?.cancel();
        setState(() {
          _heard = text.trim();
          _final = finalResult;
          if (finalResult) {
            _active = false;
            _canStop = false;
          }
        });
      });
      if (current()) setState(() => _canStop = true);
    } catch (_) {
      if (current()) _showFallback('마이크를 시작하지 못했어요. 보기로 답할 수 있어요.');
    }
  }

  Future<void> _stop() async {
    try {
      await _speech.stop();
    } catch (_) {
      if (mounted && _active) _showFallback('음성을 마치지 못했어요. 보기로 답할 수 있어요.');
    }
  }

  void _confirm() {
    if (!_final || _heard.isEmpty) return;
    final match = widget.accepted.any(
      (s) => normalizeSpokenWord(s) == normalizeSpokenWord(_heard),
    );
    if (match) {
      widget.onCorrect();
    } else {
      setState(() {
        _heard = '';
        _final = false;
        _notice = '인식된 말이 답과 달라요. 다시 말하거나 보기로 답해요.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xffeff6f4),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.prompt,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const Text('조용한 곳에서 짧게 말해요. 발음 점수는 매기지 않아요.'),
          if (_heard.isNotEmpty)
            Semantics(liveRegion: _final, child: Text('인식한 말: $_heard')),
          if (_notice != null)
            Semantics(liveRegion: true, child: Text(_notice!)),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.tonalIcon(
                key: const ValueKey('english-reading-speech-record'),
                onPressed: _active ? (_canStop ? _stop : null) : _start,
                icon: Icon(_active ? Icons.stop : Icons.mic_none),
                label: Text(
                  _active ? '듣는 중 · 멈춤' : (_final ? '다시 말하기' : '마이크 시작'),
                ),
              ),
              if (_final)
                FilledButton(
                  key: const ValueKey('english-reading-speech-confirm'),
                  onPressed: _confirm,
                  child: const Text('이 답으로 확인'),
                ),
              TextButton(
                key: const ValueKey('english-reading-speech-skip'),
                onPressed: widget.onClose,
                child: const Text('보기로 답하기 / 말하기 건너뛰기'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
