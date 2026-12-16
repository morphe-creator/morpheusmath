/// 고등 선택과학(v2) 홈: 트랙(일반선택 · 진로선택) → 과목 탭 → 단원 카드(진도 · 잠금 · 실험실 표시).
///
/// 과목: 물리학Ⅰ · 화학Ⅰ · 생명과학Ⅰ · 지구과학Ⅰ(각 6단원) + 진로선택 「역학과 에너지」(6단원) = 30단원.
/// 단원 카드 → [HighSciV2UnitScreen] (단원 지도 → 개념 → Step 1 → [실험실] → Step 2 → 실전 → 심화).
/// 기존 과학학습소(물리 숲 · 「역학과 에너지」 P-EY 지도)와 고등 통합과학은 그대로 둔다.
/// 앱에 붙일 때: 과학학습실 칠판 「고등 선택과학」 → `Navigator.push(MaterialPageRoute(builder: (_) => const HighSciV2HomeScreen()))`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart' show WorksheetAdapterIds, WorksheetRangeButton;
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';

import '../common.dart';
import '../template/spec.dart';
import 'high_sci_v2_frame.dart';
import 'high_sci_v2_learning_pass.dart';
import 'high_sci_v2_progress.dart';
import 'high_sci_v2_sound.dart';
import 'high_sci_v2_subjects.dart';
import 'high_sci_v2_unit_screen.dart';

class HighSciV2HomeScreen extends ConsumerStatefulWidget {
  const HighSciV2HomeScreen({super.key, this.initialSubject = 0});

  /// [highSciV2Subjects] 위치 (0 물리학Ⅰ · 1 화학Ⅰ · 2 생명과학Ⅰ · 3 지구과학Ⅰ · 4 역학과 에너지)
  final int initialSubject;

  @override
  ConsumerState<HighSciV2HomeScreen> createState() => _HighSciV2HomeScreenState();
}

class _HighSciV2HomeScreenState extends ConsumerState<HighSciV2HomeScreen> {
  late int _sel = widget.initialSubject.clamp(0, highSciV2Subjects.length - 1);
  Map<String, int> _done = const {};

  /// 학습 자유이용권이 없어 잠긴 단원 배지.
  Set<String> _locked = const {};

  @override
  void initState() {
    super.initState();
    HighSciV2Sound.attach(ref);
    _reload();
  }

  @override
  void dispose() {
    HighSciV2Sound.detach();
    super.dispose();
  }

  Future<void> _reload() async {
    final m = await ref.read(highSciV2ProgressProvider).loadAll(highSciV2AllUnits);
    if (!mounted) return;
    final locked = <String>{};
    for (final s in highSciV2Subjects) {
      final pass = highSciV2PassSubject(s);
      for (final u0 in s.units) {
        final a = await learningPassAccessOf(context, subject: pass, unitId: u0.badge, started: (m[u0.badge] ?? 0) > 0);
        if (!a.canOpen) locked.add(u0.badge);
        if (!mounted) return;
      }
    }
    if (mounted) {
      setState(() {
        _done = m;
        _locked = locked;
      });
    }
  }

