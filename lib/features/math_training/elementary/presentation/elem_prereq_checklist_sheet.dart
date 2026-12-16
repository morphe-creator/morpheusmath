/// 단원 맵의 「준비 개념」 체크리스트 화면 조각.
///
/// - [ElemPrereqChip]: 대단원 노드 아래 작은 단추(언제든 다시 열기). `준비 2/3` · `준비 완료`.
/// - [ElemPrereqBanner]: 아직 시작하지 않은 대단원이 있으면 단원 맵 위에 한 번 보이는 안내 띠.
/// - [showElemPrereqChecklist]: 왼쪽(단원 안내 · 진행) | 오른쪽(개념 목록) 가로 배치 체크리스트 창.
///   항목마다 「알고 있어요」 체크와 「배우러 가기」(앞 단원 소단원으로 바로 이동) 단추가 있다.
///
/// 체크 상태는 [ElemPrereqChecklistStore] 에만 저장한다(진도 · 별 · 점수 키는 건드리지 않는다).
/// 색은 EyChrome 쌍만 쓴다: 채운 단추 seal/흰 글자(9.6:1), 테두리 단추 paperCard/seal(9.2:1).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_checklist.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// 체크리스트 창을 닫으며 고른 일.
sealed class ElemPrereqChoice {
  const ElemPrereqChoice();
}

/// 「이 단원 시작하기」.
final class ElemPrereqStart extends ElemPrereqChoice {
  const ElemPrereqStart();
}

/// 「배우러 가기」: 앞 단원 소단원으로 이동.
final class ElemPrereqGo extends ElemPrereqChoice {
  const ElemPrereqGo(this.concept, this.target);

  final ElemPrereqConcept concept;
  final ElemPrereqTarget target;
}

/// 대단원 노드 아래 「준비 개념」 단추.
class ElemPrereqChip extends StatelessWidget {
  const ElemPrereqChip({super.key, required this.unit, required this.known, required this.total, required this.onTap});

  final ElemUnit unit;
  final int known;
  final int total;
  final VoidCallback onTap;

  static const double height = 34;

  @override
  Widget build(BuildContext context) {
    final done = total > 0 && known >= total;
    final fg = done ? Colors.white : EyChrome.seal;
    final bg = done ? EyChrome.seal : EyChrome.paperCard;
    return Semantics(
      button: true,
      label: '${unit.title} 준비 개념, $total개 중 $known개 알고 있어요',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: StadiumBorder(
          side: BorderSide(color: EyChrome.seal, width: done ? 0 : 1.4),
        ),
        child: InkWell(
          key: ValueKey('elem-prereq-chip-${unit.id}'),
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(done ? Icons.task_alt_rounded : Icons.checklist_rounded, size: 17, color: fg),
                    const SizedBox(width: 4),
                    Text(
                      done ? '준비 완료' : '준비 $known/$total',
                      style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 단원 맵 위 안내 띠(한 번 보이고, 열거나 닫으면 다시 나오지 않는다).
class ElemPrereqBanner extends StatelessWidget {
  const ElemPrereqBanner({
    super.key,
    required this.unit,
    required this.count,
    required this.onOpen,
    required this.onDismiss,
  });

  final ElemUnit unit;
  final int count;
  final VoidCallback onOpen;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('elem-prereq-banner-${unit.id}'),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: EyChrome.keyFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EyChrome.keyBorder, width: 1.4),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_rounded, color: EyChrome.keyTitle, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '「${unit.title}」 준비 개념 $count가지를 먼저 확인해 볼까요?',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: EyChrome.ink, fontSize: 15, fontWeight: FontWeight.w800, height: 1.25),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const ValueKey('elem-prereq-banner-open'),
            style: elemFilled().copyWith(
              minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
              textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            ),
            onPressed: onOpen,
            child: const Text('확인하기'),
          ),
          IconButton(
            key: const ValueKey('elem-prereq-banner-close'),
            tooltip: '안내 닫기',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: const Icon(Icons.close_rounded, color: EyChrome.ink),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

/// 준비 개념 체크리스트 창. 닫기 · 바깥 누르기는 null.
Future<ElemPrereqChoice?> showElemPrereqChecklist({
  required BuildContext context,
  required ElemUnit unit,
  required int grade,
  required ElemPrereqChecklistStore store,
}) {
  return showDialog<ElemPrereqChoice>(
    context: context,
    builder: (ctx) {
      final size = MediaQuery.sizeOf(ctx);
      final insetH = size.width < 700 ? 12.0 : 24.0;
      final insetV = size.height < 420 ? 8.0 : 16.0;
      return Theme(
        data: EyChrome.theme(Theme.of(ctx)),
        child: Dialog(
          key: ValueKey('elem-prereq-dialog-${unit.id}'),
          backgroundColor: EyChrome.paperCard,
          insetPadding: EdgeInsets.symmetric(horizontal: insetH, vertical: insetV),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: EyChrome.line),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 920, maxHeight: (size.height - insetV * 2).clamp(200.0, 620.0)),
            child: ElemPrereqChecklistPanel(
              unit: unit,
              grade: grade,
              store: store,
              onClose: (choice) => Navigator.of(ctx).pop(choice),
            ),
          ),
        ),
      );
    },
  );
}

/// 체크리스트 본문(창 없이도 테스트할 수 있게 따로 둔다).
class ElemPrereqChecklistPanel extends StatefulWidget {
  const ElemPrereqChecklistPanel({
    super.key,
    required this.unit,
    required this.grade,
    required this.store,
    required this.onClose,
  });

