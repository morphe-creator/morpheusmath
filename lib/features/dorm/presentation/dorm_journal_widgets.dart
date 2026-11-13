import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_portrait_lock.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/dorm/data/dorm_repository.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

/// 일기장처럼 세로가 긴 화면. 기숙사에서만 쓰고, 나가면 가로로 되돌린다.
class DormPortraitLock extends StatelessWidget {
  const DormPortraitLock({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppPortraitLock(child: child);
}

abstract final class DormPalette {
  static const wood = Color(0xFF2A2118);
  static const cream = Color(0xFFF6EED4);
  static const gold = Color(0xFFD4A574);
  static const goldBright = Color(0xFFFFE082);
  static const diaryPaper = Color(0xFFF6EED4);
  static const diaryLine = Color(0xFFD9C9A8);
  static const diaryMargin = Color(0xFFD98A8A);
  static const diaryInk = Color(0xFF3A2A16);
  static const plannerPaper = Color(0xFFEEF3E8);
  static const plannerSage = Color(0xFFD5E2D0);
  static const plannerInk = Color(0xFF2C3A2E);
  static const plannerLine = Color(0xFFC5D4C0);
  static const plannerCheck = Color(0xFF5E8A66);
}

class DormNavChip extends StatelessWidget {
  const DormNavChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTapObject(
      haptic: HubHapticKind.selection,
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xCC3A2A16),
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            border: const Border.fromBorderSide(
              BorderSide(color: DormPalette.gold, width: 1.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: DormPalette.goldBright),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: DormPalette.cream,
                    fontWeight: FontWeight.w800,
                    fontSize: 9,
                    height: 1,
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

class DormDateHeader extends StatelessWidget {
  const DormDateHeader({
    super.key,
    required this.day,
    required this.ink,
    required this.onPrev,
    required this.onNext,
    this.canNext = true,
  });

  final DateTime day;
  final Color ink;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final bool canNext;

  @override
  Widget build(BuildContext context) {
    final titleSize = responsiveScaled(context, phone: 18, tablet: 24);
    return Row(
      children: [
        _ChevronButton(label: '◀', ink: ink, onTap: onPrev),
        Expanded(
          child: Text(
            formatDormDateKo(day),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.w800,
              fontSize: titleSize,
              letterSpacing: 0.4,
            ),
          ),
        ),
        _ChevronButton(
          label: '▶',
          ink: ink,
          onTap: canNext ? onNext : null,
        ),
      ],
    );
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({
    required this.label,
    required this.ink,
    required this.onTap,
  });

  final String label;
  final Color ink;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            color: ink.withValues(alpha: enabled ? 0.9 : 0.25),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class DormDayStrip extends StatelessWidget {
  const DormDayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.ink,
    required this.fill,
    required this.onPick,
  });

  final List<DateTime> days;
  final DateTime selected;
  final Color ink;
  final Color fill;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final d = days[i];
          final on = dormDayKey(d) == dormDayKey(selected);
          return GestureDetector(
            onTap: () => onPick(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: on ? ink.withValues(alpha: 0.88) : fill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ink.withValues(alpha: 0.28)),
              ),
              child: Text(
                '${d.month}.${d.day}',
                style: TextStyle(
                  color: on ? fill : ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class LinedPaperPainter extends CustomPainter {
  LinedPaperPainter({
    required this.lineHeight,
    required this.lineColor,
    this.marginColor,
    this.topInset = 0,
    this.leftMargin = 0,
  });

  final double lineHeight;
  final Color lineColor;
  final Color? marginColor;
  final double topInset;
  final double leftMargin;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    for (double y = topInset + lineHeight; y < size.height; y += lineHeight) {
      canvas.drawLine(
        Offset(leftMargin > 0 ? leftMargin : 0, y),
        Offset(size.width, y),
        paint,
      );
    }
    if (marginColor != null && leftMargin > 0) {
      final m = Paint()
        ..color = marginColor!
        ..strokeWidth = 1.4;
      canvas.drawLine(Offset(leftMargin, 0), Offset(leftMargin, size.height), m);
    }
  }

  @override
  bool shouldRepaint(covariant LinedPaperPainter oldDelegate) {
    return oldDelegate.lineHeight != lineHeight ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.marginColor != marginColor ||
        oldDelegate.topInset != topInset ||
        oldDelegate.leftMargin != leftMargin;
  }
}

List<DateTime> dormStripDays({
  required List<DateTime> saved,
  required DateTime selected,
  required DateTime today,
}) {
  final map = <String, DateTime>{};
  void add(DateTime d) {
    final k = dormDayKey(d);
    map[k] = dormDateOnly(d);
  }

  for (final d in saved) {
    add(d);
  }
  add(today);
  add(selected);
  final list = map.values.toList()..sort();
  return list;
}

class DormOwnerNameDialog extends StatefulWidget {
  const DormOwnerNameDialog({
    super.key,
    required this.initial,
    required this.firstTime,
    required this.onSubmit,
  });

  final String initial;
  final bool firstTime;
  final Future<bool> Function(String name) onSubmit;

  @override
  State<DormOwnerNameDialog> createState() => _DormOwnerNameDialogState();
}

class _DormOwnerNameDialogState extends State<DormOwnerNameDialog> {
  late final TextEditingController _ctrl;
  String? _error;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '이름을 적어 줘.');
      return;
    }
    if (name.length > kDormOwnerNameMaxLen) {
      setState(() => _error = '이름은 12자까지.');
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    final ok = await widget.onSubmit(name);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _error = '이름을 적어 줘.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: maxH),
        child: Material(
          color: DormPalette.cream,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DormPalette.gold, width: 1.6),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.firstTime ? '이 기숙사, 누구 이름으로 둘까?' : '이름을 바꿀까?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: DormPalette.wood,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.firstTime
                        ? '문패에 적을 이름이야. 나중에 언제든 바꿀 수 있어.'
                        : '문패만 다시 적을게.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: DormPalette.wood.withValues(alpha: 0.7),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ctrl,
                    autofocus: true,
                    maxLength: kDormOwnerNameMaxLen,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    style: const TextStyle(
                      color: DormPalette.wood,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: '이름',
                      hintStyle: TextStyle(
                        color: DormPalette.wood.withValues(alpha: 0.35),
                      ),
                      counter: const SizedBox.shrink(),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: DormPalette.gold),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: DormPalette.wood,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFB05050),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: DormPalette.gold,
                      foregroundColor: DormPalette.wood,
                      disabledBackgroundColor: DormPalette.gold.withValues(
                        alpha: 0.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      minimumSize: const Size.fromHeight(40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      widget.firstTime ? '들어가기' : '저장',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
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

enum DormDiaryLockMode { setPin, unlock }

class DormDiaryLockPane extends StatefulWidget {
  const DormDiaryLockPane({
    super.key,
    required this.mode,
    required this.onSubmit,
    required this.onCancel,
  });

  final DormDiaryLockMode mode;
  final Future<bool> Function(String pin) onSubmit;
  final VoidCallback onCancel;

  @override
  State<DormDiaryLockPane> createState() => _DormDiaryLockPaneState();
}

class _DormDiaryLockPaneState extends State<DormDiaryLockPane> {
  late final TextEditingController _pin;
  late final TextEditingController _confirm;
  String? _error;
  var _busy = false;

  bool get _isSet => widget.mode == DormDiaryLockMode.setPin;

  @override
  void initState() {
    super.initState();
    _pin = TextEditingController();
    _confirm = TextEditingController();
  }

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pin = _pin.text.trim();
    if (pin.length < kDormDiaryPinMin || pin.length > kDormDiaryPinMax) {
      setState(() {
        _error = '비밀번호는 $kDormDiaryPinMin~$kDormDiaryPinMax자로 해 줘.';
      });
      return;
    }
    if (_isSet && pin != _confirm.text.trim()) {
      setState(() => _error = '비밀번호가 서로 달라.');
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    final ok = await widget.onSubmit(pin);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _error = _isSet ? '비밀번호를 다시 정해 줘.' : '비밀번호가 틀렸어.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Material(
          color: DormPalette.cream,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DormPalette.gold, width: 1.6),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    _isSet ? Icons.lock_open_rounded : Icons.lock_rounded,
                    color: DormPalette.wood,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isSet ? '일기장 비밀번호를 정할까?' : '비밀번호를 적어 줘.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: DormPalette.wood,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSet
                        ? '다음에 올 때 이 번호로만 열어 볼 수 있어.'
                        : '일기를 보려면 비밀번호가 필요해.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: DormPalette.wood.withValues(alpha: 0.7),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pin,
                    autofocus: true,
                    obscureText: true,
                    maxLength: kDormDiaryPinMax,
                    textInputAction:
                        _isSet ? TextInputAction.next : TextInputAction.done,
                    onSubmitted: (_) {
                      if (_isSet) return;
                      _submit();
                    },
                    style: const TextStyle(
                      color: DormPalette.wood,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: '비밀번호',
                      hintStyle: TextStyle(
                        color: DormPalette.wood.withValues(alpha: 0.35),
                      ),
                      counter: const SizedBox.shrink(),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: DormPalette.gold),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: DormPalette.wood,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  if (_isSet) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _confirm,
                      obscureText: true,
                      maxLength: kDormDiaryPinMax,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      style: const TextStyle(
                        color: DormPalette.wood,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: '한 번 더',
                        hintStyle: TextStyle(
                          color: DormPalette.wood.withValues(alpha: 0.35),
                        ),
                        counter: const SizedBox.shrink(),
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: DormPalette.gold),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: DormPalette.wood,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFB05050),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: DormPalette.gold,
                      foregroundColor: DormPalette.wood,
                      disabledBackgroundColor:
                          DormPalette.gold.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      minimumSize: const Size.fromHeight(40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      _isSet ? '정하기' : '열기',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : widget.onCancel,
                    child: Text(
                      '방으로 돌아가기',
                      style: TextStyle(
                        color: DormPalette.wood.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w700,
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
