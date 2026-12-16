import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_plan.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_result.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_lab_screen.dart';

class IqResultScreen extends StatelessWidget {
  const IqResultScreen({super.key, required this.result});

  final IqResult result;

  static const _paper = Color(0xFFF4F0E6);
  static const _ink = Color(0xFF2F2A21);
  static const _soft = Color(0xFF665D4D);
  static const _bar = Color(0xFF4A2C12);
  static const _barInk = Color(0xFFFFF3C4);
  static const _seal = Color(0xFF9A531D);
  static const _card = Color(0xFFFFF9EC);
  static const _line = Color(0xFFD4BE91);
  static const _shadow = Color(0x3D4A2C12);
  static const _track = Color(0xFFE6D3B0);
  static const _fill = Color(0xFF9A531D);

  @override
  Widget build(BuildContext context) {
    final reached = result.reachedLevel == 0
        ? '아직 1단계 과반에 이르지 못했어요'
        : IqSessionPlan.levelTitle(result.reachedLevel);
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _bar,
        foregroundColor: _barInk,
        elevation: 0,
        title: const Text('연습 결과'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            _cardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '연습용 추정 IQ  ${result.iqEstimate}',
                    key: const ValueKey('iq-result-iq'),
                    style: const TextStyle(
                      color: _seal,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${result.correct} / ${result.total}',
                    key: const ValueKey('iq-result-score'),
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '도달 단계  $reached',
                    key: const ValueKey('iq-result-reached'),
                    style: const TextStyle(
                      color: _seal,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '1단계부터 8문항 중 4문항 이상을 연속으로 맞힌 가장 높은 단계예요. 표준화 자료가 없어 IQ로 바꾸지 않아요.',
                    style: TextStyle(color: _soft, height: 1.45, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result.noteKo,
                    key: const ValueKey('iq-result-note'),
                    style: const TextStyle(
                      color: _soft,
                      height: 1.45,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    IqSessionResultDisclaimer.note,
                    style: TextStyle(color: _soft, height: 1.45, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _cardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '단계별',
                    style: TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (var level = 1; level <= IqSessionPlan.levels; level++)
                    if (result.byLevel.containsKey(level))
                      _scoreRow(
                        label: IqSessionPlan.levelTitle(level),
                        correct: result.byLevel[level]!.correct,
                        attempted: result.byLevel[level]!.attempted,
                      ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _cardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '유형별',
                    style: TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final type in IqItemTypes.all)
                    if (result.byType.containsKey(type.id))
                      _scoreRow(
                        label: type.labelKo,
                        correct: result.byType[type.id]!.correct,
                        attempted: result.byType[type.id]!.attempted,
                      ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _seal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 2,
                shadowColor: _shadow,
              ),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.iqLab);
                }
              },
              child: const Text(
                '연습실로',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _cardBox({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
        boxShadow: const [
          BoxShadow(color: _shadow, blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: child,
    );
  }

  static Widget _scoreRow({
    required String label,
    required int correct,
    required int attempted,
  }) {
    final value = attempted == 0 ? 0.0 : correct / attempted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: _ink, height: 1.3, fontSize: 14),
                ),
              ),
              Text(
                '$correct/$attempted',
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: _track,
              color: _fill,
            ),
          ),
        ],
      ),
    );
  }
}
