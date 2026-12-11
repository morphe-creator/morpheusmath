import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart'
    show EyPaperCard;

enum _Setup {
  normal('모두 연결'),
  internetOff('외부 회선 끊기'),
  cableOff('PC B 케이블 빼기');

  const _Setup(this.label);
  final String label;
}

typedef _Reach = ({bool local, bool outside});

const _predictions = <String, _Reach>{
  'both': (local: true, outside: true),
  'local': (local: true, outside: false),
  'outside': (local: false, outside: true),
  'neither': (local: false, outside: false),
};
const _predictionLabels = {
  'both': '두 곳 모두 된다',
  'local': 'PC B에만 된다',
  'outside': '외부 서버에만 된다',
  'neither': '두 곳 모두 안 된다',
};

/// A toy topology, not a check or change of the device's real connections.
class InformaticsNetworkExperiment extends StatefulWidget {
  const InformaticsNetworkExperiment({super.key});

  @override
  State<InformaticsNetworkExperiment> createState() =>
      _InformaticsNetworkExperimentState();
}

class _InformaticsNetworkExperimentState
    extends State<InformaticsNetworkExperiment> {
  _Setup _setup = _Setup.normal;
  String? _predicted;
  _Reach? _result;
  final _resultKey = GlobalKey();

  void _change(_Setup setup) {
    setState(() {
      _setup = setup;
      _predicted = null;
      _result = null;
    });
  }

  void _choose(String prediction) {
    setState(() {
      _predicted = prediction;
      _result = null;
    });
  }

  void _run() {
    if (_predicted == null) return;
    final links = <(String, String)>[
      ('A', 'switch'),
      if (_setup != _Setup.cableOff) ('switch', 'B'),
      ('switch', 'router'),
      if (_setup != _Setup.internetOff) ('router', 'server'),
    ];
    final reachable = <String>{'A'};
    final pending = <String>['A'];
    while (pending.isNotEmpty) {
      final start = pending.removeLast();
      for (final (a, b) in links) {
        final next = a == start
            ? b
            : b == start
            ? a
            : null;
        if (next != null && reachable.add(next)) pending.add(next);
      }
    }
    setState(
      () => _result = (
        local: reachable.contains('B'),
        outside: reachable.contains('server'),
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _resultKey.currentContext;
      if (mounted && target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => EyPaperCard(
    padding: const EdgeInsets.all(10),
    child: ListView(
      key: const ValueKey('informatics-network-experiment'),
      children: [
        const ElemPaneLabel('통신 장치 연결 실험'),
        const SizedBox(height: 8),
        const Text(
          '연결을 하나 바꾸고, PC A에서 어디까지 데이터를 보낼 수 있을지 먼저 예상해 보세요. 두 PC는 같은 LAN에 있어요.',
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            for (final setup in _Setup.values)
              ChoiceChip(
                key: ValueKey('inf-net-setup-${setup.name}'),
                label: Text(setup.label),
                selected: _setup == setup,
                onSelected: (_) {
                  if (_setup != setup) _change(setup);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        _PathLine(
          heading: '교실 안 · LAN',
          route: 'PC A → 스위치 → PC B',
          link: 'PC B 케이블',
          connected: _setup != _Setup.cableOff,
        ),
        const SizedBox(height: 6),
        _PathLine(
          heading: '교실 밖 · 외부망',
          route: 'PC A → 스위치 → 라우터 → 외부 서버',
          link: '라우터 뒤 외부 회선',
          connected: _setup != _Setup.internetOff,
        ),
        const SizedBox(height: 12),
        const Text('내 예상', style: TextStyle(fontWeight: FontWeight.w900)),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            for (final option in _predictionLabels.entries)
              ChoiceChip(
                key: ValueKey('inf-net-guess-${option.key}'),
                label: Text(option.value),
                selected: _predicted == option.key,
                onSelected: (_) => _choose(option.key),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilledButton(
              key: const ValueKey('inf-net-run'),
              style: elemFilled(),
              onPressed: _predicted == null ? null : _run,
              child: const Text('데이터 보내기'),
            ),
            OutlinedButton(
              key: const ValueKey('inf-net-reset'),
              style: elemOutlined(),
              onPressed: () => _change(_Setup.normal),
              child: const Text('초기화'),
            ),
          ],
        ),
        if (_result case final reach?) ...[
          const SizedBox(height: 10),
          Container(
            key: _resultKey,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _predictions[_predicted] == reach
                  ? EyChrome.choiceCorrect
                  : EyChrome.choiceSelected,
              border: Border.all(color: EyChrome.seal),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              key: const ValueKey('inf-net-result'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _predictions[_predicted] == reach
                      ? '예상과 같아요.'
                      : '예상과 다른 곳을 비교해 보세요.',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 5),
                Text(
                  'PC B: ${reach.local ? '전달 성공' : '전달 안 됨'}',
                  key: const ValueKey('inf-net-local-result'),
                ),
                Text(
                  '외부 서버: ${reach.outside ? '전달 성공' : '전달 안 됨'}',
                  key: const ValueKey('inf-net-outside-result'),
                ),
                const SizedBox(height: 5),
                Text(switch (_setup) {
                  _Setup.normal => '교실 안은 스위치를 거치고, 교실 밖은 라우터와 외부 회선까지 거쳐요.',
                  _Setup.internetOff =>
                    '외부 회선만 끊겼어요. 같은 LAN의 PC B까지는 스위치로 연결돼 있어요.',
                  _Setup.cableOff =>
                    'PC B로 가는 케이블만 빠졌어요. 외부 서버로 가는 라우터 쪽 경로는 남아요.',
                }),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _PathLine extends StatelessWidget {
  const _PathLine({
    required this.heading,
    required this.route,
    required this.link,
    required this.connected,
  });
  final String heading;
  final String route;
  final String link;
  final bool connected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: EyChrome.paper,
      border: Border.all(color: EyChrome.line),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: EyChrome.seal,
            ),
          ),
          Text(route),
          const SizedBox(height: 3),
          Row(
            children: [
              Icon(connected ? Icons.link_outlined : Icons.link_off, size: 18),
              const SizedBox(width: 5),
              Expanded(child: Text('$link · ${connected ? '연결됨' : '끊김'}')),
            ],
          ),
        ],
      ),
    ),
  );
}
