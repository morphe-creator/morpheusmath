/// 철학 1~2단계 본문 화면의 읽어주기·멈춤·다시 듣기와 읽는 문장 강조.
///
/// 사운드 설정(읽어주기 켜기/끄기, 목소리 크기, 배경음)은 초등 학습소와
/// 같은 창을 쓰고, 목소리는 [SpeakerVoicePresets]를 쓴다. 화면을 나가면 멈춘다.
/// 대사 마디의 감탄·의문·말줄임은 [SpeechProsody]로 높낮이와 속도를 살짝 조절한다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/tts/speaker_voice_presets.dart';
import 'package:morpheusmath/core/tts/speech_prosody.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_sound_settings.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';

/// 지금 읽고 있는 토막. [StagedReadingParagraphs]가 이 범위만 강조한다.
class PhilosophyPassageHighlight {
  const PhilosophyPassageHighlight({
    required this.source,
    required this.paragraphIndex,
    required this.start,
    required this.end,
  });

  final String source;
  final int paragraphIndex;
  final int start;
  final int end;
}

class _PhilosophyPassageSpeechScope extends InheritedWidget {
  const _PhilosophyPassageSpeechScope({
    required this.highlight,
    required this.speaking,
    required this.paused,
    required this.host,
    required super.child,
  });

  final PhilosophyPassageHighlight? highlight;
  final bool speaking;
  final bool paused;
  final _PhilosophyPassageSpeechHostState host;

  @override
  bool updateShouldNotify(_PhilosophyPassageSpeechScope old) =>
      highlight != old.highlight ||
      speaking != old.speaking ||
      paused != old.paused;
}

/// 본문·해설을 순서대로 읽고, 상단 단추와 강조를 자식에게 전한다.
class PhilosophyPassageSpeechHost extends StatefulWidget {
  const PhilosophyPassageSpeechHost({
    super.key,
    required this.unit,
    required this.child,
    this.onSpeakingExplain,
    this.autoStart = true,
    this.storyOnly = false,
  });

  final StagedReadingUnit unit;
  final Widget child;
  final VoidCallback? onSpeakingExplain;
  final bool autoStart;
  final bool storyOnly;

  static PhilosophyPassageHighlight? highlightOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_PhilosophyPassageSpeechScope>()
        ?.highlight;
  }

  @override
  State<PhilosophyPassageSpeechHost> createState() =>
      _PhilosophyPassageSpeechHostState();
}

