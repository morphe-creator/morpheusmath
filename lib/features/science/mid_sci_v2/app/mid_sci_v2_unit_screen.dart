/// 새 23단원 한 단원: 저장된 진도로 단원 지도를 열고, 노드를 마칠 때마다 저장 + 보상.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';

import '../common.dart';
import '../quiz_bank.dart' show sciUnitId, sciUnitsOfGrade;
import '../template/flow.dart';
import '../units/catalog.dart';
import '../units/review_infographics.dart';
import 'mid_sci_v2_progress.dart';
import 'mid_sci_v2_rewards.dart';

class MidSciV2UnitScreen extends ConsumerStatefulWidget {
  const MidSciV2UnitScreen({super.key, required this.index});

  /// 0 ~ 22 (중1 0~6 · 중2 7~14 · 중3 15~22)
  final int index;

  static Future<void> open(BuildContext context, int index) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MidSciV2UnitScreen(index: index)));

  @override
  ConsumerState<MidSciV2UnitScreen> createState() => _MidSciV2UnitScreenState();
}

class _MidSciV2UnitScreenState extends ConsumerState<MidSciV2UnitScreen> {
  int? _initial;

  /// 학습 자유이용권(단원 구매 또는 전단원)으로 연 단원이면 모든 노드를 연다.
  bool _openAll = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await ref.read(midSciV2ProgressProvider).load(widget.index);
    var openAll = false;
    if (mounted) {
      var grade = 1;
      for (final g in const [1, 2, 3]) {
        if (sciUnitsOfGrade(g).contains(widget.index)) grade = g;
      }
      final a = await learningPassAccessOf(
        context,
        subject: LearningPassSubjects.midScienceV2(grade),
        unitId: sciUnitId(widget.index),
      );
      openAll = a == LearningPassAccess.unitOwned || a == LearningPassAccess.fullPass;
    }
    if (mounted) {
      setState(() {
        _initial = v;
        _openAll = openAll;
      });
    }
  }

  Future<void> _onProgress(int done) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    await ref.read(midSciV2ProgressProvider).save(widget.index, done);
    final msg = await ref.read(midSciV2RewardHookProvider).onNodeDone(widget.index, done);
    if (msg != null) messenger?.showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final init = _initial;
    if (init == null) {
      return const Scaffold(backgroundColor: kBg, body: Center(child: CircularProgressIndicator()));
    }
    return UnitFlowScreen(
      unit: allUnits[widget.index],
      initialDone: init,
      reviewFigure: midScienceReviewFigures[sciUnitId(widget.index)],
      openAll: _openAll,
      onProgress: _onProgress,
      onWorksheet: () => openWorksheetExport(context, ref, adapterId: WorksheetAdapterIds.midSciV2, unitId: sciUnitId(widget.index)),
    );
  }
}
