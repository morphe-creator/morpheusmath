import 'package:flutter/material.dart';

import '../mech_energy/ey_chrome.dart';

/// Classroom schematic of photosynthesis, not an experimental simulation.
Future<void> showPhotosynthesisWalkthrough(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _PhotosynthesisWalkthrough(),
  );
}

enum _Scene {
  linear('선형 전자 흐름', '틸라코이드 막', Icons.wb_sunny_outlined),
  cyclic('순환 전자 흐름', '틸라코이드 막', Icons.loop),
  carbon('CO₂가 들어오는 곳', '스트로마', Icons.input),
  reduction('G3P가 생기는 곳', '스트로마', Icons.alt_route),
  split('G3P의 두 갈래', '스트로마', Icons.call_split);

  const _Scene(this.label, this.place, this.icon);
  final String label, place;
  final IconData icon;
}

class _PhotosynthesisWalkthrough extends StatefulWidget {
  const _PhotosynthesisWalkthrough();

  @override
  State<_PhotosynthesisWalkthrough> createState() =>
      _PhotosynthesisWalkthroughState();
}

class _PhotosynthesisWalkthroughState
    extends State<_PhotosynthesisWalkthrough> {
  int _step = 0;
  int _reached = 0;
  bool? _prediction;
  bool _summary = false;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _jumpTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _select(int i) {
    setState(() {
      _step = i;
      if (i > _reached) _reached = i;
    });
    _jumpTop();
  }

  void _reset() {
    setState(() {
      _step = 0;
      _reached = 0;
      _prediction = null;
    });
    _jumpTop();
  }

  void _toggleSummary() {
    setState(() => _summary = !_summary);
    _jumpTop();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _Scene.values[_step];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Theme(
      data: EyChrome.theme(Theme.of(context)),
      child: Dialog(
        key: const ValueKey('cm22-photosynthesis-dialog'),
        backgroundColor: EyChrome.paper,
        insetPadding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 640),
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
                      '빛에서 당의 재료까지',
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        key: const ValueKey('cm22-photosynthesis-summary'),
                        onPressed: _toggleSummary,
                        icon: Icon(
                          _summary ? Icons.touch_app_outlined : Icons.notes,
                        ),
                        label: Text(_summary ? '단계 탐색으로' : '움직임 없이 한눈에'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_summary)
                      const _Summary()
                    else ...[
                      const Text('다음 물질을 눌러 전자와 탄소의 길을 따로 따라가요.'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final (i, entry) in _Scene.values.indexed)
                            ChoiceChip(
                              key: ValueKey('cm22-photo-scene-$i'),
                              label: Text('${i + 1}. ${entry.label}'),
                              selected: i == _step,
                              onSelected: i <= _reached
                                  ? (_) => _select(i)
                                  : null,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 160),
                        child: _SceneCard(key: ValueKey(scene), scene: scene),
                      ),
                      const SizedBox(height: 10),
                      if (scene == _Scene.cyclic) ...[
                        const Text(
                          '빛을 받은 전자가 광계 I로 돌아오는 경로 자체에서 더 얻는 것은?',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton(
                              key: const ValueKey('cm22-photo-answer-nadph'),
                              onPressed: () =>
                                  setState(() => _prediction = false),
                              child: const Text('NADPH'),
                            ),
                            OutlinedButton(
                              key: const ValueKey('cm22-photo-answer-atp'),
                              onPressed: () =>
                                  setState(() => _prediction = true),
                              child: const Text('ATP'),
                            ),
                          ],
                        ),
                        if (_prediction != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              _prediction!
                                  ? '맞아요. 돌아오는 전자의 흐름이 막 양쪽의 수소 이온 농도 차를 만드는 데 기여해요. 이 차를 이용해 ATP를 더 만들 수 있어요.'
                                  : '이 경로의 전자는 NADP⁺에 전달되지 않아요. 막 양쪽의 수소 이온 차가 어디에 쓰이는지 다시 보세요.',
                              key: const ValueKey('cm22-photo-feedback'),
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
                          key: const ValueKey('cm22-photo-next'),
                          onPressed:
                              scene == _Scene.cyclic && _prediction != true
                              ? null
                              : scene == _Scene.split
                              ? _reset
                              : () => _select(_step + 1),
                          child: Text(switch (scene) {
                            _Scene.linear => '광계 I로 돌아가는 전자 보기',
                            _Scene.cyclic => 'CO₂와 RuBP가 만나는 곳 보기',
                            _Scene.carbon => '3-PGA에서 G3P로',
                            _Scene.reduction => 'G3P가 가는 길 보기',
                            _Scene.split => '처음부터 다시 보기',
                          }),
                        ),
                      ),
                    ],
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

class _SceneCard extends StatelessWidget {
  const _SceneCard({super.key, required this.scene});
  final _Scene scene;

  @override
  Widget build(BuildContext context) => Container(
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
          scene.place,
          style: const TextStyle(
            color: EyChrome.inkSoft,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          scene.label,
          style: const TextStyle(
            color: EyChrome.ink,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        ...switch (scene) {
          _Scene.linear => const [
            _Flow(
              '전자',
              '물 → 광계 II → 광계 I → NADP⁺ → NADPH',
              Icons.bolt_outlined,
            ),
            _Flow(
              '에너지',
              '수소 이온의 차 → ATP 합성',
              Icons.battery_charging_full_outlined,
            ),
            _Caption(
              '호롱이: 물에서 나온 전자가 이동하고, 산소가 함께 나와요. 전자 이동과 물의 분해는 막 양쪽의 수소 이온 차 형성에 기여해요.',
            ),
          ],
          _Scene.cyclic => const [
            _Flow('전자', '광계 I → 전자 전달 경로 → 광계 I', Icons.loop),
            _Flow(
              '에너지',
              '수소 이온의 차 → 추가 ATP 합성',
              Icons.battery_charging_full_outlined,
            ),
            _Caption(
              '호롱이: 이 경로 자체에서는 물을 분해하지 않아 산소가 나오지 않고, NADPH도 새로 만들지 않아요. 캘빈 회로에 필요한 ATP를 보충하는 길이에요.',
            ),
          ],
          _Scene.carbon => const [
            _Flow('탄소', 'CO₂(1C) + RuBP(5C) → 3-PGA 두 분자(각 3C)', Icons.grain),
            _Caption('호롱이: CO₂ 속 탄소가 유기물에 들어가요. 빛이나 ATP가 탄소 재료로 바뀌는 건 아니에요.'),
          ],
          _Scene.reduction => const [
            _Flow('탄소', '3-PGA → 3탄소 G3P', Icons.grain),
            _Flow(
              '에너지와 전자',
              'ATP: 반응에 필요한 에너지 · NADPH: 환원에 필요한 전자',
              Icons.bolt_outlined,
            ),
            _Caption(
              '호롱이: ATP와 NADPH가 서로 다른 역할을 해요. 여기서 바로 6탄소 포도당이 생기는 게 아니라, 당의 재료가 되는 G3P가 나와요.',
            ),
          ],
          _Scene.split => const [
            _Flow('탄소 · 당의 재료', 'G3P 일부 → 여러 당을 만드는 데 쓰임', Icons.call_made),
            _Flow('탄소 · 다시 순환', '나머지 G3P + ATP 사용 → RuBP 재생', Icons.loop),
            _Caption(
              '호롱이: 다음 CO₂를 받으려면 RuBP가 다시 필요해요. 잎은 당의 일부를 녹말로 저장해 밤에 이용할 수 있어요.',
            ),
          ],
        },
      ],
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) => const Column(
    key: ValueKey('cm22-photo-static-summary'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Flow(
        '선형 전자 흐름',
        '빛·물 → 산소가 나오고, ATP와 NADPH가 만들어져요.',
        Icons.wb_sunny_outlined,
      ),
      _Flow(
        '순환 전자 흐름',
        '광계 I에서 출발한 전자가 돌아와 ATP 합성을 돕지만 이 경로 자체에서 NADPH와 산소는 새로 생기지 않아요.',
        Icons.loop,
      ),
      _Flow(
        '캘빈 회로',
        'CO₂가 RuBP와 만나 3-PGA가 되고, ATP와 NADPH가 쓰여 G3P가 생겨요. 일부는 당의 재료로, 나머지는 RuBP 재생으로 이어져요.',
        Icons.call_split,
      ),
    ],
  );
}

class _Flow extends StatelessWidget {
  const _Flow(this.label, this.body, this.icon);
  final String label, body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final fill = switch (icon) {
      Icons.grain || Icons.call_made => EyChrome.choiceCorrect,
      Icons.battery_charging_full_outlined => EyChrome.teacherBubble,
      _ => EyChrome.choiceSelected,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: EyChrome.seal, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(color: EyChrome.ink, height: 1.35),
                    children: [
                      TextSpan(
                        text: '$label\n',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      TextSpan(text: body),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(color: EyChrome.ink, height: 1.4));
}
