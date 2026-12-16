/// 초등 사회 단원 맵(트리): 호롱이 개념 대화 → 연습 1~4(각 8문항) → 단원 끝 인터랙션
/// (+ 마을 계획 판이 있는 단원은 「도전 · 우리 고장 배치하기」).
///
/// 초등 과학 단원 화면과 같은 흐름이다. 칸은 잠그지 않고(아이가 원하는 곳부터 시작 가능),
/// 끝낸 칸에는 ✓와 점수·별을 보여 준다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_soc_plan_store.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_soc_town_plans.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialogs.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_progress.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_soc_town_planner_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_dialog_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_practice_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';
import 'package:morpheusmath/features/social/elementary/presentation/interactions/elem_soc_interaction_screen.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';

/// 진도 저장소. 시험에서는 덮어쓸 수 있다.
final elemSocialProgressProvider = Provider<ElemSocialProgressStore>((ref) => ElemSocialProgressStore());

class ElemSocialUnitMapScreen extends ConsumerStatefulWidget {
  const ElemSocialUnitMapScreen({super.key, required this.unit});

  final ElemSocialUnit unit;

  @override
  ConsumerState<ElemSocialUnitMapScreen> createState() => _ElemSocialUnitMapScreenState();
}

class _ElemSocialUnitMapScreenState extends ConsumerState<ElemSocialUnitMapScreen> {
  ElemSocialUnitProgress _p = const ElemSocialUnitProgress();

  /// 「우리 고장 배치하기」 같은 마을 계획 도전 최고 등급(없으면 null).
  String? _planBest;

  ElemSocialProgressStore get _store => ref.read(elemSocialProgressProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final p = await _store.load(widget.unit);
    final plan = kElemSocTownPlans.containsKey(widget.unit.id)
        ? await ref.read(elemSocPlanStoreProvider).best(widget.unit.id)
        : null;
    if (mounted) {
      setState(() {
        _p = p;
        _planBest = plan;
      });
    }
  }

