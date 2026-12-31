/// 「학습 자유이용권」 공용 화면: 잠긴 단원 구매 창 · 머리띠 버튼 · 단원 열기 전 확인.
///
/// 어느 학습소든 과목([LearningPassSubject])과 단원 id만 넘기면 된다.
/// ```dart
/// if (!await ensureLearningPassUnit(context, subject: s, unitId: id)) return;
/// ```
/// 결제는 [WalletStarGate.trySpend] 를 써서 하늘별이 모자라면 공용 충전 · 광고 · 교환 창이 뜬다.
/// 산 이용권은 기기에 저장되고 곧바로 계정(Firestore)에 올린다(실패하면 다음 동기화 때 다시 올린다).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/study_template/study_colors.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProviderContainer? _containerOf(BuildContext context) {
  try {
    return ProviderScope.containerOf(context, listen: false);
  } catch (_) {
    return null;
  }
}

Future<SharedPreferences> _prefsOf(ProviderContainer? c) async {
  SharedPreferences? fromScope;
  if (c != null) {
    try {
      fromScope = c.read(sharedPreferencesProvider);
    } catch (_) {
      // 시험처럼 설정 저장소를 덮어쓰지 않았으면 기기 기본값을 쓴다.
      fromScope = null;
    }
  }
  return fromScope ?? await SharedPreferences.getInstance();
}

/// 지금 이 단원을 열 수 있는지(창은 띄우지 않는다).
Future<LearningPassAccess> learningPassAccessOf(
  BuildContext context, {
  required LearningPassSubject subject,
  required String unitId,
  bool started = false,
}) async {
  final prefs = await _prefsOf(_containerOf(context));
  return LearningPassStore(prefs).access(subject, unitId, started: started);
}

/// 단원을 열기 전에 부른다. 열 수 있으면 true, 잠겨 있으면 구매 창을 띄우고 산 경우에만 true.
///
/// [started]는 이용권 도입 전에 이미 진도가 있는 단원이다(진행 중인 학생을 막지 않는다).
/// ProviderScope 가 없는 화면(옛 시험 등)에서는 잠그지 않는다.
Future<bool> ensureLearningPassUnit(
  BuildContext context, {
  required LearningPassSubject subject,
  required String unitId,
  bool started = false,
  Color accent = StudyColors.accent,
  Color paper = StudyColors.paper,
}) async {
  if (!subject.containsUnit(unitId)) return false;
  if (subject.isFreeUnit(unitId) || started) return true;
  final container = _containerOf(context);
  if (container == null) return true;
  final prefs = await _prefsOf(container);
  final store = LearningPassStore(prefs);
  if (store.canOpen(subject, unitId, started: started)) return true;
  if (!context.mounted) return false;
  final bought = await showLearningPassSheet(
    context,
    subject: subject,
    focusUnitId: unitId,
    accent: accent,
    paper: paper,
  );
  return bought && store.ownsUnit(subject, unitId);
}

/// 구매 창. 단원을 넘기면 「이 단원만」과 「전단원」을 함께 보여 준다. 샀으면 true.
Future<bool> showLearningPassSheet(
  BuildContext context, {
  required LearningPassSubject subject,
  String? focusUnitId,
  Color accent = StudyColors.accent,
  Color paper = StudyColors.paper,
}) async {
  final prefs = await _prefsOf(_containerOf(context));
  if (!context.mounted) return false;
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => LearningPassSheet(
      subject: subject,
      focusUnitId: focusUnitId,
      prefs: prefs,
      accent: accent,
      paper: paper,
    ),
  );
  return r == true;
}

class LearningPassSheet extends ConsumerStatefulWidget {
  const LearningPassSheet({
    super.key,
    required this.subject,
    required this.prefs,
    this.focusUnitId,
    this.accent = StudyColors.accent,
    this.paper = StudyColors.paper,
  });

  final LearningPassSubject subject;
  final SharedPreferences prefs;
  final String? focusUnitId;
  final Color accent;
  final Color paper;

