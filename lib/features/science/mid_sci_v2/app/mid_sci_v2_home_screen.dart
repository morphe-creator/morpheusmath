/// 중등 과학 학습소(새 23단원) 홈: 중1 · 중2 · 중3 탭 + 단원 지도(진도 및 잠금 표시).
///
/// 단원 카드 → [MidSciV2UnitScreen] (단원 지도 → 개념학습 → 개념대화 → Step 1~3 → 인터랙션·심화).
/// [legacyHomeBuilder]가 있으면 오른쪽 위에 「이전 학습소」 버튼으로 구 버전을 연다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';

import '../../presentation/science_math_unit_map.dart';
import '../common.dart';
import '../quiz_bank.dart';
import '../template/flow.dart';
import '../template/shell.dart';
import '../units/catalog.dart';
import 'mid_sci_v2_progress.dart';
import 'mid_sci_v2_rewards.dart';
import 'mid_sci_v2_unit_screen.dart';

class MidSciV2HomeScreen extends ConsumerStatefulWidget {
  const MidSciV2HomeScreen({
    super.key,
    this.initialGrade = 1,
    this.fixedGrade = false,
    this.legacyHomeBuilder,
  });

  final int initialGrade;
  final bool fixedGrade;
  final WidgetBuilder? legacyHomeBuilder;

  @override
  ConsumerState<MidSciV2HomeScreen> createState() => _MidSciV2HomeScreenState();
}

class _MidSciV2HomeScreenState extends ConsumerState<MidSciV2HomeScreen> {
  late int _grade = widget.initialGrade.clamp(1, 3);
  final StudySettings _settings = StudySettings();
  Map<int, int> _done = const {};

  /// 이용권이 없어 잠긴 단원(카드에 🔒). 구매하면 다시 계산한다.
  Set<int> _locked = const {};
  Set<int> _openAll = const {};
  bool _openingNode = false;

