import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_topic_screen.dart';
import '../science_math_unit_map.dart';
import 'ey_live_worksheet.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/learning_tree_actions.dart';

class EyClassroom extends ConsumerStatefulWidget {
  const EyClassroom({super.key});

  @override
  ConsumerState<EyClassroom> createState() => _EyClassroomState();
}

class _EyClassroomState extends ConsumerState<EyClassroom> {
  int _groupIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final changed = await MechEnergyCatalog.migrateSplitPractice(
        ref.read(scienceScoreRepositoryProvider),
      );
      if (mounted && changed) setState(() {});
    });
  }

  /// 이용권 도입 전에 이 대단원을 이미 공부한 학생은 막지 않는다.
  bool _groupStarted(EyGroup group, Map<String, dynamic> records) =>
      MechEnergyCatalog.levelsOf(group).any((l) => records.containsKey(l.id));

  /// 대단원 Ⅰ은 맛보기. Ⅱ·Ⅲ은 그 대단원 이용권(또는 전단원)이 있어야 연다.
  Future<bool> _gateGroup(EyGroup group) async {
    final records = ref.read(scienceScoreRepositoryProvider).getAllBestRecords();
    return ensureLearningPassUnit(
      context,
      subject: eyLearningPassSubject,
      unitId: group.zoneId,
      started: _groupStarted(group, records),
      accent: const Color(MechEnergyCatalog.zoneAccent),
    );
  }

  Future<void> _open(String id) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EyTopicScreen(levelId: id, fromClassroom: true),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final groups = MechEnergyCatalog.groups;
    final group = groups[_groupIndex];
    final scores = ref.watch(scienceScoreRepositoryProvider);
    final records = scores.getAllBestRecords();
    final prefs = ref.watch(sharedPreferencesProvider);
    final unlocks = ContentProgression.directUnlockIds(prefs);
    final openAll =
        ContentProgression.unlockAll(prefs) ||
        (prefs.getBool('science_tester_unlock') ?? false);
    final hasGroupPass = LearningPassStore(
      prefs,
    ).ownsUnit(eyLearningPassSubject, group.zoneId);
    final levels = MechEnergyCatalog.levelsOf(group);
    final positions = {for (final (i, level) in levels.indexed) level.id: i};

    (bool, String) stateOf(String id) {
      final record = records[id];
      final i = positions[id]!;
      final isOpen =
          openAll ||
          hasGroupPass ||
          unlocks.contains(id) ||
          record != null ||
          i == 0 ||
          levels.take(i).every((level) => records.containsKey(level.id));
      return (
        isOpen,
        !isOpen
            ? '잠김'
            : record == null
            ? '학습하기'
            : '${record.percent}%',
      );
    }

    Future<void> visit(String id) async {
      if (!stateOf(id).$1) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('이 대단원의 앞 학습부터 마치면 열려요.')),
          );
        return;
      }
      if (!await _gateGroup(group) || !mounted) return;
      await _open(id);
    }


    ScienceMathMapStage stage(String title, String id) =>
        ScienceMathMapStage(id, title, stateOf(id).$2, () => visit(id));

    return ElemPageScaffold(
      title: '역학과 에너지',
      showLeftScale: false,
      showRightScale: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (i, g) in groups.indexed)
                ChoiceChip(
                  key: ValueKey('ey-group-$i'),
                  label: Text('${g.roman} ${g.subtitle}'),
                  selected: i == _groupIndex,
                  onSelected: (_) => setState(() => _groupIndex = i),
                ),
            ],
          ),
          LearningTreeActions(
            subject: eyLearningPassSubject,
            accent: const Color(MechEnergyCatalog.zoneAccent),
            passUnitIdOf: eyWorksheetPassUnitId,
            loadUnits: (_) async => buildEyLiveWorksheetUnits(),
            onPassChanged: () {
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ScienceMathUnitMap(
              key: ValueKey('ey-map-${group.zoneId}'),
              id: 'ey-classroom-${group.zoneId}',
              unitKeyPrefix: 'ey-unit',
              units: [
                for (final (i, unit) in group.units.indexed)
                  ScienceMathMapUnit(
                    id: unit.topicId,
                    title: unit.title,
                    number: i + 1,
                    section: '${group.roman} ${group.subtitle}',
                    onTap: () => visit('${unit.topicId}-T'),
                    stages: [
                      stage('개념', '${unit.topicId}-T'),
                      stage('기본 연습', '${unit.topicId}-B'),
                      stage('유형 연습', '${unit.topicId}-P'),
                    ],
                    extra: unit.topicId != 'P-EY-02A'
                        ? null
                        : IconButton(
                            key: const ValueKey('ey-projectile-lab'),
                            tooltip: '포물선 운동 실험',
                            icon: const Icon(Icons.science_outlined),
                            onPressed: () => context.push<void>(
                              AppRoutes.scienceProjectileLab,
                            ),
                          ),
                  ),
              ],
              after: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('대단원 통합 모의 · 한 회 20문항'),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (i, mock) in group.mocks.indexed)
                        ActionChip(
                          key: ValueKey(mock.id),
                          avatar: Icon(
                            stateOf(mock.id).$1
                                ? Icons.assignment_outlined
                                : Icons.lock_outline,
                            size: 17,
                          ),
                          label: Text(
                            '통합 모의 ${i + 1}회 · ${stateOf(mock.id).$2}',
                          ),
                          onPressed: () => visit(mock.id),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
