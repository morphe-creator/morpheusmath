/// 고등 통합과학 학습소 홈: 통합과학1 · 통합과학2 탭 + 단원 카드(표지 그림 · 코드 · 진도).
///
/// 앱에 붙일 때: `Navigator.push(context, MaterialPageRoute(builder: (_) => const HighIntScienceHomeScreen()))`.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_catalog.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_progress.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_unit_map_screen.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

class HighIntScienceHomeScreen extends ConsumerStatefulWidget {
  const HighIntScienceHomeScreen({super.key, this.initialGrade = 1, this.textScaleModel});

  final int initialGrade;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<HighIntScienceHomeScreen> createState() => _HighIntScienceHomeScreenState();
}

class _HighIntScienceHomeScreenState extends ConsumerState<HighIntScienceHomeScreen> {
  late int _grade = widget.initialGrade.clamp(1, 2);
  final Map<String, HighIntSciUnitProgress> _progress = {};
  StudyTextScaleModel? _own;

  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final store = ref.read(highIntSciProgressProvider);
    for (final u in HighIntSciCatalog.allUnits) {
      _progress[u.id] = await store.load(u);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final grade = HighIntSciCatalog.grade(_grade);
    final accent = grade.units.first.accent;
    return StudyScope(
      layout: StudyTemplateLayout.forGrade(10),
      model: _model,
      child: Scaffold(
        backgroundColor: StudyColors.paper,
        body: SafeArea(
          child: Column(
            children: [
              HighIntSciTopBar(title: '고등 통합과학 학습소', accent: accent),
              // Draft access does not alter old progress, rewards or pass rules.
              if (const bool.fromEnvironment('MOFE_SCIENCE_TXT', defaultValue: !kReleaseMode))
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextButton.icon(
                      key: const ValueKey('science-txt-entry'),
                      icon: const Icon(Icons.auto_stories_outlined),
                      label: const Text('새 대화 수업 · 미리보기'),
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(builder: (_) => ScienceTxtClassroom(grade: _grade)),
                      ),
                    ),
                  ),
                ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                child: Row(children: [
                  for (final g in HighIntSciCatalog.grades) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: ValueKey('high-is-grade-${g.grade}'),
                        label: Text(g.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                        selected: _grade == g.grade,
                        selectedColor: HighIntSciColors.tint(accent),
                        onSelected: (_) => setState(() => _grade = g.grade),
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(grade.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: StudyColors.inkSoft, fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  LearningPassChip(
                    key: ValueKey('learning-pass-highIntegratedScience-$_grade'),
                    subject: LearningPassSubjects.highIntegratedScience(_grade),
                    compact: true,
                  ),
                ]),
              ),
              Expanded(
                child: StudyTextPane.body(
                  child: LayoutBuilder(builder: (context, c) {
                    final cols = c.maxWidth >= 1000 ? 3 : (c.maxWidth >= 560 ? 3 : (c.maxWidth >= 380 ? 2 : 1));
                    final w = (c.maxWidth - 24 - 12 * (cols - 1)) / cols;
                    return SingleChildScrollView(
                      key: ValueKey('high-is-home-$_grade'),
                      padding: const EdgeInsets.all(12),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final u in grade.units)
                            SizedBox(
                              width: w,
                              child: _UnitCard(
                                unit: u,
                                progress: _progress[u.id] ?? const HighIntSciUnitProgress(),
                                onTap: () async {
                                  // 학습 자유이용권: 맛보기 1단원 · 산 단원 · 전단원 이용권 · 이미 시작한 단원만 연다.
                                  final ok = await ensureLearningPassUnit(
                                    context,
                                    subject: LearningPassSubjects.highIntegratedScience(_grade),
                                    unitId: u.id,
                                    started: (_progress[u.id]?.doneSteps ?? 0) > 0,
                                  );
                                  if (!ok || !context.mounted) return;
                                  await Navigator.of(context).push<void>(MaterialPageRoute(
                                    builder: (_) => HighIntSciUnitMapScreen(unit: u, textScaleModel: widget.textScaleModel),
                                  ));
                                  await _reload();
                                },
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({required this.unit, required this.progress, required this.onTap});

  final HighIntSciUnit unit;
  final HighIntSciUnitProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frac = progress.doneSteps / HighIntSciUnitProgress.totalSteps;
    return Semantics(
      button: true,
      label: '${unit.code} ${unit.title}, ${progress.doneSteps}/${HighIntSciUnitProgress.totalSteps}',
      excludeSemantics: true,
      child: Material(
        key: ValueKey('high-is-unit-${unit.id}'),
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: progress.complete ? HighIntSciColors.good : HighIntSciColors.soft(unit.accent), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(aspectRatio: 16 / 7, child: HighIntSciArt(path: unit.cover, accent: unit.accent, radius: 12)),
                const SizedBox(height: 6),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: HighIntSciColors.fill(unit.accent), borderRadius: BorderRadius.circular(8)),
                    child: Text(unit.code,
                        style: TextStyle(color: studyOnFill(HighIntSciColors.fill(unit.accent)), fontSize: 12, fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(unit.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: StudyColors.ink, fontSize: 16, fontWeight: FontWeight.w900, height: 1.25)),
                  ),
                  if (progress.complete) const Text('🏅', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 18)),
                ]),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: frac,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFEDE8DD),
                    color: progress.complete ? HighIntSciColors.good : HighIntSciColors.fill(unit.accent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
