import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/core/widgets/star_recharge_entry_button.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:morpheusmath/features/social/domain/social_ox_bank.dart';
import 'package:morpheusmath/features/social/presentation/social_ox_check_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_glossary_dialog.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/social/presentation/social_topic_notes.dart';

/// 단원 개념 정리. 핵심이 있는 단원은 주제마다 왼쪽 핵심 · 오른쪽 설명으로 넘긴다.
class SocialIntegratedNotesScreen extends StatefulWidget {
  const SocialIntegratedNotesScreen({
    super.key,
    required this.unitId,
    this.openDialogue = false,
    this.openOx = false,
  });

  final String unitId;
  final bool openDialogue;
  final bool openOx;

  @override
  State<SocialIntegratedNotesScreen> createState() =>
      _SocialIntegratedNotesScreenState();
}

class _SocialIntegratedNotesScreenState
    extends State<SocialIntegratedNotesScreen> {
  var _ready = false;
  var _blocked = false;
  int? _entryCost;
  var _fontScale = socialNotesFontScaleDefault;

  void _setFontScale(double next) {
    final clamped = next.clamp(
      socialNotesFontScaleMin,
      socialNotesFontScaleMax,
    );
    if ((clamped - _fontScale).abs() < 0.001) return;
    setState(() => _fontScale = clamped);
  }

  String get unitId => widget.unitId;

  @override
  void initState() {
    super.initState();
    final unit = socialIntegratedById(unitId);
    if (unit == null || unit.number <= StarEconomy.freeLessonChapterCount) {
      _ready = true;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _charge());
  }

  Future<void> _charge() async {
    final container = lessonContainerOf(context);
    if (!mounted) return;
    if (container == null) {
      setState(() => _ready = true);
      return;
    }
    final store = container.read(lessonMasteryStoreProvider);
    final wallet = container.read(gamificationRepositoryProvider);
    final plan = lessonEntryPlan(
      store: store,
      track: socialTrackOf(unitId),
      levelId: unitId,
      stage: LessonStage.concept,
    );
    if (plan.cost <= 0) {
      setState(() => _ready = true);
      return;
    }
    if (wallet.blueStars < plan.cost) {
      setState(() {
        _ready = true;
        _blocked = true;
      });
      return;
    }
    final ok = await chargeLessonEntry(
      store: store,
      wallet: wallet,
      track: socialTrackOf(unitId),
      levelId: unitId,
      stage: LessonStage.concept,
      category: socialLedgerCategoryOf(unitId),
      labelKo: isHistoryWorldUnitId(unitId) ? '세계사 개념 정리' : '사회 개념 정리',
    );
    if (ok) container.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    setState(() {
      _ready = true;
      _blocked = !ok;
      if (ok) _entryCost = plan.cost;
    });
  }

  LessonMasteryStore? get _storeOrNull {
    final container = lessonContainerOf(context);
    if (container == null) return null;
    try {
      return container.read(lessonMasteryStoreProvider);
    } on Object {
      return null;
    }
  }

  int? _conceptStars(String id) {
    return _storeOrNull?.bestStars(socialTrackOf(id), id, LessonStage.concept);
  }

  bool _practiceOpen(SocialIntegratedUnit unit) {
    if (unit.practiceQuestions.isEmpty) return false;
    final store = _storeOrNull;
    if (store == null) return false;
    if (socialTreeOwned(store, unit.id)) return true;
    return LessonStarPolicy.canEnterPractice(
      store.bestStars(socialTrackOf(unit.id), unit.id, LessonStage.concept) ??
          0,
    );
  }

  /// tool/sync_concepts.dart 가 만든 대화형 원고가 있으면 호롱 대화 화면을 띄운다(정리노트는 그대로 남는다).
  void _openDialogue(BuildContext context, SocialIntegratedUnit unit) {
    final plan = socialConceptPlan(unit.id);
    if (plan == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SocialConceptDialogueScreen(
          title: '${unit.title} · 대화로 익히기',
          plan: plan,
          onFinish: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  String get _returnLocation => widget.openDialogue
      ? AppRoutes.socialIntegratedNew
      : socialRouteBaseOf(unitId);

  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_returnLocation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unit = socialIntegratedById(unitId);
    if (widget.openDialogue && _ready && !_blocked) {
      final plan = unit == null ? null : socialConceptPlan(unit.id);
      return PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(_returnLocation);
        },
        child:
            widget.openOx &&
                unit != null &&
                socialOxAssetsByUnit.containsKey(unit.id)
            ? SocialOxCheckScreen(
                unitId: unit.id,
                unitTitle: unit.title,
                onBack: () => _leave(context),
              )
            : plan == null || unit == null
            ? Scaffold(
                appBar: AppBar(
                  leading: BackButton(onPressed: () => _leave(context)),
                  title: const Text('새 사회교실'),
                ),
                body: const Center(child: Text('이 단원의 대화 수업은 아직 준비 중이에요.')),
              )
            : SocialConceptDialogueScreen(
                title: '${unit.title} · 대화로 익히기',
                plan: plan,
                finishLabel: '단원 선택으로',
                onFinish: () => _leave(context),
              ),
      );
    }
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(_returnLocation);
      },
      child: Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _NotesHeader(
                  unit: unit,
                  stars: unit == null ? null : _conceptStars(unit.id),
                  onLeave: () => _leave(context),
                  world: isHistoryWorldUnitId(unitId),
                  fontScale: _fontScale,
                  onFontScale: _setFontScale,
                ),
                const SizedBox(height: 8),
                if (_ready && !_blocked && _entryCost != null) ...[
                  SocialLessonChargeNotice(cost: _entryCost!),
                  const SizedBox(height: 8),
                ],
                if (_ready &&
                    !_blocked &&
                    unit != null &&
                    socialConceptPlan(unit.id) != null) ...[
                  SizedBox(
                    height: 44,
                    child: FilledButton.tonalIcon(
                      key: ValueKey('social-dialogue-${unit.id}'),
                      onPressed: () => _openDialogue(context, unit),
                      icon: const Icon(Icons.forum_outlined),
                      label: const Text('호롱이와 대화로 개념 익히기'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: SocialStudyChrome.paperCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: SocialStudyChrome.line),
                    ),
                    child: !_ready || _blocked
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _blocked
                                        ? '하늘 별 ${StarEconomy.blueConceptEntryCost}개가 필요해요.\n만능별로 바꾸거나 충전한 뒤 다시 들어와 주세요.'
                                        : '하늘 별을 확인하고 있어요.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: SocialStudyChrome.ink,
                                      fontWeight: FontWeight.w800,
                                      height: 1.45,
                                    ),
                                  ),
                                  if (_blocked) ...[
                                    const SizedBox(height: 14),
                                    StarRechargeEntryButton(
                                      kind: StarKind.blue,
                                      needed: StarEconomy.blueConceptEntryCost,
                                      color: SocialStudyChrome.seal,
                                      onResolved: () async {
                                        if (!mounted) return;
                                        setState(() {
                                          _blocked = false;
                                          _ready = false;
                                        });
                                        await _charge();
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        : unit == null || !unit.hasNotes
                        ? const Center(
                            child: Text(
                              '이 단원의 개념 정리를 넣고 있어요.',
                              style: TextStyle(
                                color: SocialStudyChrome.inkSoft,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        : unit.usesDualNotes
                        ? SocialTopicNotes(
                            fontScale: _fontScale,
                            unit: unit,
                            practiceOpen: _practiceOpen(unit),
                            onConcept: unit.conceptQuestions.isEmpty
                                ? null
                                : () {
                                    context.push(
                                      '${socialRouteBaseOf(unit.id)}/quiz?unit=${unit.id}&layer=concept',
                                    );
                                  },
                            onPractice: () {
                              context.push(
                                '${socialRouteBaseOf(unit.id)}/quiz?unit=${unit.id}&layer=practice',
                              );
                            },
                          )
                        : MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                              textScaler: TextScaler.linear(
                                MediaQuery.textScalerOf(context).scale(1) *
                                    _fontScale,
                              ),
                            ),
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                18,
                                18,
                                28,
                              ),
                              children: [
                                Text(
                                  unit.areaTitle,
                                  style: const TextStyle(
                                    color: SocialStudyChrome.seal,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (_conceptStars(unit.id) != null) ...[
                                  AchievementStarRow(
                                    stars: _conceptStars(unit.id)!,
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                Text(
                                  unit.title,
                                  style: const TextStyle(
                                    color: SocialStudyChrome.ink,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  unit.subtitle,
                                  style: const TextStyle(
                                    color: SocialStudyChrome.inkSoft,
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                  ),
                                ),
                                if (unit.overview.trim().isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    unit.overview,
                                    style: const TextStyle(
                                      color: SocialStudyChrome.ink,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                                for (final section in unit.sections) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    section.title,
                                    style: const TextStyle(
                                      color: SocialStudyChrome.seal,
                                      fontWeight: FontWeight.w900,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    section.body,
                                    style: const TextStyle(
                                      color: SocialStudyChrome.ink,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                                if (unit.thinkingSteps.isNotEmpty) ...[
                                  const SizedBox(height: 18),
                                  const Text(
                                    '판단 순서',
                                    style: TextStyle(
                                      color: SocialStudyChrome.seal,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  for (
                                    var i = 0;
                                    i < unit.thinkingSteps.length;
                                    i++
                                  )
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        '${i + 1}. ${unit.thinkingSteps[i]}',
                                        style: const TextStyle(
                                          color: SocialStudyChrome.ink,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                ],
                                if (unit.oneLineSummary.trim().isNotEmpty) ...[
                                  const SizedBox(height: 18),
                                  const Text(
                                    '한 줄 정리',
                                    style: TextStyle(
                                      color: SocialStudyChrome.seal,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    unit.oneLineSummary,
                                    style: const TextStyle(
                                      color: SocialStudyChrome.ink,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                                if (unit.examTrap.trim().isNotEmpty) ...[
                                  const SizedBox(height: 18),
                                  const Text(
                                    '시험 함정',
                                    style: TextStyle(
                                      color: SocialStudyChrome.justice,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    unit.examTrap,
                                    style: const TextStyle(
                                      color: SocialStudyChrome.ink,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                                if (unit.conceptQuestions.isNotEmpty) ...[
                                  const SizedBox(height: 22),
                                  FilledButton(
                                    key: const ValueKey('social-notes-concept'),
                                    onPressed: () {
                                      context.push(
                                        '${socialRouteBaseOf(unit.id)}/quiz?unit=${unit.id}&layer=concept',
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: SocialStudyChrome.seal,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                    ),
                                    child: const Text(
                                      '개념문제',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (_practiceOpen(unit)) ...[
                                    const SizedBox(height: 8),
                                    FilledButton(
                                      key: const ValueKey(
                                        'social-notes-practice',
                                      ),
                                      onPressed: () {
                                        context.push(
                                          '${socialRouteBaseOf(unit.id)}/quiz?unit=${unit.id}&layer=practice',
                                        );
                                      },
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            SocialStudyChrome.peace,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                      ),
                                      child: const Text(
                                        '연습문제',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotesHeader extends StatelessWidget {
  const _NotesHeader({
    required this.unit,
    required this.stars,
    required this.onLeave,
    this.fontScale = socialNotesFontScaleDefault,
    this.onFontScale,
    this.world = false,
  });

  /// 개념 정리 글자 배율과 변경 콜백. 콜백이 없거나 노트가 없으면 버튼을 숨긴다.
  final double fontScale;
  final ValueChanged<double>? onFontScale;

  /// 중등 세계사(HST3-) 단원이면 제목 문구가 역사학습소로 바뀐다.
  final bool world;
  final SocialIntegratedUnit? unit;
  final int? stars;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final current = unit;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final topicText = current != null && current.usesDualNotes
        ? '${current.title} · ${current.subtitle}'
        : '';
    final topicLine = topicText.isNotEmpty;
    final narrow = MediaQuery.sizeOf(context).width < 480;
    final back = IconButton(
      tooltip: '단원 맵',
      onPressed: onLeave,
      icon: const Icon(Icons.arrow_back_rounded),
      color: SocialStudyChrome.ink,
      visualDensity: VisualDensity.compact,
    );
    final heading = Text(
      current == null
          ? (world ? '역사학습소' : '사회학습소')
          : '${current.number}단원 · 개념 정리',
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: SocialStudyChrome.ink,
        fontWeight: FontWeight.w900,
        fontSize: wide ? 18 : 15,
      ),
    );
    final topic = Text(
      topicText,
      maxLines: wide ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: SocialStudyChrome.inkSoft,
        fontWeight: FontWeight.w700,
        fontSize: wide ? 15 : 13,
        height: 1.25,
      ),
    );
    final referenceButtons = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: SocialReferenceButtons(unit: current),
    );
    final change = onFontScale;
    final Widget? fontButtons =
        current == null || !current.hasNotes || change == null
        ? null
        : SocialFontSizeButtons(
            key: const ValueKey('social-notes-font-controls'),
            scale: fontScale,
            onDecrease: fontScale > socialNotesFontScaleMin + 0.001
                ? () => change(fontScale - socialNotesFontScaleStep)
                : null,
            onIncrease: fontScale < socialNotesFontScaleMax - 0.001
                ? () => change(fontScale + socialNotesFontScaleStep)
                : null,
          );
    if (narrow) {
      // 좁은 화면: 제목·버튼 줄과 주제 줄을 나눠 가로로 넘치지 않게 한다.
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              back,
              Expanded(child: heading),
              if (stars != null) ...[
                const SizedBox(width: 4),
                AchievementStarRow(stars: stars!),
              ],
              // 남는 폭은 제목이 아니라 참고 버튼 칸이 받아 글자 버튼이 맨 오른쪽에 붙는다.
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: referenceButtons,
                ),
              ),
              ?fontButtons,
            ],
          ),
          if (topicLine)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: topic,
            ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              back,
              Flexible(child: heading),
              if (topicLine) ...[
                const SizedBox(width: 10),
                Expanded(child: topic),
                if (stars != null) ...[
                  const SizedBox(width: 6),
                  AchievementStarRow(stars: stars!),
                ],
              ],
            ],
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.4,
          ),
          child: referenceButtons,
        ),
        ?fontButtons,
      ],
    );
  }
}
