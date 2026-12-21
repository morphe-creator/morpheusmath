/// 듣기(원어민 TTS 보통/느리게) · 말하기(기기 녹음 · 내 목소리 비교 · 선택적 STT) 공용 패널.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';
import 'package:morpheusmath/templates/unit_select/unit_select_split_view.dart';

class SpeakingPracticePanel extends StatefulWidget {
  const SpeakingPracticePanel({
    super.key,
    required this.clipId,
    required this.targetJapanese,
    required this.pronunciationGuide,
    required this.ttsClient,
    required this.recorderService,
    this.accentColor = const Color(0xFF2B6CB0),
    this.onPractice,
    this.compact = false,
  });

  final String clipId;
  final String targetJapanese;
  final String pronunciationGuide;
  final JapaneseTtsClient ttsClient;
  final PronunciationRecorderService recorderService;
  final Color accentColor;
  final VoidCallback? onPractice;

  /// true면 듣기 버튼 없이 「따라 말하기 · 녹음」 한 줄 슬림 바로 그린다.
  /// (듣기 보통/느리게는 호롱이 말풍선 바로 아래에 따로 둔다.)
  final bool compact;

  @override
  State<SpeakingPracticePanel> createState() => _SpeakingPracticePanelState();
}

class _SpeakingPracticePanelState extends State<SpeakingPracticePanel> {
  bool _isRecording = false;
  bool _isListeningStt = false;
  String? _recordedPath;
  String? _statusMessage;
  String? _sttText;