  bool _canOpenAll(LearningPassAccess access) =>
      access == LearningPassAccess.unitOwned ||
      access == LearningPassAccess.fullPass;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final m = await ref.read(midSciV2ProgressProvider).loadAll();
    final locked = <int>{};
    final openAll = <int>{};
    for (var i = 0; i < allUnits.length; i++) {
      if (!mounted) return;
      final a = await learningPassAccessOf(
        context,
        subject: LearningPassSubjects.midScienceV2(_gradeOfUnit(i)),
        unitId: sciUnitId(i),
        started: (m[i] ?? 0) > 0,
      );
      if (!a.canOpen) locked.add(i);
      if (_canOpenAll(a)) openAll.add(i);
    }
    if (mounted) {
      setState(() {
        _done = m;
        _locked = locked;
        _openAll = openAll;
      });
    }
  }

  int _gradeOfUnit(int index) {
    for (final g in const [1, 2, 3]) {
      if (sciUnitsOfGrade(g).contains(index)) return g;
    }
    return _grade;
  }

  Future<void> _open(int index) async {
    // 학습 자유이용권(중등 대단원 만능별 180 · 전체 1단원 할인). 맛보기 1단원 · 이미 시작한 단원은 바로 연다.
    final ok = await ensureLearningPassUnit(
      context,
      subject: LearningPassSubjects.midScienceV2(_gradeOfUnit(index)),
      unitId: sciUnitId(index),
      started: (_done[index] ?? 0) > 0,
      accent: kBlue,
      paper: kBg,
    );
    if (!ok || !mounted) return;
    await MidSciV2UnitScreen.open(context, index);
    await _reload();
  }

  Future<void> _openNode(int unitIndex, int nodeIndex) async {
    if (_openingNode) return;
    _openingNode = true;
    try {
      final subject = LearningPassSubjects.midScienceV2(
        _gradeOfUnit(unitIndex),
      );
      final unitId = sciUnitId(unitIndex);
      final progress = ref.read(midSciV2ProgressProvider);
      final done = await progress.load(unitIndex);
      if (!mounted) return;
      final ok = await ensureLearningPassUnit(
        context,
        subject: subject,
        unitId: unitId,
        started: done > 0,
        accent: kBlue,
        paper: kBg,
      );
      if (!ok || !mounted) return;
      final access = await learningPassAccessOf(
        context,
        subject: subject,
        unitId: unitId,
        started: done > 0,
      );
      if (!mounted) return;
      if (nodeIndex > done && !_canOpenAll(access)) return;
      final finished = await UnitFlowScreen.openNode(
        context,
        unit: allUnits[unitIndex],
        index: nodeIndex,
        settings: _settings,
      );
      if (!mounted) return;
      if (finished && nodeIndex == done) {
        final reward = ref.read(midSciV2RewardHookProvider);
        await progress.save(unitIndex, done + 1);
        final message = await reward.onNodeDone(unitIndex, done + 1);
        if (mounted && message != null) {
          ScaffoldMessenger.maybeOf(
            context,
          )?.showSnackBar(SnackBar(content: Text(message)));
        }
      }
      if (mounted) await _reload();
    } finally {
      _openingNode = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final units = sciUnitsOfGrade(_grade);
    return SciFrame(
      settings: _settings,
      child: Builder(
        builder: (context) {
          final legacy = widget.legacyHomeBuilder;
          final showBadge = !compact && MediaQuery.sizeOf(context).width >= 760;
          final title = widget.fixedGrade ? '중$_grade 과학' : '중등 과학 학습소';
          return Scaffold(
            backgroundColor: kBg,
            body: SafeArea(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: u(14),
                      vertical: u(10),
                    ),
                    decoration: const BoxDecoration(
                      color: kBg,
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0xFFEBDDD6),
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, bounds) {
                        final narrow = bounds.maxWidth < 880 ||
                            MediaQuery.textScalerOf(context).scale(1) * 740 > bounds.maxWidth;
                        final actions = <Widget>[
                          StudyWrongNoteButton(subject: LearningPassSubjects.midScienceV2(_grade).id, title: '중$_grade 과학', accent: kBlue),
                          SizedBox(width: u(8)),
                          LearningPassChip(
                            key: ValueKey('msciPass$_grade'),
                            subject: LearningPassSubjects.midScienceV2(_grade),
                            accent: kBlue,
                            paper: kBg,
                            compact: true,
                            onChanged: _reload,
                          ),
                          SizedBox(width: u(8)),
                          WorksheetRangeButton(
                            adapterId: WorksheetAdapterIds.midSciV2,
                            initialCourseId: 'mid_sci_v2/g$_grade',
                            accent: kBlue,
                            compact: true,
                          ),
                          SizedBox(width: u(8)),
                          // 학습지 만들기: 대단원 · 소단원 선택 → 개념 1단 · 문제 2단 학습지
                          WorksheetRangeButton(
                            key: ValueKey('msv2Worksheet_g$_grade'),
                            adapterId: WorksheetAdapterIds.midSciV2,
                            initialCourseId: 'mid_sci_v2/g$_grade',
                            accent: kBlue,
                            compact: true,
                            worksheet: true,
                          ),
                          if (!widget.fixedGrade) ...[
                            SizedBox(width: u(8)),
                            for (final g in const [1, 2, 3]) ...[
                              _tab(g),
                              SizedBox(width: u(6)),
                            ],
                          ],
                          if (legacy != null) ...[
                            SizedBox(width: u(6)),
                            GestureDetector(
                              key: const ValueKey('msciLegacy'),
                              onTap: () => Navigator.of(
                                context,
                              ).push(MaterialPageRoute<void>(builder: legacy)),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: u(10),
                                  vertical: u(6),
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(u(14)),
                                  border: Border.all(
                                    color: const Color(0xFFD9CFCF),
                                    width: 1.5,
                                  ),
                                ),
                                child: MT(
                                  '이전 학습소',
                                  size: 15,
                                  color: kGrey,
                                  weight: FontWeight.w700,
                                  height: 1.2,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ],
                        ];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  key: const ValueKey('msciHomeBack'),
                                  onTap: () => Navigator.of(context).maybePop(),
                                  child: _circle(
                                    Icons.arrow_back_ios_new_rounded,
                                  ),
                                ),
                                SizedBox(width: u(12)),
                                Expanded(
                                  child: MT(
                                    title,
                                    color: kInk,
                                    size: 22,
                                    weight: FontWeight.w800,
                                    height: 1.2,
                                    maxLines: 1,
                                  ),
                                ),
                                SizedBox(width: u(8)),
                                if (showBadge) ...[
                                  Chip2(
                                    widget.fixedGrade
                                        ? '2022 개정 · ${units.length}단원'
                                        : '2022 개정 · 23단원',
                                    color: kBlue,
                                    size: 15,
                                  ),
                                  SizedBox(width: u(12)),
                                ],
                                if (!narrow) ...actions,
                              ],
                            ),
                            if (narrow) ...[
                              SizedBox(height: u(6)),
                              Wrap(
                                spacing: u(4),
                                runSpacing: u(4),
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: actions
                                    .where((widget) => widget is! SizedBox)
                                    .toList(),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: ScienceMathUnitMap(
                      key: ValueKey('msci-map-$_grade'),
                      id: 'msciGrid$_grade',
                      unitKeyPrefix: 'msci-map-unit',
                      units: [
                        for (final (index, unit) in units.indexed)
                          _mapUnit(index + 1, unit),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _circle(IconData i) => Container(
    width: u(44),
    height: u(44),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      border: Border.all(color: const Color(0xFFD9CFCF), width: 2),
    ),
    child: Icon(i, size: u(22), color: kInk),
  );

  Widget _tab(int g) {
    final on = g == _grade;
    return GestureDetector(
      key: ValueKey('msciTab$g'),
      onTap: () => setState(() => _grade = g),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(7)),
        decoration: BoxDecoration(
          color: on ? kBlue : Colors.white,
          borderRadius: BorderRadius.circular(u(18)),
          border: Border.all(
            color: on ? kBlue : const Color(0xFFD9CFCF),
            width: 2,
          ),
        ),
        child: MT(
          '중$g',
          size: 17,
          color: on ? Colors.white : kInk,
          weight: FontWeight.w800,
          height: 1.2,
          maxLines: 1,
        ),
      ),
    );
  }

  ScienceMathMapUnit _mapUnit(int number, int i) {
    final content = allUnits[i];
    final total = UnitFlowScreen.nodeCount(content);
    final done = (_done[i] ?? 0).clamp(0, total);
    final locked = _locked.contains(i);
    return ScienceMathMapUnit(
      id: sciUnitId(i),
      key: ValueKey('msciUnit$i'),
      title: content.title,
      number: number,
      onTap: () => _open(i),
      section: '중$_grade 과학 · 2022 개정',
      stages: [
        for (final (node, label) in UnitFlowScreen.nodeLabels(content).indexed)
          ScienceMathMapStage(
            'msci-map-node-$i-$node',
            label,
            locked
                ? '이용권 필요'
                : node < done
                ? '완료'
                : node == done
                ? '이어서 학습'
                : _openAll.contains(i)
                ? '학습 가능'
                : '이전 단계 먼저',
            () => _openNode(i, node),
            available: locked
                ? node == 0
                : node <= done || _openAll.contains(i),
          ),
      ],
    );
  }
}