class _PhilosophyPassageSpeechHostState
    extends State<PhilosophyPassageSpeechHost> {
  final _prosodyGate = SpeechProsodyPause();
  var _started = false;
  var _speaking = false;
  var _paused = false;
  var _currentSpanIndex = 0;
  PhilosophyPassageHighlight? _highlight;
  WordTtsService? _tts;
  ProviderContainer? _container;
  ProviderSubscription<bool>? _readAloudSub;

  List<PhilosophySpokenSpan> get _spans {
    final spans = philosophySpokenSpans(widget.unit);
    if (!widget.storyOnly) return spans;
    return spans.where((span) => span.source == 'story').toList();
  }

  bool get _readAloudOn {
    final c = _container;
    if (c == null) return false;
    try {
      return c.read(elemReadAloudEnabledProvider);
    } catch (_) {
      return false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bindContainer();
    if (!_started) {
      _started = true;
      if (widget.autoStart && _readAloudOn) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _readAloudOn && _prosodyGate.sessionId == 0) {
            _start();
          }
        });
      }
    }
  }

  void _bindContainer() {
    ProviderContainer? next;
    try {
      next = ProviderScope.containerOf(context, listen: false);
      next.read(sharedPreferencesProvider);
    } catch (_) {
      next = null;
    }
    if (next == _container) return;
    _readAloudSub?.close();
    _readAloudSub = null;
    _container = next;
    if (next == null) return;
    try {
      _readAloudSub = next.listen<bool>(elemReadAloudEnabledProvider, (
        prev,
        nextValue,
      ) {
        if (!mounted) return;
        if (widget.autoStart && nextValue) {
          _start();
        } else if (!nextValue) {
          _stop();
        }
      });
    } catch (_) {
      _container = null;
    }
  }

  @override
  void didUpdateWidget(covariant PhilosophyPassageSpeechHost old) {
    super.didUpdateWidget(old);
    if (old.unit.id != widget.unit.id) {
      _stop();
      if (widget.autoStart && _readAloudOn) _start();
    }
  }

  @override
  void dispose() {
    _prosodyGate.cancel();
    _readAloudSub?.close();
    unawaited(_tts?.stop());
    super.dispose();
  }

  WordTtsService? _service() {
    if (_tts != null) return _tts;
    final c = _container;
    if (c == null) return null;
    try {
      _tts = c.read(wordTtsServiceProvider);
    } catch (_) {}
    return _tts;
  }

  double _volume(PhilosophySpeakerVoice voice) {
    final c = _container;
    if (c == null) return kElemTtsVolumeDefault;
    try {
      if (voice == PhilosophySpeakerVoice.narrator) {
        return c.read(narratorTtsVolumeProvider);
      }
      return c.read(studentTtsVolumeProvider);
    } catch (_) {
      return kElemTtsVolumeDefault;
    }
  }

  void replay() => _start();

  void pauseOrResume() {
    if (_speaking) {
      _pause();
    } else if (_paused) {
      _resume();
    }
  }

  void stopSpeaking() => _stop();

  Future<void> toggleReadAloud() async {
    final c = _container;
    if (c == null) return;
    try {
      final on = c.read(elemReadAloudEnabledProvider);
      await c.read(elemReadAloudEnabledProvider.notifier).setEnabled(!on);
    } catch (_) {}
  }

  void _start() {
    final token = _prosodyGate.begin();
    final spans = _spans;
    if (spans.isEmpty) return;
    _currentSpanIndex = 0;
    _paused = false;
    unawaited(_speakSpans(token, spans, startIndex: 0));
  }

  void _resume() {
    final spans = _spans;
    if (spans.isEmpty) return;
    final token = _prosodyGate.begin();
    _paused = false;
    unawaited(
      _speakSpans(
        token,
        spans,
        startIndex: _currentSpanIndex.clamp(0, spans.length - 1),
      ),
    );
  }

  Future<void> _speakSpans(
    int token,
    List<PhilosophySpokenSpan> spans, {
    required int startIndex,
  }) async {
    final tts = _service();
    if (tts == null) return;
    if (mounted && _prosodyGate.isCurrent(token)) {
      setState(() => _speaking = true);
    }
    for (var index = startIndex; index < spans.length; index++) {
      final span = spans[index];
      if (!mounted || !_prosodyGate.isCurrent(token)) return;
      _currentSpanIndex = index;
      if (span.source == 'explain') {
        widget.onSpeakingExplain?.call();
      }
      setState(() {
        _highlight = PhilosophyPassageHighlight(
          source: span.source,
          paragraphIndex: span.paragraphIndex,
          start: span.start,
          end: span.end,
        );
        _speaking = true;
        _paused = false;
      });
      final preset = span.preset;
      try {
        final voices = await tts.listVoices();
        if (!mounted || !_prosodyGate.isCurrent(token)) return;
        final voice = SpeakerVoicePresets.matchVoice(
          voices: voices,
          preferredName: preset.name,
          locale: preset.locale,
        );
        final clauses = SpeechProsody.split(
          text: span.speakText,
          baseRate: preset.rate,
          basePitch: preset.pitch,
        );
        for (final clause in clauses) {
          if (!mounted || !_prosodyGate.isCurrent(token)) return;
          await tts.speakKoreanWithVoice(
            clause.text,
            voice: voice,
            language: preset.locale,
            rate: clause.rate,
            pitch: clause.pitch,
            volume: _volume(span.voice),
          );
          if (!mounted || !_prosodyGate.isCurrent(token)) return;
          await _prosodyGate.wait(clause.pauseAfterMs, token);
        }
      } catch (_) {}
      if (!mounted || !_prosodyGate.isCurrent(token)) return;
    }
    if (mounted && _prosodyGate.isCurrent(token)) {
      setState(() {
        _highlight = null;
        _speaking = false;
        _paused = false;
        _currentSpanIndex = 0;
      });
    }
  }

  void _pause() {
    _prosodyGate.cancel();
    unawaited(_tts?.stop());
    if (mounted) {
      setState(() {
        _speaking = false;
        _paused = true;
      });
    }
  }

  void _stop() {
    _prosodyGate.cancel();
    unawaited(_tts?.stop());
    if (mounted && (_highlight != null || _speaking)) {
      setState(() {
        _highlight = null;
        _speaking = false;
        _paused = false;
        _currentSpanIndex = 0;
      });
    } else {
      _highlight = null;
      _speaking = false;
      _paused = false;
      _currentSpanIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PhilosophyPassageSpeechScope(
      highlight: _highlight,
      speaking: _speaking,
      paused: _paused,
      host: this,
      child: widget.child,
    );
  }
}

