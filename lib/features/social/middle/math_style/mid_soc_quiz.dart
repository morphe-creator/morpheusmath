/// 중등 사회 공통: 단원 문제 DB(마무리 · 개념별 연습)와 풀이 화면.
///
/// - 원본: `batch/content/quiz/<단원>.json`(사람이 고치는 곳, 형식은 content/quiz/README.md) →
///   `tool/quiz_build.py` 가 `units/<u>_math/<u>_quiz.g.dart` 를 만든다(생성 파일, 손대지 않음).
/// - 종류: 5지선다(choice) · ㄱㄴㄷ(abc: ㄱ 쉬움 · ㄴ 보통 · ㄷ 어려움, 선지 고정) · 주관식(short, 비슷한 답 목록) · O/X(ox, 개념별 연습).
/// - 쓰임: `final`(단원 마무리) · `practice`(개념별 연습, `concept` 태그로 묶음). 둘은 겹치지 않는다.
/// - 단원 마무리: 처음 들어갈 때 가운데 팝업에서 10 · 15 · 20문항을 고른다(DB 보다 많은 수는 못 고름).
///   다시 풀 때도 같은 팝업, 바로 전 세트와 겹치지 않게 뽑는다. 별은 문항 수와 상관없이 정답률로.
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart' show MidSocHorongMood;
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mid_soc_source.dart';

enum MidSocQuizType { choice, abc, short, ox }

/// ㄱㄴㄷ 문항의 진술 하나.
class MidSocAbcItem {
  const MidSocAbcItem(this.text, this.truth, this.explain);
  final String text;
  final bool truth;
  final String explain;
}

/// ㄱㄴㄷ 고정 선지: ① ㄱ ② ㄷ ③ ㄱ, ㄴ ④ ㄴ, ㄷ ⑤ ㄱ, ㄴ, ㄷ.
const kMidSocAbcChoices = ['ㄱ', 'ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'];
const _abcPatterns = [
  [true, false, false],
  [false, false, true],
  [true, true, false],
  [false, true, true],
  [true, true, true],
];

/// ㄱㄴㄷ 참·거짓 꼴이 몇 번 선지인지(없으면 -1).
int midSocAbcAnswer(List<bool> t) => _abcPatterns.indexWhere((p) => p[0] == t[0] && p[1] == t[1] && p[2] == t[2]);

class MidSocQuizQ {
  const MidSocQuizQ({
    required this.id,
    required this.type,
    required this.use,
    required this.concept,
    required this.question,
    required this.explain,
    this.choices = const [],
    this.answer = 0,
    this.accept = const [],
    this.why = const [],
    this.abc = const [],
    this.source,
    this.from,
  });

  final String id;
  final MidSocQuizType type;

  /// `final` · `practice`.
  final String use;

  /// 개념(차시) 태그, 예 `l1`.
  final String concept;
  final String question;
  final String explain;

  /// choice: 보기 5개, ox: ['O', 'X'].
  final List<String> choices;

  /// choice · ox · abc: 정답 번호(0부터). short 는 쓰지 않음.
  final int answer;

  /// short: 정답과 비슷한 답(첫째가 대표 답).
  final List<String> accept;

  /// choice: 보기마다 왜 맞고 왜 틀리는지(없으면 빈 목록).
  final List<String> why;
  final List<MidSocAbcItem> abc;

  /// 왼쪽에 보여 줄 자료(지도 · 그래프 · 표 · 사례).
  final MidSocSource? source;

  /// 옛 16문항 풀에서 왔으면 그 id.
  final String? from;

  List<String> get shownChoices => type == MidSocQuizType.abc ? kMidSocAbcChoices : choices;

  static String _norm(String s) => s.replaceAll(RegExp(r'[\s·,.()「」\-]'), '').toLowerCase();

  bool isRight({int? pick, String? text}) {
    if (type == MidSocQuizType.short) {
      final t = _norm(text ?? '');
      return t.isNotEmpty && accept.any((a) => _norm(a) == t);
    }
    return pick == answer;
  }
}

