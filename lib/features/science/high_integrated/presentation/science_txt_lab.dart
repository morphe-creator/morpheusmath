import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/science_neutralization.dart';
import 'package:morpheusmath/features/science/presentation/titration_lab_screen.dart';

const _scienceLabPage = 'science.authoredLab';
const _neutralizationAnchor = (
  unit: 'SCI2-08',
  step: 6,
  title: '기준 N을 이용한 계산 심화',
  model: 'chem.neutralization',
);

// Only these verified scenarios are clickable; adding a design JSON row alone
// never makes it executable or associates it with a different scenario.
typedef _ScienceLabDefinition = ({
  String title,
  String prompt,
  WidgetBuilder builder,
});

final _implementedLabs = <ScienceExperimentKey, _ScienceLabDefinition>{
  _neutralizationAnchor: (
    title: '중화 반응',
    prompt:
        'H⁺가 2N, OH⁻가 1.5N일 때 누가 남을까요? 먼저 예상하고 섞어 보세요. 같은 양으로 다시 섞었을 때와도 비교해 봐요.',
    builder: (_) => const _NeutralizationLessonLab(),
  ),
};

void registerScienceExperimentPage() {
  ElemPageRegistry.registerExtra(_scienceLabPage, (context) {
    final entry = _implementedLabs.entries
        .where(
          (entry) =>
              '${entry.key.unit}.S${entry.key.step}' == context.field('lab'),
        )
        .firstOrNull;
    if (entry == null) return context.chat();
    final board = ElemTextScalePane.left(
      child: Builder(builder: entry.value.builder),
    );
    final chat = ElemTextScalePane.right(child: context.chat());
    return LayoutBuilder(
      builder: (_, bounds) {
        if (bounds.maxWidth >= 680) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 12, child: board),
              const SizedBox(width: 10),
              Expanded(flex: 9, child: chat),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 8, child: board),
            const SizedBox(height: 8),
            Expanded(flex: 4, child: chat),
          ],
        );
      },
    );
  });
}

class _NeutralizationLessonLab extends StatelessWidget {
  const _NeutralizationLessonLab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: const NeutralizationLab()),
        TextButton.icon(
          key: const ValueKey('science-open-titration'),
          icon: const Icon(Icons.science_outlined),
          label: const Text('심화 실험 · 중화 적정'),
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              fullscreenDialog: true,
              builder: (_) => const TitrationLabScreen(returnToLesson: true),
            ),
          ),
        ),
      ],
    );
  }
}

class ScienceLabFrame extends StatelessWidget {
  const ScienceLabFrame({
    super.key,
    required this.title,
    required this.description,
    required this.controls,
    required this.observation,
  });

  final String title;
  final String description;
  final Widget controls;
  final Widget observation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surface,
      margin: const EdgeInsets.all(4),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          Text(description, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          controls,
          const Divider(height: 12),
          observation,
        ],
      ),
    );
  }
}

class NeutralizationLab extends StatefulWidget {
  const NeutralizationLab({super.key});

  @override
  State<NeutralizationLab> createState() => _NeutralizationLabState();
}

class _NeutralizationLabState extends State<NeutralizationLab> {
  int _acid = 4;
  int _base = 3;
  bool _mixed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 450);
    final initial = (
      hydrogen: _acid,
      hydroxide: _base,
      sodium: _base,
      chloride: _acid,
      water: 0,
    );
    final result = _mixed ? neutralize(_acid, _base) : initial;
    final condition = result.hydrogen > 0
        ? '산성'
        : result.hydroxide > 0
        ? '염기성'
        : '중성';
    final total =
        result.hydrogen + result.hydroxide + result.sodium + result.chloride;
    return ScienceLabFrame(
      title: '중화 실험실',
      description:
          '완전히 해리하는 HCl과 NaOH의 상대 입자 수 모형이에요. 물의 자체 이온화는 무시하며 pH 측정값은 아니에요.',
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _amount(
            '산의 H⁺',
            'science-acid-slider',
            _acid,
            (value) => _acid = value,
          ),
          _amount(
            '염기의 OH⁻',
            'science-base-slider',
            _base,
            (value) => _base = value,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              FilledButton.icon(
                key: const ValueKey('science-mix'),
                onPressed: _mixed ? null : () => setState(() => _mixed = true),
                icon: const Icon(Icons.science_outlined),
                label: const Text('섞기'),
              ),
              OutlinedButton(
                onPressed: () => setState(() {
                  _acid = 4;
                  _base = 3;
                  _mixed = false;
                }),
                child: const Text('원고 예시로 돌아가기'),
              ),
            ],
          ),
        ],
      ),
      observation: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: AnimatedSwitcher(
              duration: duration,
              child: Text(
                _mixed
                    ? '섞은 뒤 · $condition · 남은 이온 ${formatHalfN(total)}'
                    : '섞기 전 · 갈라진 두 용액의 입자',
                key: ValueKey('science-result-$_mixed-$total-$condition'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          _particles('H⁺', result.hydrogen, Colors.red.shade700, duration),
          _particles('OH⁻', result.hydroxide, Colors.blue.shade700, duration),
          _particles(
            'Na⁺',
            result.sodium,
            Colors.deepOrange.shade700,
            duration,
          ),
          _particles('Cl⁻', result.chloride, Colors.teal.shade700, duration),
          _particles('새 물', result.water, Colors.indigo.shade600, duration),
          const SizedBox(height: 6),
          const Text('점 하나 = 0.5N. Na⁺와 Cl⁻는 반응 전후 양이 같아요.'),
        ],
      ),
    );
  }

  Widget _amount(String label, String id, int value, ValueChanged<int> change) {
    return Row(
      children: [
        SizedBox(width: 100, child: Text('$label ${formatHalfN(value)}')),
        Expanded(
          child: Semantics(
            label: label,
            child: Slider(
              key: ValueKey(id),
              value: value.toDouble(),
              max: 8,
              divisions: 8,
              label: formatHalfN(value),
              semanticFormatterCallback: (ticks) => formatHalfN(ticks.round()),
              onChanged: (ticks) => setState(() {
                change(ticks.round());
                _mixed = false;
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _particles(String label, int count, Color color, Duration duration) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text('$label ${formatHalfN(count)}')),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < 8; i++)
                  AnimatedScale(
                    duration: duration,
                    curve: Curves.easeOutBack,
                    scale: i < count ? 1 : .45,
                    child: AnimatedContainer(
                      duration: duration,
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: i < count ? color : color.withValues(alpha: .14),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

ElemLessonPlan withScienceExperiments(
  ElemLessonPlan source,
  Set<ScienceExperimentKey> designs,
) {
  final output = <ElemConceptStep>[];
  var stepNumber = 0;
  for (final step in source.steps) {
    if (!step.isIntro) stepNumber++;
    if (!step.isIntro) {
      for (final entry in _implementedLabs.entries) {
        final lab = entry.key;
        if (lab.unit != source.unitId ||
            lab.step != stepNumber ||
            lab.title != step.title ||
            !designs.contains(lab)) {
          continue;
        }
        output.add(
          ElemConceptStep(
            title: '실험실 · ${entry.value.title}',
            type: _scienceLabPage,
            fields: {'lab': '${lab.unit}.S${lab.step}'},
            beats: [ElemStepBeat(speech: entry.value.prompt)],
          ),
        );
      }
    }
    output.add(step);
  }
  return ElemLessonPlan(
    unitId: source.unitId,
    treeId: source.treeId,
    title: source.title,
    supplements: source.supplements,
    supplementAfter: source.supplementAfter,
    steps: List.unmodifiable(output),
  );
}
