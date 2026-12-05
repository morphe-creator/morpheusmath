/// 갈림(「알아요 / 잘 모르겠어요」) — 수학 · 과학이 함께 쓰는 개념 틀 부품 (2026-12-05).
///
/// 원고에서 호롱 물음 줄 바로 아래에 `그림: ext:<그림 이름>:<갈림 id> | 설명` 을 붙이면 왼쪽 그림 칸에
/// 두 단추가 나온다. 그림 이름은 [ElemBranches.registerFigure] 로 정한다(수학 `elem_branch`, 과학 `msci_branch`).
///
/// - 「알아요」([ElemBranch.knowLabel]): 고른 표시를 남긴다. [ElemStepConceptView.figureCanAdvance] 가 켜져 있으면
///   「다음」을 누르지 않아도 곧바로 원래 흐름의 다음 대사로 넘어간다(꺼져 있으면 예전처럼 「다음」을 누른다).
/// - 「잘 모르겠어요」([ElemBranch.unsureLabel]): 누르는 즉시 [ElemBranch.plan] 짧은 흐름을 개념 틀 그대로 띄운다.
///   끝나고 돌아오면, [ElemStepConceptView.figureCanAdvance] 가 켜져 있을 때 곧바로 다음 대사로 넘어간다.
/// 원래 흐름의 다음 대사는 두 길 모두에서 자연스럽게 읽히게 쓴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 갈림 하나. [id] 는 원고의 `ext:<그림 이름>:<id>`.
class ElemBranch {
  const ElemBranch({
    required this.id,
    required this.topic,
    required this.plan,
    this.knowLabel = '알아요',
    this.unsureLabel = '잘 모르겠어요',
    this.backLabel = '원래 그림으로',
    this.ask = '뜻을 알 것 같나요?',
    this.learnedLabel = '함께 알아봤어요',
    this.enterFirst = false,
  });

  final String id;

  /// 카드 머리말(예: 「반사 · 흡수」).
  final String topic;

  /// 「잘 모르겠어요」로 들어가는 짧은 흐름(개념 틀 원고 그대로).
  final ElemLessonPlan Function() plan;
  final String knowLabel;
  final String unsureLabel;

  /// 짧은 흐름 마지막 단추.
  final String backLabel;

  /// 카드 머리말 아래 물음(예: 「뜻을 알 것 같나요?」 · 「더 알아볼까요?」).
  final String ask;

  /// 짧은 흐름을 보고 돌아왔을 때 표시.
  final String learnedLabel;

  /// true 면 들어가기 단추([unsureLabel])를 앞에(덧붙임 설명 「궁금해요 / 넘어갈게요」).
  final bool enterFirst;
}

enum ElemBranchPick { know, learned }

/// 짧은 흐름을 여는 방법(과목마다 테두리 · 호롱이 얼굴이 다르다). 끝나면 돌아온다.
typedef ElemBranchOpener = Future<void> Function(BuildContext context, ElemBranch b);

abstract final class ElemBranches {
  static final _all = <String, ElemBranch>{};
  static final _registeredFigures = <String>{};

  /// 이번 실행 동안 고른 길(같은 쪽을 다시 열면 고른 표시가 남는다).
  static final picks = <String, ElemBranchPick>{};

  static void register(ElemBranch b) => _all[b.id] = b;

  /// [f] 가 갈림 카드 그림이면 true. 개념 틀은 이 그림을 그림 칸(왼쪽 큰 판)이 아니라 호롱이 말 아래(오른쪽)에 작은 카드로 둔다.
  static bool isFigure(ElemFigure? f) => f is ElemExternalFigure && _registeredFigures.contains(f.name);

  static ElemBranch? of(String id) => _all[id];

  /// 원고 그림 이름 [name] 으로 갈림 카드를 등록한다(여러 번 불러도 된다). [open] 이 없으면 [openElemBranch].
  static void registerFigure(String name, {ElemBranchOpener? open}) {
    if (!_registeredFigures.add(name)) return;
    ElemExternalFigures.register(name, (c, f) {
      final b = f.args.isEmpty ? null : _all[f.args.first];
      if (b == null) return const SizedBox.shrink();
      return ElemBranchCard(branch: b, open: open ?? openElemBranch);
    });
  }
}

/// 기본 짧은 흐름: 개념 틀을 새 화면으로 띄운다.
Future<void> openElemBranch(BuildContext context, ElemBranch b) => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (rc) => elemBranchView(b, onFinish: () => Navigator.of(rc).maybePop()),
    ));

