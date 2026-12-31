import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_progress.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/study_learning_layout.dart';
import 'package:morpheusmath/features/second_language/services/japanese_listening_audio_player.dart';
import 'package:morpheusmath/features/second_language/services/japanese_correct_sound.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/templates/unit_select/unit_select_split_view.dart';

/// 공용 두 번 터치 퀴즈.
///
/// 청해 원문 대본은 풀이 중에는 화면에 노출하지 않고, 정답 제출 후 해설 탭에서
/// 화자별 일본어 원문·한국어 해석·호롱이의 체계적 해설과 함께 공개한다.
class ReadingQuizScreen extends ConsumerStatefulWidget {
  const ReadingQuizScreen({
    super.key,
    required this.title,
    required this.unitId,
    required this.items,
    this.accentColor = const Color(0xFF2B6CB0),
    this.ttsClient,
    this.audioPlayer,
    this.bossMode = false,
    this.comparisonCards = const [],
    this.horongGuide,
  });

  final String title;
  final String unitId;
  final List<ReadingQuizItem> items;
  final Color accentColor;
  final JapaneseTtsClient? ttsClient;
  final JapaneseListeningAudioPlayer? audioPlayer;
  final bool bossMode;
  final List<LanguageGuideCard> comparisonCards;
  final JlptHorongGuide? horongGuide;

  @override
  ConsumerState<ReadingQuizScreen> createState() => _ReadingQuizScreenState();
}

class _ReadingQuizScreenState extends ConsumerState<ReadingQuizScreen> {
  int _index = 0;
  int _correct = 0;
  int _pending = -1;
  int _submitted = -1;
  int _combo = 0;
  int _bestCombo = 0;
  int _bestScore = 0;
  bool _finished = false;
  bool _everFinished = false;
  bool _review = false;
  bool _reviewDone = false;
  bool _showChoices = false;
  bool _showGuide = false;
  bool _isPlayingAudio = false;
  bool _playingSlow = false;
  String? _ttsNote;
  double _typeScale = 1;
  final _wrong = <ReadingQuizItem>[];

  late final JapaneseListeningAudioPlayer _audioPlayer;
  late final bool _ownsAudioPlayer;
  StreamSubscription<bool>? _audioSub;
  Future<void>? _answerSound;

  List<ReadingQuizItem> get _items => _review ? _wrong : widget.items;
  bool get _hasGuide =>
      widget.horongGuide != null || widget.comparisonCards.isNotEmpty;
  int get _score => (_correct * 100 / widget.items.length).round();
  int get _stars => _score == 100
      ? 3
      : _score >= 80
      ? 2
      : _score >= 60
      ? 1
      : 0;

  @override
  void initState() {
    super.initState();
    _showGuide = _hasGuide;
    _ownsAudioPlayer = widget.audioPlayer == null;
    _audioPlayer = widget.audioPlayer ?? AudioplayersListeningAudioPlayer();
    _audioSub = _audioPlayer.playingStream.listen((playing) {
      if (!mounted) return;
      setState(() => _isPlayingAudio = playing);
    });
  }

  @override
  void dispose() {
    _audioSub?.cancel();
    if (_ownsAudioPlayer) {
      _audioPlayer.dispose();
    } else {
      _audioPlayer.stop();
    }
    super.dispose();
  }