  Future<void> _open(UnitSpec u) async {
    // 학습 자유이용권: 맛보기(1단원) · 산 단원 · 전단원 이용권 · 이미 시작한 단원만 바로 연다.
    final pass = highSciV2PassSubject(highSciV2SubjectOf(u));
    final ok = await ensureLearningPassUnit(context, subject: pass, unitId: u.badge, started: (_done[u.badge] ?? 0) > 0, accent: u.area.color);
    if (!ok || !mounted) {
      if (mounted) await _reload();
      return;
    }
    await HighSciV2UnitScreen.open(context, u);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return HighSciV2Frame(
      child: Builder(builder: (context) {
        final subj = highSciV2Subjects[_sel];
        final total = highSciV2AllUnits.length;
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(8)),
                decoration: const BoxDecoration(color: kBg, border: Border(bottom: BorderSide(color: Color(0xFFEBDDD6), width: 1.5))),
                child: Row(children: [
                  GestureDetector(
                    key: const ValueKey('hsciHomeBack'),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: _circle(Icons.arrow_back_ios_new_rounded),
                  ),
                  SizedBox(width: u(12)),
                  Flexible(child: MT('고등 선택과학', size: 22, weight: FontWeight.w800, height: 1.2)),
                  SizedBox(width: u(8)),
                  if (!compact) Chip2('2022 개정 · ${highSciV2Subjects.length}과목 $total단원', color: kBlue, size: 15),
                  const Spacer(),
                  // 학습지 만들기: 과목 → 대단원 · 소단원(Step) 선택 → 개념 1단 · 문제 2단 학습지
                  WorksheetRangeButton(
                    key: ValueKey('hsciWorksheet_${subj.id}'),
                    adapterId: WorksheetAdapterIds.highSciFor(subj.area.name),
                    initialCourseId: '${WorksheetAdapterIds.highSciFor(subj.area.name)}/${subj.area.name}',
                    accent: subj.color,
                    compact: true,
                    worksheet: true,
                  ),
                  SizedBox(width: u(8)),
                  LearningPassChip(
                    key: ValueKey('hsciPass_${subj.id}'),
                    subject: highSciV2PassSubject(subj),
                    accent: subj.color,
                    compact: compact,
                    onChanged: _reload,
                  ),
                ]),
              ),
              SizedBox(
                height: u(compact ? 48 : 58) + u(14) * (gText - 1),
                child: SingleChildScrollView(
                  key: const ValueKey('hsciSubjectBar'),
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(7)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final t in HighSciV2Track.values) ...[
                      Center(child: MT(t.label, size: 15, color: kGrey, weight: FontWeight.w800, height: 1.2)),
                      SizedBox(width: u(6)),
                      for (var i = 0; i < highSciV2Subjects.length; i++)
                        if (highSciV2Subjects[i].track == t) ...[_tab(i), SizedBox(width: u(6))],
                      SizedBox(width: u(10)),
                    ],
                  ]),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  key: ValueKey('hsciGrid${subj.id}'),
                  padding: EdgeInsets.fromLTRB(u(14), u(4), u(14), u(14)),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: isTablet ? 420 : 360,
                    mainAxisExtent: u(compact ? 150 : 132) * gText,
                    crossAxisSpacing: u(12),
                    mainAxisSpacing: u(12),
                  ),
                  itemCount: subj.units.length,
                  itemBuilder: (_, k) => _card(subj.units[k]),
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

  Widget _tab(int i) {
    final s = highSciV2Subjects[i];
    final on = i == _sel;
    return GestureDetector(
      key: ValueKey('hsciSubject_${s.id}'),
      onTap: () => setState(() => _sel = i),
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: u(14)),
        decoration: BoxDecoration(color: on ? s.color : Colors.white, borderRadius: BorderRadius.circular(u(18)), border: Border.all(color: on ? s.color : const Color(0xFFD9CFCF), width: 2)),
        child: MT('${s.label} ${s.units.length}', size: 16, color: on ? Colors.white : kInk, weight: FontWeight.w800, height: 1.2),
      ),
    );
  }

  Widget _card(UnitSpec u0) {
    final n = highSciV2NodeCount(u0);
    final done = (_done[u0.badge] ?? 0).clamp(0, n);
    final c = u0.area.color;
    return GestureDetector(
      key: ValueKey('hsciUnit_${u0.badge}'),
      onTap: () => _open(u0),
      child: CardBox(
        pad: 12,
        line: done == n ? kGreen.withValues(alpha: .6) : const Color(0xFFEBDDD6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Row(children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(3)),
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(u(14))),
              child: MT(u0.badge, size: 14, color: Colors.white, weight: FontWeight.w800, height: 1.2),
            ),
            SizedBox(width: u(8)),
            if (u0.lab != null) Icon(Icons.science_rounded, key: ValueKey('hsciLab_${u0.badge}'), size: u(18), color: kOrange),
            const Spacer(),
            if (_locked.contains(u0.badge))
              Icon(Icons.lock_outline_rounded, key: ValueKey('hsciLock_${u0.badge}'), size: u(18), color: kGrey),
          ]),
          SizedBox(height: u(5)),
          Expanded(child: MT(u0.title, size: 18, weight: FontWeight.w800, height: 1.25)),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: done / n, minHeight: u(7), color: done == n ? kGreen : c, backgroundColor: const Color(0xFFEFE8E8)),
          ),
          SizedBox(height: u(3)),
          MT(done == n ? '완료 🏅' : (done == 0 ? '시작 전 · $n칸' : '$done / $n칸'), size: 13, color: kGrey, weight: FontWeight.w700, height: 1.2),
        ]),
      ),
    );
  }
}
