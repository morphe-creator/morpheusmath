import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/counting_diagram_layout.dart';

/// 합의 법칙: 이어지지 않은 두 갈래. 하나만 고른다.
class SumCountingDiagram extends StatelessWidget {
  const SumCountingDiagram({super.key, required this.data});

  final SumCountingDiagramData data;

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
            '하나만 골라요',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 13).clamp(11.5, 15.0),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 10)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < data.groups.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: EdgeInsets.only(top: scaledSpacing(context, 28)),
                    child: Text(
                      '또는',
                      style: TextStyle(
                        color: accent,
                        fontSize: scaled(context, 13).clamp(11.5, 15.0),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                Expanded(child: _GroupCard(group: data.groups[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final SumCountingGroup group;

  @override
  Widget build(BuildContext context) {
    final marks = group.count.clamp(1, 8);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            group.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: scaled(context, 13).clamp(11.5, 15.0),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var i = 0; i < marks; i++)
                Container(
                  width: scaled(context, 16).clamp(12.0, 18.0),
                  height: scaled(context, 20).clamp(16.0, 24.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF80DEEA).withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: const Color(0xFF80DEEA).withValues(alpha: 0.8),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Text(
            '${group.count}${group.unit}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: scaled(context, 12).clamp(11.0, 14.0),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
