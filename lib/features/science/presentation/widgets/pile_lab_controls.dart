import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/pile_work.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 은설·흑설 질량·높이, 땅의 버티는 힘 f, 함께/각자 시작.
class PileLabControls extends StatelessWidget {
  const PileLabControls({
    super.key,
    required this.eunHeightM,
    required this.heukHeightM,
    required this.eunMassKg,
    required this.heukMassKg,
    required this.eunFrictionN,
    required this.heukFrictionN,
    required this.sharedFriction,
    required this.running,
    required this.finished,
    required this.eunDone,
    required this.heukDone,
    required this.eunHolding,
    required this.heukHolding,
    required this.onEunHeight,
    required this.onHeukHeight,
    required this.onEunMass,
    required this.onHeukMass,
    required this.onEunFriction,
    required this.onHeukFriction,
    required this.onSharedFriction,
    required this.onStartBoth,
    required this.onStartEun,
    required this.onStartHeuk,
    required this.onReset,
  });

  final double eunHeightM;
  final double heukHeightM;
  final double eunMassKg;
  final double heukMassKg;
  final double eunFrictionN;
  final double heukFrictionN;
  final bool sharedFriction;
  final bool running;
  final bool finished;
  final bool eunDone;
  final bool heukDone;
  final bool eunHolding;
  final bool heukHolding;
  final ValueChanged<double> onEunHeight;
  final ValueChanged<double> onHeukHeight;
  final ValueChanged<double> onEunMass;
  final ValueChanged<double> onHeukMass;
  final ValueChanged<double> onEunFriction;
  final ValueChanged<double> onHeukFriction;
  final ValueChanged<bool> onSharedFriction;
  final VoidCallback onStartBoth;
  final VoidCallback onStartEun;
  final VoidCallback onStartHeuk;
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
        Text('조건 설정', style: LabChrome.titleStyle(context)),
        const SizedBox(height: 3),
        Text(
          '다이빙대에서 물체만 떨어뜨린다. 땅이 버티는 힘이 한 일을 받는다.',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: LabChrome.hintStyle(context),
        ),
        const SizedBox(height: 4),
        Text(
          'g=10 · PE=mgh, KE=½mv², 한 일 W=f·d, d=mgh/f',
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
                '은설 높이',
                '${PileWork.formatNumber(eunHeightM)} m',
                eunHeightM,
                PileWork.minHeightM,
                PileWork.maxHeightM,
                locked ? null : onEunHeight,
              ),
              _row(
                '흑설 높이',
                '${PileWork.formatNumber(heukHeightM)} m',
                heukHeightM,
                PileWork.minHeightM,
                PileWork.maxHeightM,
                locked ? null : onHeukHeight,
              ),
              _row(
                '은설 질량',
                '${PileWork.formatNumber(eunMassKg)} kg',
                eunMassKg,
                PileWork.minMassKg,
                PileWork.maxMassKg,
                locked ? null : onEunMass,
              ),
              _row(
                '흑설 질량',
                '${PileWork.formatNumber(heukMassKg)} kg',
                heukMassKg,
                PileWork.minMassKg,
                PileWork.maxMassKg,
                locked ? null : onHeukMass,
              ),
              if (sharedFriction)
                _row(
                  '땅의 버티는 힘 f',
                  '${PileWork.formatNumber(eunFrictionN)} N',
                  eunFrictionN,
                  PileWork.minFrictionN,
                  PileWork.maxFrictionN,
                  locked ? null : onEunFriction,
                )
              else ...[
                _row(
                  '은설 땅 f',
                  '${PileWork.formatNumber(eunFrictionN)} N',
                  eunFrictionN,
                  PileWork.minFrictionN,
                  PileWork.maxFrictionN,
                  locked ? null : onEunFriction,
                ),
                _row(
                  '흑설 땅 f',
                  '${PileWork.formatNumber(heukFrictionN)} N',
                  heukFrictionN,
                  PileWork.minFrictionN,
                  PileWork.maxFrictionN,
                  locked ? null : onHeukFriction,
                ),
              ],
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                '땅 따로',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LabChrome.labelStyle(context),
              ),
            ),
            Switch(
              value: !sharedFriction,
              onChanged: locked
                  ? null
                  : (v) => onSharedFriction(!v),
              activeThumbColor: LabChrome.teal,
            ),
            Text(
              sharedFriction ? '같이' : '각자',
              style: LabChrome.labelStyle(context),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: LabFilledButton(
                label: '함께',
                onPressed: finished || running || (!eunHolding && !heukHolding)
                    ? null
                    : onStartBoth,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: LabFilledButton(
                label: '은설',
                onPressed: eunHolding && !finished ? onStartEun : null,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: LabFilledButton(
                label: '흑설',
                onPressed: heukHolding && !finished ? onStartHeuk : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LabOutlinedButton(
          label: '다시',
          onPressed: onReset,
        ),
      ],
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
