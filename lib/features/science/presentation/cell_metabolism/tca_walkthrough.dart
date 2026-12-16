import 'package:flutter/material.dart';

import '../mech_energy/ey_chrome.dart';

/// High-school conceptual model, with no experimental controls or measurements.
Future<void> showTcaWalkthrough(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _TcaWalkthrough(),
  );
}

enum _Frame {
  join('아세틸기 + 옥살로아세트산'),
  citrate('시트르산'),
  relay('이산화 탄소와 전자'),
  renew('옥살로아세트산 재생');

  const _Frame(this.label);
  final String label;
}

class _TcaWalkthrough extends StatefulWidget {
  const _TcaWalkthrough();

  @override
  State<_TcaWalkthrough> createState() => _TcaWalkthroughState();
}

class _TcaWalkthroughState extends State<_TcaWalkthrough> {
  int _step = 0;
  int _reached = 0;
  bool? _prediction;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() {
      _step = index;
      if (index > _reached) _reached = index;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final frame = _Frame.values[_step];
    return Theme(
      data: EyChrome.theme(Theme.of(context)),
      child: Dialog(
        key: const ValueKey('cm22-tca-dialog'),
        backgroundColor: EyChrome.paper,
        insetPadding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 610),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 4, 2),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'TCA 회로 따라가기',
                      style: TextStyle(
                        color: EyChrome.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '수업으로 돌아가기',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                controller: _scroll,
                key: const ValueKey('tca-scroll'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('중간산물을 눌러, 무엇이 바뀌고 무엇이 돌아오는지 따라가요.'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final (i, destination) in _Frame.values.indexed)
                          ChoiceChip(
                            key: ValueKey('tca-step-$i'),
                            label: Text('${i + 1}. ${destination.label}'),
                            selected: i == _step,
                            onSelected:
                                i <= _reached ||
                                    (i == _step + 1 &&
                                        (frame != _Frame.relay ||
                                            _prediction == true))
                                ? (_) => _select(i)
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      child: _Stage(key: ValueKey(frame), frame: frame),
                    ),
                    const SizedBox(height: 12),
                    if (frame == _Frame.relay) ...[
                      const Text(
                        '다음 회전이 시작되려면 어떤 물질이 다시 필요할까요?',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            key: const ValueKey('tca-answer-citrate'),
                            onPressed: () =>
                                setState(() => _prediction = false),
                            child: const Text('시트르산'),
                          ),
                          OutlinedButton(
                            key: const ValueKey('tca-answer-oxaloacetate'),
                            onPressed: () => setState(() => _prediction = true),
                            child: const Text('옥살로아세트산'),
                          ),
                        ],
                      ),
                      if (_prediction != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            _prediction!
                                ? '맞아요. 처음에 아세틸기를 받아 준 물질이 다시 만들어져요.'
                                : '시트르산은 두 물질이 만난 뒤 생겨요. 처음에 아세틸기를 받은 쪽을 떠올려 보세요.',
                            key: const ValueKey('tca-prediction-feedback'),
                            style: TextStyle(
                              color: _prediction!
                                  ? EyChrome.correctInk
                                  : EyChrome.wrongInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        key: const ValueKey('tca-next'),
                        onPressed: frame == _Frame.relay && _prediction != true
                            ? null
                            : () {
                                if (frame == _Frame.renew) {
                                  setState(() {
                                    _reached = 0;
                                    _prediction = null;
                                  });
                                  _select(0);
                                } else {
                                  _select(_step + 1);
                                }
                              },
                        child: Text(switch (frame) {
                          _Frame.join => '시트르산 보기',
                          _Frame.citrate => '전자와 탄소 따라가기',
                          _Frame.relay => '다시 만들어진 물질 보기',
                          _Frame.renew => '처음부터 다시 보기',
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({super.key, required this.frame});
  final _Frame frame;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EyChrome.paperCard,
        border: Border.all(color: EyChrome.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            switch (frame) {
              _Frame.join => '두 물질이 만나며 시작',
              _Frame.citrate => '6탄소 시트르산이 생겨요',
              _Frame.relay => '탄소와 전자는 다른 길로',
              _Frame.renew => '4탄소 물질로 돌아와요',
            },
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          switch (frame) {
            _Frame.join => const Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _CarbonCard('아세틸기', 2),
                Text('+'),
                _CarbonCard('옥살로아세트산', 4),
              ],
            ),
            _Frame.citrate => const _CarbonCard('시트르산', 6),
            _Frame.relay => const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Path(
                  icon: Icons.open_in_new,
                  title: '탄소 두 개가 나가는 길',
                  text: '회로가 한 바퀴 도는 동안 이산화 탄소 두 분자가 나와요.',
                ),
                SizedBox(height: 8),
                _Path(
                  icon: Icons.bolt_outlined,
                  title: '전자가 이동하는 길',
                  text:
                      'NAD⁺와 FAD가 전자를 받아 NADH와 FADH₂가 돼요. 전자는 호흡 전자전달계로 이어지고, 수소 이온 차를 형성해 ATP 합성을 돕는 데 쓰여요.',
                ),
              ],
            ),
            _Frame.renew => const _CarbonCard('옥살로아세트산', 4),
          },
          const SizedBox(height: 8),
          Text(switch (frame) {
            _Frame.join =>
              '호롱이: 점 하나는 탄소 원자 하나를 뜻해요. 아세틸기에는 2개, 아세틸기를 받는 옥살로아세트산에는 4개가 있어요.',
            _Frame.citrate =>
              '호롱이: 아세틸기의 탄소 2개가 옥살로아세트산의 4개와 합쳐져 시트르산의 탄소는 6개예요.',
            _Frame.relay =>
              '호롱이: 이 그림은 중간 단계를 묶어 표시해요. 첫 회전에 나온 이산화 탄소가 방금 들어온 아세틸기의 탄소라는 뜻은 아니에요.',
            _Frame.renew =>
              '호롱이: 다시 만들어진 옥살로아세트산이 새 아세틸기를 받을 수 있어요. 그래서 이 과정을 회로라고 불러요.',
          }, style: const TextStyle(color: EyChrome.ink, height: 1.35)),
        ],
      ),
    );
  }
}

class _CarbonCard extends StatelessWidget {
  const _CarbonCard(this.label, this.count);
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label, 탄소 원자 $count개',
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: EyChrome.choiceSelected,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label · ${count}C',
              style: const TextStyle(color: EyChrome.ink),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: List.generate(
                count,
                (_) => const Icon(Icons.circle, size: 12, color: EyChrome.seal),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Path extends StatelessWidget {
  const _Path({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: EyChrome.choiceSelected,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: EyChrome.seal),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(color: EyChrome.ink, height: 1.3),
                children: [
                  TextSpan(
                    text: '$title\n',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