  @override
  ConsumerState<LearningPassSheet> createState() => _LearningPassSheetState();
}

class _LearningPassSheetState extends ConsumerState<LearningPassSheet> {
  bool _busy = false;

  /// 목록에서 단원을 하나라도 샀는지(닫을 때 결과로 돌려준다).
  bool _changed = false;

  LearningPassStore get _store => LearningPassStore(widget.prefs);
  Color get _fill => studyButtonFill(widget.accent);
  Color get _onFill => studyOnFill(_fill);
  Color get _accentInk => studyContrast(widget.accent, widget.paper) >= 4.5
      ? widget.accent
      : StudyColors.ink;

  int? _balance(StarKind kind) {
    try {
      return ref.read(gamificationRepositoryProvider).starsOf(kind);
    } catch (_) {
      return null;
    }
  }

  Future<void> _buy({required bool full, String? unit}) async {
    if (_busy) return;
    final s = widget.subject;
    final unitId = unit ?? widget.focusUnitId;
    if (!full && unitId == null) return;
    setState(() => _busy = true);
    final cost = full ? _store.fullPassPrice(s) : s.unitPrice;
    final label = full
        ? '${s.title} ${LearningPassLabels.fullPurchase}'
        : '${s.title} ${s.unitTitleOf(unitId!)} ${LearningPassLabels.name}';
    final contentId = full
        ? LearningPassIds.full(s.id)
        : LearningPassIds.unit(s.id, unitId!);
    var paid = cost <= 0;
    if (!paid) {
      paid = await WalletStarGate.trySpend(
        context: context,
        ref: ref,
        cost: cost,
        actionLabel: label,
        kind: s.starKind,
        category: s.ledgerCategory,
        contentId: contentId,
      );
    }
    if (!paid) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (full) {
      await _store.grantFull(s);
    } else {
      await _store.grantUnit(s, unitId!);
    }
    try {
      ref.read(cloudSyncServiceProvider).pushTreePasses().ignore();
    } catch (_) {
      // 동기화 서비스가 없는 환경(시험)에서는 기기에만 남고, 다음 동기화 때 올라간다.
    }
    if (!mounted) return;
    if (!full && unit != null) {
      // 목록에서 산 경우: 창을 닫지 않고 다른 단원도 고를 수 있게 둔다.
      setState(() {
        _busy = false;
        _changed = true;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  /// 대단원 목록: 단원마다 「만능 N개」 구매 버튼(맛보기 · 보유는 표시만).
  List<Widget> _unitRows(LearningPassSubject s, StarKind kind, Color ink) {
    return [
      for (final id in s.unitIds)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Expanded(
              child: Text(
                s.unitTitleOf(id),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w700, height: 1.3),
              ),
            ),
            const SizedBox(width: 8),
            _unitTrailing(s, kind, id, ink),
          ]),
        ),
    ];
  }