  JapaneseTtsClient get _tts =>
      widget.ttsClient ??
      WordJapaneseTtsClient(ref.read(wordTtsServiceProvider));

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    await _tts.stop();
    if (mounted) {
      setState(() {
        _isPlayingAudio = false;
        _playingSlow = false;
      });
    }
  }

  Future<void> _speak(ReadingQuizItem item, {bool slow = false}) async {
    final pendingSound = _answerSound;
    if (pendingSound != null) await pendingSound;
    if (!mounted || _finished || !identical(_items[_index], item)) return;
    setState(() {
      _ttsNote = null;
      _playingSlow = slow;
    });

    final asset = item.audioAsset?.trim();
    if (asset != null && asset.isNotEmpty) {
      final played = await _audioPlayer.playAsset(asset, rate: slow ? 0.8 : 1.0);
      if (!mounted || _finished || !identical(_items[_index], item)) return;
      if (played) {
        setState(() {
          _isPlayingAudio = true;
          _ttsNote = null;
        });
        return;
      }
    }

    final value = item.ttsText;
    if (value == null || value.trim().isEmpty) return;
    final ok = slow ? await _tts.speakSlow(value) : await _tts.speakNormal(value);
    if (!mounted || _finished || !identical(_items[_index], item)) return;
    setState(() {
      _isPlayingAudio = false;
      _ttsNote = ok
          ? null
          : item.isListening
          ? '내장 음원 또는 일본어 음성이 필요해요. 잠시 후 다시 시도해 주세요.'
          : '기기에 일본어 TTS가 없어 텍스트로 문제를 풀어 주세요.';
    });
  }

  void _tapChoice(ReadingQuizItem item, int index) {
    if (_submitted >= 0) return;
    setState(() {
      if (_pending != index) {
        _pending = index;
        return;
      }
      _submitted = index;
      _showChoices = false;
      if (!_review) {
        if (index == item.correctIndex) {
          _correct++;
          _combo++;
          _bestCombo = math.max(_bestCombo, _combo);
        } else {
          _combo = 0;
          _wrong.add(item);
        }
      }
    });
    if (_submitted == index && index == item.correctIndex) {
      _answerSound = playJapaneseCorrectSound(
        context,
        beforePlay: _stopAudio,
      );
    }
  }

  void _resetQuestion() {
    _pending = _submitted = -1;
    _showChoices = false;
    _ttsNote = null;
    _isPlayingAudio = false;
    _playingSlow = false;
  }

  void _next() {
    if (_submitted < 0) return;
    _stopAudio();
    if (_index + 1 < _items.length) {
      setState(() {
        _index++;
        _resetQuestion();
      });
      return;
    }
    if (!_review) {
      _bestScore = math.max(
        _bestScore,
        math.max(
          _score,
          SecondLanguageProgress.scoreOf(
                context,
                widget.unitId,
                SecondLanguageProgress.partQuiz,
              ) ??
              0,
        ),
      );
      SecondLanguageProgress.recordFromContext(
        context,
        unitId: widget.unitId,
        part: SecondLanguageProgress.partQuiz,
        correct: _correct,
        total: widget.items.length,
      );
      _everFinished = true;
    } else {
      _reviewDone = true;
    }
    setState(() {
      _review = false;
      _finished = true;
    });
  }

  void _restart({bool review = false}) {
    _stopAudio();
    setState(() {
      _review = review;
      _index = 0;
      if (!review) {
        _correct = _combo = _bestCombo = 0;
        _wrong.clear();
        _reviewDone = false;
      }
      _finished = false;
      _resetQuestion();
    });
  }

  Widget _card(Widget child, {Key? key, Color? color}) => Container(
    key: key,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color ?? UnitSelectPalette.card,
      border: Border.all(color: UnitSelectPalette.line),
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );

  Widget _guide() {
    final horong = widget.horongGuide;
    return ListView(
      key: const ValueKey('second-lang-guide-view'),
      padding: const EdgeInsets.all(16),
      children: [
        if (horong != null) ...[
          HorongSpeechBubble(
            title: horong.title,
            accentColor: widget.accentColor,
            child: Text(
              horong.greeting,
              style: TextStyle(
                color: SecondLanguageChrome.teacherInk,
                fontSize: 15 * _typeScale,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (horong.examPurpose.isNotEmpty) ...[
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.flag_rounded,
                        size: 18,
                        color: widget.accentColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '출제 의도',
                        style: TextStyle(
                          color: widget.accentColor,
                          fontSize: 15 * _typeScale,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    horong.examPurpose,
                    style: TextStyle(
                      color: SecondLanguageChrome.ink,
                      fontSize: 14.5 * _typeScale,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (horong.solvingSteps.isNotEmpty) ...[
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_list_numbered_rounded,
                        size: 18,
                        color: widget.accentColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '호롱이의 풀이 순서',
                        style: TextStyle(
                          color: widget.accentColor,
                          fontSize: 15 * _typeScale,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < horong.solvingSteps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: widget.accentColor.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                color: widget.accentColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              horong.solvingSteps[i],
                              style: TextStyle(
                                color: SecondLanguageChrome.ink,
                                fontSize: 14.5 * _typeScale,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (horong.listeningPoints.isNotEmpty) ...[
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.headphones_rounded,
                        size: 18,
                        color: Color(0xFF0F766E),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '청해 듣기 핵심 포인트',
                        style: TextStyle(
                          color: Color(0xFF0F766E),
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final pt in horong.listeningPoints)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        '• $pt',
                        style: TextStyle(
                          color: SecondLanguageChrome.ink,
                          fontSize: 14.5 * _typeScale,
                          height: 1.45,
                        ),
                      ),
                    ),
                ],
              ),
              color: const Color(0xFFF0FDFA),
            ),
            const SizedBox(height: 10),
          ],
          if (horong.trapPatterns.isNotEmpty) ...[
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: Color(0xFFB45309),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '자주 나오는 함정 패턴',
                        style: TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final trap in horong.trapPatterns)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        '• $trap',
                        style: TextStyle(
                          color: SecondLanguageChrome.ink,
                          fontSize: 14.5 * _typeScale,
                          height: 1.45,
                        ),
                      ),
                    ),
                ],
              ),
              color: const Color(0xFFFFFBEB),
            ),
            const SizedBox(height: 12),
          ],
        ],
        if (widget.comparisonCards.isNotEmpty) ...[
          Text(
            '쌍둥이 글자 비교',
            style: TextStyle(
              color: SecondLanguageChrome.ink,
              fontSize: 23 * _typeScale,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (final card in widget.comparisonCards) ...[
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.title,
                    style: TextStyle(
                      color: SecondLanguageChrome.ink,
                      fontSize: 16 * _typeScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final glyph in card.glyphs)
                        Container(
                          constraints: const BoxConstraints(minWidth: 58),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.accentColor.withValues(alpha: .09),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: widget.accentColor.withValues(alpha: .35),
                            ),
                          ),
                          child: Text(
                            glyph,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: SecondLanguageChrome.ink,
                              fontSize: 38 * _typeScale,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.text,
                    style: TextStyle(
                      color: SecondLanguageChrome.ink,
                      fontSize: 15 * _typeScale,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
        FilledButton(
          key: horong != null
              ? const ValueKey('second-lang-guide-start')
              : const ValueKey('second-lang-twin-start'),
          style: FilledButton.styleFrom(
            backgroundColor: widget.accentColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () => setState(() => _showGuide = false),
          child: Text(
            horong != null ? '호롱이 공략 확인 완료 · 문제 시작' : '비교 퀴즈 시작',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
        ),
      ],
    );
  }

  Widget _audioControls(ReadingQuizItem item, {bool replayMode = false}) {
    final hasAudio =
        (item.audioAsset?.trim().isNotEmpty ?? false) ||
        (item.ttsText?.trim().isNotEmpty ?? false);
    if (!hasAudio) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.tonalIcon(
              key: replayMode
                  ? const ValueKey('second-lang-transcript-replay')
                  : const ValueKey('second-lang-play-normal'),
              style: FilledButton.styleFrom(
                backgroundColor: widget.accentColor.withValues(alpha: 0.14),
                foregroundColor: SecondLanguageChrome.ink,
              ),
              onPressed: () => _speak(item),
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: Text(
                replayMode
                    ? '대본 보며 다시 듣기'
                    : (item.isListening ? '청해 듣기' : '발음 듣기'),
              ),
            ),
            OutlinedButton.icon(
              key: replayMode
                  ? const ValueKey('second-lang-transcript-replay-slow')
                  : const ValueKey('second-lang-play-slow'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SecondLanguageChrome.ink,
              ),
              onPressed: () => _speak(item, slow: true),
              icon: const Icon(Icons.slow_motion_video_rounded, size: 18),
              label: const Text('느리게 (0.8x)'),
            ),
            if (_isPlayingAudio)
              OutlinedButton.icon(
                key: const ValueKey('second-lang-play-stop'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF991B1B),
                  side: const BorderSide(color: Color(0xFFDC2626)),
                ),
                onPressed: _stopAudio,
                icon: const Icon(Icons.stop_circle_outlined, size: 18),
                label: const Text('정지'),
              ),
          ],
        ),
        if (_isPlayingAudio && !replayMode) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.graphic_eq_rounded,
                size: 16,
                color: widget.accentColor,
              ),
              const SizedBox(width: 6),
              Text(
                _playingSlow ? '느린 속도(0.8x)로 재생 중…' : '원어민 대화 재생 중…',
                style: TextStyle(
                  color: widget.accentColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _prompt(ReadingQuizItem item) => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (item.badge != null)
              Text(
                item.badge!,
                style: TextStyle(
                  color: widget.accentColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            if (item.listeningType != null && item.listeningType!.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFC4B5FD)),
                ),
                child: Text(
                  '유형 · ${item.listeningType}',
                  style: const TextStyle(
                    color: Color(0xFF5B21B6),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          item.prompt,
          style: TextStyle(
            fontSize: (item.prompt.length <= 2 ? 52.0 : 21.0) * _typeScale,
            fontWeight: FontWeight.w800,
            color: UnitSelectPalette.ink,
            height: 1.4,
          ),
        ),
        if (item.subPrompt != null) ...[
          const SizedBox(height: 10),
          Text(
            item.subPrompt!,
            style: TextStyle(
              color: UnitSelectPalette.inkSoft,
              fontSize: 15 * _typeScale,
              height: 1.4,
            ),
          ),
        ],
        if (item.isListening) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: SecondLanguageChrome.paper,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: SecondLanguageChrome.line),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.hearing_rounded,
                  size: 16,
                  color: SecondLanguageChrome.inkSoft,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '음성을 듣고 정답을 골라 주세요. 정답을 확정하면 일본어 대본과 호롱이 해설이 열립니다.',
                    style: TextStyle(
                      color: SecondLanguageChrome.inkSoft,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if ((item.audioAsset?.trim().isNotEmpty ?? false) ||
            (item.ttsText?.trim().isNotEmpty ?? false)) ...[
          const SizedBox(height: 12),
          _audioControls(item),
        ],
        if (_ttsNote case final note?) ...[
          const SizedBox(height: 8),
          Text(
            note,
            style: const TextStyle(
              color: Color(0xFF991B1B),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    ),
    key: const ValueKey('second-lang-question-pane'),
  );

  Widget _speakerBadge(ListeningTranscriptLine line) {
    final (bg, fg) = switch (line.speaker.toUpperCase()) {
      'M' => (const Color(0xFFDBEAFE), const Color(0xFF1E40AF)),
      'F' => (const Color(0xFFFCE7F3), const Color(0xFF9D174D)),
      _ => (const Color(0xFFCCFBF1), const Color(0xFF115E59)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        line.speakerLabel,
        style: TextStyle(
          color: fg,
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _listeningTranscriptCard(ReadingQuizItem item) {
    final hasLines = item.listeningLines.isNotEmpty;
    final rawTts = item.ttsText?.trim() ?? '';
    if (!hasLines && rawTts.isEmpty) return const SizedBox.shrink();

    return Container(
      key: const ValueKey('second-lang-listening-transcript'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SecondLanguageChrome.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.subtitles_rounded, size: 17, color: widget.accentColor),
              const SizedBox(width: 6),
              Text(
                '청해 원문 대본 · 한국어 해석',
                style: TextStyle(
                  color: widget.accentColor,
                  fontSize: 13.5 * _typeScale,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasLines)
            for (final line in item.listeningLines)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _speakerBadge(line),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.ja,
                            style: TextStyle(
                              color: SecondLanguageChrome.ink,
                              fontSize: 14.5 * _typeScale,
                              fontWeight: FontWeight.w800,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            line.ko,
                            style: TextStyle(
                              color: SecondLanguageChrome.inkSoft,
                              fontSize: 13 * _typeScale,
                              fontWeight: FontWeight.w600,
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
          else
            Text(
              rawTts,
              style: TextStyle(
                color: SecondLanguageChrome.ink,
                fontSize: 14.5 * _typeScale,
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
          const SizedBox(height: 4),
          _audioControls(item, replayMode: true),
        ],
      ),
    );
  }

  Widget _answers(ReadingQuizItem item) {
    final answered = _submitted >= 0;
    final correct = _submitted == item.correctIndex;
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (answered)
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('보기'),
                  selected: _showChoices,
                  onSelected: (_) => setState(() => _showChoices = true),
                ),
                ChoiceChip(
                  label: const Text('해설'),
                  selected: !_showChoices,
                  onSelected: (_) => setState(() => _showChoices = false),
                ),
              ],
            )
          else
            const Text(
              '보기',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: SecondLanguageChrome.ink,
              ),
            ),
          const SizedBox(height: 8),
          if (!answered || _showChoices)
            for (var i = 0; i < item.choices.length; i++) ...[
              OutlinedButton(
                key: ValueKey('second-lang-choice-$i'),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  foregroundColor: UnitSelectPalette.ink,
                  backgroundColor: answered && i == item.correctIndex
                      ? UnitSelectPalette.doneBg
                      : i == _pending
                      ? widget.accentColor.withValues(alpha: .13)
                      : Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                onPressed: () => _tapChoice(item, i),
                child: Text(
                  '${i + 1}. ${item.choices[i]}${!answered && _pending == i ? '\n한 번 더 눌러 확정' : ''}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16 * _typeScale,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ]
          else ...[
            Text(
              correct ? '정답이에요!' : '아쉬워요, 호롱이 해설을 확인해 보세요.',
              style: TextStyle(
                color: correct
                    ? UnitSelectPalette.doneInk
                    : const Color(0xFF991B1B),
                fontSize: 17 * _typeScale,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '정답: ${item.choices[item.correctIndex]}',
              style: TextStyle(
                color: SecondLanguageChrome.ink,
                fontSize: 15 * _typeScale,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (item.isListening) ...[
              const SizedBox(height: 10),
              _listeningTranscriptCard(item),
            ],
            const SizedBox(height: 8),
            if (widget.horongGuide != null ||
                item.isListening ||
                (item.listeningPoint?.trim().isNotEmpty ?? false) ||
                (item.trapAnalysis?.trim().isNotEmpty ?? false))
              HorongSpeechBubble(
                title: '호롱이의 체계적 해설',
                accentColor: widget.accentColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.explanation,
                      style: TextStyle(
                        color: SecondLanguageChrome.teacherInk,
                        fontSize: 14.5 * _typeScale,
                        fontWeight: FontWeight.w600,
                        height: 1.48,
                      ),
                    ),
                    if (item.listeningPoint != null &&
                        item.listeningPoint!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: const Color(0xFF99F6E4)),
                        ),
                        child: Text(
                          '핵심 포인트: ${item.listeningPoint!.trim()}',
                          style: TextStyle(
                            color: const Color(0xFF115E59),
                            fontSize: 13.5 * _typeScale,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                    if (item.trapAnalysis != null &&
                        item.trapAnalysis!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Text(
                          '오답 함정: ${item.trapAnalysis!.trim()}',
                          style: TextStyle(
                            color: const Color(0xFF991B1B),
                            fontSize: 13.5 * _typeScale,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else
              Text(
                item.explanation,
                style: TextStyle(
                  color: SecondLanguageChrome.ink,
                  fontSize: 15 * _typeScale,
                  height: 1.45,
                ),
              ),
          ],
          if (answered) ...[
            const SizedBox(height: 10),
            FilledButton(
              key: const ValueKey('second-lang-quiz-next'),
              onPressed: _next,
              child: Text(_index + 1 == _items.length ? '결과 보기' : '다음 문제'),
            ),
          ],
        ],
      ),
      key: const ValueKey('second-lang-answer-pane'),
    );
  }

  Widget _result() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                _score >= 60
                    ? Icons.emoji_events_rounded
                    : Icons.school_rounded,
                size: 44,
                color: widget.accentColor,
              ),
              const SizedBox(height: 8),
              Text(
                widget.bossMode
                    ? (_stars > 0 ? '미니 보스 클리어!' : '미니 보스 재도전')
                    : '퀴즈 완료! $_score점',
                key: const ValueKey('second-lang-quiz-score'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SecondLanguageChrome.ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (widget.bossMode) ...[
                const SizedBox(height: 8),
                Text(
                  List.generate(3, (i) => i < _stars ? '★' : '☆').join(' '),
                  key: const ValueKey('second-lang-boss-stars'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 29,
                    color: Color(0xFF936207),
                  ),
                ),
                Text(
                  '$_score점 · 최고 $_bestScore점 · 최대 $_bestCombo 콤보',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SecondLanguageChrome.ink),
                ),
                Text(
                  _stars > 0 ? '다음 단원이 열렸어요.' : '60점 이상이면 다음 단원이 열려요.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SecondLanguageChrome.inkSoft),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                '${widget.items.length}문제 중 $_correct문제 정답',
                textAlign: TextAlign.center,
                style: const TextStyle(color: SecondLanguageChrome.ink),
              ),
              if (_reviewDone)
                const Text(
                  '오답 복습을 마쳤어요.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: SecondLanguageChrome.inkSoft),
                ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (_wrong.isNotEmpty)
                    OutlinedButton(
                      onPressed: () => _restart(review: true),
                      child: const Text('오답 복습'),
                    ),
                  OutlinedButton(
                    onPressed: _restart,
                    child: const Text('다시 풀기'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('돌아가기'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (_items.isEmpty) {
      body = const Center(child: Text('출제할 문제가 아직 없습니다.'));
    } else if (_finished) {
      body = _result();
    } else if (_showGuide) {
      body = _guide();
    } else {
      final item = _items[_index];
      body = SafeArea(
        child: Column(
          children: [
            if (widget.bossMode && !_review)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: _card(
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          _index == 0 && _submitted == -1
                              ? '미니 보스 등장!'
                              : '단어 읽기 미니 보스',
                          style: TextStyle(
                            color: widget.accentColor,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(
                        '🔥 $_combo 콤보',
                        key: const ValueKey('second-lang-boss-combo'),
                        style: const TextStyle(color: SecondLanguageChrome.ink),
                      ),
                    ],
                  ),
                ),
              ),
            if (_review)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '오답 복습',
                  style: TextStyle(
                    color: SecondLanguageChrome.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            LinearProgressIndicator(
              value: (_index + 1) / _items.length,
              color: widget.accentColor,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  if (box.maxWidth >= 660) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ListView(
                            key: ValueKey('question-$_index-$_review'),
                            padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
                            children: [_prompt(item)],
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            key: ValueKey(
                              'answer-$_index-$_review-$_submitted-$_showChoices',
                            ),
                            padding: const EdgeInsets.fromLTRB(6, 12, 12, 12),
                            children: [_answers(item)],
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView(
                    key: ValueKey('single-$_index-$_review'),
                    padding: const EdgeInsets.all(12),
                    children: [
                      _prompt(item),
                      const SizedBox(height: 10),
                      _answers(item),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      );
    }

    return Theme(
      data: SecondLanguageChrome.lightTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: UnitSelectPalette.paper,
        appBar: AppBar(
          backgroundColor: SecondLanguageChrome.paper,
          foregroundColor: SecondLanguageChrome.ink,
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
          actionsIconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
          titleTextStyle: SecondLanguageChrome.titleStyle,
          leading: _everFinished
              ? BackButton(onPressed: () => Navigator.of(context).pop(true))
              : null,
          title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            if (!_finished && _hasGuide)
              TextButton.icon(
                key: const ValueKey('second-lang-toggle-guide'),
                style: SecondLanguageChrome.textButtonStyle(
                  color: widget.accentColor,
                ),
                onPressed: () {
                  _stopAudio();
                  setState(() => _showGuide = !_showGuide);
                },
                icon: Icon(
                  _showGuide
                      ? Icons.play_arrow_rounded
                      : Icons.menu_book_rounded,
                  size: 18,
                ),
                label: Text(_showGuide ? '문제로' : '호롱 공략'),
              ),
            if (!_finished && _items.isNotEmpty) ...[
              IconButton(
                tooltip: '글자 크기 줄이기',
                onPressed: _typeScale > .85
                    ? () => setState(
                        () => _typeScale = math.max(.85, _typeScale - .15),
                      )
                    : null,
                icon: const Icon(Icons.text_decrease_rounded),
              ),
              IconButton(
                tooltip: '글자 크기 키우기',
                onPressed: _typeScale < 1.45
                    ? () => setState(
                        () => _typeScale = math.min(1.45, _typeScale + .15),
                      )
                    : null,
                icon: const Icon(Icons.text_increase_rounded),
              ),
              if (!_showGuide)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      '${_index + 1} / ${_items.length}',
                      style: const TextStyle(
                        color: SecondLanguageChrome.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
        body: body,
      ),
    );
  }
}
