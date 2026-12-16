/// 중등 과학 학습소 홈: 중1 · 중2 · 중3 탭 + 단원 카드(표지 그림 · 코드 · 진도).
///
/// 앱에 붙일 때: `Navigator.push(context, MaterialPageRoute(builder: (_) => const MidScienceHomeScreen()))`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_catalog.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_progress.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_unit_map_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_widgets.dart';

class MidScienceHomeScreen extends ConsumerStatefulWidget {
  const MidScienceHomeScreen({super.key, this.initialGrade = 1, this.textScaleModel});

  final int initialGrade;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<MidScienceHomeScreen> createState() => _MidScienceHomeScreenState();
}

class _MidScienceHomeScreenState extends ConsumerState<MidScienceHomeScreen> {
  late int _grade = widget.initialGrade.clamp(1, 3);
  final Map<String, MidSciUnitProgress> _progress = {};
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
    final store = ref.read(midSciProgressProvider);
    for (final u in MidSciCatalog.allUnits) {
      _progress[u.id] = await store.load(u);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final grade = MidSciCatalog.grade(_grade);
    final accent = grade.units.first.accent;
    return StudyScope(
      layout: StudyTemplateLayout.forGrade(_grade + 6),
      model: _model,
      child: Scaffold(
        backgroundColor: StudyColors.paper,
        body: SafeArea(
          child: Column(
            children: [
              MidSciTopBar(title: '중등 과학 학습소', accent: accent),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                child: Row(children: [
                  for (final g in MidSciCatalog.grades) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: ValueKey('mid-sci-grade-${g.grade}'),
                        label: Text(g.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                        selected: _grade == g.grade,
                        selectedColor: MidSciColors.tint(accent),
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
                    key: ValueKey('learning-pass-midScienceLegacy-$_grade'),
                    subject: LearningPassSubjects.midScienceLegacy(_grade),
                    accent: Color(accent),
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
                      key: ValueKey('mid-sci-home-$_grade'),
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
                                progress: _progress[u.id] ?? const MidSciUnitProgress(),
                                onTap: () async {
                                  // 학습 자유이용권: 맛보기 1단원 · 산 단원 · 전단원 이용권 · 이미 시작한 단원만 연다.
                                  final ok = await ensureLearningPassUnit(
                                    context,
                                    subject: LearningPassSubjects.midScienceLegacy(_grade),
                                    unitId: u.id,
                                    started: (_progress[u.id]?.doneSteps ?? 0) > 0,
                                    accent: Color(accent),
                                  );
                                  if (!ok || !context.mounted) return;
                                  await Navigator.of(context).push<void>(MaterialPageRoute(
                                    builder: (_) => MidSciUnitMapScreen(unit: u, textScaleModel: widget.textScaleModel),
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

  final MidSciUnit unit;
  final MidSciUnitProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final frac = progress.doneSteps / MidSciUnitProgress.totalSteps;
    return Semantics(
      button: true,
      label: '${unit.code} ${unit.title}, ${progress.doneSteps}/${MidSciUnitProgress.totalSteps}',
      excludeSemantics: true,
      child: Material(
        key: ValueKey('mid-sci-unit-${unit.id}'),
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: progress.complete ? MidSciColors.good : MidSciColors.soft(unit.accent), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(aspectRatio: 16 / 7, child: MidSciArt(path: unit.cover, accent: unit.accent, radius: 12)),
                const SizedBox(height: 6),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: MidSciColors.fill(unit.accent), borderRadius: BorderRadius.circular(8)),
                    child: Text(unit.code,
                        style: TextStyle(color: studyOnFill(MidSciColors.fill(unit.accent)), fontSize: 12, fontWeight: FontWeight.w900)),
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
                    color: progress.complete ? MidSciColors.good : MidSciColors.fill(unit.accent),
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
