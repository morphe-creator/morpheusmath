import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/math_training/domain/graph_lab_models.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_chrome.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/graph_lab_math_text.dart';
import 'package:morpheusmath/features/math_training/presentation/graph_lab/widgets/function_curve_painter.dart';

class GraphLabHubScreen extends StatelessWidget {
  const GraphLabHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomMath);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF040610),
        body: StarryBackground(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                scaledSpacing(context, 12),
                scaledSpacing(context, 6),
                scaledSpacing(context, 12),
                scaledSpacing(context, 10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.classroomMath);
                          }
                        },
                        icon: const Icon(Icons.arrow_back_rounded),
                        color: Colors.white,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              '그래프 연구소',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: scaledFont(context, 20),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '상수를 바꾸면 그래프가 어떻게 움직일까',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.62),
                                fontSize: scaledFont(context, 12),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const WalletStarAppBarAction(focus: StarKind.blue),
                    ],
                  ),
                  SizedBox(height: scaledSpacing(context, 8)),
                  Expanded(
                    child: ListView(
                      children: [
                        _SectionTitle(
                          title: '다항함수 연구동',
                          subtitle: '일차 · 이차 · 삼차 · 사차 — 계수를 넣고 예측한 뒤 그래프를 확인합니다.',
                        ),
                        SizedBox(height: scaledSpacing(context, 8)),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 960;
                            final cards = [
                              for (final kind in GraphLabKindX.polynomials)
                                _LabEntryCard(
                                  kind: kind,
                                  onOpen: () => context.push(_routeOf(kind)),
                                ),
                            ];
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < cards.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 10),
                                    Expanded(child: cards[i]),
                                  ],
                                ],
                              );
                            }
                            return Column(
                              children: [
                                for (var i = 0; i < cards.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  cards[i],
                                ],
                              ],
                            );
                          },
                        ),
                        SizedBox(height: scaledSpacing(context, 16)),
                        const _SectionTitle(
                          title: '절댓값 연구동',
                          subtitle: '꼭짓점에서 기울기가 반대인 두 직선이 어떻게 만나는지 봅니다.',
                        ),
                        SizedBox(height: scaledSpacing(context, 8)),
                        _LabEntryCard(
                          kind: GraphLabKind.absolute,
                          onOpen: () =>
                              context.push(_routeOf(GraphLabKind.absolute)),
                        ),
                        SizedBox(height: scaledSpacing(context, 16)),
                        const _SectionTitle(
                          title: '유리·무리 연구동',
                          subtitle: '점근선과 시작점 — 식을 바꾸고 그래프가 어떻게 붙는지 봅니다.',
                        ),
                        SizedBox(height: scaledSpacing(context, 8)),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 560;
                            final cards = [
                              for (final kind in GraphLabKindX.extraLabs)
                                _LabEntryCard(
                                  kind: kind,
                                  onOpen: () => context.push(_routeOf(kind)),
                                ),
                            ];
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < cards.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 10),
                                    Expanded(child: cards[i]),
                                  ],
                                ],
                              );
                            }
                            return Column(
                              children: [
                                for (var i = 0; i < cards.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  cards[i],
                                ],
                              ],
                            );
                          },
                        ),
                        SizedBox(height: scaledSpacing(context, 16)),
                        const _SectionTitle(
                          title: '지수·로그 연구동',
                          subtitle: '밑과 평행이동 — 증가·감소와 점근선이 어떻게 붙는지 봅니다.',
                        ),
                        SizedBox(height: scaledSpacing(context, 8)),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 560;
                            final cards = [
                              for (final kind in GraphLabKindX.expLogLabs)
                                _LabEntryCard(
                                  kind: kind,
                                  onOpen: () => context.push(_routeOf(kind)),
                                ),
                            ];
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < cards.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 10),
                                    Expanded(child: cards[i]),
                                  ],
                                ],
                              );
                            }
                            return Column(
                              children: [
                                for (var i = 0; i < cards.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  cards[i],
                                ],
                              ],
                            );
                          },
                        ),
                        SizedBox(height: scaledSpacing(context, 16)),
                        const _SectionTitle(
                          title: '삼각함수 연구동',
                          subtitle:
                              '진폭·주기·위상 — sin · cos · tan 물결이 어떻게 움직이는지 봅니다.',
                        ),
                        SizedBox(height: scaledSpacing(context, 8)),
                        _LabEntryCard(
                          kind: GraphLabKind.trig,
                          onOpen: () =>
                              context.push(_routeOf(GraphLabKind.trig)),
                        ),
                        SizedBox(height: scaledSpacing(context, 16)),
                        const _SectionTitle(
                          title: '원의 방정식 연구동',
                          subtitle: '표준형과 일반형 — 중심과 반지름이 원을 어떻게 바꾸는지 봅니다.',
                        ),
                        SizedBox(height: scaledSpacing(context, 8)),
                        _LabEntryCard(
                          kind: GraphLabKind.circle,
                          onOpen: () =>
                              context.push(_routeOf(GraphLabKind.circle)),
                        ),
                      ],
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

String _routeOf(GraphLabKind kind) => switch (kind) {
  GraphLabKind.linear => AppRoutes.mathGraphLabLinear,
  GraphLabKind.quadratic => AppRoutes.mathGraphLabQuadratic,
  GraphLabKind.cubic => AppRoutes.mathGraphLabCubic,
  GraphLabKind.quartic => AppRoutes.mathGraphLabQuartic,
  GraphLabKind.absolute => AppRoutes.mathGraphLabAbsolute,
  GraphLabKind.rational => AppRoutes.mathGraphLabRational,
  GraphLabKind.radical => AppRoutes.mathGraphLabRadical,
  GraphLabKind.exponential => AppRoutes.mathGraphLabExponential,
  GraphLabKind.log => AppRoutes.mathGraphLabLog,
  GraphLabKind.trig => AppRoutes.mathGraphLabTrig,
  GraphLabKind.circle => AppRoutes.mathGraphLabCircle,
};

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: GraphLabChrome.curve,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: GraphLabChrome.ink,
                  fontSize: scaledFont(context, 15),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.58),
            fontSize: scaledFont(context, 12),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LabEntryCard extends StatelessWidget {
  const _LabEntryCard({required this.kind, required this.onOpen});

  final GraphLabKind kind;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GraphLabChrome.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: GraphLabChrome.curve.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _CurveThumb(kind: kind),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kind.titleKo,
                      style: TextStyle(
                        color: GraphLabChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: scaledFont(context, 16),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GraphLabMathText(
                      expression: kind.equationKo,
                      style: TextStyle(
                        color: GraphLabChrome.ghost,
                        fontWeight: FontWeight.w800,
                        fontSize: scaledFont(context, 12.5),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      kind.blurbKo,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: scaledFont(context, 12.5),
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurveThumb extends StatelessWidget {
  const _CurveThumb({required this.kind});

  final GraphLabKind kind;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104,
      height: 104,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GraphLabChrome.plot,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: GraphLabChrome.curve.withValues(alpha: 0.45),
          ),
        ),
        child: CustomPaint(
          key: ValueKey('graph-lab-thumb-${kind.name}'),
          painter: FunctionCurvePainter(
            kind: kind,
            params: graphLabOpening(kind),
            showGuide: false,
            revealAfter: true,
            compact: true,
          ),
        ),
      ),
    );
  }
}
