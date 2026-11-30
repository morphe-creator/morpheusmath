/// 소단원 팝업: 소단원 하나의 유형을 한 줄씩 보여 주고, 하나씩 진행하게 한다.
///
/// 목록 순서: 개념정리 → (유형 예제) → 유형(연산·문장제 단계) … → [연산 연습 자리] → 소단원 총괄평가.
/// 지금 할 차례 한 줄만 강조한다. 모든 유형을 통과하면 총괄평가가 열린다(잠금은 안내만, 그래도 해 볼 수 있다).
/// 팝업은 고른 항목([ElemSubunitChoice])만 돌려주고, 실제 화면 이동은 부른 쪽이 한다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

enum ElemSubunitStep { concept, examples, stage, finalTest, legacy, quickDrill }

class ElemSubunitChoice {
  const ElemSubunitChoice(this.step, [this.index = 0]);

  final ElemSubunitStep step;

  /// [ElemSubunitStep.stage] 일 때 단계 번호.
  final int index;
}

/// 소단원 팝업에 보여 줄 트리 이용권·입장료(하늘 별) 안내.
class ElemLabStarOffer {
  const ElemLabStarOffer({
    required this.owned,
    required this.passRedCost,
    required this.redStars,
    required this.adminBypass,
    required this.conceptCost,
    required this.examplesCost,
    required this.stageCosts,
    required this.drillCost,
    required this.finalCost,
    this.onBuy,
  });

  final bool owned;
  final int passRedCost;
  final int redStars;
  final bool adminBypass;
  final int conceptCost;
  final int examplesCost;
  final List<int> stageCosts;
  final int drillCost;
  final int finalCost;
  final Future<bool> Function()? onBuy;
}

/// 「연산 연습」 입구 전체 스위치. 켜 두어도 그 소단원에 맞는 연산 생성기가 없으면(drillAvailable false)
/// 한 줄이 나오지 않는다. 있으면 유형 목록 끝(총괄평가 앞)에 한 줄이 생기고 [ElemSubunitStep.quickDrill] 이 돌아온다.
abstract final class ElemQuickDrill {
  static const bool enabled = true;
}

Future<ElemSubunitChoice?> showElemSubunitPopup({
  required BuildContext context,
  required ElemUnit unit,
  required ElemTree tree,
  required ElemProgressStore? store,
  required bool Function(int stageIndex) stageLocked,
  required bool unitDone,
  bool showHint = false,
  bool drillAvailable = false,
  ElemLabStarOffer? starOffer,
}) {
  return showDialog<ElemSubunitChoice>(
    context: context,
    builder: (ctx) => Theme(
      data: EyChrome.theme(Theme.of(ctx)),
      child: Dialog(
        key: ValueKey('elem-subunit-popup-${tree.id}'),
        backgroundColor: EyChrome.paperCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: EyChrome.line),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 600,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
          ),
          child: _SubunitPopupBody(
            unit: unit,
            tree: tree,
            store: store,
            stageLocked: stageLocked,
            unitDone: unitDone,
            showHint: showHint,
            drillAvailable: drillAvailable,
            starOffer: starOffer,
          ),
        ),
      ),
    ),
  );
}

class _Row {
  const _Row({
    required this.buttonKey,
    required this.icon,
    required this.title,
    required this.sub,
    required this.label,
    required this.choice,
    this.done = false,
    this.locked = false,
    this.optional = false,
  });

  final Key buttonKey;
  final IconData icon;
  final String title;
  final String sub;
  final String label;
  final ElemSubunitChoice choice;
  final bool done;
  final bool locked;

  /// 해도 되고 안 해도 되는 줄(연산 연습). 「지금 할 차례」 강조에서 빠진다.
  final bool optional;
}

class _SubunitPopupBody extends StatefulWidget {
  const _SubunitPopupBody({
    required this.unit,
    required this.tree,
    required this.store,
    required this.stageLocked,
    required this.unitDone,
    required this.showHint,
    required this.drillAvailable,
    this.starOffer,
  });

  final ElemUnit unit;
  final ElemTree tree;
  final ElemProgressStore? store;
  final bool Function(int) stageLocked;
  final bool unitDone;
  final bool showHint;
  final bool drillAvailable;
  final ElemLabStarOffer? starOffer;

  @override
  State<_SubunitPopupBody> createState() => _SubunitPopupBodyState();
}

