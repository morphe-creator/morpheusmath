import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/flame_test.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 불꽃 반응 장면. 대기 그림에서 금속색 놀람 그림으로 바뀐다.
class FlameLabScene extends StatelessWidget {
  const FlameLabScene({super.key, required this.run});

  final FlameTestRun run;

  @override
  Widget build(BuildContext context) {
    final idle = run.idleAsset(run.actor);
    final wow = run.wowAsset(run.actor);
    final showWow = run.mix > 0.35;
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0E1A22)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: Image.asset(
                showWow ? wow : idle,
                key: ValueKey('${run.actor.name}-${showWow ? wow : idle}'),
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stack) =>
                    _FallbackFlame(run: run),
              ),
            ),
            if (run.mix > 0.15)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.42, 0.08),
                      radius: 0.72,
                      colors: [
                        run.spec.glow.withValues(alpha: 0.18 * run.mix),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 8,
              top: 8,
              child: _badge(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(BuildContext context) {
    final ready = run.showingColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC12182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (ready ? run.spec.flame : LabChrome.cream)
              .withValues(alpha: 0.55),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
        child: Text(
          ready ? '${run.spec.colorKo} 불꽃' : '겉불꽃',
          style: TextStyle(
            color: ready ? run.spec.glow : LabChrome.creamSoft,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _FallbackFlame extends StatelessWidget {
  const _FallbackFlame({required this.run});

  final FlameTestRun run;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF12182C),
      child: Center(
        child: Text(
          run.showingColor
              ? '${run.spec.nameKo} · ${run.spec.colorKo}'
              : '선을 겉불꽃에 넣는다',
          style: LabChrome.titleStyle(context),
        ),
      ),
    );
  }
}