class MidSocQuizBank {
  const MidSocQuizBank({required this.unitId, required this.items});
  final String unitId;
  final List<MidSocQuizQ> items;

  List<MidSocQuizQ> get finals => [for (final q in items) if (q.use == 'final') q];
  List<MidSocQuizQ> practice(String concept) => [for (final q in items) if (q.use == 'practice' && q.concept == concept) q];
}

/// 정답률로 별(과학 단원 종합과 같은 3단계: 다 맞히면 ★3, 오답 20% 이하 ★2, 나머지 ★1).
int midSocQuizStars(int right, int total) {
  if (total <= 0) return 0;
  final wrongRate = (total - right) / total;
  return wrongRate == 0 ? 3 : (wrongRate <= .2 ? 2 : 1);
}

/// 마무리 세트 뽑기: [n]문항, [avoid](바로 전 세트)와 겹치지 않게(모자라면 그때만 겹침 허용),
/// ㄱㄴㄷ 은 10문항당 2~3개 · 주관식 1~2개, 나머지 5지선다. 개념(차시)이 고루 섞이게.
List<MidSocQuizQ> midSocPickFinal(List<MidSocQuizQ> pool, int n, {Set<String> avoid = const {}, Random? rng}) {
  final r = rng ?? Random();
  List<MidSocQuizQ> of(MidSocQuizType t) {
    final fresh = [for (final q in pool) if (q.type == t && !avoid.contains(q.id)) q]..shuffle(r);
    final old = [for (final q in pool) if (q.type == t && avoid.contains(q.id)) q]..shuffle(r);
    return [...fresh, ...old];
  }

  final abc = of(MidSocQuizType.abc), short = of(MidSocQuizType.short), choice = of(MidSocQuizType.choice);
  final wantAbc = min(abc.length, (n * .25).round().clamp(2, 5));
  final wantShort = min(short.length, (n * .12).round().clamp(1, 3));
  final out = <MidSocQuizQ>[...abc.take(wantAbc), ...short.take(wantShort)];
  // 5지선다는 개념을 돌아가며 뽑는다(바로 전 세트에 없던 것 먼저).
  for (final fresh in [true, false]) {
    final byConcept = <String, List<MidSocQuizQ>>{};
    for (final q in choice) {
      if (avoid.contains(q.id) != fresh) byConcept.putIfAbsent(q.concept, () => []).add(q);
    }
    final keys = byConcept.keys.toList()..sort();
    var k = 0;
    while (out.length < n && byConcept.values.any((l) => l.isNotEmpty)) {
      final l = byConcept[keys[k++ % keys.length]]!;
      if (l.isNotEmpty) out.add(l.removeAt(0));
    }
  }
  for (final rest in [abc.skip(wantAbc), short.skip(wantShort)]) {
    for (final q in rest) {
      if (out.length >= n) break;
      out.add(q);
    }
  }
  out.shuffle(r);
  // 주관식은 끝 쪽에.
  out.sort((a, b) => (a.type == MidSocQuizType.short ? 1 : 0) - (b.type == MidSocQuizType.short ? 1 : 0));
  return out.take(n).toList();
}