/// 본문 화면 상단의 읽어주기·멈춤·다시 듣기와 사운드 설정.
class PhilosophyPassageSpeechBar extends StatelessWidget {
  const PhilosophyPassageSpeechBar({
    super.key,
    this.onOpenNarration,
    this.trailing,
  });

  final VoidCallback? onOpenNarration;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_PhilosophyPassageSpeechScope>();
    if (scope == null) return const SizedBox.shrink();
    final host = scope.host;
    final readAloud = _readAloud(context);
    return KeyedSubtree(
      key: const ValueKey('philosophy-passage-speech-bar'),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _barButton(
            key: const ValueKey('philosophy-passage-read-aloud'),
            icon: Icons.chrome_reader_mode_rounded,
            label: '읽어주기',
            selected: onOpenNarration == null && readAloud,
            onPressed: onOpenNarration == null
                ? () => unawaited(host.toggleReadAloud())
                : () {
                    onOpenNarration!();
                    host.replay();
                  },
          ),
          if (onOpenNarration == null) ...[
            _barButton(
              key: const ValueKey('philosophy-passage-stop'),
              icon: Icons.stop_rounded,
              label: '멈춤',
              selected: false,
              onPressed: scope.speaking ? host.stopSpeaking : null,
            ),
            _barButton(
              key: const ValueKey('philosophy-passage-replay'),
              icon: Icons.replay_rounded,
              label: '다시 듣기',
              selected: false,
              onPressed: host.replay,
            ),
          ],
          const ElemSoundSettingsButton(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }

  bool _readAloud(BuildContext context) {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      return container.read(elemReadAloudEnabledProvider);
    } catch (_) {
      return false;
    }
  }

  Widget _barButton({
    required Key key,
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback? onPressed,
  }) {
    return TextButton.icon(
      key: key,
      style: TextButton.styleFrom(
        foregroundColor: selected ? Colors.white : SocialStudyChrome.ink,
        backgroundColor: selected ? SocialStudyChrome.seal : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? SocialStudyChrome.seal : SocialStudyChrome.line,
          ),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(
        label,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// 전체화면 만화 낭독의 오른쪽 세로 조작부.
class PhilosophyPassageFullscreenControls extends StatelessWidget {
  const PhilosophyPassageFullscreenControls({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_PhilosophyPassageSpeechScope>();
    if (scope == null) return const SizedBox.shrink();
    final active = scope.speaking || scope.paused;
    return SafeArea(
      minimum: const EdgeInsets.all(12),
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _controlButton(
              key: const ValueKey('philosophy-narration-close'),
              icon: active ? Icons.close_rounded : Icons.arrow_back_rounded,
              label: active ? '읽어주기 종료' : '닫기',
              onPressed: () {
                scope.host.stopSpeaking();
                onClose();
              },
            ),
            const SizedBox(height: 10),
            _controlButton(
              key: const ValueKey('philosophy-narration-pause'),
              icon: scope.paused
                  ? Icons.play_arrow_rounded
                  : Icons.pause_rounded,
              label: scope.paused ? '이어 듣기' : '일시정지',
              onPressed: active ? scope.host.pauseOrResume : null,
            ),
            const SizedBox(height: 10),
            _controlButton(
              key: const ValueKey('philosophy-narration-replay'),
              icon: Icons.replay_rounded,
              label: '다시 듣기',
              onPressed: scope.host.replay,
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlButton({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return FilledButton.icon(
      key: key,
      style: FilledButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xC9202A27),
        disabledForegroundColor: Colors.white54,
        disabledBackgroundColor: const Color(0x7A202A27),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.white70),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
    );
  }
}
