import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/dorm/data/dorm_repository.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_journal_widgets.dart';

class DormDiaryScreen extends ConsumerStatefulWidget {
  const DormDiaryScreen({super.key, this.dayKey});

  final String? dayKey;

  @override
  ConsumerState<DormDiaryScreen> createState() => _DormDiaryScreenState();
}

enum _DiaryGate { checking, open, setPin, unlock }

class _DormDiaryScreenState extends ConsumerState<DormDiaryScreen>
    with WidgetsBindingObserver {
  static const _lineHeight = 32.0;
  static const _leftMargin = 28.0;

  late DateTime _day;
  late final TextEditingController _ctrl;
  var _loaded = false;
  var _gate = _DiaryGate.checking;

  DateTime get _today => dormDateOnly(DateTime.now());

  bool get _canNext => _day.isBefore(_today);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _day = parseDormDayKey(widget.dayKey) ?? _today;
    if (_day.isAfter(_today)) _day = _today;
    _ctrl = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyGate());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_loaded) {
      unawaited(
        ref.read(dormRepositoryProvider).saveDiary(_day, _ctrl.text),
      );
    }
    _ctrl.dispose();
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

  void _applyGate() {
    if (!mounted) return;
    final repo = ref.read(dormRepositoryProvider);
    if (!repo.hasAnyDiaryText) {
      _unlockAndLoad();
      return;
    }
    setState(() {
      _gate = repo.hasDiaryPassword ? _DiaryGate.unlock : _DiaryGate.setPin;
    });
  }

  void _unlockAndLoad() {
    if (!mounted) return;
    final entry = ref.read(dormRepositoryProvider).diaryOn(_day);
    _ctrl.text = entry?.body ?? '';
    setState(() {
      _gate = _DiaryGate.open;
      _loaded = true;
    });
  }

  Future<bool> _onSetPin(String pin) async {
    final ok = await ref.read(dormRepositoryProvider).setDiaryPassword(pin);
    if (!ok) return false;
    ref.invalidate(dormRepositoryProvider);
    _unlockAndLoad();
    return true;
  }

  Future<bool> _onUnlock(String pin) async {
    if (!ref.read(dormRepositoryProvider).checkDiaryPassword(pin)) {
      return false;
    }
    _unlockAndLoad();
    return true;
  }

  Future<void> _persist() async {
    if (!_loaded) return;
    await ref.read(dormRepositoryProvider).saveDiary(_day, _ctrl.text);
  }

  Future<void> _goTo(DateTime day) async {
    final next = dormDateOnly(day);
    if (next.isAfter(_today)) return;
    if (dormDayKey(next) == dormDayKey(_day)) return;
    await _persist();
    if (!mounted) return;
    setState(() {
      _day = next;
      _ctrl.text = ref.read(dormRepositoryProvider).diaryOn(next)?.body ?? '';
    });
  }

  void _pop() {
    unawaited(_persist());
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.dormMine);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dorm = ref.watch(dormRepositoryProvider);
    final strip = dormStripDays(
      saved: dorm.diaryDays,
      selected: _day,
      today: _today,
    );
    final pad = responsiveScaled(context, phone: 16, tablet: 28);

    return DormPortraitLock(
      child: PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, _) {
          unawaited(_persist());
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFE8D7B0),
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
                          '일기장',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: DormPalette.diaryInk,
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
                  if (_gate == _DiaryGate.checking)
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: DormPalette.diaryInk,
                        ),
                      ),
                    )
                  else if (_gate != _DiaryGate.open)
                    Expanded(
                      child: DormDiaryLockPane(
                        mode: _gate == _DiaryGate.setPin
                            ? DormDiaryLockMode.setPin
                            : DormDiaryLockMode.unlock,
                        onSubmit: _gate == _DiaryGate.setPin
                            ? _onSetPin
                            : _onUnlock,
                        onCancel: _pop,
                      ),
                    )
                  else
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: DormPalette.diaryPaper,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFC9B48A),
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
                            padding: const EdgeInsets.fromLTRB(10, 14, 14, 12),
                            child: Column(
                              children: [
                                DormDateHeader(
                                  day: _day,
                                  ink: DormPalette.diaryInk,
                                  onPrev: () => _goTo(
                                    _day.subtract(const Duration(days: 1)),
                                  ),
                                  onNext: () => _goTo(
                                    _day.add(const Duration(days: 1)),
                                  ),
                                  canNext: _canNext,
                                ),
                                const SizedBox(height: 8),
                                DormDayStrip(
                                  days: strip,
                                  selected: _day,
                                  ink: DormPalette.diaryInk,
                                  fill: DormPalette.diaryPaper,
                                  onPick: _goTo,
                                ),
                                const SizedBox(height: 8),
                                const Divider(
                                  height: 1,
                                  color: Color(0xFFD9C9A8),
                                ),
                                Expanded(
                                  child: CustomPaint(
                                    painter: LinedPaperPainter(
                                      lineHeight: _lineHeight,
                                      lineColor: DormPalette.diaryLine,
                                      marginColor: DormPalette.diaryMargin,
                                      leftMargin: _leftMargin,
                                    ),
                                    child: TextField(
                                      controller: _ctrl,
                                      maxLines: null,
                                      expands: true,
                                      keyboardType: TextInputType.multiline,
                                      textAlignVertical: TextAlignVertical.top,
                                      cursorColor: DormPalette.diaryInk,
                                      scrollPadding: const EdgeInsets.only(
                                        bottom: 72,
                                      ),
                                      style: const TextStyle(
                                        color: DormPalette.diaryInk,
                                        fontSize: 16,
                                        height: _lineHeight / 16,
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: '오늘 있었던 일을 적어 봐.',
                                        hintStyle: TextStyle(
                                          color: DormPalette.diaryInk
                                              .withValues(alpha: 0.35),
                                          fontSize: 16,
                                          height: _lineHeight / 16,
                                        ),
                                        contentPadding: const EdgeInsets.only(
                                          left: _leftMargin + 10,
                                          right: 8,
                                          top: 4,
                                          bottom: 24,
                                        ),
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