/// 문항 수 고르기(가운데 팝업). 고른 수 또는 null(닫음).
Future<int?> showMidSocQuizCountDialog(BuildContext context, {required int poolSize, required int accent, String title = '몇 문항 풀까요?'}) {
  return showDialog<int>(
    context: context,
    builder: (ctx) {
      final h = MediaQuery.sizeOf(ctx).height;
      final tight = h < 420;
      return Dialog(
        key: const ValueKey('msoc-quiz-count'),
        insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: tight ? 12 : 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: EdgeInsets.fromLTRB(22, tight ? 14 : 22, 22, tight ? 12 : 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: TextStyle(fontSize: tight ? 19 : 22, fontWeight: FontWeight.w900, color: StudyColors.ink)),
                SizedBox(height: tight ? 4 : 8),
                Text('문제 은행 $poolSize문항 가운데에서 뽑아요. 별은 정답률로 매겨요.',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: StudyColors.inkSoft)),
                SizedBox(height: tight ? 10 : 16),
                Row(
                  children: [
                    for (final n in const [10, 15, 20]) ...[
                      if (n != 10) const SizedBox(width: 10),
                      Expanded(
                        child: MidSocButton(
                          key: ValueKey('msoc-quiz-count-$n'),
                          label: '$n문항${n == 10 ? ' (기본)' : ''}',
                          filled: n == 10,
                          accent: accent,
                          minHeight: tight ? 48 : 58,
                          onTap: n > poolSize ? null : () => Navigator.of(ctx).pop(n),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: tight ? 6 : 10),
                TextButton(
                  key: const ValueKey('msoc-quiz-count-cancel'),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('나중에', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// 마무리(또는 개념별 연습) 풀이 화면.
class MidSocQuizScreen extends StatefulWidget {
  const MidSocQuizScreen({
    super.key,
    required this.title,
    required this.unitId,
    required this.bank,
    required this.accent,
    required this.onFinished,
    this.concept,
    this.seed,
    this.initialCount,
    this.wrongNoteSubject,
  });

  final String title;
  final String unitId;
  final MidSocQuizBank bank;
  final int accent;

  /// null 이면 단원 마무리, 있으면 그 개념의 연습(5~6문항, 문항 수 고르기 없음).
  final String? concept;

  /// 끝낼 때(별 0~3). 별 1 이상이면 노드 끝냄.
  final ValueChanged<int> onFinished;

  /// 시험용 고정 씨앗.
  final int? seed;

  /// 시험용: 팝업 없이 바로 이 수로 시작.
  final int? initialCount;
  final String? wrongNoteSubject;

  @override
  State<MidSocQuizScreen> createState() => _MidSocQuizScreenState();
}

class _MidSocQuizScreenState extends State<MidSocQuizScreen> {
  List<MidSocQuizQ> _set = const [];
  int _i = 0;
  int? _pick;
  bool _checked = false;

  /// 두 번 터치 확정: 첫 터치 때 「한 번 더 누르면 확정」 안내를 보여 준다. 처음 [_hintMax]번만(기기에 횟수 저장).
  static const String _hintKey = 'mid_soc_quiz_double_tap_hint_count';
  static const int _hintMax = 3;
  int _hintCount = 0;
  bool _showHint = false;

  /// 짧은 화면의 왼쪽 칸 탭: 0 = 자료, 1 = 보기 · 문제(처음 · 문항이 바뀔 때).
  int _leftTab = 1;
  int _right = 0;
  bool _done = false;
  final _text = TextEditingController();
  late final Random _rng = widget.seed == null ? Random() : Random(widget.seed);

  bool get _isFinal => widget.concept == null;
  String get _lastKey => 'mid_soc_quiz_last:${widget.unitId}:${widget.concept ?? 'final'}';

  @override
  void initState() {
    super.initState();
    _loadHintCount();
    if (!_isFinal) {
      _start(widget.bank.practice(widget.concept!).length);
    } else if (widget.initialCount != null) {
      _start(widget.initialCount!);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _loadHintCount() async {
    try {
      final p = await SharedPreferences.getInstance();
      final n = p.getInt(_hintKey) ?? 0;
      if (mounted) _hintCount = max(_hintCount, n);
    } catch (_) {}
  }

  /// 객관식(5지선다 · ㄱㄴㄷ)과 O/X: 첫 터치는 고르기, 같은 보기를 다시 터치하면 확정하고 채점한다. 다른 보기는 선택만 옮긴다.
  Future<void> _tapChoice(int c) async {
    if (_checked) return;
    if (_pick == c) {
      _check();
      return;
    }
    final first = _pick == null;
    setState(() {
      _pick = c;
      if (first) _showHint = _hintCount < _hintMax;
    });
    if (first && _showHint) {
      _hintCount++;
      try {
        final p = await SharedPreferences.getInstance();
        await p.setInt(_hintKey, _hintCount);
      } catch (_) {}
    }
  }

  Future<void> _ask() async {
    final n = await showMidSocQuizCountDialog(context, poolSize: widget.bank.finals.length, accent: widget.accent);
    if (!mounted) return;
    if (n == null) {
      if (_set.isEmpty) Navigator.of(context).maybePop();
      return;
    }
    await _start(n);
  }

  Future<void> _start(int n) async {
    SharedPreferences? p;
    try {
      p = await SharedPreferences.getInstance();
    } catch (_) {}
    final avoid = (p?.getStringList(_lastKey) ?? const <String>[]).toSet();
    final set = _isFinal ? midSocPickFinal(widget.bank.finals, n, avoid: avoid, rng: _rng) : (widget.bank.practice(widget.concept!)..shuffle(_rng));
    await p?.setStringList(_lastKey, [for (final q in set) q.id]);
    if (!mounted) return;
    setState(() {
      _set = set;
      _i = 0;
      _pick = null;
      _showHint = false;
      _leftTab = 1;
      _checked = false;
      _right = 0;
      _done = false;
      _text.clear();
    });
  }

  MidSocQuizQ get _q => _set[_i];

  void _check() {
    if (_checked || (_q.type == MidSocQuizType.short ? _text.text.trim().isEmpty : _pick == null)) return;
    final ok = _q.isRight(pick: _pick, text: _text.text);
    if (!ok && widget.wrongNoteSubject != null) _recordWrong(widget.wrongNoteSubject!, _q);
    setState(() {
      _checked = true;
      _showHint = false;
      if (ok) _right++;
    });
  }

  Future<void> _recordWrong(String subject, MidSocQuizQ q) async {
    try {
      final unit = widget.unitId;
      final title = widget.title;
      final store = await StudyWrongNoteStore.open();
      await store.wrong(subject, {
        'id': '$unit|${q.id}',
        'unit': title,
        'prompt': [q.question, for (final (i, a) in q.abc.indexed) '${'ㄱㄴㄷㄹㅁ'[i]}. ${a.text}'].join('\n'),
        'options': q.shownChoices,
        'answer': q.type == MidSocQuizType.short ? q.accept.first : q.answer,
        'alt': q.accept,
        'explanation': q.explain,
        if (q.source case final source?) 'midSocialSource': {
          'kind': source.kind, 'title': source.title,
          'body': source.body, 'figure': source.figure,
        },
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
      );
    }
  }

  void _next() {
    if (_i + 1 >= _set.length) {
      setState(() => _done = true);
      widget.onFinished(midSocQuizStars(_right, _set.length));
      return;
    }
    setState(() {
      _i++;
      _pick = null;
      _showHint = false;
      _leftTab = 1;
      _checked = false;
      _text.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = _set.isEmpty
        ? const SizedBox.shrink()
        : _done
            ? _result()
            : StudySplit(left: StudyTextPane.left(child: _left()), right: StudyTextPane.right(child: _right_()));
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(8),
      title: widget.title,
      subtitle: _set.isEmpty || _done ? null : '${_i + 1} / ${_set.length} · ${_typeName(_q.type)}',
      accent: Color(widget.accent),
      body: Padding(padding: const EdgeInsets.fromLTRB(12, 6, 12, 10), child: body),
    );
  }

  static String _typeName(MidSocQuizType t) => switch (t) {
        MidSocQuizType.choice => '5지선다',
        MidSocQuizType.abc => '<보기> 고르기',
        MidSocQuizType.short => '주관식',
        MidSocQuizType.ox => 'O/X',
      };

  Widget _left() {
    final q = _q;
    // 높이가 짧은 화면(폰 가로)은 물음 · <보기> 줄간격과 여백을 줄여 ㄱㄴㄷ 까지 한 화면에 보이게 한다.
    return LayoutBuilder(builder: (context, box) => _leftBody(q, box.maxHeight < 460));
  }

  Widget _leftBody(MidSocQuizQ q, bool tight) {
    final ts = TextStyle(color: StudyColors.ink, height: tight ? 1.3 : 1.5);
    final question = Text(q.question, key: const ValueKey('msoc-quiz-question'), style: ts.copyWith(fontSize: tight ? 18 : 20, fontWeight: FontWeight.w900));
    final abc = q.type != MidSocQuizType.abc
        ? null
        : Container(
            key: const ValueKey('msoc-quiz-abc'),
            padding: EdgeInsets.fromLTRB(14, tight ? 6 : 10, 14, tight ? 8 : 10),
            decoration: BoxDecoration(border: Border.all(color: StudyColors.line, width: 1.5), borderRadius: BorderRadius.circular(10), color: Colors.white),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Text('<보 기>', style: TextStyle(fontSize: tight ? 14 : 15, fontWeight: FontWeight.w900, height: tight ? 1.2 : null))),
              for (var k = 0; k < q.abc.length; k++)
                Padding(
                  padding: EdgeInsets.only(top: tight ? 3 : 6),
                  child: Text('${'ㄱㄴㄷ'[k]}. ${q.abc[k].text}', style: ts.copyWith(fontSize: tight ? 16 : 17, fontWeight: FontWeight.w700)),
                ),
            ]),
          );
    final src = q.source;
    if (src == null) {
      return StudyScrollPane(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [question, if (abc != null) ...[const SizedBox(height: 10), abc]]));
    }
    // 자료 문항(공통, t3246u): 시험지처럼 물음 → 자료(표 · 그래프 · 사례) → <보기> 순서. 선지 ①–⑤ 는 오른쪽 그대로.
    // 높이가 짧은 화면(폰 가로 800x360 등)은 왼쪽 칸 위 탭 「자료」|「보기·문제」로 바꿔 본다(처음엔 「보기·문제」 — 물음부터 읽게).
    return LayoutBuilder(builder: (context, box) {
      final card = MidSocSourceCard(source: src, compact: true, big: box.maxHeight >= 460);
      if (box.maxHeight >= 460) {
        return StudyScrollPane(
          key: const ValueKey('msoc-quiz-left-full'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            question,
            const SizedBox(height: 10),
            card,
            if (abc != null) ...[const SizedBox(height: 10), abc],
          ]),
        );
      }
      Widget tab(int i, String label) {
        final on = _leftTab == i;
        return Expanded(
          child: InkWell(
            key: ValueKey('msoc-quiz-tab-$i'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _leftTab = i),
            child: Container(
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? Color(widget.accent) : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: on ? Color(widget.accent) : StudyColors.line, width: 1.4),
              ),
              child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: on ? Colors.white : StudyColors.ink)),
            ),
          ),
        );
      }

      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [tab(0, '자료'), const SizedBox(width: 8), tab(1, abc != null ? '보기 · 문제' : '문제')]),
        const SizedBox(height: 8),
        Expanded(
          child: StudyScrollPane(
            key: ValueKey('msoc-quiz-left-tab$_leftTab'),
            child: _leftTab == 0
                ? card
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [question, if (abc != null) ...[SizedBox(height: tight ? 6 : 10), abc]]),
          ),
        ),
      ]);
    });
  }

  // ignore: non_constant_identifier_names
  Widget _right_() {
    final q = _q;
    final ok = _checked && q.isRight(pick: _pick, text: _text.text);
    final feedback = !_checked
        ? null
        : '${ok ? '맞아요!' : '아쉬워요. 정답은 「${q.type == MidSocQuizType.short ? q.accept.first : q.shownChoices[q.answer]}」예요.'} ${q.explain}'
            '${q.type == MidSocQuizType.abc ? '\n${[for (var k = 0; k < q.abc.length; k++) '${'ㄱㄴㄷ'[k]} ${q.abc[k].truth ? '(옳음)' : '(틀림)'} ${q.abc[k].explain}'].join('\n')}' : ''}'
            '${q.type == MidSocQuizType.choice && !ok && _pick != null && _pick! < q.why.length && q.why[_pick!].isNotEmpty ? '\n고른 보기: ${q.why[_pick!]}' : ''}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: StudyScrollPane(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (q.type == MidSocQuizType.short)
              TextField(
                key: const ValueKey('msoc-quiz-input'),
                controller: _text,
                enabled: !_checked,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '답을 써 보세요'),
                onChanged: (_) => setState(() {}),
              )
            else
              for (var c = 0; c < q.shownChoices.length; c++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  // 확정할 때 고른 보기가 톡 튀어 오른다(0 → 1 한 번, 끝나면 제 크기).
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey('msoc-quiz-pop-$_i-$c'),
                    tween: Tween<double>(begin: 0, end: _checked && c == _pick ? 1 : 0),
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOut,
                    builder: (context, v, child) => Transform.scale(scale: 1 + 0.06 * sin(pi * v), child: child),
                    child: MidSocButton(
                      key: ValueKey('msoc-quiz-choice-$c'),
                      label: q.shownChoices[c],
                      leading: q.type == MidSocQuizType.ox ? null : '①②③④⑤'[c],
                      filled: false,
                      accent: widget.accent,
                      minHeight: 42,
                      background: _checked && c == q.answer
                          ? MidSocColors.goodBg
                          : (_checked && c == _pick ? MidSocColors.badBg : (_pick == c ? MidSocColors.tint(widget.accent) : null)),
                      onTap: _checked ? null : () => _tapChoice(c),
                    ),
                  ),
                ),
            if (feedback != null) ...[
              const SizedBox(height: 8),
              MidSocHorongSays(
                key: ValueKey('msoc-quiz-fb-$_i'),
                text: feedback,
                mood: ok ? MidSocHorongMood.happy : MidSocHorongMood.sad,
                avatar: 48,
                size: 16,
                textKey: const ValueKey('msoc-quiz-feedback'),
              ),
            ],
          ]),
        ),
      ),
      // 첫 터치 안내(처음 3번만): 스크롤 칸 밖 아래에 붙여, 보기가 길어도 항상 보인다.
      if (_showHint && !_checked && _pick != null && q.type != MidSocQuizType.short)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: MidSocColors.tint(widget.accent), borderRadius: BorderRadius.circular(10)),
            child: Text('한 번 더 누르면 확정', key: const ValueKey('msoc-quiz-hint'), textAlign: TextAlign.center, style: TextStyle(color: Color(widget.accent), fontSize: 16, fontWeight: FontWeight.w900)),
          ),
        ),
      // 객관식 · O/X 는 「확인」 단추 없이 보기를 두 번 터치해 확정한다. 주관식만 「확인」을 쓴다.
      if (_checked || q.type == MidSocQuizType.short) ...[
        const SizedBox(height: 6),
        MidSocButton(
          key: ValueKey(_checked ? 'msoc-quiz-next' : 'msoc-quiz-check'),
          label: _checked ? (_i + 1 >= _set.length ? '결과 보기' : '다음 문제') : '확인',
          leading: '▶',
          accent: widget.accent,
          onTap: _checked ? _next : (_text.text.trim().isNotEmpty ? _check : null),
        ),
      ],
    ]);
  }

  Widget _result() {
    final stars = midSocQuizStars(_right, _set.length);
    final pct = (_right * 100 / _set.length).round();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('★' * stars + '☆' * (3 - stars), key: const ValueKey('msoc-quiz-stars'), style: const TextStyle(fontSize: 40, color: Color(0xFFE0A100))),
            Text('${_set.length}문항 중 $_right문항 맞혔어요 (정답률 $pct%)',
                key: const ValueKey('msoc-quiz-score'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: StudyColors.ink)),
            const SizedBox(height: 16),
            Row(children: [
              if (_isFinal) ...[
                Expanded(
                  child: MidSocButton(
                      key: const ValueKey('msoc-quiz-again'), label: '다시 풀기', leading: '↻', filled: false, accent: widget.accent, onTap: () => unawaitedAsk()),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: MidSocButton(
                    key: const ValueKey('msoc-quiz-close'), label: '끝내기', leading: '✓', accent: widget.accent, onTap: () => Navigator.of(context).maybePop()),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void unawaitedAsk() {
    _ask();
  }
}
