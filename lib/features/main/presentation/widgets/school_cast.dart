import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

enum SchoolCast { eunseol, heukseol, dad }

abstract final class SchoolCastAssets {
  static const eunseolSd = 'assets/image/cast/eunseol_sd.webp';
  static const eunseolCounsel = 'assets/image/cast/eunseol_counsel.webp';
  static const heukseolSd = 'assets/image/cast/heukseol_sd.webp';
  static const heukseolCounsel = 'assets/image/cast/heukseol_counsel.webp';
  static const heukseolCouncil = 'assets/image/intro/heukseol_council.webp';
  static const dadSd = 'assets/image/cast/appanyang_sd.webp';
  static const eunseolStory = 'assets/image/cast/eunseol_story.webp';
  static const heukseolStory = 'assets/image/cast/heukseol_story.webp';
  static const eunseolStudentId = 'assets/image/cast/eunseol_student_id.webp';
  static const heukseolStudentId = 'assets/image/cast/heukseol_student_id.webp';
  static const dadStory = 'assets/image/cast/appanyang_story.webp';

  static String sdOf(SchoolCast cast) => switch (cast) {
        SchoolCast.eunseol => eunseolSd,
        SchoolCast.heukseol => heukseolSd,
        SchoolCast.dad => dadSd,
      };

  static String storyOf(SchoolCast cast) => switch (cast) {
        SchoolCast.eunseol => eunseolStory,
        SchoolCast.heukseol => heukseolStory,
        SchoolCast.dad => dadStory,
      };
}

List<String> mathResultLines(SchoolCast cast, String grade) {
  final g = grade.toUpperCase();
  return switch ((cast, g)) {
    (SchoolCast.dad, 'S') => [
        '잘하셨군요. 오늘의 흐름이 아주 좋아요.',
        '이 페이스라면 다음 단원도 든든합니다.',
      ],
    (SchoolCast.dad, 'A') => [
        '잘했어요. 조금만 더 다듬으면 S가 됩니다.',
        '점수가 좋았어요. 이 감각을 기억해 두세요.',
      ],
    (SchoolCast.dad, 'B') => [
        '괜찮습니다. 약한 곳만 다시 보면 됩니다.',
        '오늘은 여기까지도 충분한 하루입니다.',
      ],
    (SchoolCast.dad, _) => [
        '결과가 아쉽다고 스스로를 탓하지 말아요.',
        '천천히 다시 가면 분명 열립니다.',
      ],
    (SchoolCast.heukseol, 'S') => [
        '흥. 이 정도는 기본이지.',
        '잘했어. 뭐, 괜찮아. 여기까지.',
      ],
    (SchoolCast.heukseol, 'A') => [
        '나쁘지 않아. 방심은 말고.',
        'S가 코앞이야. 게으름만 피우지 마.',
      ],
    (SchoolCast.heukseol, 'B') => [
        '중간은 했군. 만족할 거야?',
        '틀린 문항, 다시 보면 숨이 트인다.',
      ],
    (SchoolCast.heukseol, _) => [
        '다시 해. 변명은 거절.',
        '이 성적은 네가 낼 수 있어.',
      ],
    (SchoolCast.eunseol, 'S') => [
        '진짜 정말 잘했어. 나도 기뻐.',
        '반짝인다. 오늘 너 멋있었어.',
      ],
    (SchoolCast.eunseol, 'A') => [
        '거의 다 왔어. 조금만 더 같이 가자.',
        '실력이 보여. 다음에는 잘할 거야.',
      ],
    (SchoolCast.eunseol, 'B') => [
        '괜찮아. 같이 틀린 것만 짚어보자.',
        '여기까지 와 준 게 제일 좋아.',
      ],
    (SchoolCast.eunseol, _) => [
        '힘들었지? 그래도 여기까지 온 거야.',
        '나랑 천천히 할게. 다시 해보자.',
      ],
  };
}

SchoolCast resultSpeakerForGrade(String grade) =>
    switch (grade.toUpperCase()) {
      'S' => SchoolCast.eunseol,
      'A' => SchoolCast.dad,
      'B' => SchoolCast.heukseol,
      _ => SchoolCast.dad,
    };

class SchoolSpeechBubble extends StatelessWidget {
  const SchoolSpeechBubble({
    super.key,
    required this.text,
    this.maxWidth = 220,
  });

  final String text;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xF2FFF8E7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF8D6E4A), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF3A2A16),
              fontWeight: FontWeight.w700,
              fontSize: 12,
              height: 1.25,
            ),
          ),
        ),
      ),
    );
  }
}

/// SD sprite on a chair seat. Tap: flip + cycle speech.
/// 교탁 uses standing [ClassroomTeacher] sprites, not 아빠냥.
class ClassroomCastHotspot extends StatefulWidget {
  const ClassroomCastHotspot({
    super.key,
    required this.cast,
    required this.lines,
    this.forcedLine,
    this.alignBubble = Alignment.topCenter,
    this.spriteAsset,
    this.sitCrop = false,
  });

  final SchoolCast cast;
  final List<String> lines;
  final String? forcedLine;
  final Alignment alignBubble;
  /// School-hub override (e.g. council standing). Counsel/intro use [storyOf]. Seats keep SD.
  final String? spriteAsset;
  /// Crop a standing sprite so the chair seat shows bust/torso, not full height.
  final bool sitCrop;

  @override
  State<ClassroomCastHotspot> createState() => ClassroomCastHotspotState();
}

class ClassroomCastHotspotState extends State<ClassroomCastHotspot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn;
  int _line = 0;
  bool _show = false;

  @override
  void initState() {
    super.initState();
    _turn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ClassroomCastHotspot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.forcedLine != null &&
        widget.forcedLine != oldWidget.forcedLine) {
      setState(() => _show = true);
    }
  }

  Future<void> speak([String? line]) async {
    if (line != null) {
      setState(() => _show = true);
    } else {
      await _onTap();
    }
  }

  Future<void> _onTap() async {
    if (widget.lines.isEmpty) return;
    setState(() {
      _show = true;
      _line = (_line + 1) % widget.lines.length;
    });
    await _turn.forward(from: 0);
    if (mounted) _turn.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.forcedLine ??
        (widget.lines.isEmpty ? '' : widget.lines[_line]);
    return HubTapObject(
      haptic: HubHapticKind.selection,
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: _turn,
        builder: (context, child) {
          final flip = math.cos(_turn.value * math.pi);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY((1 - flip) * 0.08)
              ..scaleByDouble(flip.abs().clamp(0.12, 1.0), 1.0, 1.0, 1.0),
            child: child,
          );
        },
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              child: ClipRect(
                child: Image.asset(
                  widget.spriteAsset ?? SchoolCastAssets.sdOf(widget.cast),
                  fit: widget.sitCrop ? BoxFit.cover : BoxFit.contain,
                  alignment: widget.sitCrop
                      ? const Alignment(0, -0.55)
                      : Alignment.bottomCenter,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
            if (_show && text.isNotEmpty)
              Align(
                alignment: widget.alignBubble,
                child: Transform.translate(
                  offset: const Offset(0, -6),
                  child: SchoolSpeechBubble(text: text),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