/// 짧은 흐름 본문(개념 틀).
Widget elemBranchView(ElemBranch b, {required VoidCallback onFinish, bool koreanSteps = true, bool numberedChoices = false}) => ElemStepConceptView(
      key: ValueKey('msciBranch-${b.id}'),
      title: '${b.topic} 알아보기',
      plan: b.plan(),
      finishLabel: b.backLabel,
      onFinish: onFinish,
      showRightScale: false,
      koreanSteps: koreanSteps,
      wideChoices: true,
      numberedChoices: numberedChoices,
    );

class ElemBranchCard extends StatefulWidget {
  const ElemBranchCard({super.key, required this.branch, this.open = openElemBranch});
  final ElemBranch branch;
  final ElemBranchOpener open;

  @override
  State<ElemBranchCard> createState() => _ElemBranchCardState();
}

class _ElemBranchCardState extends State<ElemBranchCard> {
  ElemBranch get _b => widget.branch;
  ElemBranchPick? get _pick => ElemBranches.picks[_b.id];

  @override
  void initState() {
    super.initState();
    // 말풍선이 길어 카드가 아래로 밀려도 놓치지 않게, 나타나면 보이는 자리로 살짝 스크롤한다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      Scrollable.ensureVisible(context, duration: ElemPageMotion.enabled ? const Duration(milliseconds: 250) : Duration.zero, alignment: 1);
    });
  }

  void _know() {
    ElemPageSfx.play(ElemSfxEvent.tap);
    final adv = ElemStepAdvance.maybeOf(context);
    setState(() => ElemBranches.picks[_b.id] = ElemBranchPick.know);
    adv?.next();
  }

  Future<void> _learn() async {
    ElemPageSfx.play(ElemSfxEvent.tap);
    final adv = ElemStepAdvance.maybeOf(context);
    await widget.open(context, _b);
    if (!mounted) return;
    setState(() => ElemBranches.picks[_b.id] = ElemBranchPick.learned);
    adv?.next();
  }

  Widget _chip(String s) => Semantics(
        label: '고른 길 $s',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: EyChrome.choiceCorrect,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF2E7D4F), width: 1.6),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF2E7D4F)),
            const SizedBox(width: 6),
            Text(s, style: const TextStyle(color: Color(0xFF2E7D4F), fontSize: 17, fontWeight: FontWeight.w900)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = _pick;
    final auto = ElemStepAdvance.maybeOf(context) != null;
    const note = TextStyle(color: EyChrome.inkSoft, fontSize: 15, fontWeight: FontWeight.w700, height: 1.25);
    const label = TextStyle(fontSize: 17, fontWeight: FontWeight.w900);
    Widget btn(Key k, String s, VoidCallback f, bool primary) => primary
        ? FilledButton(key: k, style: FilledButton.styleFrom(minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 20)), onPressed: f, child: Text(s, style: label))
        : OutlinedButton(key: k, style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 20)), onPressed: f, child: Text(s, style: label));
    Widget know(bool primary) => btn(ValueKey('branch-know-${_b.id}'), _b.knowLabel, _know, primary);
    Widget enter(bool primary) => btn(ValueKey('branch-unsure-${_b.id}'), _b.unsureLabel, _learn, primary);
    final kids = <Widget>[
      Text(_b.topic, style: const TextStyle(color: EyChrome.ink, fontSize: 19, fontWeight: FontWeight.w900, height: 1.2)),
      const SizedBox(height: 2),
      Text(_b.ask, style: note),
      const SizedBox(height: 10),
      if (p == null)
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: _b.enterFirst ? [enter(true), know(false)] : [know(true), enter(false)],
        )
      else ...[
        _chip(p == ElemBranchPick.know ? _b.knowLabel : _b.learnedLabel),
        if (!auto) ...[
          const SizedBox(height: 8),
          const Text('「다음」을 누르면 이어서 배워요.', style: note),
        ],
        TextButton(
          key: ValueKey('branch-again-${_b.id}'),
          onPressed: _learn,
          child: Text(p == ElemBranchPick.know ? '그래도 보기' : '다시 보기', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        ),
      ],
    ];
    // 작은 카드: 말풍선 아래에 놓이며, 그림 칸(큰 흰 판)을 차지하지 않는다.
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: ValueKey('branch-card-${_b.id}'),
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: EyChrome.keyFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: EyChrome.keyBorder, width: 1.4),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: kids),
      ),
    );
  }
}
