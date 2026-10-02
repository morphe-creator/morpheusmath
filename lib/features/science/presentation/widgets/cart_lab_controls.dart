import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/cart_kinematics.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 힘·질량·마찰·초기속도·시간 슬라이더와 시작/일시정지/다시.
class CartLabControls extends StatelessWidget {
  const CartLabControls({
    super.key,
    required this.forceN,
    required this.massKg,
    required this.frictionN,
    required this.initialVelocity,
    required this.durationS,
    required this.running,
    required this.finished,
    required this.onForce,
    required this.onMass,
    required this.onFriction,
    required this.onInitialVelocity,
    required this.onDuration,
    required this.onStart,
    required this.onPause,
    required this.onReset,
  });

  final double forceN;
  final double massKg;
  final double frictionN;
  final double initialVelocity;
  final double durationS;
  final bool running;
  final bool finished;
  final ValueChanged<double> onForce;
  final ValueChanged<double> onMass;
  final ValueChanged<double> onFriction;
  final ValueChanged<double> onInitialVelocity;
  final ValueChanged<double> onDuration;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tight = constraints.maxHeight > 0 &&
            constraints.maxHeight.isFinite &&
            constraints.maxHeight < 160;
        final sliderTheme = SliderTheme.of(context).copyWith(
          trackHeight: 4,
          activeTrackColor: LabChrome.teal,
          inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
          thumbColor: LabChrome.cream,
          overlayColor: LabChrome.teal.withValues(alpha: 0.2),
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        );
        final sliders = <Widget>[
          _RowSlider(
            label: '힘 F',
            valueLabel: '${CartKinematics.formatNumber(forceN)} N',
            value: forceN,
            min: CartKinematics.minForceN,
            max: CartKinematics.maxForceN,
            onChanged: onForce,
          ),
          _RowSlider(
            label: '질량 m',
            valueLabel: '${CartKinematics.formatNumber(massKg)} kg',
            value: massKg,
            min: 1,
            max: 6,
            onChanged: onMass,
          ),
          _RowSlider(
            label: '마찰 f',
            valueLabel: '${CartKinematics.formatNumber(frictionN)} N',
            value: frictionN,
            min: CartKinematics.minFrictionN,
            max: forceN < CartKinematics.minFrictionN
                ? CartKinematics.minFrictionN
                : forceN,
            onChanged: onFriction,
          ),
          _RowSlider(
            label: '초기속도',
            valueLabel: '${CartKinematics.formatNumber(initialVelocity)} m/s',
            value: initialVelocity,
            min: 0,
            max: 8,
            onChanged: onInitialVelocity,
          ),
          _RowSlider(
            label: '시간',
            valueLabel: '${CartKinematics.formatNumber(durationS)} s',
            value: durationS,
            min: CartKinematics.minDurationS,
            max: CartKinematics.maxDurationS,
            onChanged: onDuration,
          ),
        ];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('조건 설정', style: LabChrome.titleStyle(context)),
            const SizedBox(height: 4),
            Text(
              '슬라이더를 바꾸면 달리기가 일시정지됩니다',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: LabChrome.hintStyle(context),
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: sliderTheme,
              child: tight
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(child: sliders[0]),
                            Expanded(child: sliders[1]),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(child: sliders[2]),
                            Expanded(child: sliders[3]),
                          ],
                        ),
                        sliders[4],
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: sliders,
                    ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LabFilledButton(
                    label: running ? '일시정지' : '시작',
                    onPressed: finished
                        ? null
                        : (running ? onPause : onStart),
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
      },
    );
  }
}

class _RowSlider extends StatelessWidget {
  const _RowSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final hi = max <= min ? min : max;
    final v = value.clamp(min, hi);
    final span = (hi - min).round();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            Flexible(
              flex: 4,
              child: Text(
                '$label $valueLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LabChrome.labelStyle(context),
              ),
            ),
            Expanded(
              flex: 6,
              child: Slider(
                value: v,
                min: min,
                max: hi,
                divisions: span > 0 ? span : null,
                onChanged: hi <= min ? null : onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
