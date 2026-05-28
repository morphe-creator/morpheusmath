import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class IntermediateHelperInputs extends StatelessWidget {
  const IntermediateHelperInputs({
    super.key,
    required this.steps,
    required this.controllers,
    required this.enabled,
  });

  final List<IntermediateStep> steps;
  final List<TextEditingController> controllers;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Row(
            children: [
              Text(
                steps[i].label,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(width: 8),
              Container(
                width: 72,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.amber.withValues(alpha: 0.8),
                      width: 2,
                    ),
                  ),
                ),
                child: TextField(
                  controller: controllers[i],
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
          if (i < steps.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
              child: Container(width: 2, height: 12, color: Colors.white24),
            ),
        ],
      ],
    );
  }
}

bool validateIntermediateAnswers({
  required List<IntermediateStep> steps,
  required List<TextEditingController> controllers,
}) {
  for (var i = 0; i < steps.length; i++) {
    final user = controllers[i].text.trim();
    if (!numericAnswersEqual(steps[i].expectedAnswer, user)) {
      return false;
    }
  }
  return true;
}
