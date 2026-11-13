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

/// 보조계산을 자유입력 대신 단계별 숫자 객관식으로 고르는 입력판.
///
/// 각 칸은 앞 단계부터 순서대로 활성화되어, 여러 중간값을 한 번에
/// 입력하다가 어느 단계에서 틀렸는지 모호해지는 문제를 줄입니다.
class IntermediateHelperChoiceInputs extends StatelessWidget {
  const IntermediateHelperChoiceInputs({
    super.key,
    required this.steps,
    required this.controllers,
    required this.enabled,
    required this.onSelected,
  });

  final List<IntermediateStep> steps;
  final List<TextEditingController> controllers;
  final bool enabled;
  final void Function(int stepIndex, String value) onSelected;

  List<String> _optionsFor(String expected) {
    final value = int.tryParse(expected.trim());
    if (value == null) return [expected];
    final candidates = <int>[
      value,
      value + 1,
      value - 1,
      value + 2,
      value - 2,
    ];
    final unique = <int>[];
    for (final candidate in candidates) {
      if (!unique.contains(candidate)) unique.add(candidate);
      if (unique.length == 4) break;
    }
    unique.shuffle();
    return unique.map((n) => '$n').toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    if (steps.length != controllers.length) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '보조계산의 답을 1번부터 순서대로 고르세요.',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 6),
        for (var i = 0; i < steps.length; i++) ...[
          _buildStep(context, i),
          if (i < steps.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildStep(BuildContext context, int index) {
    final selected = controllers[index].text.trim();
    final previousDone = index == 0 || controllers[index - 1].text.trim().isNotEmpty;
    final stepEnabled = enabled && previousDone;
    final options = _optionsFor(steps[index].expectedAnswer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          steps[index].label,
          style: TextStyle(
            color: stepEnabled ? Colors.white70 : Colors.white38,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 5),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final option in options)
              InkWell(
                onTap: stepEnabled
                    ? () => onSelected(index, option)
                    : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 54, minHeight: 34),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: selected == option
                        ? const Color(0xFF168AAD)
                        : Colors.white12,
                    border: Border.all(
                      color: selected == option
                          ? const Color(0xFFB2EBF2)
                          : Colors.white30,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    option,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

bool validateIntermediateAnswers({
  required List<IntermediateStep> steps,
  required List<TextEditingController> controllers,
}) {
  if (steps.length != controllers.length) return false;
  for (var i = 0; i < steps.length; i++) {
    final user = controllers[i].text.trim();
    if (user.isEmpty) return false;
    if (!numericAnswersEqual(steps[i].expectedAnswer, user)) {
      return false;
    }
  }
  return true;
}
