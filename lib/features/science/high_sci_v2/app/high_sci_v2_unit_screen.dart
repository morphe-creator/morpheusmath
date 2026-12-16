/// 고등 선택과학 v2 한 단원: 저장된 진도로 단원 지도를 열고, 노드를 처음 마칠 때마다 저장 + 보상.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';

import '../common.dart';
import '../template/spec.dart';
import 'high_sci_v2_progress.dart';
import 'high_sci_v2_rewards.dart';
import 'high_sci_v2_sound.dart';
import 'high_sci_v2_unit_flow.dart';

class HighSciV2UnitScreen extends ConsumerStatefulWidget {
  const HighSciV2UnitScreen({super.key, required this.unit});

  final UnitSpec unit;

  static Future<void> open(BuildContext context, UnitSpec unit) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => HighSciV2UnitScreen(unit: unit)));

  @override
  ConsumerState<HighSciV2UnitScreen> createState() => _HighSciV2UnitScreenState();
}

class _HighSciV2UnitScreenState extends ConsumerState<HighSciV2UnitScreen> {
  int? _initial;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await ref.read(highSciV2ProgressProvider).load(widget.unit);
    if (mounted) setState(() => _initial = v);
  }

  Future<void> _onNodeDone(int node, int correct, int total) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final done = node + 1;
    await ref.read(highSciV2ProgressProvider).save(widget.unit, done);
    final msg = await ref.read(highSciV2RewardHookProvider).onNodeDone(widget.unit, node, done, correct: correct, total: total);
    if (msg != null) messenger?.showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final init = _initial;
    if (init == null) {
      return const Scaffold(backgroundColor: kBg, body: Center(child: CircularProgressIndicator()));
    }
    return HighSciV2UnitFlowScreen(
      unit: widget.unit,
      initialDone: init,
      onNodeDone: _onNodeDone,
      onAnswer: (ok) => HighSciV2Sound.answer(ref, ok),
      onWorksheet: () => openWorksheetExport(context, ref,
          adapterId: WorksheetAdapterIds.highSciFor(widget.unit.area.name), unitId: widget.unit.badge),
    );
  }
}
