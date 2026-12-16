/// 모든 과목 공용 「앱 모의시험」 템플릿 (T-231, 2026-12-05).
///
/// - 시험 화면 [MockExamScreen]: 문항 이동 · 제출. 푸는 동안 정답 · 해설은 보이지 않는다.
///   객관식 · O/X 는 「같은 보기를 두 번 눌러 확정」(첫 번째 = 고르기, 두 번째 = 확정), 주관식은 입력.
/// - 결과 화면 [MockExamResultScreen]: 제출한 뒤에만 채점. 왼쪽 점수 · 맞힌 개수, 오른쪽 탭
///   「문항별 채점」(누르면 해설) · 「영역 분석」(단원 · 소단원별 정답률 막대). 가로 화면 기준(좁으면 세로로 쌓는다).
/// 과목 · 단원별 코드는 두지 않는다: 호출하는 쪽이 [MockExamItem] 목록으로 바꿔 넘긴다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';

/// 시험 문항 하나 (과목 공통)
class MockExamItem {
  const MockExamItem({
    required this.stem,
    this.choices = const [],
    this.answerIndex,
    this.answerText,
    this.explanation = const [],
    this.area = '',
    this.subArea,
    this.materials = const [],
    this.math = false,
    this.altAnswers = const [],
    this.groupBanner,
    this.reviewId,
    this.reviewSubject,
  });

  final String stem;

  /// 객관식 · O/X 보기 (비면 주관식)
  final List<String> choices;
  final int? answerIndex;

  /// 주관식 정답 · 모범 답안
  final String? answerText;
  final List<String> explanation;

  /// 시험 범위 영역: 대단원 · 소단원
  final String area;
  final String? subArea;

  /// 자료(표 · 지문 · 그림) 위젯
  final List<Widget Function()> materials;

  /// 묶음 머리말. 예: [11~12] 다음 자료를 보고 물음에 답하시오.
  final String? groupBanner;
  final String? reviewId, reviewSubject;

  /// true 면 글을 앱 수식 표시기([BoxAwareMathText]: 분수 · 위첨자 · 근호 막대)로 그린다 (수학).
  final bool math;

  /// 주관식에서 정답으로 인정할 다른 표기 (예: 접두어 `x=` 를 붙인 꼴)
  final List<String> altAnswers;

  bool matches(String input) {
    String normalize(String value) => math ? value.replaceAll(RegExp(r'\s+'), '').toLowerCase() : _norm(value);
    final n = normalize(input);
    if (n.isEmpty) return false;
    return n == normalize(answerText ?? '') || altAnswers.any((a) => normalize(a) == n);
  }

  bool get isChoice => choices.isNotEmpty;

  /// 짧은 정답은 자동 채점, 긴 서술형은 결과 화면에서 스스로 채점한다.
  bool get autoGradable => isChoice || (answerText != null && _norm(answerText!).length <= 12);

  String get answerLabel => isChoice && answerIndex != null && answerIndex! < choices.length ? '${_circ(answerIndex! + 1)} ${choices[answerIndex!]}' : (answerText ?? '');
}

class MockExamSpec {
  const MockExamSpec({required this.title, required this.items, this.subtitle = '', this.accent = const Color(0xFF2563EB), this.wrongNoteSubject, this.onWrongAnswer});
  final String title;
  final String subtitle;
  final Color accent;
  final List<MockExamItem> items;
  final String? wrongNoteSubject;
  final Future<void> Function(MockExamItem)? onWrongAnswer;
}

String _norm(String s) => s.replaceAll(RegExp(r'[\s.,·]'), '').toLowerCase();
String _circ(int n) => n >= 1 && n <= 10 ? '①②③④⑤⑥⑦⑧⑨⑩'[n - 1] : '($n)';

/// 글 한 덩어리. 수학이면 수식 표시기, 아니면 보통 글.
Widget mockExamText(String text, TextStyle style, {required bool math, int? maxLines, TextOverflow? overflow}) =>
    math ? BoxAwareMathText(text: text, style: style) : Text(text, style: style, maxLines: maxLines, overflow: overflow);

const _ink = Color(0xFF1A2332);
const _muted = Color(0xFF4B5563);
const _line = Color(0xFFE2E8F0);
const _bg = Color(0xFFF8FAFC);
const _ok = Color(0xFF16A34A);
const _bad = Color(0xFFDC2626);

