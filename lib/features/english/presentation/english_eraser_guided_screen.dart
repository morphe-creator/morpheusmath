import 'dart:async';

import 'package:flutter/material.dart';
import 'english_eraser_messenger.dart';
import 'english_horongi_find.dart';

/// The first guided story lesson. Other reading lessons keep their own flow.
class EnglishEraserGuidedScreen extends StatefulWidget {
  const EnglishEraserGuidedScreen({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.hotspot,
    required this.speakKorean,
    required this.speakEnglish,
    required this.stopSpeaking,
    required this.correctSound,
    this.dialogueCue,
    this.speakAs,
  });

  final String title, imageAsset;
  final Rect hotspot;
  final Future<void> Function(String) speakKorean, speakEnglish;
  final Future<void> Function() stopSpeaking, correctSound;
  final Future<void> Function(EraserSpeaker)? dialogueCue;
  final Future<void> Function(String,EraserSpeaker,bool,bool Function())? speakAs;

  @override
  State<EnglishEraserGuidedScreen> createState() =>
      _EnglishEraserGuidedScreenState();
}

const _paper = Color(0xfff7f2e7);
const _ink = Color(0xff243445);
const _muted = Color(0xff4b5d61);
const _teal = Color(0xff265943);
const _line = Color(0xffd9cfb8);
const _red = Color(0xffb92027);
const _blue = Color(0xff2372b7);
const _ruby = Color(0xffca414b);
const _soft = Color(0xfffffcf5);
const _question = 'Which eraser do you want?';
const _answerBlue = 'The blue one, please.';
const _answerRed = 'The red one, please.';
const _pleasePencil = 'A blue pencil, please.';
const _handover = 'Here you go.';

typedef _Line = ({bool student, String ko, String en});
const _dialogue = <_Line>[
  (student: false, ko: '어떤 지우개를 원해?', en: _question),
  (student: true, ko: '파란색 지우개를 부탁해.', en: _answerBlue),
  (student: false, ko: '여기, 받아.', en: _handover),
];

const _explanations = [
  '엘리아가 **Which eraser**(어떤 지우개를) **do you want?**(원해?)라고 물었지? 어떤 지우개를 고를지 묻는 말이야.',
  '학생은 **The blue one**(파란색 지우개를), **please**(부탁해)라고 답했어. **one**은 앞에 나온 **eraser**, 지우개를 대신해.',
  '엘리아가 **Here you go.**라고 했어. 물건을 건네면서 하는 **여기, 받아**라는 말이야. 단어 하나씩 옮기기보다 문장째 기억해 봐.',
];

