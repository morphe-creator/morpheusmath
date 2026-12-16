/// 고등 사회학습소(v2) 홈: 트랙(사회 탐구 · 역사 선택 · 한국사·지리) → 과목 탭 → 단원 카드(진도).
///
/// 단원 카드 → [HighSocV2UnitScreen] (단원 지도 → 개념 → Step 1 · 2 → [게임] → 실전 → 심화).
/// 기존 고등 통합사회(29단원)는 사회학습실 칠판의 「고등 통합사회」에서 그대로 연다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart' show WorksheetAdapterIds, WorksheetRangeButton;

import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';

import 'package:morpheusmath/features/social/high_v2/app/high_ethics_dialogue_catalog.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_frame.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_progress.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_sound.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_unit_screen.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';

class HighSocV2HomeScreen extends ConsumerStatefulWidget {
  const HighSocV2HomeScreen({super.key, this.initialSubject = 0});

  /// [highSocV2Subjects] 위치
  final int initialSubject;

  @override
  ConsumerState<HighSocV2HomeScreen> createState() => _HighSocV2HomeScreenState();
}

class _HighSocV2HomeScreenState extends ConsumerState<HighSocV2HomeScreen> {
  late int _sel = widget.initialSubject.clamp(0, highSocV2Subjects.length - 1);
  Map<String, int> _done = const {};

  /// 학습 자유이용권이 없어 잠긴 단원 배지.
  Set<String> _locked = const {};

  @override
  void initState() {
    super.initState();
    HighSocV2Sound.attach(ref);
    _reload();
  }

  @override
  void dispose() {
    HighSocV2Sound.detach();
    super.dispose();
  }

  Future<void> _reload() async {
    final m = await ref.read(highSocV2ProgressProvider).loadAll(highSocV2AllUnits);
    if (!mounted) return;
    final locked = <String>{};
    for (final s in highSocV2Subjects) {
      final pass = LearningPassSubjects.highSocialV2(s);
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
    final pass = LearningPassSubjects.highSocialV2(highSocV2SubjectOf(u));
    final ok = await ensureLearningPassUnit(context, subject: pass, unitId: u.badge, started: (_done[u.badge] ?? 0) > 0, accent: u.area.color);
    if (!ok || !mounted) {
      if (mounted) await _reload();
      return;
    }
    await HighSocV2UnitScreen.open(context, u);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return HighSocV2Frame(
      child: Builder(builder: (context) {
        final subj = highSocV2Subjects[_sel];
        final total = highSocV2AllUnits.length;
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(8)),
                decoration: const BoxDecoration(color: kBg, border: Border(bottom: BorderSide(color: Color(0xFFEBDDD6), width: 1.5))),
                child: Row(children: [
                  GestureDetector(
                    key: const ValueKey('hsv2HomeBack'),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: _circle(Icons.arrow_back_ios_new_rounded),
                  ),
                  SizedBox(width: u(12)),
                  Flexible(child: MT('고등 사회학습소', size: 22, weight: FontWeight.w800, height: 1.2)),
                  SizedBox(width: u(8)),
                  if (!compact) Chip2('2022 개정 · ${highSocV2Subjects.length}과목 $total단원', color: kBlue, size: 15),
                  const Spacer(),
                  // 학습지 만들기: 과목 → 대단원 · 소단원(Step) 선택 → 개념 1단 · 문제 2단 학습지
                  WorksheetRangeButton(
                    key: ValueKey('hsv2Worksheet_${subj.id}'),
                    adapterId: WorksheetAdapterIds.highSocialFor(subj.area.name),
                    initialCourseId: '${WorksheetAdapterIds.highSocialFor(subj.area.name)}/${subj.area.name}',
                    accent: subj.color,
                    compact: true,
                    worksheet: true,
                  ),
                  SizedBox(width: u(8)),
                  LearningPassChip(
                    key: ValueKey('hsv2Pass_${subj.id}'),
                    subject: LearningPassSubjects.highSocialV2(subj),
                    accent: subj.color,
                    compact: compact,
                    onChanged: _reload,
                  ),
                ]),
              ),
              SizedBox(
                height: u(compact ? 48 : 58) + u(14) * (gText - 1),
                child: SingleChildScrollView(
                  key: const ValueKey('hsv2SubjectBar'),
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(7)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final t in HighSocV2Track.values) ...[
                      Center(child: MT(t.label, size: 15, color: kGrey, weight: FontWeight.w800, height: 1.2)),
                      SizedBox(width: u(6)),
                      for (var i = 0; i < highSocV2Subjects.length; i++)
                        if (highSocV2Subjects[i].track == t) ...[_tab(i), SizedBox(width: u(6))],
                      for (final p in highSocV2PendingSubjects)
                        if (p.track == t) ...[_pending(p), SizedBox(width: u(6))],
                      SizedBox(width: u(10)),
                    ],
                  ]),
                ),
              ),
              if (subj.id == 'ethics' && HighEthicsDialogueCatalog.hasLessons)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: u(14)),
                  child: OutlinedButton.icon(
                    key: const ValueKey('hsv2EthicsDialogue'),
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('호롱이 개념 대화'),
                    onPressed: () async {
                      await Navigator.of(context).push<void>(MaterialPageRoute(
                        builder: (_) => HighEthicsDialogueCatalog(
                          subject: subj,
                          startedUnits: _done,
                        ),
                      ));
                      if (mounted) await _reload();
                    },
                  ),
                ),
              Expanded(
                child: GridView.builder(
                  key: ValueKey('hsv2Grid${subj.id}'),
                  padding: EdgeInsets.fromLTRB(u(14), u(4), u(14), u(14)),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: gTablet ? 420 : 360,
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
    final s = highSocV2Subjects[i];
    final on = i == _sel;
    return GestureDetector(
      key: ValueKey('hsv2Subject_${s.id}'),
      onTap: () => setState(() => _sel = i),
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: u(14)),
        decoration: BoxDecoration(color: on ? s.color : Colors.white, borderRadius: BorderRadius.circular(u(18)), border: Border.all(color: on ? s.color : const Color(0xFFD9CFCF), width: 2)),
        child: MT('${s.label} ${s.units.length}', size: 16, color: on ? Colors.white : kInk, weight: FontWeight.w800, height: 1.2),
      ),
    );
  }

  Widget _pending(HighSocV2PendingSubject p) => Container(
        key: ValueKey('hsv2Pending_${p.label}'),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: u(12)),
        decoration: BoxDecoration(color: const Color(0xFFF3EFEF), borderRadius: BorderRadius.circular(u(18)), border: Border.all(color: const Color(0xFFE2DADA), width: 1.5)),
        child: MT('${p.label} · 준비 중', size: 15, color: kGrey, weight: FontWeight.w700, height: 1.2),
      );

  Widget _card(UnitSpec u0) {
    final n = highSocV2NodeCount(u0);
    final done = (_done[u0.badge] ?? 0).clamp(0, n);
    final c = u0.area.color;
    return GestureDetector(
      key: ValueKey('hsv2Unit_${u0.badge}'),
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
            if (u0.game != null) Icon(Icons.sports_esports_rounded, size: u(18), color: kOrange),
            const Spacer(),
            if (_locked.contains(u0.badge))
              Icon(Icons.lock_outline_rounded, key: ValueKey('hsv2Lock_${u0.badge}'), size: u(18), color: kGrey),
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
