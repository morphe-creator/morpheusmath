import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/dorm/data/dorm_repository.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_journal_widgets.dart';

class DormPlannerScreen extends ConsumerStatefulWidget {
  const DormPlannerScreen({super.key, this.dayKey});

  final String? dayKey;

  @override
  ConsumerState<DormPlannerScreen> createState() => _DormPlannerScreenState();
}

class _DormPlannerScreenState extends ConsumerState<DormPlannerScreen>
    with WidgetsBindingObserver {
  late DormPlannerDay _day;
  late final TextEditingController _todayAdd;
  late final TextEditingController _tomorrowAdd;
  late final TextEditingController _stuckMemo;
  var _loaded = false;

  DateTime get _today => dormDateOnly(DateTime.now());

  bool get _canNext => _day.day.isBefore(_today);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    var start = parseDormDayKey(widget.dayKey) ?? _today;
    if (start.isAfter(_today)) start = _today;
    _day = DormPlannerDay(day: start);
    _todayAdd = TextEditingController();
    _tomorrowAdd = TextEditingController();
    _stuckMemo = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(start));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_loaded) {
      final snapshot = _day.copyWith(stuckMemo: _stuckMemo.text);
      unawaited(ref.read(dormRepositoryProvider).savePlanner(snapshot));
    }
    _todayAdd.dispose();
    _tomorrowAdd.dispose();
    _stuckMemo.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(_persist());
    }
  }

  void _load(DateTime day) {
    if (!mounted) return;
    final loaded = ref.read(dormRepositoryProvider).plannerOn(day);
    _stuckMemo.text = loaded.stuckMemo;
    setState(() {
      _day = loaded;
      _loaded = true;
    });
  }

  Future<void> _persist() async {
    if (!_loaded) return;
    final snapshot = _day.copyWith(stuckMemo: _stuckMemo.text);
    await ref.read(dormRepositoryProvider).savePlanner(snapshot);
  }

  Future<void> _goTo(DateTime day) async {
    final next = dormDateOnly(day);
    if (next.isAfter(_today)) return;
    if (dormDayKey(next) == dormDayKey(_day.day)) return;
    await _persist();
    if (!mounted) return;
    _load(next);
  }

  void _pop() {
    unawaited(_persist());
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.dormMine);
    }
  }

  void _addToday() {
    final text = _todayAdd.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _day = _day.copyWith(
        todayItems: [..._day.todayItems, DormPlannerItem(text: text)],
      );
      _todayAdd.clear();
    });
    unawaited(_persist());
  }

  void _addTomorrow() {
    final text = _tomorrowAdd.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _day = _day.copyWith(
        tomorrowItems: [..._day.tomorrowItems, DormPlannerItem(text: text)],
      );
      _tomorrowAdd.clear();
    });
    unawaited(_persist());
  }

  void _toggleToday(int i) {
    final items = [..._day.todayItems];
    items[i] = items[i].copyWith(done: !items[i].done);
    setState(() => _day = _day.copyWith(todayItems: items));
    unawaited(_persist());
  }

  void _toggleTomorrow(int i) {
    final items = [..._day.tomorrowItems];
    items[i] = items[i].copyWith(done: !items[i].done);
    setState(() => _day = _day.copyWith(tomorrowItems: items));
    unawaited(_persist());
  }

  void _removeToday(int i) {
    final items = [..._day.todayItems]..removeAt(i);
    setState(() => _day = _day.copyWith(todayItems: items));
    unawaited(_persist());
  }

  void _removeTomorrow(int i) {
    final items = [..._day.tomorrowItems]..removeAt(i);
    setState(() => _day = _day.copyWith(tomorrowItems: items));
    unawaited(_persist());
  }

  @override
  Widget build(BuildContext context) {
    final dorm = ref.watch(dormRepositoryProvider);
    final strip = dormStripDays(
      saved: dorm.plannerDays,
      selected: _day.day,
      today: _today,
    );
    final pad = responsiveScaled(context, phone: 14, tablet: 24);
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;

    final todayCard = _ChecklistCard(
      expand: tablet,
      title: '오늘 공부',
      hint: '오늘 할 공부를 적어 봐.',
      items: _day.todayItems,
      addController: _todayAdd,
      onAdd: _addToday,
      onToggle: _toggleToday,
      onRemove: _removeToday,
    );
    final tomorrowCard = _ChecklistCard(
      expand: tablet,
      title: '내일 할 일',
      hint: '내일 할 일을 적어 봐.',
      items: _day.tomorrowItems,
      addController: _tomorrowAdd,
      onAdd: _addTomorrow,
      onToggle: _toggleTomorrow,
      onRemove: _removeTomorrow,
      checkable: false,
    );

    return DormPortraitLock(
      child: PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, _) {
          unawaited(_persist());
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFD5DFD0),
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Padding(
            padding: EdgeInsets.fromLTRB(pad, 8, pad, pad),
            child: Column(
              children: [
                Row(
                  children: [
                    DormNavChip(
                      label: '방',
                      icon: Icons.night_shelter_outlined,
                      onTap: _pop,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '학습일지',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: DormPalette.plannerInk,
                          fontWeight: FontWeight.w800,
                          fontSize: responsiveScaled(
                            context,
                            phone: 16,
                            tablet: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: DormPalette.plannerPaper,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFB7C8B0),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                      child: Column(
                        children: [
                          DormDateHeader(
                            day: _day.day,
                            ink: DormPalette.plannerInk,
                            onPrev: () => _goTo(
                              _day.day.subtract(const Duration(days: 1)),
                            ),
                            onNext: () => _goTo(
                              _day.day.add(const Duration(days: 1)),
                            ),
                            canNext: _canNext,
                          ),
                          const SizedBox(height: 8),
                          DormDayStrip(
                            days: strip,
                            selected: _day.day,
                            ink: DormPalette.plannerInk,
                            fill: DormPalette.plannerPaper,
                            onPick: _goTo,
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: tablet
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(child: todayCard),
                                      const SizedBox(width: 10),
                                      Expanded(child: tomorrowCard),
                                    ],
                                  )
                                : ListView(
                                    children: [
                                      todayCard,
                                      const SizedBox(height: 10),
                                      tomorrowCard,
                                    ],
                                  ),
                          ),
                          const SizedBox(height: 10),
                          _SelfScorePanel(
                            score: _day.selfScore,
                            memo: _stuckMemo,
                            onScore: (v) {
                              setState(
                                () => _day = _day.copyWith(selfScore: v),
                              );
                              unawaited(_persist());
                            },
                            onMemoChanged: (_) => unawaited(_persist()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({
    required this.title,
    required this.hint,
    required this.items,
    required this.addController,
    required this.onAdd,
    required this.onToggle,
    required this.onRemove,
    this.expand = false,
    this.checkable = true,
  });

  final String title;
  final String hint;
  final List<DormPlannerItem> items;
  final TextEditingController addController;
  final VoidCallback onAdd;
  final ValueChanged<int> onToggle;
  final ValueChanged<int> onRemove;
  final bool expand;
  final bool checkable;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DormPalette.plannerLine),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: DormPalette.plannerInk,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            if (!expand) ...[
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, top: 2),
                  child: Text(
                    '아직 비어 있어.',
                    style: TextStyle(
                      color: DormPalette.plannerInk.withValues(alpha: 0.45),
                      fontSize: 12,
                    ),
                  ),
                ),
              for (var i = 0; i < items.length; i++)
                _CheckRow(
                  item: items[i],
                  checkable: checkable,
                  onToggle: () => onToggle(i),
                  onRemove: () => onRemove(i),
                ),
            ] else
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, top: 2),
                        child: Text(
                          '아직 비어 있어.',
                          style: TextStyle(
                            color: DormPalette.plannerInk.withValues(alpha: 0.45),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    for (var i = 0; i < items.length; i++)
                      _CheckRow(
                        item: items[i],
                        checkable: checkable,
                        onToggle: () => onToggle(i),
                        onRemove: () => onRemove(i),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: DormPalette.plannerLine,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: addController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => onAdd(),
                        style: const TextStyle(
                          color: DormPalette.plannerInk,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: hint,
                          hintStyle: TextStyle(
                            color: DormPalette.plannerInk.withValues(
                              alpha: 0.45,
                            ),
                            fontSize: 13,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      indent: 8,
                      endIndent: 8,
                      color: DormPalette.plannerLine,
                    ),
                    TextButton(
                      onPressed: onAdd,
                      style: TextButton.styleFrom(
                        foregroundColor: DormPalette.plannerCheck,
                        minimumSize: const Size(60, 52),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(6),
                            bottomRight: Radius.circular(6),
                          ),
                        ),
                      ),
                      child: const Text(
                        '추가',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.item,
    required this.onToggle,
    required this.onRemove,
    this.checkable = true,
  });

  final DormPlannerItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final bool checkable;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          if (checkable)
            InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  item.done
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 22,
                  color: item.done
                      ? DormPalette.plannerCheck
                      : DormPalette.plannerInk.withValues(alpha: 0.55),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
              child: Icon(
                Icons.circle,
                size: 8,
                color: DormPalette.plannerInk.withValues(alpha: 0.4),
              ),
            ),
          Expanded(
            child: Text(
              item.text,
              style: TextStyle(
                color: DormPalette.plannerInk,
                fontSize: 14,
                decoration: item.done ? TextDecoration.lineThrough : null,
                decorationColor: DormPalette.plannerInk.withValues(alpha: 0.4),
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close,
              size: 16,
              color: DormPalette.plannerInk.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelfScorePanel extends StatelessWidget {
  const _SelfScorePanel({
    required this.score,
    required this.memo,
    required this.onScore,
    required this.onMemoChanged,
  });

  final int? score;
  final TextEditingController memo;
  final ValueChanged<int> onScore;
  final ValueChanged<String> onMemoChanged;

  @override
  Widget build(BuildContext context) {
    final shown = score;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DormPalette.plannerSage,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFB7C8B0)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '스스로 평가하기',
              style: TextStyle(
                color: DormPalette.plannerInk,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    final next = (shown ?? 1) - 1;
                    onScore(next.clamp(0, kDormSelfScoreMax));
                  },
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.remove_circle_outline, size: 26),
                  color: DormPalette.plannerInk,
                ),
                Expanded(
                  child: Text(
                    shown == null ? '—점' : '$shown점',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: DormPalette.plannerInk,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    final next = (shown ?? 0) + 1;
                    onScore(next.clamp(0, kDormSelfScoreMax));
                  },
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.add_circle_outline, size: 26),
                  color: DormPalette.plannerCheck,
                ),
                Text(
                  '/ $kDormSelfScoreMax점',
                  style: TextStyle(
                    color: DormPalette.plannerInk.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            TextField(
              controller: memo,
              onChanged: onMemoChanged,
              style: const TextStyle(
                color: DormPalette.plannerInk,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: '한 줄 메모 (선택)',
                hintStyle: TextStyle(
                  color: DormPalette.plannerInk.withValues(alpha: 0.4),
                  fontSize: 12,
                ),
                border: InputBorder.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