/// 답안지: 객관식은 보기 번호, 주관식은 글
class MockExamAnswers {
  final Map<int, int> choice = {};
  final Map<int, String> text = {};
  final Map<int, bool> selfGrade = {};

  bool answered(int i, MockExamItem it) => it.isChoice ? choice.containsKey(i) : (text[i]?.trim().isNotEmpty ?? false);

  /// 맞음 true · 틀림 false · 스스로 채점 전 null
  bool? correct(int i, MockExamItem it) {
    if (it.isChoice) return choice[i] != null && choice[i] == it.answerIndex;
    if (it.autoGradable) return it.matches(text[i] ?? '');
    return selfGrade[i];
  }
}

// ───────────────────────── 시험 화면 ─────────────────────────

class MockExamScreen extends StatefulWidget {
  const MockExamScreen({super.key, required this.spec});
  final MockExamSpec spec;

  @override
  State<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends State<MockExamScreen> {
  final answers = MockExamAnswers();
  final Map<int, int> armed = {};
  final Map<int, TextEditingController> ctrls = {};
  int index = 0;
  final _materialKey = GlobalKey();
  final _materials = <int, Future<String?>>{};

  List<MockExamItem> get items => widget.spec.items;
  Color get accent => widget.spec.accent;

  @override
  void dispose() {
    for (final c in ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  void go(int i) {
    _rememberMaterial();
    setState(() => index = i.clamp(0, items.length - 1));
  }

  void _rememberMaterial() {
    final item = items[index];
    if ((item.reviewSubject ?? widget.spec.wrongNoteSubject) == null ||
        item.materials.isEmpty || !answers.answered(index, item)) return;
    final current = index;
    final previous = _materials[current];
    final capture = studyWrongMaterial(_materialKey);
    _materials[current] = capture.then((value) async => value ?? await previous);
  }

  Future<void> _saveWrongAnswers() async {
    try {
      final callback = widget.spec.onWrongAnswer;
      final defaultSubject = widget.spec.wrongNoteSubject;
      for (final (i, item) in items.indexed) {
        if (!answers.answered(i, item) || answers.correct(i, item) != false) continue;
        if (callback != null) await callback(item);
        final subject = item.reviewSubject ?? defaultSubject;
        if (subject == null) continue;
        final store = await StudyWrongNoteStore.open();
        final solution = item.isChoice ? item.answerIndex : item.answerText;
        if (solution == null || (solution is int && (solution < 0 || solution >= item.choices.length))) continue;
        await store.wrong(subject, {
          'id': item.reviewId ?? [item.area, item.stem, ...item.choices, item.answerLabel].join('\u001f'),
          'prompt': item.stem,
          'unit': item.area,
          'options': item.choices,
          'answer': solution,
          'alt': item.altAnswers,
          'math': item.math,
          'explanation': item.explanation.join('\n'),
          'needsMaterial': item.materials.isNotEmpty,
          'material': await _materials[i],
        });
      }
    } catch (_) {
      // Saving optional review history must not disrupt submitted exam results.
    }
  }


  void tapChoice(int c) {
    setState(() {
      if (armed[index] == c) {
        answers.choice[index] = c;
        armed.remove(index);
      } else {
        armed[index] = c;
      }
    });
  }

  Future<void> submit() async {
    _rememberMaterial();
    final left = [for (var i = 0; i < items.length; i++) if (!answers.answered(i, items[i])) i + 1];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('제출할까요?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Text(left.isEmpty ? '모든 문항에 답했어요. 제출하면 채점 결과를 보여 줘요.' : '아직 답하지 않은 문항이 ${left.length}개 있어요: ${left.take(12).join(', ')}${left.length > 12 ? ' …' : ''}\n그래도 제출할까요?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('계속 풀기')),
          FilledButton(key: const ValueKey('mockExamSubmitOk'), style: FilledButton.styleFrom(backgroundColor: accent), onPressed: () => Navigator.of(ctx).pop(true), child: const Text('제출')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (widget.spec.onWrongAnswer != null || widget.spec.wrongNoteSubject != null || items.any((item) => item.reviewSubject != null)) {
      unawaited(_saveWrongAnswers());
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => MockExamResultScreen(spec: widget.spec, answers: answers)));
  }

  Future<bool> _confirmLeave() async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('시험을 그만둘까요?'),
        content: const Text('지금 나가면 푼 답이 저장되지 않아요.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('계속 풀기')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('나가기')),
        ],
      ),
    );
    return r == true;
  }