class _SubunitPopupBodyState extends State<_SubunitPopupBody> {
  late bool _owned;

  @override
  void initState() {
    super.initState();
    _owned = widget.starOffer?.owned ?? false;
  }

  bool _passed(String id) => widget.store?.passed(id) ?? false;

  String _record(String id) {
    final r = widget.store?.stage(id);
    if (r == null) return '';
    return '최고 ${r.bestCorrect}개 · 평균 ${r.bestAverageSeconds.toStringAsFixed(1)}초';
  }

  String _starHint(int cost) => cost <= 0 ? '' : ' · 하늘 별 $cost개';

  List<_Row> _rows() {
    final tree = widget.tree;
    final applied = tree.cycle == ElemCycle.applied;
    final seen = widget.store?.conceptSeen(tree.id) ?? false;
    final offer = widget.starOffer;
    final conceptCost = _owned ? 0 : (offer?.conceptCost ?? 0);
    final examplesCost = _owned ? 0 : (offer?.examplesCost ?? 0);
    final drillCost = _owned ? 0 : (offer?.drillCost ?? 0);
    final finalCost = _owned ? 0 : (offer?.finalCost ?? 0);
    final rows = <_Row>[
      _Row(
        buttonKey: ValueKey('elem-open-concept-${tree.id}'),
        icon: seen ? Icons.check_circle : Icons.menu_book_outlined,
        title: applied ? '떠올리기' : '개념정리',
        sub: (seen ? '다 읽었어요. 다시 볼 수 있어요.' : '먼저 읽고 시작해요.') + _starHint(conceptCost),
        label: seen ? '다시 보기' : '시작',
        choice: const ElemSubunitChoice(ElemSubunitStep.concept),
        done: seen,
      ),
      if (tree.examples.isNotEmpty)
        _Row(
          buttonKey: ValueKey('elem-open-examples-${tree.id}'),
          icon: seen ? Icons.check_circle : Icons.lightbulb_outline,
          title: '유형 예제',
          sub: '풀이 방법을 예제로 확인해요.${_starHint(examplesCost)}',
          label: seen ? '다시 보기' : '열기',
          choice: const ElemSubunitChoice(ElemSubunitStep.examples),
          done: seen,
        ),
    ];
    for (var i = 0; i < tree.stages.length; i++) {
      final s = tree.stages[i];
      final passed = _passed(s.id);
      final locked = widget.stageLocked(i);
      final hide = ElemHollong.points && locked && !passed;
      final stageCost = _owned
          ? 0
          : (offer != null && i < offer.stageCosts.length ? offer.stageCosts[i] : 0);
      rows.add(_Row(
        buttonKey: ValueKey('elem-stage-${s.id}'),
        icon: passed ? Icons.check_circle : (hide ? Icons.help_outline : (locked ? Icons.lock_outline : Icons.play_arrow_rounded)),
        title: hide ? '다음 유형' : s.title,
        sub: passed
            ? _record(s.id) + _starHint(stageCost)
            : ((locked ? '앞 유형을 통과하면 열려요.' : '90% 이상 맞히면 통과') + _starHint(stageCost)),
        label: passed ? '다시' : '시작',
        choice: ElemSubunitChoice(ElemSubunitStep.stage, i),
        done: passed,
        locked: locked && !passed,
      ));
    }
    if (ElemQuickDrill.enabled && widget.drillAvailable && !applied) {
      final best = widget.store?.drill(tree.id);
      rows.add(_Row(
        buttonKey: ValueKey('elem-quick-drill-${tree.id}'),
        icon: Icons.bolt_rounded,
        title: '연산 연습',
        sub: (best == null
                ? '이 소단원의 기초 연산만 빠르게 반복해요.'
                : '최고 ${best.correct}/${best.count}개 · 평균 ${best.averageSeconds.toStringAsFixed(1)}초') +
            _starHint(drillCost),
        label: best == null ? '시작' : '다시',
        choice: const ElemSubunitChoice(ElemSubunitStep.quickDrill),
        optional: true,
      ));
    }
    if (ElemFinalAssessment.exists(tree)) {
      final id = ElemFinalAssessment.stageId(tree);
      final passed = _passed(id);
      final open = ElemFinalAssessment.unlocked(tree, _passed);
      final n = ElemFinalAssessment.passedCount(tree, _passed);
      rows.add(_Row(
        buttonKey: ValueKey('elem-final-${tree.id}'),
        icon: passed ? Icons.check_circle : (open ? Icons.flag_rounded : Icons.lock_outline),
        title: ElemFinalAssessment.title,
        sub: (passed
                ? _record(id)
                : (open ? '유형을 섞어서 풀어요. 90% 이상 맞히면 통과' : '유형을 모두 통과하면 열려요 ($n/${tree.stages.length})')) +
            _starHint(finalCost),
        label: passed ? '다시' : '시작',
        choice: const ElemSubunitChoice(ElemSubunitStep.finalTest),
        done: passed,
        locked: !open && !passed,
      ));
    }
    return rows;
  }

