/// 중등 과학 학습소(새 23단원) 홈: 중1 · 중2 · 중3 탭 + 단원 카드(그림 · 진도).
///
/// 단원 카드 → [MidSciV2UnitScreen] (단원 지도 → 개념학습 → 개념대화 → Step 1~3 → 인터랙션·심화).
/// [legacyHomeBuilder]가 있으면 오른쪽 위에 「이전 학습소」 버튼으로 구 버전을 연다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';

import '../common.dart';
import '../quiz_bank.dart';
import '../template/flow.dart';
import '../template/shell.dart';
import '../units/catalog.dart';
import 'mid_sci_v2_progress.dart';
import 'mid_sci_v2_unit_screen.dart';

class MidSciV2HomeScreen extends ConsumerStatefulWidget {
  const MidSciV2HomeScreen({super.key, this.initialGrade = 1, this.legacyHomeBuilder});

  final int initialGrade;
  final WidgetBuilder? legacyHomeBuilder;

  @override
  ConsumerState<MidSciV2HomeScreen> createState() => _MidSciV2HomeScreenState();
}

class _MidSciV2HomeScreenState extends ConsumerState<MidSciV2HomeScreen> {
  late int _grade = widget.initialGrade.clamp(1, 3);
  final StudySettings _settings = StudySettings();
  Map<int, int> _done = const {};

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
    if (mounted) setState(() => _done = m);
  }

  int _gradeOfUnit(int index) {
    for (final g in const [1, 2, 3]) {
      if (sciUnitsOfGrade(g).contains(index)) return g;
    }
    return _grade;
  }

  Future<void> _open(int index) async {
    // 학습 자유이용권(중등 단원 80 · 전단원 1단원 할인). 맛보기 1단원 · 이미 시작한 단원은 바로 연다.
    final ok = await ensureLearningPassUnit(
      context,
      subject: LearningPassSubjects.midScienceV2(_gradeOfUnit(index)),
      unitId: sciUnitId(index),
      started: (_done[index] ?? 0) > 0,
      accent: kBlue,
    );
    if (!ok || !mounted) return;
    await MidSciV2UnitScreen.open(context, index);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final units = sciUnitsOfGrade(_grade);
    return SciFrame(
      settings: _settings,
      child: Builder(builder: (context) {
        final legacy = widget.legacyHomeBuilder;
        final ts = MediaQuery.textScalerOf(context).scale(1);
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(
            child: Column(children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(10)),
                decoration: const BoxDecoration(color: kBg, border: Border(bottom: BorderSide(color: Color(0xFFEBDDD6), width: 1.5))),
                child: Row(children: [
                  GestureDetector(
                    key: const ValueKey('msciHomeBack'),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: _circle(Icons.arrow_back_ios_new_rounded),
                  ),
                  SizedBox(width: u(12)),
                  Flexible(child: MT('중등 과학 학습소', size: 22, weight: FontWeight.w800, height: 1.2, maxLines: 1)),
                  SizedBox(width: u(8)),
                  if (!compact) const Chip2('2022 개정 · 23단원', color: kBlue, size: 15),
                  const Spacer(),
                  LearningPassChip(
                    key: ValueKey('msciPass$_grade'),
                    subject: LearningPassSubjects.midScienceV2(_grade),
                    accent: kBlue,
                    compact: true,
                    onChanged: _reload,
                  ),
                  SizedBox(width: u(8)),
                  for (final g in const [1, 2, 3]) ...[
                    _tab(g),
                    SizedBox(width: u(6)),
                  ],
                  if (legacy != null) ...[
                    SizedBox(width: u(6)),
                    GestureDetector(
                      key: const ValueKey('msciLegacy'),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: legacy)),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(6)),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: const Color(0xFFD9CFCF), width: 1.5)),
                        child: MT('이전 학습소', size: 15, color: kGrey, weight: FontWeight.w700, height: 1.2, maxLines: 1),
                      ),
                    ),
                  ],
                ]),
              ),
              Expanded(
                child: GridView.builder(
                  key: ValueKey('msciGrid$_grade'),
                  padding: EdgeInsets.all(u(14)),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 430, mainAxisExtent: u(132) * ts, crossAxisSpacing: u(12), mainAxisSpacing: u(12)),
                  itemCount: units.length,
                  itemBuilder: (_, k) => _card(units[k]),
                ),
              ),
            ]),
          ),
        );
      }),
    );
  }

  Widget _circle(IconData i) => Container(
        width: u(44),
        height: u(44),
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: const Color(0xFFD9CFCF), width: 2)),
        child: Icon(i, size: u(22), color: kInk),
      );

  Widget _tab(int g) {
    final on = g == _grade;
    return GestureDetector(
      key: ValueKey('msciTab$g'),
      onTap: () => setState(() => _grade = g),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(7)),
        decoration: BoxDecoration(color: on ? kBlue : Colors.white, borderRadius: BorderRadius.circular(u(18)), border: Border.all(color: on ? kBlue : const Color(0xFFD9CFCF), width: 2)),
        child: MT('중$g', size: 17, color: on ? Colors.white : kInk, weight: FontWeight.w800, height: 1.2, maxLines: 1),
      ),
    );
  }

  Widget _card(int i) {
    final u0 = allUnits[i];
    final n = UnitFlowScreen.nodeCount(u0);
    final done = (_done[i] ?? 0).clamp(0, n);
    final c = u0.accent;
    return GestureDetector(
      key: ValueKey('msciUnit$i'),
      onTap: () => _open(i),
      child: CardBox(
        pad: 10,
        line: done == n ? kGreen.withValues(alpha: .6) : const Color(0xFFEBDDD6),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(u(12)),
            child: SizedBox(
              width: u(100),
              height: double.infinity,
              child: Image.asset(u0.study.first.image.asset, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(color: c.withValues(alpha: .15))),
            ),
          ),
          SizedBox(width: u(12)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              MT('${u0.badge} · ${u0.area.label}', size: 14, color: c, weight: FontWeight.w800, height: 1.2, maxLines: 1),
              SizedBox(height: u(3)),
              MT(u0.title, size: 18, weight: FontWeight.w800, height: 1.25, maxLines: 2),
              SizedBox(height: u(6)),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: done / n, minHeight: u(7), color: done == n ? kGreen : c, backgroundColor: const Color(0xFFEFE8E8)),
              ),
              SizedBox(height: u(3)),
              MT(done == n ? '완료 🏅' : (done == 0 ? '시작 전 · $n칸' : '$done / $n칸'), size: 13, color: kGrey, weight: FontWeight.w700, height: 1.2, maxLines: 1),
            ]),
          ),
        ]),
      ),
    );
  }
}