  @override
  Widget build(BuildContext context) {
    final it = items[index];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmLeave()) nav.pop();
      },
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: _ink,
          elevation: 0,
          title: Text(widget.spec.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18), maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            Center(child: Text('${[for (var i = 0; i < items.length; i++) if (answers.answered(i, items[i])) i].length} / ${items.length} 답함  ', style: const TextStyle(color: _muted, fontWeight: FontWeight.w700))),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(key: const ValueKey('mockExamSubmit'), style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.white), onPressed: submit, child: const Text('제출', style: TextStyle(fontWeight: FontWeight.w900))),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= 720;
            final nav = _navGrid(wide);
            final body = _question(it);
            return wide
                ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(width: 220, child: nav), const VerticalDivider(width: 1, color: _line), Expanded(child: body)])
                : Column(children: [SizedBox(height: 64, child: nav), const Divider(height: 1, color: _line), Expanded(child: body)]);
          }),
        ),
      ),
    );
  }

  Widget _navGrid(bool wide) {
    Widget cell(int i) {
      final done = answers.answered(i, items[i]);
      final cur = i == index;
      return InkWell(
        key: ValueKey('mockExamNav$i'),
        onTap: () => go(i),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? accent : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cur ? _ink : (done ? accent : _line), width: cur ? 2.4 : 1.4),
          ),
          child: Text('${i + 1}', style: TextStyle(color: done ? Colors.white : _ink, fontWeight: FontWeight.w800)),
        ),
      );
    }

    final cells = [for (var i = 0; i < items.length; i++) cell(i)];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: wide
          ? SingleChildScrollView(child: Wrap(spacing: 8, runSpacing: 8, children: cells))
          : ListView.separated(scrollDirection: Axis.horizontal, itemCount: cells.length, separatorBuilder: (_, _) => const SizedBox(width: 8), itemBuilder: (_, i) => cells[i]),
    );
  }

  Widget _question(MockExamItem it) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(24, 20, 24, 12), children: [
          Text('${index + 1}번${it.area.isEmpty ? '' : '  ·  ${it.area}'}', style: TextStyle(color: accent, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (it.groupBanner != null && it.groupBanner!.isNotEmpty) ...[
            Text(it.groupBanner!, style: TextStyle(fontSize: 16, height: 1.4, fontWeight: FontWeight.w800, color: accent)),
            const SizedBox(height: 8),
          ],
          mockExamText(it.stem, const TextStyle(fontSize: 18, height: 1.5, fontWeight: FontWeight.w700, color: _ink), math: it.math),
          if (it.materials.isNotEmpty) RepaintBoundary(
            key: _materialKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final m in it.materials) Padding(padding: const EdgeInsets.only(top: 12), child: m()),
            ]),
          ),
          const SizedBox(height: 16),
          if (it.isChoice) ...[
            for (var c = 0; c < it.choices.length; c++) _choiceTile(it, c),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(armed[index] != null ? '같은 보기를 한 번 더 누르면 답이 확정돼요.' : (answers.choice[index] != null ? '답을 확정했어요. 바꾸려면 다른 보기를 두 번 누르세요.' : '보기를 고르고, 한 번 더 눌러 확정하세요.'),
                  style: const TextStyle(color: _muted, fontSize: 13)),
            ),
          ] else
            TextField(
              key: ValueKey('mockExamText$index'),
              controller: ctrls.putIfAbsent(index, () => TextEditingController(text: answers.text[index] ?? '')),
              minLines: 2,
              maxLines: 6,
              onChanged: (v) => setState(() => answers.text[index] = v),
              decoration: const InputDecoration(hintText: '답을 입력하세요', filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
            ),
        ]),
      ),
      Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          OutlinedButton.icon(onPressed: index == 0 ? null : () => go(index - 1), icon: const Icon(Icons.chevron_left_rounded), label: const Text('이전')),
          const Spacer(),
          if (index < items.length - 1)
            FilledButton.icon(key: const ValueKey('mockExamNext'), style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.white), onPressed: () => go(index + 1), icon: const Icon(Icons.chevron_right_rounded), label: const Text('다음'))
          else
            FilledButton(style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.white), onPressed: submit, child: const Text('제출하기')),
        ]),
      ),
    ]);
  }

  Widget _choiceTile(MockExamItem it, int c) {
    final confirmed = answers.choice[index] == c;
    final isArmed = armed[index] == c;
    final bg = confirmed ? accent : (isArmed ? accent.withAlpha(31) : Colors.white);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: confirmed || isArmed ? accent : _line, width: 1.6)),
        child: InkWell(
          key: ValueKey('mockExamChoice$c'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => tapChoice(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Text(_circ(c + 1), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: confirmed ? Colors.white : _ink)),
              const SizedBox(width: 10),
              Expanded(child: mockExamText(it.choices[c], TextStyle(fontSize: 16, height: 1.4, color: confirmed ? Colors.white : _ink, fontWeight: FontWeight.w600), math: it.math)),
              if (isArmed) Text('한 번 더!', style: TextStyle(color: accent, fontWeight: FontWeight.w900)),
              if (confirmed) const Icon(Icons.check_circle_rounded, color: Colors.white),
            ]),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── 결과 화면 ─────────────────────────

