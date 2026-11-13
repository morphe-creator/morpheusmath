import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/counting_diagram_layout.dart';

/// 길이 둘 이상이고, 그중 하나만 고르는 길찾기.
class AlternativeRoutesDiagram extends StatelessWidget {
  const AlternativeRoutesDiagram({super.key, required this.data});

  final AlternativeRoutesExtras data;

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFFFFCC80);
    return Container(
      margin: EdgeInsets.only(top: scaledSpacing(context, 10)),
      padding: EdgeInsets.all(scaledSpacing(context, 12)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF17233D).withValues(alpha: 0.88),
            const Color(0xFF271A46).withValues(alpha: 0.82),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '길 중 하나만 골라요',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 13).clamp(11.5, 15.0),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          for (var i = 0; i < data.routes.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: scaledSpacing(context, 4),
                ),
                child: Text(
                  '또는',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    fontSize: scaled(context, 12.5).clamp(11.0, 14.0),
                  ),
                ),
              ),
            _RouteRow(index: i + 1, route: data.routes[i]),
          ],
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.index, required this.route});

  final int index;
  final AlternativeRouteCounts route;

  @override
  Widget build(BuildContext context) {
    final nodeStyle = TextStyle(
      color: Colors.white.withValues(alpha: 0.92),
      fontSize: scaled(context, 14).clamp(12.0, 16.0),
      fontWeight: FontWeight.w800,
    );
    final countStyle = TextStyle(
      color: const Color(0xFF80DEEA),
      fontSize: scaled(context, 12).clamp(11.0, 14.0),
      fontWeight: FontWeight.w800,
    );
    return Row(
      children: [
        Text(
          '길 $index',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: scaled(context, 12).clamp(11.0, 13.5),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              Text('A', style: nodeStyle),
              Text('${route.first}', style: countStyle),
              Text(route.via, style: nodeStyle),
              Text('${route.second}', style: countStyle),
              Text(route.dest, style: nodeStyle),
            ],
          ),
        ),
      ],
    );
  }
}
