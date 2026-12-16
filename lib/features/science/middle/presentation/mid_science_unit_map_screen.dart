/// 단원 지도: 개념 대화 → 연습 1 → 인터랙션(단원 중간) → 연습 2.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/middle/data/mid_science_progress.dart';
import 'package:morpheusmath/features/science/middle/domain/mid_science_models.dart';
import 'package:morpheusmath/features/science/middle/presentation/games/mid_sci_game_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_dialog_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_flow.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_practice_screen.dart';
import 'package:morpheusmath/features/science/middle/presentation/mid_science_widgets.dart';

class MidSciUnitMapScreen extends ConsumerStatefulWidget {
  const MidSciUnitMapScreen({super.key, required this.unit, this.textScaleModel});

  final MidSciUnit unit;
  final StudyTextScaleModel? textScaleModel;

  @override
  ConsumerState<MidSciUnitMapScreen> createState() => _MidSciUnitMapScreenState();
}

class _MidSciUnitMapScreenState extends ConsumerState<MidSciUnitMapScreen> {
  MidSciUnitProgress _p = const MidSciUnitProgress();
  StudyTextScaleModel? _own;

  StudyTextScaleModel get _model => widget.textScaleModel ?? (_own ??= StudyTextScaleModel());
  MidSciUnit get u => widget.unit;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final p = await ref.read(midSciProgressProvider).load(u);
    if (mounted) setState(() => _p = p);
  }

  Future<void> _push(Widget w) => Navigator.of(context).push<Object?>(MaterialPageRoute(builder: (_) => w));

  Future<void> _openConcept() async {
    MidSciDialogExit? exit;
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (ctx) => MidSciDialogScreen(
        unit: u,
        textScaleModel: widget.textScaleModel,
        onFinished: (e) {
          exit = e;
          Navigator.of(ctx).pop();
        },
      ),
    ));
    if (!mounted) return;
    final reward = await midSciCheckUnitReward(ref, u);
    if (!mounted) return;
    if (reward != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('단원 완료! $reward')));
    }
    switch (exit) {
      case MidSciDialogExit.practice:
        await _push(MidSciPracticeScreen(unit: u, setIndex: 0, textScaleModel: widget.textScaleModel));
      case MidSciDialogExit.game:
        await _push(MidSciGameScreen(unit: u, textScaleModel: widget.textScaleModel));
      case MidSciDialogExit.done:
      case null:
        break;
    }
    await _reload();
  }

  Future<void> _open(int node) async {
    switch (node) {
      case 0:
        return _openConcept();
      case 1:
        await _push(MidSciPracticeScreen(unit: u, setIndex: 0, textScaleModel: widget.textScaleModel));
      case 2:
        await _push(MidSciGameScreen(unit: u, textScaleModel: widget.textScaleModel));
      case 3:
        await _push(MidSciPracticeScreen(unit: u, setIndex: 1, textScaleModel: widget.textScaleModel));
    }
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final nodes = [
      ('개념 대화', '호롱이와 장면 → 원리 · ${u.steps.length}스텝', Icons.forum_rounded, _p.conceptDone, null),
      ('연습 1 · ${u.sets[0].title}', '5지선다 ${u.sets[0].problems.length}문항 · 최고 ${_p.setBest[0]}', Icons.edit_note_rounded, _p.setCleared(0), null),
      ('인터랙션 · ${u.game.kindLabel}', u.game.title, Icons.sports_esports_rounded, _p.gameStars > 0, _p.gameStars),
      ('연습 2 · ${u.sets[1].title}', '내신 기출형 ${u.sets[1].problems.length}문항 · 최고 ${_p.setBest[1]}', Icons.emoji_events_rounded, _p.setCleared(1), null),
    ];
    return StudyScope(
      layout: StudyTemplateLayout.forGrade(u.schoolGrade),
      model: _model,
      child: Scaffold(
        backgroundColor: StudyColors.paper,
        body: SafeArea(
          child: Column(
            children: [
              MidSciTopBar(title: '중${u.grade} 과학 · ${u.title}', badge: u.code, accent: u.accent, progress: '${_p.doneSteps} / ${MidSciUnitProgress.totalSteps}'),
              Expanded(
                child: LayoutBuilder(builder: (context, c) {
                  final wide = c.maxWidth >= 640;
                  final cover = StudyTextPane.left(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AspectRatio(aspectRatio: 16 / 9, child: MidSciArt(path: u.cover, accent: u.accent)),
                          const SizedBox(height: 8),
                          Text(u.summary, style: const TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.4)),
                          if (_p.complete) ...[
                            const SizedBox(height: 6),
                            const Text('🏅 단원 완료', key: ValueKey('mid-sci-unit-complete'), style: TextStyle(color: MidSciColors.good, fontSize: 16, fontWeight: FontWeight.w900)),
                          ],
                        ],
                      ),
                    ),
                  );
                  final list = StudyTextPane.right(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
                      child: Column(children: [
                        for (var k = 0; k < nodes.length; k++) ...[
                          if (k > 0) const SizedBox(height: 8),
                          _NodeTile(
                            key: ValueKey('mid-sci-node-$k'),
                            index: k,
                            title: nodes[k].$1,
                            detail: nodes[k].$2,
                            icon: nodes[k].$3,
                            done: nodes[k].$4,
                            stars: nodes[k].$5,
                            accent: u.accent,
                            onTap: () => _open(k),
                          ),
                        ],
                      ]),
                    ),
                  );
                  if (wide) {
                    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(flex: 42, child: SingleChildScrollView(child: cover)),
                      Expanded(flex: 58, child: SingleChildScrollView(child: list)),
                    ]);
                  }
                  return SingleChildScrollView(child: Column(children: [cover, list]));
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NodeTile extends StatelessWidget {
  const _NodeTile({
    super.key,
    required this.index,
    required this.title,
    required this.detail,
    required this.icon,
    required this.done,
    required this.stars,
    required this.accent,
    required this.onTap,
  });

  final int index;
  final String title;
  final String detail;
  final IconData icon;
  final bool done;
  final int? stars;
  final int accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = MidSciColors.fill(accent);
    return Semantics(
      button: true,
      label: '${index + 1}단계 $title${done ? ', 완료' : ''}',
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: done ? MidSciColors.good : MidSciColors.soft(accent), width: 1.5),
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: done ? MidSciColors.good : fill,
                child: Icon(done ? Icons.check_rounded : icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(color: StudyColors.ink, fontSize: 16, fontWeight: FontWeight.w900)),
                  Text(detail, style: const TextStyle(color: StudyColors.inkSoft, fontSize: 13, fontWeight: FontWeight.w700)),
                ]),
              ),
              if (stars != null && stars! > 0) MidSciStars(stars: stars!, size: 18),
              const Icon(Icons.chevron_right_rounded, color: StudyColors.inkSoft),
            ]),
          ),
        ),
      ),
    );
  }
}
