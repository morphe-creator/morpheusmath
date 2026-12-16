/// 실험소용 재생 화면: 학습소 개념 틀([ElemStepConceptView])에 대본을 올린다.
/// 예전 임시 재생기([MathScriptPlayer])는 예비로 남아 있고 `legacyPlayer` 로만 쓴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

import 'math_script_adapter.dart';
import 'math_script_model.dart';

class MathScriptStepView extends StatefulWidget {
  const MathScriptStepView({super.key, required this.script, this.onFinish});
  final MathScript script;
  final VoidCallback? onFinish;

  @override
  State<MathScriptStepView> createState() => _MathScriptStepViewState();
}

class _MathScriptStepViewState extends State<MathScriptStepView> {
  late MathScriptAdapted adapted = adaptMathScript(widget.script);

  @override
  void didUpdateWidget(MathScriptStepView old) {
    super.didUpdateWidget(old);
    if (!identical(old.script, widget.script)) {
      adapted.dispose();
      adapted = adaptMathScript(widget.script);
    }
  }

  @override
  void dispose() {
    adapted.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ElemStepConceptView(
      key: ValueKey(adapted.id),
      title: adapted.plan.title,
      plan: adapted.plan,
      koreanSteps: true,
      wideChoices: true,
      finishLabel: '끝내기',
      onFinish: widget.onFinish ?? () => Navigator.of(context).maybePop(),
    );
  }
}
