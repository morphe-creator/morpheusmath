/// 초1~3 개념 화면에서 호롱·학생 대사를 화자 목소리로 읽어 준다.
///
/// 읽어주기가 켜져 있으면 말풍선이 나타난 뒤에 읽고, 읽고 있는 말풍선을
/// [ElemSpeechHighlightScope]로 강조한다. 페이지·장면을 바꾸거나 화면을
/// 나가면 멈춘다. 4학년 이상·중등·읽어주기 끔·설정 없는 시험은 그냥 통과한다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speaker_voices.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

/// 현재 장면의 대사를 읽어 주고, 읽는 줄을 강조하는 껍데기.
class ElemConceptSpeechHost extends StatefulWidget {
  const ElemConceptSpeechHost({
    super.key,
    required this.grade,
    required this.step,
    required this.beatIndex,
    required this.child,
  });

  /// 단원이 속한 학년. 1~3만 화자별 목소리를 쓴다.
  final int? grade;
  final ElemConceptStep step;
  final int beatIndex;
  final Widget child;

  @override
  State<ElemConceptSpeechHost> createState() => _ElemConceptSpeechHostState();
}

class _ElemConceptSpeechHostState extends State<ElemConceptSpeechHost> {
  var _token = 0;
  var _started = false;
  String? _highlightText;
  var _highlightStudent = false;
  WordTtsService? _tts;
  ProviderContainer? _container;
  ProviderSubscription<bool>? _readAloudSub;

  List<ElemSpokenLine> get _lines {
    final step = widget.step;
    final i = step.beats.isEmpty
        ? 0
        : widget.beatIndex.clamp(0, step.beats.length - 1);
    final beat = step.beats.isEmpty ? null : step.beats[i];
    return elemConceptSpokenLines(
      isIntro: step.isIntro,
      introQuestion: step.fields['question'] ?? '',
      student: beat?.student ?? false,
      speech: beat?.speech ?? '',
    );
  }

  bool get _canSpeak => ElemSpeakerVoices.usesSpeakerVoices(widget.grade);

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
      if (_canSpeak && _readAloudOn) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _canSpeak && _readAloudOn && _token == 0) {
            _queueSpeak();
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
      _readAloudSub = next.listen<bool>(elemReadAloudEnabledProvider, (prev, nextValue) {
        if (!mounted) return;
        if (nextValue) {
          _queueSpeak();
        } else {
          _stop();
        }
      });
    } catch (_) {
      _container = null;
    }
  }

  @override
  void didUpdateWidget(covariant ElemConceptSpeechHost old) {
    super.didUpdateWidget(old);
    final sceneChanged =
        !identical(old.step, widget.step) || old.beatIndex != widget.beatIndex;
    if (sceneChanged) {
      _stop();
      if (_canSpeak && _readAloudOn) _queueSpeak();
    }
  }

  @override
  void dispose() {
    _token++;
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

  ElemStudentVoiceGender _gender() {
    final c = _container;
    if (c == null) return ElemSpeakerVoices.genderFromCharacterId(null);
    try {
      return ElemSpeakerVoices.genderFromCharacterId(
        c.read(profileRepositoryProvider).effectiveCharacterId,
      );
    } catch (_) {
      return ElemSpeakerVoices.genderFromCharacterId(null);
    }
  }

  double _volume(bool student) {
    final c = _container;
    if (c == null) return kElemTtsVolumeDefault;
    try {
      return student
          ? c.read(studentTtsVolumeProvider)
          : c.read(hollongTtsVolumeProvider);
    } catch (_) {
      return kElemTtsVolumeDefault;
    }
  }

  void _queueSpeak() {
    if (!_canSpeak || !_readAloudOn) return;
    final token = ++_token;
    final lines = _lines;
    if (lines.isEmpty) return;
    final first = lines.first;
    final wait = _appearDelay(first.student);
    Future<void>.delayed(wait, () {
      if (!mounted || token != _token) return;
      unawaited(_speakLines(token, lines));
    });
  }

  Duration _appearDelay(bool student) {
    if (!mounted || ElemPageMotion.off(context)) return Duration.zero;
    final extra = widget.step.isIntro ? const Duration(milliseconds: 280) : Duration.zero;
    return extra + ElemChatMessage.totalFor(student: student);
  }

  Future<void> _speakLines(int token, List<ElemSpokenLine> lines) async {
    final tts = _service();
    if (tts == null) return;
    final gender = _gender();
    for (final line in lines) {
      if (!mounted || token != _token) return;
      setState(() {
        _highlightText = line.text;
        _highlightStudent = line.student;
      });
      final preset = ElemSpeakerVoices.of(line.speaker, gender);
      try {
        final voices = await tts.listVoices();
        final voice = ElemSpeakerVoices.matchVoice(
          voices: voices,
          preferredName: preset.name,
          locale: preset.locale,
        );
        await tts.speakKoreanWithVoice(
          elemSpeechText(line.text),
          voice: voice,
          language: preset.locale,
          rate: preset.rate,
          pitch: preset.pitch,
          volume: _volume(line.student),
        );
      } catch (_) {}
      if (!mounted || token != _token) return;
    }
    if (mounted && token == _token) {
      setState(() {
        _highlightText = null;
      });
    }
  }

  void _stop() {
    _token++;
    unawaited(_tts?.stop());
    if (_highlightText != null && mounted) {
      setState(() => _highlightText = null);
    } else {
      _highlightText = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElemSpeechHighlightScope(
      text: _highlightText,
      student: _highlightStudent,
      child: widget.child,
    );
  }
}
