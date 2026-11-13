import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/word_training/data/verb_conjugation_repository.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_distractor_generator.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 3단변화 학습 단계
enum _ConjStudyPhase {
  /// 원형→과거→분사 플래시+TTS (영어 크게, 순차 소개)
  introduce,
  /// 영어 보고 뜻 고르기 (원형→과거→분사, 표 점진 기록)
  meaningQuiz,
  /// 뜻 보고 영어 고르기 (원형→과거→분사)
  englishQuiz,
}

class VerbConjugationStudyScreen extends ConsumerStatefulWidget {
  const VerbConjugationStudyScreen({
    super.key,
    required this.themeId,
    required this.count,
  });

  final String themeId;
  final int count;

  @override
  ConsumerState<VerbConjugationStudyScreen> createState() =>
      _VerbConjugationStudyScreenState();
}

class _VerbConjugationStudyScreenState
    extends ConsumerState<VerbConjugationStudyScreen> {
  static const _flashInterval = Duration(milliseconds: 450);
  static const _flashTimes = 2;
  static const _autoAdvanceDelay = Duration(milliseconds: 650);

  final _distractors = WordDistractorGenerator();

  VerbConjugationTheme? _theme;
  List<VerbConjugationEntry>? _entries;
  var _loadFailed = false;
  var _entryIndex = 0;
  var _finished = false;

  _ConjStudyPhase _phase = _ConjStudyPhase.introduce;
  VerbFormSlot _slot = VerbFormSlot.base;

  var _flashVisible = true;
  var _showChoices = false;
  List<String> _choices = [];
  String? _correctChoice;
  var _answered = false;
  var _lastAnswerCorrect = false;
  Timer? _flashTimer;
  var _flashPulse = 0;
  var _speechSerial = 0;
  var _introSlotIndex = 0;

  /// 뜻 퀴즈를 통과한 슬롯 수 (0~3). 표에 EN+KO 기록량.
  var _meaningSolved = 0;

  /// 영어 퀴즈를 통과한 슬롯 수 (0~3).
  var _englishSolved = 0;

  var _advancing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _speechSerial++;
    unawaited(ref.read(wordTtsServiceProvider).stop());
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final theme = await verbConjugationRepository.themeById(widget.themeId);
      if (!mounted) return;
      if (theme == null || theme.entries.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }
      final pool = List<VerbConjugationEntry>.from(theme.entries)..shuffle();
      final selected = pool.take(widget.count.clamp(1, pool.length)).toList();
      setState(() {
        _theme = theme;
        _entries = selected;
        _loadFailed = false;
      });
      _beginIntroduce();
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  VerbConjugationEntry? get _current {
    final e = _entries;
    if (e == null || _entryIndex >= e.length) return null;
    return e[_entryIndex];
  }

  void _beginIntroduce() {
    _flashTimer?.cancel();
    final v = _current;
    if (v == null) return;
    setState(() {
      _phase = _ConjStudyPhase.introduce;
      _introSlotIndex = 0;
      _slot = VerbFormSlot.base;
      _flashVisible = true;
      _showChoices = false;
      _answered = false;
      _choices = [];
      _correctChoice = null;
      _meaningSolved = 0;
      _englishSolved = 0;
      _advancing = false;
    });
    unawaited(_runIntroSlot());
  }

  Future<void> _runIntroSlot() async {
    final v = _current;
    if (v == null) return;
    final slot = VerbFormSlot.values[_introSlotIndex];
    setState(() {
      _slot = slot;
      _flashVisible = true;
      _flashPulse = 0;
    });
    final flashDone = Completer<void>();
    _runFlash(onDone: () {
      if (!flashDone.isCompleted) flashDone.complete();
    });
    // 소개: 영어 TTS 위주 (+ 뜻 1회) — 화면에는 영어만
    await Future.wait<void>([
      flashDone.future,
      _speakFormAndMeaning(v, slot, times: _flashTimes),
    ]);
    if (!mounted) return;
    if (_introSlotIndex < 2) {
      setState(() => _introSlotIndex++);
      await _runIntroSlot();
    } else {
      // TTS·플래시 종료 → 원형 뜻 퀴즈 (표·아래 영어만)
      _beginMeaningQuiz(VerbFormSlot.base);
    }
  }

  Future<void> _speakFormAndMeaning(
    VerbConjugationEntry v,
    VerbFormSlot slot, {
    int times = 2,
  }) async {
    final serial = ++_speechSerial;
    final tts = ref.read(wordTtsServiceProvider);
    final en = v.formOf(slot);
    final ko = v.meaningOf(slot);
    for (var i = 0; i < times; i++) {
      if (!mounted || serial != _speechSerial) return;
      await tts.speakEnglish(en);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted || serial != _speechSerial) return;
      await tts.speakKorean(ko);
      if (i < times - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
  }

  void _runFlash({VoidCallback? onDone}) {
    _flashTimer?.cancel();
    _flashPulse = 0;
    _flashTimer = Timer.periodic(_flashInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _flashPulse++;
        _flashVisible = !_flashVisible;
      });
      if (_flashPulse >= _flashTimes * 2) {
        timer.cancel();
        setState(() => _flashVisible = true);
        onDone?.call();
      }
    });
  }

  void _beginMeaningQuiz(VerbFormSlot slot) {
    final v = _current;
    if (v == null) return;
    final correct = v.meaningOf(slot);
    final pool = <String>{correct};
    if (slot == VerbFormSlot.pastParticiple && v.ingKo.isNotEmpty) {
      pool.add(v.ingKo);
    }
    for (final other in [
      v.baseKo,
      v.pastKo,
      v.ppKo,
      if (v.ingKo.isNotEmpty) v.ingKo,
    ]) {
      if (other.isNotEmpty) pool.add(other);
    }
    final extra = _distractors.koreanChoices(correct);
    for (final e in extra) {
      pool.add(e);
      if (pool.length >= 6) break;
    }
    final list = pool.toList()..shuffle();
    setState(() {
      _phase = _ConjStudyPhase.meaningQuiz;
      _slot = slot;
      _correctChoice = correct;
      _choices = list.take(5).toList();
      if (!_choices.contains(correct)) {
        _choices = [correct, ..._choices.take(4)]..shuffle();
      }
      _showChoices = true;
      _answered = false;
      _lastAnswerCorrect = false;
      _flashVisible = true;
      _advancing = false;
    });
    unawaited(ref.read(wordTtsServiceProvider).speakEnglish(v.formOf(slot)));
  }

  void _beginEnglishQuiz(VerbFormSlot slot) {
    final v = _current;
    if (v == null) return;
    final correct = v.formOf(slot);
    final pool = <String>{
      v.base,
      v.past,
      v.pastParticiple,
      v.presentParticiple,
    };
    final extra = _distractors.englishChoices(correct);
    for (final e in extra) {
      pool.add(e);
      if (pool.length >= 6) break;
    }
    final list = pool.toList()..shuffle();
    setState(() {
      _phase = _ConjStudyPhase.englishQuiz;
      _slot = slot;
      _correctChoice = correct;
      _choices = list.take(5).toList();
      if (!_choices.contains(correct)) {
        _choices = [correct, ..._choices.take(4)]..shuffle();
      }
      _showChoices = true;
      _answered = false;
      _lastAnswerCorrect = false;
      _flashVisible = true;
      _advancing = false;
    });
    unawaited(ref.read(wordTtsServiceProvider).speakKorean(v.meaningOf(slot)));
  }

  Future<void> _pick(String choice) async {
    if (!_showChoices || _answered || _correctChoice == null || _advancing) {
      return;
    }
    final ok = choice == _correctChoice;
    setState(() {
      _answered = true;
      _lastAnswerCorrect = ok;
    });
    if (ok) {
      await ref.read(hapticServiceProvider).correct();
      if (ref.read(soundEffectsEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).playCorrect());
      }
      // 정답 → 표 기록 갱신 후 다음 슬롯으로 순차 진행
      _advancing = true;
      await Future<void>.delayed(_autoAdvanceDelay);
      if (!mounted) return;
      _advanceAfterAnswer();
    } else {
      await ref.read(hapticServiceProvider).wrong();
      if (ref.read(soundEffectsEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).playWrong());
      }
    }
  }

  void _retry() {
    setState(() {
      _answered = false;
      _lastAnswerCorrect = false;
      _advancing = false;
    });
  }

  void _advanceAfterAnswer() {
    if (_phase == _ConjStudyPhase.meaningQuiz) {
      if (_slot == VerbFormSlot.base) {
        setState(() => _meaningSolved = 1);
        _beginMeaningQuiz(VerbFormSlot.past);
      } else if (_slot == VerbFormSlot.past) {
        setState(() => _meaningSolved = 2);
        _beginMeaningQuiz(VerbFormSlot.pastParticiple);
      } else {
        setState(() => _meaningSolved = 3);
        _beginEnglishQuiz(VerbFormSlot.base);
      }
      return;
    }
    if (_phase == _ConjStudyPhase.englishQuiz) {
      if (_slot == VerbFormSlot.base) {
        setState(() => _englishSolved = 1);
        _beginEnglishQuiz(VerbFormSlot.past);
      } else if (_slot == VerbFormSlot.past) {
        setState(() => _englishSolved = 2);
        _beginEnglishQuiz(VerbFormSlot.pastParticiple);
      } else {
        setState(() => _englishSolved = 3);
        if (_entryIndex + 1 >= (_entries?.length ?? 0)) {
          setState(() => _finished = true);
          return;
        }
        setState(() => _entryIndex++);
        _beginIntroduce();
      }
    }
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.wordTraining);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loadFailed) {
      return WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: const Text('3단변화 학습'),
          ),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.levelNotFound,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                StarBurstButton(
                  onPressed: () => _handleBack(context),
                  child: Text(l10n.back),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_entries == null) {
      return const WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_finished) {
      return WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(_theme?.nameKo ?? '3단변화'),
          ),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '학습 완료!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                StarBurstButton(
                  onPressed: () => _handleBack(context),
                  child: Text(l10n.back),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final v = _current!;
    final total = _entries!.length;

    return WordLibraryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            '${_theme?.nameKo ?? '3단변화'}  ${_entryIndex + 1}/$total',
            style: const TextStyle(fontSize: 16),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _handleBack(context),
          ),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = useSideBySideLearningLayout(context, constraints.maxWidth);
            final left = _buildLeftPanel(v);
            final right = _buildRightPanel(v);
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: left),
                  Container(width: 1, color: Colors.white24),
                  Expanded(flex: 2, child: right),
                ],
              );
            }
            return Column(
              children: [
                Expanded(flex: 3, child: left),
                const Divider(color: Colors.white24, height: 1),
                Expanded(flex: 2, child: right),
              ],
            );
          },
        ),
      ),
    );
  }

  // ─── Left panel ───────────────────────────────────────────

  Widget _buildLeftPanel(VerbConjugationEntry v) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _phaseHint(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          // 상단 3단 기록판
          _recordTable(v),
          const SizedBox(height: 18),
          // 하단 큰 제시 (플래시 느낌)
          AnimatedOpacity(
            opacity: _flashVisible ? 1 : 0.12,
            duration: const Duration(milliseconds: 120),
            child: _bigPrompt(v),
          ),
          if (_answered && !_lastAnswerCorrect) ...[
            const SizedBox(height: 16),
            _wrongHint(v),
          ],
        ],
      ),
    );
  }

  String _phaseHint() {
    return switch (_phase) {
      _ConjStudyPhase.introduce =>
        '① 소개 · 원형 → 과거 → 분사를 보고 들어요 (영어를 크게 기억)',
      _ConjStudyPhase.meaningQuiz =>
        '② 뜻 맞히기 · 영어만 보고 뜻을 고르면 표에 차곡차곡 기록돼요',
      _ConjStudyPhase.englishQuiz =>
        '③ 영어 맞히기 · 뜻을 보고 영어 형태를 고르세요',
    };
  }

  /// 상단 3단 기록판 — 슬롯별 EN/KO 공개 규칙을 따름
  Widget _recordTable(VerbConjugationEntry v) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          for (final slot in VerbFormSlot.values)
            Expanded(child: _recordCell(v, slot)),
        ],
      ),
    );
  }

  ({bool showEn, bool showKo}) _cellVisibility(VerbFormSlot slot) {
    if (_phase == _ConjStudyPhase.introduce) {
      // 소개 중: 현재까지 본 슬롯 EN만
      final revealed = slot.index <= _introSlotIndex;
      return (showEn: revealed, showKo: false);
    }
    if (_phase == _ConjStudyPhase.meaningQuiz) {
      // 해결된 슬롯: EN+KO / 현재 슬롯: EN만 / 이후: 비움
      if (slot.index < _meaningSolved) {
        return (showEn: true, showKo: true);
      }
      if (slot == _slot) {
        return (showEn: true, showKo: false);
      }
      return (showEn: false, showKo: false);
    }
    // englishQuiz: 뜻은 모두 기록됨, 영어는 해결된 것만 + 현재는 숨김
    if (slot.index < _englishSolved) {
      return (showEn: true, showKo: true);
    }
    if (slot == _slot) {
      return (showEn: false, showKo: true); // 뜻만 제시
    }
    // 아직 안 푼 뒤 슬롯: 뜻은 이미 알고 있음(의미 단계 완료)
    return (showEn: false, showKo: true);
  }

  Widget _recordCell(VerbConjugationEntry v, VerbFormSlot slot) {
    final vis = _cellVisibility(slot);
    final hi = _slot == slot && _phase != _ConjStudyPhase.introduce
        ? true
        : (_phase == _ConjStudyPhase.introduce && slot.index == _introSlotIndex);
    final en = v.formOf(slot);
    final ko = v.meaningOf(slot);

    return InkWell(
      onTap: vis.showEn
          ? () => unawaited(ref.read(wordTtsServiceProvider).speakEnglish(en))
          : (vis.showKo
              ? () => unawaited(ref.read(wordTtsServiceProvider).speakKorean(ko))
              : null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: hi ? Colors.amber.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: hi
              ? Border.all(color: Colors.amber.withValues(alpha: 0.5))
              : null,
        ),
        child: Column(
          children: [
            Text(
              slot.labelKo,
              style: TextStyle(
                color: hi ? Colors.amber.shade200 : Colors.white54,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              vis.showEn ? en : '· · ·',
              style: TextStyle(
                color: vis.showEn ? Colors.white : Colors.white30,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              vis.showKo ? ko : '',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 하단 큰 제시 카드
  Widget _bigPrompt(VerbConjugationEntry v) {
    String label;
    String primary;
    String? note;

    if (_phase == _ConjStudyPhase.introduce) {
      label = '${_slot.labelKo} · 보고 들어요';
      primary = v.formOf(_slot);
      note = null; // 영어만
    } else if (_phase == _ConjStudyPhase.meaningQuiz) {
      label = '${_slot.labelKo} · 이 영어의 뜻은?';
      primary = v.formOf(_slot);
      note = null;
    } else {
      label = '${_slot.labelKo} · 이 뜻의 영어는?';
      primary = v.meaningOf(_slot);
      note = _slot == VerbFormSlot.pastParticiple
          ? '현재분사 뜻과 헷갈리지 마세요'
          : null;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.45), width: 1.4),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.amber.shade200, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            primary,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
          if (note != null) ...[
            const SizedBox(height: 10),
            Text(
              note,
              style: TextStyle(color: Colors.lightBlue.shade200, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _wrongHint(VerbConjugationEntry v) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '정답: $_correctChoice\n'
        '${_slot.labelKo}: ${v.formOf(_slot)} = ${v.meaningOf(_slot)}',
        style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
      ),
    );
  }

  // ─── Right panel ──────────────────────────────────────────

  Widget _buildRightPanel(VerbConjugationEntry v) {
    if (_phase == _ConjStudyPhase.introduce && !_showChoices) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.hearing, color: Colors.amber.shade200, size: 36),
            const SizedBox(height: 12),
            const Text(
              '형태를 보고 들어 보세요…',
              style: TextStyle(color: Colors.white54, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              '${_introSlotIndex + 1} / 3',
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _phase == _ConjStudyPhase.englishQuiz
                ? '맞는 영어 형태를 고르세요'
                : '맞는 뜻을 고르세요',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          if (_phase == _ConjStudyPhase.meaningQuiz &&
              _slot == VerbFormSlot.pastParticiple)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '※ 현재분사 뜻과 비교해 보세요',
                style: TextStyle(color: Colors.lightBlue.shade200, fontSize: 11),
              ),
            ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: [
                for (final c in _choices) _choiceTile(c),
              ],
            ),
          ),
          if (_answered && !_lastAnswerCorrect)
            StarBurstButton(
              onPressed: _retry,
              child: const Text('다시 풀기'),
            ),
          if (_answered && _lastAnswerCorrect)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                '정답! 다음으로 넘어갑니다…',
                textAlign: TextAlign.center,
                style: TextStyle(color: WordLibraryPalette.sage, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _choiceTile(String choice) {
    Color? bg;
    if (_answered) {
      if (choice == _correctChoice) {
        bg = Colors.green.withValues(alpha: 0.35);
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: bg ?? Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: _answered ? null : () => _pick(choice),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              choice,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }
}