class MockExamResultScreen extends StatefulWidget {
  const MockExamResultScreen({super.key, required this.spec, required this.answers});
  final MockExamSpec spec;
  final MockExamAnswers answers;

  @override
  State<MockExamResultScreen> createState() => _MockExamResultScreenState();
}

class MockExamAreaStat {
  MockExamAreaStat(this.label, {this.sub = false});
  final String label;
  final bool sub;
  int right = 0, total = 0;
  double get rate => total == 0 ? 0 : right / total;
}

/// 채점 요약 (테스트 · 화면 공용)
class MockExamScore {
  MockExamScore(this.spec, this.answers);
  final MockExamSpec spec;
  final MockExamAnswers answers;

  List<MockExamItem> get items => spec.items;
  int get right => [for (var i = 0; i < items.length; i++) if (answers.correct(i, items[i]) == true) i].length;
  int get pending => [for (var i = 0; i < items.length; i++) if (answers.correct(i, items[i]) == null) i].length;
  int get graded => items.length - pending;
  int get score => graded == 0 ? 0 : (right * 100 / graded).round();

  /// 대단원 → 소단원 순, 정답률 낮은 대단원부터
  List<MockExamAreaStat> areas() {
    final top = <String, MockExamAreaStat>{};
    final subs = <String, Map<String, MockExamAreaStat>>{};
    for (var i = 0; i < items.length; i++) {
      final it = items[i];
      final c = answers.correct(i, it);
      if (c == null) continue;
      final a = it.area.isEmpty ? '시험 범위' : it.area;
      final t = top.putIfAbsent(a, () => MockExamAreaStat(a));
      t.total++;
      if (c) t.right++;
      final sa = it.subArea;
      if (sa != null && sa.isNotEmpty) {
        final s = (subs[a] ??= {}).putIfAbsent(sa, () => MockExamAreaStat(sa, sub: true));
        s.total++;
        if (c) s.right++;
      }
    }
    final order = top.values.toList()..sort((x, y) => x.rate.compareTo(y.rate));
    return [
      for (final t in order) ...[t, ...((subs[t.label]?.values.toList() ?? [])..sort((x, y) => x.rate.compareTo(y.rate)))],
    ];
  }
}

