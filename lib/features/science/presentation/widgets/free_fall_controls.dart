import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/science/domain/free_fall_motion.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 높이·질량·초속·공기저항 + 시작/다시.
class FreeFallControls extends StatelessWidget {
  const FreeFallControls({
    super.key,
    required this.heightM,
    required this.eunMassKg,
    required this.heukMassKg,
    required this.eunV0x,
    required this.heukV0x,
    required this.eunV0y,
    required this.heukV0y,
    required this.airOn,
    required this.strongDrag,
    required this.running,
    required this.finished,
    required this.onHeight,
    required this.onEunMass,
    required this.onHeukMass,
    required this.onEunV0x,
    required this.onHeukV0x,
    required this.onEunV0y,
    required this.onHeukV0y,
    required this.onAir,
    required this.onStrongDrag,
    required this.onStart,
    required this.onReset,
  });

  final double heightM;
  final double eunMassKg;
  final double heukMassKg;
  final double eunV0x;
  final double heukV0x;
  final double eunV0y;
  final double heukV0y;
  final bool airOn;
  final bool strongDrag;
  final bool running;
  final bool finished;
  final ValueChanged<double> onHeight;
  final ValueChanged<double> onEunMass;
  final ValueChanged<double> onHeukMass;
  final ValueChanged<double> onEunV0x;
  final ValueChanged<double> onHeukV0x;
  final ValueChanged<double> onEunV0y;
  final ValueChanged<double> onHeukV0y;
  final ValueChanged<bool> onAir;
  final ValueChanged<bool> onStrongDrag;
  final VoidCallback onStart;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final locked = running;
    final sliderTheme = SliderTheme.of(context).copyWith(
      trackHeight: 4,
      activeTrackColor: LabChrome.teal,
      inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
      thumbColor: LabChrome.cream,
      overlayColor: LabChrome.teal.withValues(alpha: 0.2),
      disabledActiveTrackColor: LabChrome.teal.withValues(alpha: 0.35),
      disabledInactiveTrackColor: LabChrome.cream.withValues(alpha: 0.12),
      disabledThumbColor: LabChrome.cream.withValues(alpha: 0.4),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('조건 설정', maxLines: 1, overflow: TextOverflow.ellipsis, style: LabChrome.titleStyle(context)),
        const SizedBox(height: 3),
        Text(
          '같은 높이 다이빙대. 은설은 +x, 흑설은 −x. 마주 보면 부딪칠 수 있다. g=10',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: LabChrome.hintStyle(context),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: sliderTheme,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _row(
                '높이 h',
                '${FreeFallMotion.formatNumber(heightM)} m',
                heightM,
                FreeFallMotion.minHeightM,
                FreeFallMotion.maxHeightM,
                locked ? null : onHeight,
              ),
              _row(
                '은설 질량',
                '${FreeFallMotion.formatNumber(eunMassKg)} kg',
                eunMassKg,
                FreeFallMotion.minMassKg,
                FreeFallMotion.maxMassKg,
                locked ? null : onEunMass,
              ),
              _row(
                '흑설 질량',
                '${FreeFallMotion.formatNumber(heukMassKg)} kg',
                heukMassKg,
                FreeFallMotion.minMassKg,
                FreeFallMotion.maxMassKg,
                locked ? null : onHeukMass,
              ),
              _row(
                '은설 수평 +x',
                '${FreeFallMotion.formatNumber(eunV0x)} m/s',
                eunV0x,
                FreeFallMotion.minV0x,
                FreeFallMotion.maxV0x,
                locked ? null : onEunV0x,
              ),
              _row(
                '은설 연직',
                eunV0y <= 0
                    ? '0 놓기'
                    : '${FreeFallMotion.formatNumber(eunV0y)} m/s',
                eunV0y,
                FreeFallMotion.minV0y,
                FreeFallMotion.maxV0y,
                locked ? null : onEunV0y,
              ),
              _row(
                '흑설 수평 −x',
                '${FreeFallMotion.formatNumber(heukV0x)} m/s',
                heukV0x,
                FreeFallMotion.minV0x,
                FreeFallMotion.maxV0x,
                locked ? null : onHeukV0x,
              ),
              _row(
                '흑설 연직',
                heukV0y <= 0
                    ? '0 놓기'
                    : '${FreeFallMotion.formatNumber(heukV0y)} m/s',
                heukV0y,
                FreeFallMotion.minV0y,
                FreeFallMotion.maxV0y,
                locked ? null : onHeukV0y,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        _airRow(context, locked),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: LabFilledButton(
                label: '시작',
                onPressed: finished || running ? null : onStart,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LabOutlinedButton(
                label: '다시',
                onPressed: onReset,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _airRow(BuildContext context, bool locked) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '공기저항',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LabChrome.labelStyle(context),
              ),
            ),
            Switch(
              value: airOn,
              onChanged: locked ? null : onAir,
              activeThumbColor: LabChrome.teal,
            ),
            Text(
              airOn ? '켜짐' : '꺼짐',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LabChrome.labelStyle(context),
            ),
          ],
        ),
        if (airOn)
          Row(
            children: [
              Expanded(
                child: _presetChip(
                  context,
                  '약  c=${FreeFallMotion.formatNumber(FreeFallMotion.dragMild)}',
                  !strongDrag,
                  locked ? null : () => onStrongDrag(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _presetChip(
                  context,
                  '강  c=${FreeFallMotion.formatNumber(FreeFallMotion.dragStrong)}',
                  strongDrag,
                  locked ? null : () => onStrongDrag(true),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _presetChip(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback? onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected
                ? LabChrome.teal.withValues(alpha: 0.35)
                : LabChrome.navy.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? LabChrome.teal
                  : LabChrome.cream.withValues(alpha: 0.35),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LabChrome.creamSoft,
                fontSize: scaledFont(context, 13),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String valueLabel,
    double value,
    double min,
    double max,
    ValueChanged<double>? onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            Flexible(
              flex: 5,
              child: Text(
                '$label $valueLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFFF6E4),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: (max - min).round(),
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
