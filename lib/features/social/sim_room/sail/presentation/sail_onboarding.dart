/// 첫 항해 안내 카드(P1): 새 게임에서만 ① 매입 → ② 소문·시세 → ③ 출항 → ④ 도착 정산을 호롱이가 한 단계씩 안내해요.
///
/// 각 행동을 마치면 엔진이 다음 단계로 넘기고, 「건너뛰기」로 언제든 닫을 수 있어요.
/// 예전 저장본(onboardStep = -1)에는 뜨지 않아요.
library;

import 'package:flutter/material.dart';

import '../domain/sail_types.dart';
import '../domain/sail_world.dart';
import 'sail_controller.dart';
import 'sail_theme.dart';

/// 단계별 (제목, 설명, 바로 가기 패널).
List<(String, String, SailPanel?)> sailOnboardingSteps(String portId) {
  final port = sailPort(portId);
  final local = [for (final g in kSailGoods) if (port.roleOf(g.id) == SailGoodRole.producer) g.name];
  final example = local.isEmpty ? '특산품' : local.take(2).join('·');
  return [
    ('① 시장에서 특산품 사기', '「시장」에서 「특산」 표시가 붙은 $example 등을 5~10상자 사 보세요. 만드는 곳이라 싸게 살 수 있어요.', SailPanel.market),
    ('② 선술집에서 소문·시세 보기', '「선술집」에서 다른 항구의 시세 소문을 들어 보세요. 어디서 비싸게 팔리는지 알면 목적지를 고르기 쉬워요.', SailPanel.tavern),
    ('③ 출항하기', '「출항」에서 목적지·화물·인원을 정하고 예상 정산서를 확인한 뒤 떠나요. 첫 왕복은 현실 시간 10~15분 안에 경험할 수 있게 빨라요. 이후 항해는 앱을 꺼 둬도 진행되는 비동기 시간이에요.', SailPanel.voyage),
    ('④ 도착 정산 확인', '배가 도착하면 정산서가 떠요. 매출에서 비용을 뺀 순이익을 확인해 보세요. 기다리는 동안 다른 메뉴를 둘러봐도 좋아요.', null),
  ];
}

class SailOnboardingCard extends StatelessWidget {
  const SailOnboardingCard({super.key, required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final step = c.state.onboardStep;
    final steps = sailOnboardingSteps(c.portId);
    if (step < 0 || step >= steps.length) return const SizedBox.shrink();
    final (title, body, panel) = steps[step];
    return SailGlass(
      key: const ValueKey('sail-onboard'),
      glow: SailColors.gold.withValues(alpha: 0.6),
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Icon(Icons.tips_and_updates_rounded, color: SailColors.gold, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text('호롱이의 첫 항해 안내 · ${step + 1}/${steps.length}',
                  style: kSailDim.copyWith(color: SailColors.gold, fontWeight: FontWeight.w800)),
            ),
            TextButton(
              key: const ValueKey('sail-onboard-skip'),
              onPressed: c.skipOnboarding,
              child: const Text('건너뛰기'),
            ),
          ]),
          Text(title, key: const ValueKey('sail-onboard-step'), style: kSailBody.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(body, style: kSailBody.copyWith(fontSize: 12.5)),
          if (panel != null && c.panel != panel)
            Align(
              alignment: Alignment.centerRight,
              child: SailHoloButton(
                key: const ValueKey('sail-onboard-go'),
                dense: true,
                tapSound: true,
                color: SailColors.gold,
                label: '바로 가기',
                onPressed: () => c.openPanel(panel),
              ),
            ),
        ],
      ),
    );
  }
}