  @override
  void didUpdateWidget(covariant SpeakingPracticePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clipId != widget.clipId) {
      _recordedPath = null;
      _statusMessage = null;
      _sttText = null;
    }
  }

  Future<void> _speak({required bool slow}) async {
    final ok = slow
        ? await widget.ttsClient.speakSlow(widget.targetJapanese)
        : await widget.ttsClient.speakNormal(widget.targetJapanese);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _statusMessage =
            '이 기기에는 일본어 음성(ja-JP)이 없어 발음 표기("${widget.pronunciationGuide}")를 보고 연습해 주세요.';
      });
    } else {
      widget.onPractice?.call();
      setState(() {
        _statusMessage = slow ? '느리게(0.65x) 재생했어요.' : '원어민 속도로 재생했어요.';
      });
    }
  }

  Future<void> _toggleRecord() async {
    if (_isRecording) {
      final path = await widget.recorderService.stopRecording();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _recordedPath = path;
        _statusMessage = path != null
            ? '녹음 완료! 내 발음을 듣고 원어민 발음과 비교해 보세요.'
            : '녹음 파일을 저장하지 못했어요. 다시 시도해 주세요.';
      });
      return;
    }

    final status = await widget.recorderService.startRecording(widget.clipId);
    if (!mounted) return;
    switch (status) {
      case RecordingStartStatus.started:
        setState(() {
          _isRecording = true;
          _statusMessage =
              '녹음 중... "${widget.pronunciationGuide}" 라고 또박또박 말해 보세요.';
        });
      case RecordingStartStatus.permissionDenied:
        setState(() {
          _statusMessage = '마이크 권한이 필요합니다. 기기 설정에서 마이크를 허용해 주세요.';
        });
      case RecordingStartStatus.unsupported:
        setState(() {
          _statusMessage = '현재 환경에서는 마이크 녹음이 지원되지 않습니다.';
        });
      case RecordingStartStatus.error:
        setState(() {
          _statusMessage = '녹음을 시작할 수 없어요. 다른 앱이 마이크를 사용 중인지 확인해 주세요.';
        });
    }
  }

  Future<void> _playMine() async {
    final path = _recordedPath;
    if (path == null) return;
    final ok = await widget.recorderService.playRecording(path);
    if (!mounted) return;
    if (ok) widget.onPractice?.call();
    setState(() {
      _statusMessage = ok ? '내 녹음을 재생하고 있어요.' : '녹음 재생에 실패했어요.';
    });
  }

  Future<void> _compareWithNative() async {
    final path = _recordedPath;
    await _speak(slow: false);
    if (!mounted || path == null) return;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await widget.recorderService.playRecording(path);
    if (!mounted) return;
    setState(() {
      _statusMessage = '원어민 발음 → 내 발음 순서로 비교 재생했어요.';
    });
  }

  Future<void> _toggleStt() async {
    if (_isListeningStt) {
      await widget.recorderService.stopJapaneseStt();
      if (mounted) setState(() => _isListeningStt = false);
      return;
    }
    setState(() {
      _isListeningStt = true;
      _sttText = null;
      _statusMessage = '일본어 음성 인식을 듣고 있어요...';
    });
    final ok = await widget.recorderService.startJapaneseStt(
      onResult: (text, isFinal) {
        if (!mounted) return;
        setState(() {
          _sttText = text;
          if (isFinal) _isListeningStt = false;
        });
      },
      onError: (msg) {
        if (!mounted) return;
        setState(() {
          _isListeningStt = false;
          _statusMessage = '음성 인식 안내: $msg';
        });
      },
    );
    if (!ok && mounted) {
      setState(() {
        _isListeningStt = false;
        _statusMessage = '이 기기에서는 일본어 음성 인식이 지원되지 않아요. 녹음 비교 기능을 이용해 주세요.';
      });
    }
  }

  Widget _buildCompact(BuildContext context) {
    return Container(
      key: const ValueKey('second-lang-speaking-compact'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: UnitSelectPalette.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: UnitSelectPalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                _isRecording ? Icons.graphic_eq_rounded : Icons.mic_none_rounded,
                color: _isRecording
                    ? const Color(0xFFDC2626)
                    : widget.accentColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '따라 말하기 · 녹음',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: UnitSelectPalette.ink,
                  ),
                ),
              ),
              FilledButton.icon(
                key: const ValueKey('second-lang-record-btn'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: _isRecording
                      ? const Color(0xFFDC2626)
                      : widget.accentColor,
                ),
                onPressed: _toggleRecord,
                icon: Icon(
                  _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 18,
                ),
                label: Text(_isRecording ? '녹음 중지' : '녹음'),
              ),
              if (_recordedPath != null) ...[
                IconButton(
                  key: const ValueKey('second-lang-play-mine'),
                  tooltip: '내 녹음 듣기',
                  visualDensity: VisualDensity.compact,
                  onPressed: _playMine,
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  color: widget.accentColor,
                ),
                IconButton(
                  key: const ValueKey('second-lang-compare-btn'),
                  tooltip: '원어민과 비교',
                  visualDensity: VisualDensity.compact,
                  onPressed: _compareWithNative,
                  icon: const Icon(Icons.compare_arrows_rounded),
                  color: widget.accentColor,
                ),
              ],
            ],
          ),
          if (_statusMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 2),
              child: Text(
                _statusMessage!,
                key: const ValueKey('second-lang-speaking-status'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: UnitSelectPalette.inkSoft,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) return _buildCompact(context);
    final sttMatched =
        _sttText != null &&
        _sttText!.trim().isNotEmpty &&
        (_sttText!.contains(widget.targetJapanese) ||
            widget.targetJapanese.contains(_sttText!.trim()));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UnitSelectPalette.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: UnitSelectPalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.record_voice_over_rounded,
                color: widget.accentColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                '듣기 · 말하기 발음 연습',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: UnitSelectPalette.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                key: const ValueKey('second-lang-tts-normal'),
                onPressed: () => _speak(slow: false),
                icon: const Icon(Icons.volume_up_rounded, size: 18),
                label: const Text('듣기 (1.0x)'),
              ),
              OutlinedButton.icon(
                key: const ValueKey('second-lang-tts-slow'),
                onPressed: () => _speak(slow: true),
                icon: const Icon(Icons.slow_motion_video_rounded, size: 18),
                label: const Text('느리게 (0.65x)'),
              ),
              FilledButton.icon(
                key: const ValueKey('second-lang-record-btn'),
                style: FilledButton.styleFrom(
                  backgroundColor: _isRecording
                      ? const Color(0xFFDC2626)
                      : widget.accentColor,
                ),
                onPressed: _toggleRecord,
                icon: Icon(
                  _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 18,
                ),
                label: Text(_isRecording ? '녹음 중지' : '내 발음 녹음'),
              ),
              if (_recordedPath != null) ...[
                OutlinedButton.icon(
                  key: const ValueKey('second-lang-play-mine'),
                  onPressed: _playMine,
                  icon: const Icon(Icons.headphones_rounded, size: 18),
                  label: const Text('내 녹음 듣기'),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('second-lang-compare-btn'),
                  onPressed: _compareWithNative,
                  icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                  label: const Text('원어민과 비교'),
                ),
              ],
              OutlinedButton.icon(
                key: const ValueKey('second-lang-stt-btn'),
                onPressed: _toggleStt,
                icon: Icon(
                  _isListeningStt
                      ? Icons.hearing_rounded
                      : Icons.translate_rounded,
                  size: 18,
                ),
                label: Text(_isListeningStt ? '인식 중...' : '음성 인식(선택)'),
              ),
            ],
          ),
          if (_sttText != null && _sttText!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: sttMatched
                    ? UnitSelectPalette.doneBg
                    : UnitSelectPalette.todoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                sttMatched
                    ? '인식 결과: "$_sttText" — 목표 발음과 일치해요!'
                    : '인식 결과: "$_sttText" (목표: ${widget.targetJapanese})',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: sttMatched
                      ? UnitSelectPalette.doneInk
                      : UnitSelectPalette.ink,
                ),
              ),
            ),
          ],
          if (_statusMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _statusMessage!,
              key: const ValueKey('second-lang-speaking-status'),
              style: const TextStyle(
                fontSize: 12.5,
                color: UnitSelectPalette.inkSoft,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
