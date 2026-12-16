import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_plan.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_session.dart';

class IqLabScreen extends StatefulWidget {
  const IqLabScreen({super.key});

  @override
  State<IqLabScreen> createState() => _IqLabScreenState();
}

class _IqLabScreenState extends State<IqLabScreen> {
  static const _paper = Color(0xFFF4F0E6);
  static const _ink = Color(0xFF2F2A21);
  static const _soft = Color(0xFF665D4D);
  static const _bar = Color(0xFF4A2C12);
  static const _barInk = Color(0xFFFFF3C4);
  static const _seal = Color(0xFF9A531D);
  static const _card = Color(0xFFFFF9EC);
  static const _line = Color(0xFFD4BE91);
  static const _shadow = Color(0x3D4A2C12);

  bool _timeLimit = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _bar,
        foregroundColor: _barInk,
        elevation: 0,
        title: const Text('IQ측정실'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _line),
                boxShadow: const [
                  BoxShadow(
                    color: _shadow,
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '먼저 30문항을 풀고, 결과에 따라 6~8단계 도전 문제가 이어져요.',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    IqSessionResultDisclaimer.note,
                    style: TextStyle(color: _soft, height: 1.45, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Material(
              color: _card,
              elevation: 2,
              shadowColor: _shadow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: _line),
              ),
              child: SwitchListTile(
                key: const ValueKey('iq-lab-timer-toggle'),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: const Text(
                  '시간 제한 (25분)',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  '기본은 꺼 두어요. 필요하면 25분을 켤 수 있어요.',
                  style: TextStyle(color: _soft, height: 1.4, fontSize: 13),
                ),
                value: _timeLimit,
                activeTrackColor: _seal,
                onChanged: (v) => setState(() => _timeLimit = v),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              key: const ValueKey('iq-lab-start'),
              style: FilledButton.styleFrom(
                backgroundColor: _seal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 2,
                shadowColor: _shadow,
              ),
              onPressed: () {
                context.push(
                  AppRoutes.iqSession,
                  extra: IqSessionArgs.fresh(
                    timeLimitSeconds: _timeLimit
                        ? IqSessionPlan.optionalTimeLimitSeconds
                        : null,
                  ),
                );
              },
              child: const Text(
                '30문항 진단 시작',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class IqSessionResultDisclaimer {
  static const note = '이 활동은 도형·규칙 유형을 연습하는 학교 콘텐츠입니다. 표준화된 지능 검사가 아니며, 추정 IQ는 문항 난이도를 반영한 연습용 참고값입니다.';
}