class _MockExamResultScreenState extends State<MockExamResultScreen> {
  late final score = MockExamScore(widget.spec, widget.answers);
  Color get accent => widget.spec.accent;
  List<MockExamItem> get items => widget.spec.items;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(backgroundColor: Colors.white, foregroundColor: _ink, elevation: 0, title: Text('${widget.spec.title} · 결과', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18), maxLines: 1, overflow: TextOverflow.ellipsis)),
        body: SafeArea(
          child: LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= 720;
            final right = Column(children: [
              Container(
                color: Colors.white,
                child: TabBar(labelColor: accent, unselectedLabelColor: _muted, indicatorColor: accent, labelStyle: const TextStyle(fontWeight: FontWeight.w900), tabs: const [Tab(text: '문항별 채점'), Tab(text: '영역 분석')]),
              ),
              Expanded(child: TabBarView(children: [_perItem(), _areas()])),
            ]);
            return wide
                ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(width: 280, child: _scorePanel()), const VerticalDivider(width: 1, color: _line), Expanded(child: right)])
                : Column(children: [SizedBox(height: 150, child: _scorePanel()), Expanded(child: right)]);
          }),
        ),
      ),
    );
  }

  Widget _scorePanel() => Container(
        color: Colors.white,
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${score.score}점', key: const ValueKey('mockExamScore'), style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: accent)),
          const SizedBox(height: 6),
          Text('${score.right} / ${score.graded}문항 맞힘', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _ink)),
          if (score.pending > 0)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text('서술형 ${score.pending}문항은 모범 답안을 보고 스스로 채점해 주세요.', textAlign: TextAlign.center, style: const TextStyle(color: _muted, fontSize: 13))),
          if (widget.spec.subtitle.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 10), child: Text(widget.spec.subtitle, textAlign: TextAlign.center, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 12.5))),
        ]),
      );

  String _mine(int i, MockExamItem it) {
    if (it.isChoice) {
      final c = widget.answers.choice[i];
      return c == null ? '(답 없음)' : '${_circ(c + 1)} ${it.choices[c]}';
    }
    final t = widget.answers.text[i]?.trim() ?? '';
    return t.isEmpty ? '(답 없음)' : t;
  }

  Widget _perItem() => ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final it = items[i];
          final c = widget.answers.correct(i, it);
          final color = c == null ? _muted : (c ? _ok : _bad);
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: _line)),
            child: ExpansionTile(
              key: ValueKey('mockExamResult$i'),
              leading: CircleAvatar(backgroundColor: color, foregroundColor: Colors.white, child: Text(c == null ? '?' : (c ? 'O' : 'X'), style: const TextStyle(fontWeight: FontWeight.w900))),
              title: mockExamText('${i + 1}. ${it.stem}', const TextStyle(fontWeight: FontWeight.w700, color: _ink), math: it.math, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: mockExamText('내 답: ${_mine(i, it)}', const TextStyle(color: _muted), math: it.math, maxLines: 1, overflow: TextOverflow.ellipsis),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                mockExamText(it.stem, const TextStyle(color: _ink, height: 1.45), math: it.math),
                const SizedBox(height: 8),
                mockExamText('정답: ${it.answerLabel}', const TextStyle(color: _ok, fontWeight: FontWeight.w900), math: it.math),
                for (final e in it.explanation)
                  if (e.trim().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: mockExamText(e, const TextStyle(color: _ink, height: 1.45), math: it.math)),
                if (it.area.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text('영역: ${it.area}${it.subArea == null ? '' : ' › ${it.subArea}'}', style: const TextStyle(color: _muted, fontSize: 12.5))),
                if (!it.autoGradable)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(children: [
                      const Text('스스로 채점: ', style: TextStyle(fontWeight: FontWeight.w800)),
                      ChoiceChip(label: const Text('맞음'), selected: widget.answers.selfGrade[i] == true, onSelected: (_) => setState(() => widget.answers.selfGrade[i] = true)),
                      const SizedBox(width: 6),
                      ChoiceChip(label: const Text('틀림'), selected: widget.answers.selfGrade[i] == false, onSelected: (_) => setState(() => widget.answers.selfGrade[i] = false)),
                    ]),
                  ),
              ],
            ),
          );
        },
      );

  Widget _areas() {
    final stats = score.areas();
    if (stats.isEmpty) return const Center(child: Text('채점된 문항이 없어요.', style: TextStyle(color: _muted)));
    final weak = stats.firstWhere((s) => !s.sub);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: _line)),
        child: Text(weak.rate >= 1 ? '모든 영역을 다 맞혔어요!' : '가장 많이 틀린 영역: ${weak.label} (정답률 ${(weak.rate * 100).round()}%)', style: const TextStyle(fontWeight: FontWeight.w900, color: _ink)),
      ),
      const SizedBox(height: 12),
      for (final s in stats)
        Padding(
          padding: EdgeInsets.fromLTRB(s.sub ? 24 : 0, 6, 0, 6),
          child: Row(children: [
            SizedBox(width: s.sub ? 200 : 224, child: Text(s.sub ? '› ${s.label}' : s.label, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: s.sub ? FontWeight.w600 : FontWeight.w900, color: _ink))),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: s.rate, minHeight: s.sub ? 10 : 14, backgroundColor: const Color(0xFFF1F5F9), color: s.rate >= .8 ? _ok : (s.rate >= .5 ? const Color(0xFFF59E0B) : _bad)),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(width: 96, child: Text('${s.right}/${s.total} (${(s.rate * 100).round()}%)', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w800, color: _ink))),
          ]),
        ),
    ]);
  }
}
