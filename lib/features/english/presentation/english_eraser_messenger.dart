import 'package:flutter/material.dart';

enum EraserSpeaker { horongi, elia, student }

typedef EraserChatLine = ({
  EraserSpeaker speaker,
  String text,
  String? language,
});

/// An independent history pane keeps the surrounding lesson and controls usable.
class EraserMessenger extends StatefulWidget {
  const EraserMessenger({
    super.key,
    required this.lines,
    required this.sceneAsset,
    required this.height,
  });

  final List<EraserChatLine> lines;
  final String sceneAsset;
  final double height;

  @override
  State<EraserMessenger> createState() => _EraserMessengerState();
}

class _EraserMessengerState extends State<EraserMessenger> {
  final _scroll = ScrollController();

  void _follow() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }
  });

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(EraserMessenger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lines.length != widget.lines.length) _follow();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: widget.height,
    decoration: BoxDecoration(
      color: const Color(0xfffffcf5),
      border: Border.all(color: const Color(0xffddd2bb)),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(10, 4, 10, 2),
          child: Text(
            '대화 기록 · 위로 올려 다시 보기',
            style: TextStyle(
              color: Color(0xff4b5d61),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Scrollbar(
            controller: _scroll,
            child: SingleChildScrollView(
              key: const ValueKey('eraser-messenger-scroll'),
              controller: _scroll,
              primary: false,
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(8, 2, 11, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final line in widget.lines)
                    _Message(line: line, sceneAsset: widget.sceneAsset),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.line, required this.sceneAsset});

  final EraserChatLine line;
  final String sceneAsset;

  @override
  Widget build(BuildContext context) {
    final actor = line.speaker;
    final student = actor == EraserSpeaker.student;
    final (name, bubble, accent) = switch (actor) {
      EraserSpeaker.horongi => (
        '호롱이',
        const Color(0xffffefbd),
        const Color(0xff69490b),
      ),
      EraserSpeaker.elia => (
        '엘리아',
        const Color(0xffe6f2fb),
        const Color(0xff235478),
      ),
      EraserSpeaker.student => (
        '학생',
        const Color(0xffe7f1e3),
        const Color(0xff315b42),
      ),
    };
    final spans = [
      for (final (i, part) in line.text.split('**').indexed)
        TextSpan(
          text: part,
          style: i.isOdd
              ? TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  backgroundColor: Colors.white.withValues(alpha: .48),
                )
              : null,
        ),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: student
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!student) ...[
            _Avatar(actor: actor, name: name, sceneAsset: sceneAsset),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: bubble,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(12),
                  topRight: const Radius.circular(12),
                  bottomLeft: Radius.circular(student ? 12 : 3),
                  bottomRight: Radius.circular(student ? 3 : 12),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.language == null ? name : '$name · ${line.language}',
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text.rich(
                    TextSpan(children: spans),
                    style: const TextStyle(
                      color: Color(0xff243445),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (student) ...[
            const SizedBox(width: 6),
            _Avatar(actor: actor, name: name, sceneAsset: sceneAsset),
          ],
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.actor,
    required this.name,
    required this.sceneAsset,
  });

  final EraserSpeaker actor;
  final String name, sceneAsset;

  @override
  Widget build(BuildContext context) {
    const size = 32.0;
    final student = actor == EraserSpeaker.student;
    Widget fallback() => Center(
      child: Text(
        name.substring(0, 1),
        style: const TextStyle(
          color: Color(0xff243445),
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: ColoredBox(
            color: const Color(0xffede6d6),
            child: actor == EraserSpeaker.horongi
                ? Image.asset(
                    'assets/english_reading/game_horongi.webp',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback(),
                  )
                : Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned(
                        // Crop a face from the same scene the child is looking at.
                        left: size / 2 - 170 * (student ? .77 : .35),
                        top: size / 2 - 95.625 * (student ? .285 : .32),
                        width: 170,
                        height: 95.625,
                        child: Image.asset(
                          sceneAsset,
                          fit: BoxFit.fill,
                          errorBuilder: (_, _, _) => fallback(),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
