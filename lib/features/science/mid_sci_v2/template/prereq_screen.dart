/// 단원 들어가기 전 연관 개념 O/X 확인 화면([MathPrereq]).
///
/// 호롱 소개 → O/X 문장(진행 점) → 문장마다 한 줄 반응 → 60 % 이상이면 「준비 완료!」 → 단원 시작.
/// 덜 맞히면 틀린 개념만 묶어 다시 설명하고, 앞 단원 개념 흐름 전체 보기 단추와 「그냥 시작」을 함께 둔다(권하기만, 막지 않음).
/// 결과는 단원마다 저장해 처음 들어갈 때만 묻고, 그 뒤에는 단원 지도 띠의 「연관 개념 확인」 칩으로 다시 연다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/templates/response/prerequisite_check_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'flow.dart' show SciFrame;
import 'math_nodes.dart';
import 'screens.dart' show ConceptStudyScreen;
import 'shell.dart';
import 'spec.dart';
export 'package:morpheusmath/templates/response/prerequisite_check_screen.dart'
    show MidSciOxButton, MidSciOxButtonState;

/// 단원마다 O/X 확인 결과 저장(「pass:3/4」 · 「review:1/4」 · 「skip」). 값이 있으면 다시 묻지 않는다.
class MidSciPrereqStore {
  static String key(UnitSpec u) => 'mid_sci_v2_prereq:${u.badge}:${u.title}';

  static Future<String?> load(UnitSpec u) async {
    try {
      return (await SharedPreferences.getInstance()).getString(key(u));
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(UnitSpec u, String v) async {
    try {
      await (await SharedPreferences.getInstance()).setString(key(u), v);
    } catch (_) {}
  }
}

bool _batchim(String s) {
  if (s.isEmpty) return false;
  final c = s.runes.last;
  if (c < 0xAC00 || c > 0xD7A3) return false;
  return (c - 0xAC00) % 28 != 0;
}

/// 기본 소개: 「이번 단원은 중1 「열」의 복사와 대류, 중1 「물질의 상태 변화」의 액화를 이어서 배워요. 먼저 O/X로 가볍게 확인해 볼까요?」
String midSciPrereqIntro(MathPrereq p) {
  if (p.intro != null) return p.intro!;
  final groups = <String, List<String>>{};
  for (final c in p.concepts) {
    groups.putIfAbsent(c.unitLabel, () => []).add(c.name);
  }
  String joinWa(List<String> xs) {
    final b = StringBuffer(xs.first);
    for (var i = 1; i < xs.length; i++) {
      b.write(i == xs.length - 1 ? (_batchim(xs[i - 1]) ? '과 ' : '와 ') : ', ');
      b.write(xs[i]);
    }
    return b.toString();
  }

  final parts = [
    for (final e in groups.entries) '${e.key}의 ${joinWa(e.value)}',
  ];
  final lastName = p.concepts.isEmpty ? '' : groups.values.last.last;
  return '이번 단원은 ${parts.join(', ')}${_batchim(lastName) ? '을' : '를'} 이어서 배워요. 먼저 O/X로 가볍게 확인해 볼까요?';
}

class MidSciPrereqScreen extends StatelessWidget {
  const MidSciPrereqScreen({
    super.key,
    required this.unit,
    required this.prereq,
    required this.onStart,
    this.reopen = false,
  });

  final UnitSpec unit;
  final MathPrereq prereq;
  final VoidCallback onStart;
  final bool reopen;

  Widget _firstConcept(UnitSpec t) {
    final ms = t.mathStyle;
    if (ms != null) {
      final n = ms.nodes.firstWhere(
        (n) => n.kind == MathNodeKind.concept,
        orElse: () => ms.nodes.first,
      );
      return mathNodeScreen(t, n);
    }
    return ConceptStudyScreen(unit: t);
  }

  void _openLink(BuildContext context, UnitSpec target) {
    final settings =
        context.findAncestorWidgetOfExactType<SettingsScope>()?.notifier ??
        StudySettings();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (rc) => SciFrame(
          settings: settings,
          child: UnitFlowScope(
            flow: UnitFlow(
              onBack: () => Navigator.of(rc).maybePop(),
              onComplete: () => Navigator.of(rc).maybePop(),
            ),
            child: _firstConcept(target),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ElemTextScaleDefault(
    right: kMidSciRightScale,
    child: ElemHollongFaceScope(
      asset: kMidSciHorongFace,
      child: PrerequisiteCheckScreen(
        screenKey: const ValueKey('msciPrereq'),
        title: unit.title,
        intro: midSciPrereqIntro(prereq),
        questions: [
          for (final item in prereq.items)
            PrerequisiteQuestion(
              statement: item.statement,
              isTrue: item.isTrue,
              explain: item.explain,
              topicId: item.conceptId,
            ),
        ],
        topics: [
          for (final topic in prereq.concepts)
            PrerequisiteTopic(
              id: topic.id,
              label: '${topic.unitLabel} · ${topic.name}',
              review: topic.review,
              linkLabel: topic.linkLabel,
              onOpen: topic.linkUnit == null
                  ? null
                  : (ctx) => _openLink(ctx, topic.linkUnit!()),
            ),
        ],
        passMark: prereq.passMark,
        reopen: reopen,
        onResult: (result) => MidSciPrereqStore.save(unit, result),
        onStart: onStart,
      ),
    ),
  );
}