  Future<void> _open(Widget Function(BuildContext) builder) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final nodes = <Widget>[
      _node(
        key: 'elem-soc-node-concept',
        icon: '🦉',
        title: '호롱이와 개념 대화',
        sub: '짧게 묻고 답하며 개념 알아보기',
        done: _p.conceptDone,
        status: _p.conceptDone ? '다 봤어요' : null,
        onTap: () => _open((ctx) => ElemSocialDialogScreen(
              unit: u,
              onFinished: (exit) async {
                await _store.markConcept(u);
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                if (!mounted) return;
                switch (exit) {
                  case ElemSocDialogExit.done:
                    break;
                  case ElemSocDialogExit.practice:
                    unawaited(_open((_) => ElemSocialPracticeScreen(
                          unit: u,
                          setIndex: 0,
                          onFinished: (c) => unawaited(_store.saveSet(u, 1, c)),
                        )));
                  case ElemSocDialogExit.interaction:
                    unawaited(_open((_) => ElemSocialInteractionScreen(
                          unit: u,
                          onFinished: (stars) => unawaited(_store.saveAct(u, stars)),
                        )));
                }
              },
            )),
      ),
      for (var s = 0; s < 4; s++)
        _node(
          key: 'elem-soc-node-set${s + 1}',
          icon: '✏️',
          title: '연습 ${s + 1}',
          sub: 'O/X 4 · 객관식 4',
          done: _p.setBest[s] >= 6,
          status: _p.setBest[s] > 0 ? '최고 ${_p.setBest[s]}/8' : null,
          onTap: () => _open((ctx) => ElemSocialPracticeScreen(
                unit: u,
                setIndex: s,
                onFinished: (c) => unawaited(_store.saveSet(u, s + 1, c)),
              )),
        ),
      _node(
        key: 'elem-soc-node-act',
        icon: '🎯',
        title: '마무리 · ${elemSocInteractionKindName(u.interaction.kind)}',
        sub: u.interaction.title,
        done: _p.actStars > 0,
        status: _p.actStars > 0 ? '별 ${_p.actStars}개' : null,
        onTap: () => _open((ctx) => ElemSocialInteractionScreen(
              unit: u,
              onFinished: (stars) => unawaited(_store.saveAct(u, stars)),
            )),
      ),
      if (kElemSocTownPlans[u.id] case final plan?)
        _node(
          key: 'elem-soc-node-plan',
          icon: '🏘️',
          title: '도전 · ${plan.title}',
          sub: '건물을 놓고 주민 의견 듣기',
          done: _planBest != null,
          status: _planBest != null ? '최고 $_planBest등급' : null,
          onTap: () => _open((ctx) => ElemSocTownPlannerScreen(
                spec: plan,
                accent: u.accent,
                grade: u.grade,
                onFinished: (grade, _) async {
                  await ref.read(elemSocPlanStoreProvider).save(u.id, grade.letter);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
              )),
        ),
      // 학습지(Word · PDF) 만들기 — 진도에는 세지 않는다 (2026-12-04)
      _node(
        key: 'elem-soc-node-worksheet',
        icon: '🖨️',
        title: '학습지 만들기',
        sub: '개념 정리 · 문제를 PDF로 뽑기',
        done: false,
        onTap: () => openWorksheetExport(context, ref, adapterId: WorksheetAdapterIds.elemSocial, unitId: u.id),
      ),
    ];
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(u.grade),
      title: '초${u.grade} 사회 ${u.number}단원',
      subtitle: u.title,
      accent: Color(u.accent),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: StudySplit(
          left: StudyTextPane.left(
            child: StudyScrollPane(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cover(u),
                  const SizedBox(height: 10),
                  ElemSocPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ElemSocBody('${u.emoji} ${u.title}', bold: true, size: 20),
                        const SizedBox(height: 4),
                        ElemSocBody(u.subtitle, size: 15, color: StudyColors.inkSoft),
                        const SizedBox(height: 8),
                        Text('진도 ${_p.doneSteps} / ${ElemSocialUnitProgress.totalSteps}',
                            key: const ValueKey('elem-soc-unit-progress'),
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ElemSocColors.inkOn(u.accent))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          right: StudyTextPane.right(
            child: StudyScrollPane(
              child: Column(
                key: const ValueKey('elem-soc-unit-tree'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < nodes.length; i++) ...[
                    nodes[i],
                    if (i < nodes.length - 1)
                      Center(child: Container(width: 4, height: 14, color: ElemSocColors.fill(u.accent))),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 단원 표지: 호롱이 대화 원고에 실제 WebP가 있으면 그 첫 그림, 없으면 기존 슬롯/차분한 안내 카드.
  Widget _cover(ElemSocialUnit u) {
    final asset = elemSocialCoverAsset(u.id);
    final fallback = ElemSocPicture(
      art: ElemSocArt(slotId: '${u.id}-cover', scene: u.steps.first.art.scene),
      showStickers: false,
    );
    if (asset == null) return fallback;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        key: const ValueKey('elem-soc-unit-cover-webp'),
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(asset, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
      ),
    );
  }

  Widget _node({
    required String key,
    required String icon,
    required String title,
    required String sub,
    required bool done,
    required VoidCallback onTap,
    String? status,
  }) {
    final u = widget.unit;
    return Material(
      color: done ? ElemSocColors.goodBg : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: ValueKey(key),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: done ? ElemSocColors.goodInk : StudyColors.line, width: 1.5),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: StudyColors.ink)),
                    Text(sub, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: StudyColors.inkSoft)),
                  ],
                ),
              ),
              if (status != null)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(status,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: done ? ElemSocColors.goodInk : ElemSocColors.inkOn(u.accent))),
                ),
              if (done) const Icon(Icons.check_circle_rounded, color: ElemSocColors.goodInk),
            ],
          ),
        ),
      ),
    );
  }
}