  final ElemUnit unit;
  final int grade;
  final ElemPrereqChecklistStore store;
  final ValueChanged<ElemPrereqChoice?> onClose;

  @override
  State<ElemPrereqChecklistPanel> createState() => _ElemPrereqChecklistPanelState();
}

class _ElemPrereqChecklistPanelState extends State<ElemPrereqChecklistPanel> {
  final _listScroll = ScrollController();
  late final List<ElemPrereqConcept> _items = ElemPrereqChecklist.forUnit(widget.unit.id);
  late final Map<String, bool> _known = {for (final c in _items) c.id: widget.store.known(widget.unit.id, c.id)};

  int get _knownCount => _known.values.where((v) => v).length;

  @override
  void dispose() {
    _listScroll.dispose();
    super.dispose();
  }

  Future<void> _toggle(ElemPrereqConcept c) async {
    final next = !(_known[c.id] ?? false);
    setState(() => _known[c.id] = next);
    await widget.store.setKnown(widget.unit.id, c.id, next);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final leftW = (box.maxWidth * 0.3).clamp(150.0, 250.0);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: leftW, child: _intro()),
                  const VerticalDivider(width: 1, thickness: 1, color: EyChrome.line),
                  Expanded(child: _list()),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: EyChrome.line),
            _bottomBar(),
          ],
        );
      },
    );
  }

  Widget _intro() {
    final total = _items.length;
    final known = _knownCount;
    final done = total > 0 && known == total;
    return SingleChildScrollView(
      key: const ValueKey('elem-prereq-intro'),
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(color: EyChrome.seal, shape: BoxShape.circle),
                child: const Icon(Icons.fact_check_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '준비 개념',
                  style: TextStyle(color: EyChrome.seal, fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.unit.title,
            key: const ValueKey('elem-prereq-unit-title'),
            style: const TextStyle(color: EyChrome.ink, fontSize: 19, fontWeight: FontWeight.w900, height: 1.25),
          ),
          const SizedBox(height: 6),
          const Text(
            '이 단원을 배우기 전에 알고 있으면 훨씬 쉬워지는 개념이에요. 알고 있는 개념에 체크해 보세요.',
            style: TextStyle(color: EyChrome.ink, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            '알고 있어요 $known / $total',
            key: const ValueKey('elem-prereq-progress'),
            style: const TextStyle(color: EyChrome.seal, fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : known / total,
              minHeight: 8,
              color: EyChrome.seal,
              backgroundColor: EyChrome.paperDeep,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            done ? '준비가 다 됐어요! 바로 시작해 볼까요?' : '잘 모르는 개념은 「배우러 가기」로 먼저 살펴보고 와도 좋아요.',
            key: const ValueKey('elem-prereq-tip'),
            style: const TextStyle(color: EyChrome.ink, fontSize: 14, fontWeight: FontWeight.w700, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _list() {
    return Scrollbar(
      controller: _listScroll,
      thumbVisibility: true,
      child: ListView.separated(
        key: const ValueKey('elem-prereq-list'),
        controller: _listScroll,
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _item(_items[i]),
      ),
    );
  }

  Widget _item(ElemPrereqConcept c) {
    final checked = _known[c.id] ?? false;
    final target = ElemPrereqChecklist.targetOf(c);
    return Container(
      key: ValueKey('elem-prereq-item-${c.id}'),
      decoration: BoxDecoration(
        color: checked ? EyChrome.choiceCorrect : EyChrome.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: checked ? EyChrome.correctInk : EyChrome.line, width: checked ? 1.6 : 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Semantics(
              checked: checked,
              button: true,
              label: '${c.title}, 이 개념을 알고 있어요',
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey('elem-prereq-check-${c.id}'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => _toggle(c),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: Icon(
                            checked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                            key: ValueKey('elem-prereq-box-${c.id}-${checked ? 'on' : 'off'}'),
                            size: 30,
                            color: checked ? EyChrome.correctInk : EyChrome.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.title,
                              style: const TextStyle(
                                color: EyChrome.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              c.desc,
                              style: const TextStyle(
                                color: EyChrome.ink,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                            if (target != null) ...[
                              const SizedBox(height: 3),
                              elemMathText(
                                target.label,
                                style: const TextStyle(
                                  color: EyChrome.inkSoft,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  height: 1.3,
                                ),
                              ),
                            ],
                            if (checked) ...[
                              const SizedBox(height: 3),
                              const Text(
                                '알고 있어요',
                                style: TextStyle(color: EyChrome.correctInk, fontSize: 13, fontWeight: FontWeight.w900),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (target != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 10, 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: OutlinedButton(
                  key: ValueKey('elem-prereq-go-${c.id}'),
                  style: elemOutlined().copyWith(
                    minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
                    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                    textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                  ),
                  onPressed: () => widget.onClose(ElemPrereqGo(c, target)),
                  child: const FittedBox(fit: BoxFit.scaleDown, child: Text('배우러 가기')),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: OutlinedButton(
              key: const ValueKey('elem-prereq-close'),
              style: elemOutlined(),
              onPressed: () => widget.onClose(null),
              child: const FittedBox(fit: BoxFit.scaleDown, child: Text('닫기')),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: FilledButton(
              key: const ValueKey('elem-prereq-start'),
              style: elemFilled(),
              onPressed: () => widget.onClose(const ElemPrereqStart()),
              child: const FittedBox(fit: BoxFit.scaleDown, child: Text('이 단원 시작하기')),
            ),
          ),
        ],
      ),
    );
  }
}