  Widget _unitTrailing(LearningPassSubject s, StarKind kind, String id, Color ink) {
    if (s.isFreeUnit(id)) {
      return Text('맛보기', style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w800));
    }
    if (_store.ownsUnit(s, id)) {
      return Text('보유 중', style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w800));
    }
    return FilledButton(
      key: ValueKey('lpBuyUnit_$id'),
      onPressed: _busy ? null : () => _buy(full: false, unit: id),
      style: FilledButton.styleFrom(
        backgroundColor: _fill,
        foregroundColor: _onFill,
        disabledBackgroundColor: const Color(0xFFD1D5DB),
        disabledForegroundColor: const Color(0xFF4B5563),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      child: Text('${kind.shortKo} ${s.unitPrice}개', style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.subject;
    final store = _store;
    final unitId = widget.focusUnitId;
    final full = store.hasFullPass(s);
    final unitOwned = unitId != null && store.ownsUnit(s, unitId);
    final fullPrice = store.fullPassPrice(s);
    final credit = store.ownedCredit(s);
    final owned = store.ownedUnitCount(s);
    final balance = _balance(s.starKind);
    const ink = StudyColors.ink;
    const soft = StudyColors.inkSoft;
    final kind = s.starKind;
    return Dialog(
      key: const ValueKey('learningPassSheet'),
      backgroundColor: widget.paper,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: StudyColors.line),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 460,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${s.title} ${LearningPassLabels.name}',
                style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const LearningPassDistributionNotice(),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (unitId != null && !unitOwned)
                        Text(
                          '「${s.unitTitleOf(unitId)}」은 학습 자유이용권으로 열어요. '
                          '이용권이 있으면 그 단원의 개념 · 문제 · 게임을 별 없이 계속 쓸 수 있어요.',
                          style: const TextStyle(color: ink, height: 1.45),
                        ),
                      if (unitId == null && !full)
                        Text(
                          '${LearningPassLabels.unitPurchase}(단원마다 ${kind.labelKo} ${s.unitPrice}개) 또는 '
                          '${LearningPassLabels.fullPurchase}로 열 수 있어요. '
                          '앞 ${s.freeUnitCount}단원은 이용권 없이 열려요.',
                          style: const TextStyle(color: ink, height: 1.45),
                        ),
                      if (full)
                        const Text(
                          '${LearningPassLabels.using}이에요. 이 과목의 모든 단원을 별 없이 쓸 수 있어요.',
                          key: ValueKey('lpUsing'),
                          style: TextStyle(color: ink, height: 1.45, fontWeight: FontWeight.w700),
                        ),
                      const SizedBox(height: 10),
                      Container(
                        key: const ValueKey('learningPassBenefits'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color.alphaBlend(widget.accent.withAlpha(18), widget.paper),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('이용권으로 할 수 있는 것',
                                style: TextStyle(color: ink, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            const Text('1. 자유이용권이 적용된 학습 트리를 전부 열 수 있어요.',
                                style: TextStyle(color: ink, height: 1.45)),
                            const Text('2. 자유이용권이 적용된 영역을 학습할 때 별이 차감되지 않아요.',
                                style: TextStyle(color: ink, height: 1.45)),
                            if (s.supportsWorksheet)
                              const Text('3. 적용 범위에서 문제를 생성하거나 학습지를 만들 수 있어요.',
                                  style: TextStyle(color: ink, height: 1.45)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (unitId == null && !full) ..._unitRows(s, kind, ink),
                      if (unitId == null && !full) const SizedBox(height: 4),
                      if (!full)
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: StudyColors.line),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${LearningPassLabels.fullPurchase}: 전체 ${s.unitCount}단원 '
                            '${s.excludeFreeUnitsFromFullPrice ? '(무료 ${s.freeUnitCount}단원 제외) ' : ''}'
                            '${s.pricedUnitCount * s.unitPrice}개 → 1단원 할인 −${s.fullPassDiscount}개'
                            '${owned > 0 ? '\n이미 산 $owned단원 공제 −$credit개' : ''}'
                            '\n결제: ${kind.labelKo} $fullPrice개',
                            key: const ValueKey('lpFullBreakdown'),
                            style: const TextStyle(color: ink, height: 1.45, fontSize: 13.5),
                          ),
                        ),
                      if (balance != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          '지금 가진 ${kind.labelKo}: $balance개',
                          style: const TextStyle(color: soft, fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (unitId != null && !unitOwned) ...[
                OutlinedButton(
                  key: const ValueKey('lpBuyUnit'),
                  onPressed: _busy ? null : () => _buy(full: false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _accentInk,
                    side: BorderSide(color: _accentInk, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('이 단원만 열기 · ${kind.labelKo} ${s.unitPrice}개'),
                ),
                const SizedBox(height: 8),
              ],
              if (!full)
                FilledButton(
                  key: const ValueKey('lpBuyFull'),
                  onPressed: _busy ? null : () => _buy(full: true),
                  style: FilledButton.styleFrom(
                    backgroundColor: _fill,
                    foregroundColor: _onFill,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text('전단원 열기 · ${kind.labelKo} $fullPrice개'),
                ),
              TextButton(
                key: const ValueKey('lpClose'),
                onPressed: _busy ? null : () => Navigator.of(context).pop(_changed),
                style: TextButton.styleFrom(foregroundColor: ink),
                child: const Text('닫기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Presentation only: callers keep their own wallet and ownership logic.
Future<bool?> showLearningPassConfirmation(
  BuildContext context, {
  required String title,
  required String details,
  required String confirmLabel,
  String cancelLabel = '닫기',
  bool canConfirm = true,
  Key? confirmKey,
  Color paper = StudyColors.paper,
  Color ink = StudyColors.ink,
  Color accent = StudyColors.accent,
  Color line = StudyColors.line,
}) {
  final fill = studyButtonFill(accent);
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('learningPassConfirmation'),
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: line),
      ),
      scrollable: true,
      title: Text(title, style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w900)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LearningPassDistributionNotice(ink: ink),
          const SizedBox(height: 10),
          Text(details, style: TextStyle(color: ink, height: 1.45)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          style: TextButton.styleFrom(foregroundColor: ink),
          child: Text(cancelLabel),
        ),
        FilledButton(
          key: confirmKey,
          onPressed: canConfirm ? () => Navigator.of(dialogContext).pop(true) : null,
          style: FilledButton.styleFrom(
            backgroundColor: fill,
            foregroundColor: studyOnFill(fill),
            disabledBackgroundColor: const Color(0xFFECE9EF),
            disabledForegroundColor: const Color(0xFF4B5563),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

class LearningPassDistributionNotice extends StatelessWidget {
  const LearningPassDistributionNotice({super.key, this.ink = StudyColors.ink});

  final Color ink;

  @override
  Widget build(BuildContext context) => Text(
    '이용권에 콘텐츠·학습지의 배포 권한은 포함되지 않아요. '
    '학습 사이트나 커뮤니티에 무단으로 올리거나 재배포할 수 없어요.',
    key: const ValueKey('learningPassDistributionNotice'),
    style: TextStyle(color: ink, height: 1.35, fontSize: 13),
  );
}

/// 학습소 머리띠에 두는 「학습 자유이용권」 버튼. 이용 중이면 표시만 바뀐다.
class LearningPassChip extends StatefulWidget {
  const LearningPassChip({
    super.key,
    required this.subject,
    this.onChanged,
    this.accent = StudyColors.accent,
    this.paper = StudyColors.paper,
    this.compact = false,
  });

  final LearningPassSubject subject;
  final VoidCallback? onChanged;
  final Color accent;
  final Color paper;
  final bool compact;

  @override
  State<LearningPassChip> createState() => _LearningPassChipState();
}

class _LearningPassChipState extends State<LearningPassChip> {
  bool? _full;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LearningPassChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subject.id != widget.subject.id) _load();
  }

  Future<void> _load() async {
    final subject = widget.subject;
    try {
      final prefs = await _prefsOf(_containerOf(context));
      if (!mounted || subject.id != widget.subject.id) return;
      setState(() => _full = LearningPassStore(prefs).hasFullPass(subject));
    } on MissingPluginException {
      // Standalone widget previews can have no platform persistence.
    }
  }

  Future<void> _tap() async {
    final bought = await showLearningPassSheet(
      context,
      subject: widget.subject,
      accent: widget.accent,
      paper: widget.paper,
    );
    if (!mounted) return;
    await _load();
    if (bought) widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final full = _full ?? false;
    final label = full ? '이용권 이용 중' : LearningPassLabels.name;
    final fill = studyButtonFill(widget.accent);
    final foreground = full ? studyOnFill(fill)
        : (studyContrast(widget.accent, Colors.white) >= 4.5 ? widget.accent : StudyColors.ink);
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        key: ValueKey('learningPassChip_${widget.subject.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: _tap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 8 : 11, vertical: 6),
          decoration: BoxDecoration(
            color: full ? fill : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.accent, width: 1.5),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
              full ? Icons.verified_rounded : Icons.confirmation_number_outlined,
              size: 16,
              color: foreground,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: foreground,
                fontWeight: FontWeight.w800,
                fontSize: widget.compact ? 12 : 13,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