class _EnglishEraserGuidedScreenState extends State<EnglishEraserGuidedScreen>
    with WidgetsBindingObserver {
  int _page = 0;
  int _replayIndex = 0;
  int _speechToken = 0;
  bool _speaking = false;
  bool _found = false;
  bool _hint = false;
  bool _skippedFind = false;
  int _findMisses = 0;
  int? _choice;
  final _chat = <EraserChatLine>[];
  bool _chatCues = true;

  bool get _transfer => _page == 16 || _page == 17;
  bool get _quiz => _page == 14 || _page == 16;
  int get _answer => _transfer ? 0 : 1;
  bool get _isCorrect => _choice == _answer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _recordEntry();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_listen(withCue: true));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _speechToken++;
    unawaited(_quiet(widget.stopSpeaking));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _speaking) {
      _speechToken++;
      setState(() => _speaking = false);
      unawaited(_quiet(widget.stopSpeaking));
    }
  }

  Future<void> _quiet(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Reading the bubbles and progressing remain possible without audio.
    }
  }

  _Line? get _actor {
    if (_page >= 1 && _page <= 3) return _dialogue[_page - 1];
    if (_page >= 5 && _page <= 7) return _dialogue[_page - 5];
    if (_page >= 8 && _page <= 10) return _dialogue[_page - 8];
    if (_page == 12) return _dialogue[_replayIndex];
    if (_page == 15 || _page == 17) return _dialogue.last;
    if (_quiz) {
      if (!_isCorrect) return _dialogue.first;
      return (
        student: true,
        ko: _transfer ? '빨간색 지우개를 부탁해.' : _dialogue[1].ko,
        en: _transfer ? _answerRed : _answerBlue,
      );
    }
    return null;
  }

  String get _heading => switch (_page) {
    <= 3 => '01  상황을 우리말로',
    <= 7 => '02  영어로 듣기',
    <= 10 => '03  한 문장씩 설명',
    <= 12 => '04  다시 듣기',
    13 => '05  호롱이 찾기',
    <= 15 => '06  기본 문제',
    <= 17 => '07  응용 문제',
    _ => '08  오늘 배운 말',
  };

  String get _host {
    if (_page >= 8 && _page <= 10) return _explanations[_page - 8];
    if (_quiz) {
      if (_choice == null) {
        return _transfer
            ? '이번엔 **빨간색 지우개**를 가지고 싶어. 같은 질문에 뭐라고 답해야 할까?'
            : '학생은 **파란색 지우개**를 고르고 싶어. 그림을 잘 보고 뭐라고 답할지 골라 봐.';
      }
      if (_isCorrect) {
        return _transfer
            ? '맞아! 이번엔 빨간 지우개니까 **red one**이야. 물건은 그대로이고 색만 바뀌었지?'
            : '맞아! **The blue one, please.**는 파란색 지우개를 정중하게 달라는 뜻이야.';
      }
      return switch (_choice!) {
        0 =>
          '**The red one, please.**는 빨간 지우개를 달라는 뜻이야. 이번엔 **파란색**을 원했지? 다시 골라 봐.',
        1 =>
          '**The blue one, please.**는 파란 지우개를 달라는 뜻이야. 이번엔 **빨간색**을 원했지? 다시 골라 봐.',
        _ =>
          '**A blue pencil, please.**는 파란 연필을 달라는 말이야. 엘리아는 **지우개**를 물었으니 다시 골라 봐.',
      };
    }
    return switch (_page) {
      0 => '이번엔 문구점에서 **지우개를 빌려 쓰려고 고르는 상황**이야. 한국어부터 들어보자.',
      1 || 2 || 3 => '그림을 보면서 지금 말하는 친구의 말풍선을 따라가 봐.',
      4 => '음, 빌려 쓸 지우개를 고르는 상황이네. 같은 대화를 **영어로** 들어보자!',
      5 || 6 || 7 => '이번에는 영어야. 말풍선을 보면서 한 문장씩 들어 봐.',
      11 => '이제 처음부터 다시 한번 들어볼까? 이번엔 **one**이 무엇을 뜻하는지 떠올리면서 들어 봐.',
      12 => '엘리아와 학생이 말하는 순서대로 영어를 다시 들어요.',
      13 =>
        _found
            ? '날 찾았구나! 이제 **문제**를 풀어볼까?'
            : _skippedFind
            ? '그림 놀이는 건너뛰고 문제를 풀어볼까?'
            : _hint
            ? '표시된 곳에서 나를 찾아 눌러 봐!'
            : _findMisses > 0
            ? '아직 못 찾았어. 그림을 다시 살펴봐!'
            : '이번엔 **내가 어디 숨었는지** 찾아보자. 그림에서 나를 눌러 봐!',
      15 => '엘리아가 지우개를 건네며 **Here you go.**라고 했어. 다음은 응용 문제를 풀어볼까?',
      17 => '잘 부탁했어! 엘리아가 빨간 지우개를 건네며 **Here you go.**라고 했어.',
      _ =>
        '오늘은 **Which eraser do you want?**로 묻고, **The blue/red one, please.**로 골랐어. 물건을 건넬 때는 **Here you go.**라고 해!',
    };
  }

  String get _advance => switch (_page) {
    0 => '한국어 듣기',
    3 => '어떤 상황이었지?',
    4 => '영어로 들어보기',
    7 => '한 문장씩 살펴보기',
    10 => '다시 듣기 준비',
    11 => '영어 대화 다시 듣기',
    12 => '호롱이 찾기',
    13 => '기본 문제 풀기',
    14 || 16 => '엘리아의 답 듣기',
    15 => '응용 문제 풀기',
    17 => '오늘 배운 말 정리',
    _ => '다음',
  };

  EraserSpeaker _role(_Line actor) =>
      actor.student ? EraserSpeaker.student : EraserSpeaker.elia;

  void _add(EraserSpeaker speaker, String text, [String? language]) =>
      _chat.add((speaker: speaker, text: text, language: language));

  void _recordEntry() {
    final actor = _actor;
    if (actor != null &&
        ((_page >= 1 && _page <= 3) ||
            (_page >= 5 && _page <= 7) ||
            _page == 15 ||
            _page == 17)) {
      final korean = _page <= 3;
      _add(_role(actor), korean ? actor.ko : actor.en, korean ? '한국어' : '영어');
    } else if (_quiz) {
      _add(EraserSpeaker.elia, _question, '영어');
      _add(EraserSpeaker.horongi, _host);
    } else {
      _add(EraserSpeaker.horongi, _host);
    }
  }

  Future<void> _cue(EraserSpeaker actor) async {
    if (!_chatCues) return;
    final play = widget.dialogueCue;
    if (play != null) await _quiet(() => play(actor));
  }

  EraserSpeaker get _speakingRole {
    final actor = _actor;
    if (_quiz && _choice != null) return EraserSpeaker.student;
    if (actor != null &&
        (_quiz ||
            (_page >= 1 && _page <= 3) ||
            (_page >= 5 && _page <= 7) ||
            _page == 15 ||
            _page == 17)) {
      return _role(actor);
    }
    return EraserSpeaker.horongi;
  }

  Future<void> _speakActor(String text,EraserSpeaker actor,bool korean,int token) {
    bool guard()=>mounted&&token==_speechToken;
    if(!guard())return Future<void>.value();
    final speakAs=widget.speakAs;
    if(speakAs!=null)return speakAs(text,actor,korean,guard);
    return korean?widget.speakKorean(text):widget.speakEnglish(text);
  }

  Future<void> _listen({bool withCue = false}) async {
    final token = ++_speechToken;
    final page = _page;
    if (!mounted) return;
    setState(() {
      _speaking = true;
      if (page == 12) _replayIndex = 0;
    });
    await _quiet(widget.stopSpeaking);
    if (!mounted || token != _speechToken) return;
    if (withCue && page != 12) await _cue(_speakingRole);
    if (!mounted || token != _speechToken) return;
    if (page == 12) {
      for (var i = 0; i < _dialogue.length; i++) {
        if (!mounted || token != _speechToken) break;
        setState(() => _replayIndex = i);
        if (withCue) await _cue(_role(_dialogue[i]));
        if (!mounted || token != _speechToken) break;
        await _quiet(() => _speakActor(_dialogue[i].en,_role(_dialogue[i]),false,token));
      }
    } else if (_actor case final actor? when (page >= 1 && page <= 3)) {
      await _quiet(() => _speakActor(actor.ko,_role(actor),true,token));
    } else if (_actor case final actor?
        when ((page >= 5 && page <= 7) || page == 15 || page == 17)) {
      await _quiet(() => _speakActor(actor.en,_role(actor),false,token));
    } else {
      // Korean system voices can pronounce embedded English poorly. Send
      // emphasized English fragments to the English voice separately.
      if (_quiz && (_choice == null || _isCorrect)) {
        final actor = _actor;
        if (actor != null) await _quiet(() => _speakActor(actor.en,_role(actor),false,token));
      }
      final segments = _host.split('**');
      for (final (i, text) in segments.indexed) {
        if (!mounted || token != _speechToken) break;
        if (text.trim().isEmpty) continue;
        final english = i.isOdd && !RegExp(r'[가-힣]').hasMatch(text);
        await _quiet(
          () => _speakActor(text,EraserSpeaker.horongi,!english,token),
        );
      }
    }
    if (mounted && token == _speechToken) setState(() => _speaking = false);
  }

  void _next() {
    if ((_page == 13 && !_found && !_skippedFind) ||
        (_quiz && !_isCorrect) ||
        _page == 18) {
      return;
    }
    setState(() {
      _page++;
      _choice = null;
      _replayIndex = 0;
      _recordEntry();
    });
    unawaited(_listen(withCue: true));
  }

  void _find({required bool hint}) {
    if (_page != 13 || _found || _skippedFind) return;
    if (hint) {
      setState(() => _hint = true);
      return;
    }
    setState(() {
      _found = true;
      _add(EraserSpeaker.horongi, '여기 있지!');
      _add(EraserSpeaker.horongi, _host);
    });
    _speechToken++;
    setState(() => _speaking = false);
    unawaited(() async {
      await _quiet(widget.stopSpeaking);
      await _quiet(widget.correctSound);
      if (mounted && _page == 13 && _found) unawaited(_listen(withCue: true));
    }());
  }

  void _pick(int index) {
    if (!_quiz || _isCorrect || _choice == index) return;
    setState(() {
      _choice = index;
      _add(
        EraserSpeaker.student,
        [_answerRed, _answerBlue, _pleasePencil][index],
        '영어',
      );
      _add(EraserSpeaker.horongi, _host);
    });
    if (_isCorrect) {
      final page = _page;
      _speechToken++;
      setState(() => _speaking = false);
      unawaited(() async {
        await _quiet(widget.stopSpeaking);
        await _quiet(widget.correctSound);
        if (mounted && _page == page && _isCorrect) {
          await _listen(withCue: true);
        }
      }());
      return;
    }
    unawaited(_listen(withCue: true));
  }

  Widget _illustration() => AspectRatio(
    aspectRatio: 16 / 9,
    child: LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        final target = Rect.fromLTWH(
          widget.hotspot.left * w,
          widget.hotspot.top * h,
          widget.hotspot.width * w,
          widget.hotspot.height * h,
        );

        final actor = _actor;
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_page == 13)
                HorongiTargetImage(
                  asset: widget.imageAsset,
                  target: widget.hotspot,
                  active: !_found && !_skippedFind,
                  found: _found,
                  hint: _hint && !_skippedFind,
                  onCorrect: () => _find(hint: false),
                  onMiss: () => setState(() => _findMisses++),
                  sceneLabel: '문구점에서 숨어 있는 호롱이를 찾아요',
                  hitKey: const ValueKey('eraser-hotspot'),
                  ringKey: const ValueKey('eraser-found-ring'),
                )
              else
                Image.asset(
                  widget.imageAsset,
                  fit: BoxFit.fill,
                  semanticLabel: '문구점에서 엘리아가 학생에게 지우개를 보여주는 그림',
                  errorBuilder: (_, _, _) => const ColoredBox(color: _paper),
                ),
              if (_page == 13 && _found)
                Positioned(
                  left: 6,
                  bottom: h - target.top + 4,
                  width: w * .40,
                  child: const _SceneBubble(
                    name: '호롱이',
                    line: '여기 있지!',
                    color: Color(0xffffedbd),
                  ),
                ),
              if (actor != null)
                Positioned(
                  top: 5,
                  width: w * .48,
                  left: actor.student ? w * .49 : w * .085,
                  child: _SceneBubble(
                    name: actor.student ? '학생' : '엘리아',
                    line: _page <= 3 ? actor.ko : actor.en,
                    color: actor.student
                        ? const Color(0xfffff0ce)
                        : const Color(0xffe9f4fd),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );

  Widget _scene() {
    if (!_transfer) return _illustration();
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: LayoutBuilder(
        builder: (context, box) => ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _illustration(),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  key: const ValueKey('eraser-transfer-illustration'),
                  width: double.infinity,
                  height: box.maxHeight * .43,
                  decoration: const BoxDecoration(
                    color: Color(0xffeee0c6),
                    border: Border(top: BorderSide(color: _line)),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        _eraserCard('파란 지우개', _blue, false),
                        const SizedBox(width: 12),
                        _eraserCard('빨간 지우개', _ruby, _isCorrect || _page == 17),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eraserCard(String label, Color color, bool selected) => Container(
    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
    decoration: BoxDecoration(
      color: _soft,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: selected ? _teal : _line,
        width: selected ? 3 : 1,
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 82,
          height: 42,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x331b3026),
                offset: Offset(2, 4),
                blurRadius: 2,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Text(
            'ERASER',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 10,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          label,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );

  Widget _controls() {
    const choices = [_answerRed, _answerBlue, _pleasePencil];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _heading,
                style: const TextStyle(
                  color: _teal,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('eraser-cue-toggle'),
              tooltip: _chatCues ? '말풍선 효과음 끄기' : '말풍선 효과음 켜기',
              onPressed: () => setState(() => _chatCues = !_chatCues),
              color: _teal,
              icon: Icon(
                _chatCues ? Icons.music_note_rounded : Icons.music_off_rounded,
              ),
            ),
            IconButton(
              key: const ValueKey('eraser-listen'),
              tooltip: _speaking ? '듣기 중지' : '다시 듣기',
              color: _teal,
              onPressed: () {
                if (!_speaking) {
                  unawaited(_listen());
                } else {
                  _speechToken++;
                  setState(() => _speaking = false);
                  unawaited(_quiet(widget.stopSpeaking));
                }
              },
              icon: Icon(
                _speaking
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_outlined,
              ),
            ),
          ],
        ),
        if (_quiz)
          const Padding(
            padding: EdgeInsets.only(bottom: 5),
            child: Text(
              _question,
              style: TextStyle(
                color: _ink,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        EraserMessenger(
          key: const ValueKey('eraser-messenger'),
          lines: List.unmodifiable(_chat),
          sceneAsset: widget.imageAsset,
          height: _quiz
              ? 126
              : MediaQuery.sizeOf(
                  context,
                ).height.clamp(160.0, 266.0).toDouble(),
        ),
        if (_quiz) ...[
          const SizedBox(height: 8),
          for (final (i, option) in choices.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: OutlinedButton(
                key: ValueKey('eraser-option-$i'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  disabledForegroundColor: _ink,
                  alignment: Alignment.centerLeft,
                  backgroundColor: _choice != i
                      ? _soft
                      : _isCorrect
                      ? const Color(0xffd9efe1)
                      : const Color(0xffffe4df),
                  disabledBackgroundColor: _choice == i
                      ? const Color(0xffd9efe1)
                      : _soft,
                  side: BorderSide(
                    color: _choice != i
                        ? _line
                        : _isCorrect
                        ? _teal
                        : _red,
                  ),
                  minimumSize: const Size(0, 42),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                onPressed: _isCorrect ? null : () => _pick(i),
                child: Text(
                  '${i + 1}.  $option',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
        if (_page == 18)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
              '묻기  →  고르기  →  건네기',
              style: TextStyle(color: _muted, fontWeight: FontWeight.w800),
            ),
          ),
      ],
    );
  }

  Widget _actions() {
    if (_page == 18) {
      return FilledButton.icon(
        key: const ValueKey('eraser-map'),
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.map_outlined),
        label: const Text('맵으로 돌아가기'),
        style: FilledButton.styleFrom(
          backgroundColor: _teal,
          foregroundColor: Colors.white,
        ),
      );
    }
    return Row(
      children: [
        if (_page == 13 && !_found && !_skippedFind) ...[
          Expanded(
            child: OutlinedButton.icon(
              key: const ValueKey('eraser-hint'),
              onPressed: _hint ? null : () => _find(hint: true),
              icon: const Icon(Icons.help_outline),
              label: const Text('힌트 보기'),
              style: OutlinedButton.styleFrom(foregroundColor: _teal),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextButton(
              key: const ValueKey('eraser-find-skip'),
              onPressed: () => setState(() => _skippedFind = true),
              child: const Text('건너뛰기'),
            ),
          ),
        ] else
          const Spacer(),
        if (_page != 13 || _found || _skippedFind)
          Flexible(
            flex: 2,
            child: FilledButton.icon(
              key: const ValueKey('eraser-next'),
              onPressed: _quiz && !_isCorrect ? null : _next,
              label: Text(
                _quiz && !_isCorrect ? '보기를 먼저 골라 주세요' : _advance,
                textAlign: TextAlign.center,
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              style: FilledButton.styleFrom(
                backgroundColor: _teal,
                foregroundColor: Colors.white,
                disabledForegroundColor: _muted,
                disabledBackgroundColor: const Color(0xffe8e3d5),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    appBar: AppBar(
      title: Text('초2 · ${widget.title}'),
      backgroundColor: _paper,
      foregroundColor: _ink,
      iconTheme: const IconThemeData(color: _ink),
      titleTextStyle:
          (Theme.of(context).textTheme.titleLarge ?? const TextStyle())
              .copyWith(color: _ink, fontSize: 18, fontWeight: FontWeight.w900),
      surfaceTintColor: Colors.transparent,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Center(
            child: Text(
              '${_page + 1} / 19',
              style: const TextStyle(color: _teal, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 720;
          final scene = _scene();
          final controls = _controls();
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 10, child: Center(child: scene)),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 9,
                              child: SingleChildScrollView(
                                key: ValueKey('eraser-controls-$_page'),
                                padding: const EdgeInsets.only(bottom: 8),
                                child: controls,
                              ),
                            ),
                          ],
                        )
                      : SingleChildScrollView(
                          key: ValueKey('eraser-portrait-$_page'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              scene,
                              const SizedBox(height: 6),
                              controls,
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 3),
                _actions(),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _SceneBubble extends StatelessWidget {
  const _SceneBubble({
    required this.name,
    required this.line,
    required this.color,
  });
  final String name, line;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: _teal,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              line,
              style: const TextStyle(
                color: _ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
      CustomPaint(size: const Size(15, 8), painter: _BubbleTail(color)),
    ],
  );
}

class _BubbleTail extends CustomPainter {
  const _BubbleTail(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * .48, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BubbleTail oldDelegate) => oldDelegate.color != color;
}