  Future<void> _buy() async {
    final offer = widget.starOffer;
    if (offer == null || offer.onBuy == null || _owned) return;
    final ok = await offer.onBuy!();
    if (ok && mounted) setState(() => _owned = true);
  }

  @override
  Widget build(BuildContext context) {
    final tree = widget.tree;
    final unit = widget.unit;
    final rows = _rows();
    final current = rows.indexWhere((r) => !r.done && !r.locked && !r.optional);
    final offer = widget.starOffer;
    return KeyedSubtree(
      key: ValueKey('elem-unit-detail-${tree.id}'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tree.title,
                  key: ValueKey('elem-unit-sheet-title-${tree.id}'),
                  style: const TextStyle(color: EyChrome.ink, fontSize: 20, fontWeight: FontWeight.w900, height: 1.3),
                ),
              ),
              if (offer != null && !offer.adminBypass) ...[
                if (_owned)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      '트리 이용권',
                      key: ValueKey('elem-tree-pass-owned-${tree.id}'),
                      style: const TextStyle(color: EyChrome.seal, fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: OutlinedButton(
                      key: ValueKey('elem-buy-tree-${tree.id}'),
                      style: elemOutlined(),
                      onPressed: offer.onBuy == null ? null : _buy,
                      child: Text('트리 이용권 · 만능별 ${offer.passRedCost}'),
                    ),
                  ),
              ],
              IconButton(
                key: const ValueKey('elem-unit-sheet-close'),
                tooltip: '닫기',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: EyChrome.ink),
              ),
            ],
          ),
          Text(
            [unit.title, if (tree.achievementCodes.isNotEmpty) tree.achievementCodes.map((c) => '[$c]').join(' ')].join('  '),
            style: const TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w700),
          ),
          if (tree.summary.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                tree.summary,
                style: const TextStyle(color: EyChrome.inkSoft, fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          const SizedBox(height: 8),
          if (ElemHollong.points && widget.unitDone && tree.cycle == ElemCycle.applied) ElemHollongCelebrate(unitTitle: unit.title),
          if (ElemHollong.points && widget.showHint)
            const ElemHollongHint(text: '아직 안 연 유형은 물음표로 가려 두었어요. 궁금하면 눌러 볼 수도 있어요.'),
          EyPaperCard(
            key: ValueKey('elem-tree-${tree.id}'),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const Divider(height: 10, color: EyChrome.line),
                  _RowTile(row: rows[i], current: i == current, onPick: (c) => Navigator.of(context).pop(c)),
                ],
              ],
            ),
          ),
          if (tree.legacyLevelIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  key: ValueKey('elem-legacy-${tree.id}'),
                  style: elemOutlined(),
                  onPressed: () => Navigator.of(context).pop(const ElemSubunitChoice(ElemSubunitStep.legacy)),
                  child: const Text('기존 연산 칸'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  const _RowTile({required this.row, required this.current, required this.onPick});

  final _Row row;
  final bool current;
  final ValueChanged<ElemSubunitChoice> onPick;

  @override
  Widget build(BuildContext context) {
    final color = row.done ? EyChrome.seal : (row.locked ? EyChrome.inkSoft : EyChrome.ink);
    final button = (current && !row.locked)
        ? FilledButton(key: row.buttonKey, style: elemFilled(), onPressed: () => onPick(row.choice), child: Text(row.label))
        : OutlinedButton(key: row.buttonKey, style: elemOutlined(), onPressed: () => onPick(row.choice), child: Text(row.label));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(row.icon, color: color, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.title,
                  style: TextStyle(color: color, fontSize: 17, fontWeight: current ? FontWeight.w900 : FontWeight.w800),
                ),
                if (row.sub.isNotEmpty)
                  Text(
                    row.sub,
                    style: const TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          button,
        ],
      ),
    );
  }
}
