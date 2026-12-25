import 'dart:async';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart' show showLearningPassConfirmation;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/star_shortage_sheet.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_lock.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_manuscript_files.dart';
import 'package:morpheusmath/features/nonfiction/presentation/nonfiction_manuscript_save.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_progress.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/social/presentation/widgets/study_lock_dialog.dart';

class NonfictionTrainingScreen extends ConsumerStatefulWidget {
  const NonfictionTrainingScreen({super.key});

  @override
  ConsumerState<NonfictionTrainingScreen> createState() =>
      _NonfictionTrainingScreenState();
}

class _NonfictionTrainingScreenState
    extends ConsumerState<NonfictionTrainingScreen> {
  var _tradition = NonfictionTradition.western;
  var _era = NonfictionEra.ancient;

  LessonMasteryStore get _store => ref.read(lessonMasteryStoreProvider);

  bool get _passOwned => _store.nonfictionOwned;

  Future<void> _buyPass() async {
    if (_passOwned) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(NonfictionLabels.treePassUsing)),
      );
      return;
    }
    const cost = StarEconomy.nonfictionTreePassRedCost;
    final red = ref.read(gamificationRepositoryProvider).redStars;
    final ok = await showLearningPassConfirmation(
      context,
      title: NonfictionLabels.treePass,
      details: '${NonfictionLabels.treePassOffer(cost)}\n'
          '지금 가진 만능별: $red개',
      confirmLabel: '열기',
      paper: SocialStudyChrome.paperCard,
      ink: SocialStudyChrome.ink,
      accent: SocialStudyChrome.seal,
      line: SocialStudyChrome.line,
    );
    if (ok != true || !mounted) return;
    // await 뒤에 화면이 닫혀도 업로드되도록 동기화 서비스를 먼저 잡는다.
    final sync = _cloudSyncOrNull();
    if (ref.read(gamificationRepositoryProvider).redStars < cost) {
      final filled = await showStarShortageSheet(
        context: context,
        ref: ref,
        kind: StarKind.red,
        needed: cost,
      );
      if (!filled || !mounted) return;
    }
    final store = ref.read(lessonMasteryStoreProvider);
    final wallet = ref.read(gamificationRepositoryProvider);
    final bought = await store.purchaseNonfictionTree(wallet);
    // 비문학 학습 자유이용권을 계정(Firestore)에 올린다. 실패해도 기기에 남고 다음 동기화 때 올린다.
    if (bought) sync?.pushTreePasses().ignore();
    ref.invalidate(gamificationRepositoryProvider);
    ref.invalidate(lessonMasteryStoreProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          bought
              ? NonfictionLabels.treePassOpened
              : '만능별이 모자랍니다. $cost개가 필요해요.',
        ),
      ),
    );
    setState(() {});
  }

  CloudSyncService? _cloudSyncOrNull() {
    try {
      return ref.read(cloudSyncServiceProvider);
    } catch (_) {
      return null;
    }
  }

  void _openQuiz(NonfictionUnit unit, {String? layer}) {
    final suffix = layer == null ? '' : '?layer=$layer';
    context.push('${AppRoutes.nonfictionQuiz}/${unit.id}$suffix');
  }

  Future<void> _openFiles(NonfictionUnit unit) async {
    await _openOrLock(
      unit: unit,
      target: NonfictionLockTarget.unit,
      open: () async {
        if (!nonfictionCanTakeManuscript(_store, unit)) {
          final buy = await StudyLockDialog.show(
            context,
            title: '파일 받기',
            message: '3단원부터의 원고는 학습 자유이용권이 있으면 받을 수 있어요.',
            confirmLabel: '닫기',
            actionLabel: '별로 열기',
          );
          if (buy == true && mounted) await _buyPass();
          return;
        }
        if (!mounted) return;
        await showNonfictionManuscriptDialog(context, ref, unit: unit);
      },
    );
  }

  Future<void> _openOrLock({
    required NonfictionUnit unit,
    required NonfictionLockTarget target,
    required FutureOr<void> Function() open,
  }) async {
    final notice = NonfictionLock.notice(
      store: _store,
      unit: unit,
      target: target,
      redStars: ref.read(gamificationRepositoryProvider).redStars,
    );
    if (notice == null) {
      await open();
      return;
    }
    final buy = await StudyLockDialog.show(
      context,
      key: const ValueKey('nonfiction-lock-dialog'),
      title: '해금 조건',
      message: notice.message,
      confirmLabel: '닫기',
      actionLabel: notice.canOpenWithPass ? '별로 열기' : null,
    );
    if (buy == true && mounted) await _buyPass();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(lessonMasteryStoreProvider);
    final availableEras = [
      for (final era in NonfictionEra.values)
        if (NonfictionCatalog.unitsIn(era, tradition: _tradition).isNotEmpty)
          era,
    ];
    final units = NonfictionCatalog.unitsIn(_era, tradition: _tradition);
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _era.backdropAsset,
            key: ValueKey('nonfiction-map-backdrop-${_era.name}'),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x88000000),
                  Color(0x22000000),
                  Color(0x66000000),
                ],
                stops: [0, 0.45, 1],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 8, 4),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final title = const Text(
                        NonfictionLabels.highSchoolTraining,
                        key: ValueKey('nonfiction-training-title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      );
                      final back = IconButton(
                        key: const ValueKey('nonfiction-training-back'),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.classroomKorean);
                          }
                        },
                        icon: const Icon(Icons.arrow_back),
                        color: Colors.white,
                      );
                      final actions = <Widget>[
                        TextButton(
                          key: const ValueKey('nonfiction-high-fields'),
                          onPressed: () =>
                              context.push(AppRoutes.nonfictionTraining),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('분야별 장문'),
                        ),
                        TextButton(
                          key: const ValueKey('nonfiction-wrong-note'),
                          onPressed: () =>
                              context.push(AppRoutes.nonfictionWrongNote),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text('오답노트'),
                        ),
                        TextButton(
                          key: const ValueKey('nonfiction-tree-pass'),
                          onPressed: _buyPass,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFFFF1C4),
                            visualDensity: VisualDensity.compact,
                          ),
                          child: Text(_passOwned ? '이용권 이용 중' : '학습 자유이용권'),
                        ),
                        const WalletStarAppBarAction(),
                      ];
                      final actionRow = SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: actions,
                        ),
                      );
                      if (box.maxWidth < 560) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                back,
                                Expanded(child: title),
                              ],
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: actionRow,
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          back,
                          Expanded(child: title),
                          Flexible(child: actionRow),
                        ],
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final tradition in NonfictionTradition.values) ...[
                          if (tradition != NonfictionTradition.values.first)
                            const SizedBox(width: 8),
                          _EraChip(
                            key: ValueKey(
                              'nonfiction-tradition-chip-${tradition.name}',
                            ),
                            label: tradition.labelKo,
                            selected: tradition == _tradition,
                            onTap: () {
                              final eras = [
                                for (final era in NonfictionEra.values)
                                  if (NonfictionCatalog.unitsIn(
                                    era,
                                    tradition: tradition,
                                  ).isNotEmpty)
                                    era,
                              ];
                              setState(() {
                                _tradition = tradition;
                                if (!eras.contains(_era) && eras.isNotEmpty) {
                                  _era = eras.first;
                                }
                              });
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final era in availableEras) ...[
                          if (era != availableEras.first)
                            const SizedBox(width: 8),
                          _EraChip(
                            key: ValueKey(
                              _tradition == NonfictionTradition.western
                                  ? 'nonfiction-era-chip-${era.name}'
                                  : 'nonfiction-era-chip-${_tradition.name}-${era.name}',
                            ),
                            label: era.labelKo,
                            selected: era == _era,
                            onTap: () => setState(() => _era = era),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: units.length,
                    separatorBuilder: (context, _) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final unit = units[index];
                      return _UnitCard(
                        unit: unit,
                        store: _store,
                        onLockedUnit: () => _openOrLock(
                          unit: unit,
                          target: NonfictionLockTarget.unit,
                          open: () {},
                        ),
                        onNotes: () => _openOrLock(
                          unit: unit,
                          target: NonfictionLockTarget.notes,
                          open: () => context.push(
                            '${AppRoutes.nonfictionNotes}/${unit.id}',
                          ),
                        ),
                        onCheck: () => _openOrLock(
                          unit: unit,
                          target: NonfictionLockTarget.check,
                          open: () => _openQuiz(unit, layer: 'check'),
                        ),
                        onPassage: () => _openOrLock(
                          unit: unit,
                          target: NonfictionLockTarget.passage,
                          open: () => _openQuiz(
                            unit,
                            layer: unit.kind == NonfictionUnitKind.overview
                                ? 'overview'
                                : 'passage',
                          ),
                        ),
                        onFiles: nonfictionHasManuscript(unit.id)
                            ? () => _openFiles(unit)
                            : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EraChip extends StatelessWidget {
  const _EraChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SocialStudyChrome.seal : const Color(0xCCF6F1E7),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? const Color(0xFFFFD54F)
                  : SocialStudyChrome.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : SocialStudyChrome.ink,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({
    required this.unit,
    required this.store,
    required this.onLockedUnit,
    required this.onNotes,
    required this.onCheck,
    required this.onPassage,
    this.onFiles,
  });

  final NonfictionUnit unit;
  final LessonMasteryStore store;
  final VoidCallback onLockedUnit;
  final VoidCallback onNotes;
  final VoidCallback onCheck;
  final VoidCallback onPassage;
  final VoidCallback? onFiles;

  @override
  Widget build(BuildContext context) {
    final unlocked = NonfictionProgress.unitUnlocked(store, unit);
    final notes = NonfictionProgress.notesOpen(store, unit);
    final check = NonfictionProgress.checkOpen(store, unit);
    final passage =
        NonfictionProgress.passageOpen(store, unit) ||
        (unit.kind == NonfictionUnitKind.overview && unlocked);
    final conceptStars = NonfictionProgress.stars(
      store,
      unit,
      LessonStage.concept,
    );
    final practiceStars = NonfictionProgress.stars(
      store,
      unit,
      LessonStage.practice,
    );
    final examStars = NonfictionProgress.stars(store, unit, LessonStage.exam);
    return DecoratedBox(
      key: ValueKey('nonfiction-unit-node-${unit.id}'),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: ValueKey('nonfiction-unit-lock-${unit.id}'),
              onTap: unlocked ? null : onLockedUnit,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      unit.displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  if (!unlocked)
                    const Icon(
                      Icons.lock_outline,
                      size: 18,
                      color: SocialStudyChrome.inkSoft,
                    ),
                ],
              ),
            ),
            if (unit.overviewMeta.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                unit.overviewMeta,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontSize: 12,
                ),
              ),
            ],
            if (conceptStars != null ||
                practiceStars != null ||
                examStars != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  if (conceptStars != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '개념',
                          style: TextStyle(
                            color: SocialStudyChrome.inkSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AchievementStarRow(stars: conceptStars),
                      ],
                    ),
                  if (practiceStars != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '확인',
                          style: TextStyle(
                            color: SocialStudyChrome.inkSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AchievementStarRow(stars: practiceStars),
                      ],
                    ),
                  if (examStars != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          unit.kind == NonfictionUnitKind.overview
                              ? '총괄'
                              : '실전',
                          style: const TextStyle(
                            color: SocialStudyChrome.inkSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AchievementStarRow(stars: examStars),
                      ],
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            _ActionRow(
              children: [
                if (unit.hasNotes)
                  _LaunchButton(
                    key: ValueKey('nonfiction-launch-notes-${unit.id}'),
                    label: '개념 정리',
                    enabled: notes,
                    onPressed: onNotes,
                  ),
                if (unit.checkQuestions.isNotEmpty &&
                    unit.kind != NonfictionUnitKind.overview)
                  _LaunchButton(
                    key: ValueKey('nonfiction-launch-check-${unit.id}'),
                    label: '확인 문제',
                    enabled: check,
                    onPressed: onCheck,
                  ),
                if (unit.kind == NonfictionUnitKind.overview)
                  _LaunchButton(
                    key: ValueKey('nonfiction-launch-overview-${unit.id}'),
                    label: '총괄 문제',
                    enabled: passage,
                    onPressed: onPassage,
                  )
                else if (unit.passageQuestions.isNotEmpty)
                  _LaunchButton(
                    key: ValueKey('nonfiction-launch-passage-${unit.id}'),
                    label: '비문학 실전',
                    enabled: passage,
                    onPressed: onPassage,
                  ),
                if (onFiles != null)
                  _LaunchButton(
                    key: ValueKey('nonfiction-documents-${unit.id}'),
                    label: '문서로 받기',
                    icon: Icons.download_outlined,
                    enabled: unlocked,
                    outlined: true,
                    onPressed: onFiles!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, runSpacing: 8, children: children);
  }
}

class _LaunchButton extends StatelessWidget {
  const _LaunchButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
    this.outlined = false,
    this.icon,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;
  final bool outlined;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = outlined
        ? OutlinedButton.styleFrom(
            foregroundColor: enabled
                ? SocialStudyChrome.ink
                : SocialStudyChrome.inkSoft,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            minimumSize: const Size(0, 38),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )
        : FilledButton.styleFrom(
            backgroundColor: enabled
                ? SocialStudyChrome.seal
                : SocialStudyChrome.paperDeep,
            foregroundColor: enabled ? Colors.white : SocialStudyChrome.inkSoft,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            minimumSize: const Size(0, 38),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 5)],
        Text(
          label,
          maxLines: 1,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ],
    );
    if (outlined) {
      return OutlinedButton(onPressed: onPressed, style: style, child: child);
    }
    return FilledButton(onPressed: onPressed, style: style, child: child);
  }
}
