import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart' show showLearningPassConfirmation;
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/widgets/pannable_map_viewport.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/korean/data/korean_expression_methods.dart';
import 'package:morpheusmath/features/korean/data/korean_nonfiction_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_album.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade12_chosung_vocab.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_album.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade_vocab_display_title.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_stars.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_study_record.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_unlock.dart';
import 'package:morpheusmath/features/korean/presentation/korean_expression_method_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_nonfiction_term_screen.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_album_screen.dart';
import 'package:morpheusmath/features/korean/presentation/grade12_vocab_study_screen.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/grade12_stepping_trail.dart';
import 'package:morpheusmath/features/korean/presentation/grade34_vocab_album_screen.dart';
import 'package:morpheusmath/features/korean/presentation/grade34_vocab_play_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_review_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_training_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_unit_screen.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 어휘훈련소에서 보여 줄 학년 범위. 진도·별·잠금 기록은 범위와 상관없이 같은 곳을 쓴다.
enum KoreanVocabularyScope {
  /// 3·4학년 어휘부터 고3까지 모두(예전 화면 그대로).
  all,

  /// 초등만: 1·2학년 어휘 + 3·4학년 어휘 + 초등 고학년. 「초등 국어학습소 → 초등 어휘」.
  elementary,

  /// 중·고등만: 중1~고3 + 문법적 표현 + 비문학 어휘. 국어학습실 「어휘훈련소」.
  secondary;

  static const queryKey = 'scope';

  static KoreanVocabularyScope parse(String? raw) => switch (raw) {
    'elementary' => KoreanVocabularyScope.elementary,
    'secondary' => KoreanVocabularyScope.secondary,
    _ => KoreanVocabularyScope.all,
  };

  /// 이 범위로 어휘훈련소를 여는 경로.
  String get location => this == KoreanVocabularyScope.all
      ? AppRoutes.koreanVocabulary
      : '${AppRoutes.koreanVocabulary}?$queryKey=$name';

  bool get showsElementary => this != KoreanVocabularyScope.secondary;
  bool get showsSecondary => this != KoreanVocabularyScope.elementary;

  bool includesBand(KoreanVocabularyTrainingBand band) =>
      band == KoreanVocabularyTrainingBand.elementary5to6
      ? showsElementary
      : showsSecondary;

  String get screenTitle => switch (this) {
    KoreanVocabularyScope.all => '국어 어휘훈련소',
    KoreanVocabularyScope.elementary => '초등 어휘훈련소',
    KoreanVocabularyScope.secondary => '중·고등 어휘훈련소',
  };
}

/// 국어 어휘훈련소. 학년과 초성 가지로 묶음을 연다.
class KoreanVocabularyTreeScreen extends StatefulWidget {
  const KoreanVocabularyTreeScreen({
    this.entries,
    this.initialBand = KoreanVocabularyTrainingBand.elementary5to6,
    this.initialGrade12 = false,
    this.initialGrade34 = false,
    this.scope = KoreanVocabularyScope.all,
    super.key,
  });

  final List<KoreanVocabularyTrainingEntry>? entries;
  final KoreanVocabularyTrainingBand initialBand;

  /// 보여 줄 학년 범위. 기본은 전체(기존 동작).
  final KoreanVocabularyScope scope;

  /// 처음부터 1·2학년 어휘 길을 연다.
  final bool initialGrade12;

  /// 처음부터 3·4학년 어휘 길을 연다(별관 「3·4학년 국어 길」에서 씀).
  final bool initialGrade34;

  @override
  State<KoreanVocabularyTreeScreen> createState() =>
      _KoreanVocabularyTreeScreenState();
}

class _KoreanVocabularyTreeScreenState
    extends State<KoreanVocabularyTreeScreen> {
  static const double _spacing = 156;
  static const double _nodeWidth = 128;
  static const double _start = 96;
  static const double _end = 140;
  // 노드(약 132px)가 물결 경로 위아래로 놓여도 잘리지 않는 최소 지도 높이.
  static const double _minMapHeight = 320;

  Map<KoreanVocabularyTrainingBand, List<KoreanVocabularyTreeUnit>>
  _unitsByBand = {};
  Map<KoreanVocabularyTrainingBand, List<KoreanVocabularyTreeAssessment>>
  _assessmentsByBand = {};
  late KoreanVocabularyTrainingBand _band;
  String _initial = 'ㄱ';
  var _expressions = false;
  var _nonfiction = false;
  var _grade12 = false;
  var _grade34 = false;
  String _fieldId = 'law';
  List<KoreanVocabularyTrainingEntry>? _loaded;
  Object? _loadError;
  var _loading = false;
  Map<String, int> _stars = {};
  Set<String> _directUnlocks = {};
  var _unlockAll = false;
  Set<String> _favoriteIds = {};
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _band = widget.initialBand;
    _grade12 = widget.initialGrade12;
    _grade34 = !_grade12 && widget.initialGrade34;
    final scope = widget.scope;
    if (!scope.includesBand(_band)) {
      _band = scope.showsSecondary
          ? KoreanVocabularyTrainingBand.middle1
          : KoreanVocabularyTrainingBand.elementary5to6;
    }
    if (!scope.showsElementary) {
      _grade12 = false;
      _grade34 = false;
    }
    final given = widget.entries;
    if (given != null) {
      _install(given);
    } else {
      _loading = true;
      _load();
    }
    _loadStars();
    _loadFavorites();
    if (given != null) unawaited(_loadUnlockState());
  }

  /// 묶음 잠금에 쓰는 기록을 읽는다. 합쳐진 마지막 칸의 기록 옮기기와
  /// 기존 사용자의 이미 공부한 묶음 열어 두기(한 번만)도 여기서 한다.
  Future<void> _loadUnlockState() async {
    final loaded = _loaded;
    if (loaded == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await KoreanVocabularyUnlock.migrate(prefs, loaded);
      final stars = await KoreanVocabularyStars.readAll();
      if (!mounted) return;
      setState(() {
        _stars = stars;
        _directUnlocks = ContentProgression.directUnlockIds(prefs);
        _unlockAll = ContentProgression.unlockAll(prefs);
      });
    } catch (error, stackTrace) {
      debugPrint('KoreanVocabularyTreeScreen unlock: $error\n$stackTrace');
    }
  }

  Future<void> _loadStars() async {
    final stars = await KoreanVocabularyStars.readAll();
    if (!mounted) return;
    setState(() => _stars = stars);
  }

  Future<void> _loadFavorites() async {
    final record = await KoreanVocabularyStudyRecord.open();
    if (!mounted || record == null) return;
    setState(() => _favoriteIds = record.favoriteIds().toSet());
  }

  Future<void> _openFavorites() async {
    final loaded = _loaded;
    if (loaded == null) return;
    final selected = {..._favoriteIds};
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final favorites = [
            for (final entry in loaded)
              if (selected.contains(entry.id)) entry,
          ];
          return AlertDialog(
            title: const Text('즐겨찾기'),
            content: SizedBox(
              width: 560,
              height: 420,
              child: favorites.isEmpty
                  ? const Center(child: Text('아직 즐겨찾기한 낱말이 없어.'))
                  : ListView.separated(
                      itemCount: favorites.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final entry = favorites[index];
                        return ListTile(
                          title: Text(
                            entry.word,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          subtitle: Text(
                            entry.shortMeaning,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: '즐겨찾기에서 빼기',
                            onPressed: () async {
                              await KoreanVocabularyStudyRecord.toggleFavorite(
                                entry.id,
                              );
                              if (!mounted) return;
                              setState(() => _favoriteIds.remove(entry.id));
                              setDialogState(() => selected.remove(entry.id));
                            },
                            icon: const Icon(Icons.star_rounded),
                            color: SocialStudyChrome.seal,
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              if (favorites.isNotEmpty)
                FilledButton.icon(
                  key: const ValueKey('korean-vocab-favorites-start'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    unawaited(_startFavoritePractice(favorites));
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('출제'),
                  style: FilledButton.styleFrom(
                    backgroundColor: SocialStudyChrome.seal,
                    foregroundColor: Colors.white,
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('닫기'),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted) return;
    await _loadFavorites();
  }

  Future<void> _startFavoritePractice(
    List<KoreanVocabularyTrainingEntry> favorites,
  ) async {
    final uniqueFavorites = KoreanVocabularyTrainingRepository.uniqueWords(
      favorites,
    );
    if (uniqueFavorites.isEmpty) return;
    final count = await _chooseFavoriteQuestionCount(uniqueFavorites.length);
    if (count == null || !mounted) return;
    final ok = await _takeBlue(
      labelKo: '국어 어휘 즐겨찾기 출제',
      contentId: 'korean-vocab-favorites',
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanVocabularyReviewScreen(
          entries: _loaded ?? uniqueFavorites,
          wrongOnly: false,
          fixedEntries: uniqueFavorites,
          questionCount: count,
          screenTitle: '즐겨찾기 출제',
        ),
      ),
    );
  }

  Future<int?> _chooseFavoriteQuestionCount(int maximum) {
    final options = <int>{
      5,
      10,
      20,
      maximum,
    }.where((count) => count > 0 && count <= maximum).toList()..sort();
    return showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('출제 문제 수'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('즐겨찾기한 단어 $maximum개 중 몇 문제를 출제할까?'),
            const SizedBox(height: 14),
            for (final count in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(count),
                  child: Text('$count문제'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _install(List<KoreanVocabularyTrainingEntry> entries) {
    _loaded = entries;
    _unitsByBand = {
      for (final band in KoreanVocabularyTrainingBand.values)
        band: KoreanVocabularyTrainingRepository.treeUnits(
          entries.where((entry) => entry.band == band),
        ),
    };
    _assessmentsByBand = {
      for (final band in KoreanVocabularyTrainingBand.values)
        band: KoreanVocabularyTrainingRepository.treeAssessments(
          entries.where((entry) => entry.band == band),
        ),
    };
    _initial = _firstInitial(_band);
  }

  Future<void> _load() async {
    try {
      final entries = await KoreanVocabularyTrainingRepository.load();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = null;
        _install(entries);
      });
      unawaited(_loadUnlockState());
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _firstInitial(KoreanVocabularyTrainingBand band) {
    for (final unit in _unitsByBand[band] ?? const []) {
      return unit.initial;
    }
    return 'ㄱ';
  }

  List<KoreanVocabularyTreeUnit> get _visible => [
    for (final unit in _unitsByBand[_band] ?? const [])
      if (unit.initial == _initial) unit,
  ];

  KoreanVocabularyTreeAssessment? get _visibleAssessment {
    for (final assessment in _assessmentsByBand[_band] ?? const []) {
      if (assessment.initial == _initial) return assessment;
    }
    return null;
  }

  List<String> get _initials {
    final seen = <String>[];
    for (final unit in _unitsByBand[_band] ?? const []) {
      if (!seen.contains(unit.initial)) seen.add(unit.initial);
    }
    return seen;
  }

  void _selectBand(KoreanVocabularyTrainingBand band) {
    if (band == _band && !_expressions && !_nonfiction && !_grade34 && !_grade12) {
      return;
    }
    setState(() {
      _expressions = false;
      _nonfiction = false;
      _grade12 = false;
      _grade34 = false;
      _band = band;
      _initial = _firstInitial(band);
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectExpressions() {
    if (_expressions) return;
    setState(() {
      _expressions = true;
      _nonfiction = false;
      _grade12 = false;
      _grade34 = false;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectNonfiction() {
    if (_nonfiction) return;
    setState(() {
      _nonfiction = true;
      _expressions = false;
      _grade12 = false;
      _grade34 = false;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectGrade12() {
    if (_grade12) return;
    setState(() {
      _grade12 = true;
      _grade34 = false;
      _expressions = false;
      _nonfiction = false;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectGrade34() {
    if (_grade34) return;
    setState(() {
      _grade12 = false;
      _grade34 = true;
      _expressions = false;
      _nonfiction = false;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectField(String fieldId) {
    if (fieldId == _fieldId) return;
    setState(() => _fieldId = fieldId);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectInitial(String initial) {
    if (initial == _initial) return;
    setState(() => _initial = initial);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  double _mapWidth(int count) => _start + math.max(count, 1) * _spacing + _end;

  Offset _point(int index, double height) {
    final wave = math.sin(index * 0.72 + 0.4);
    // 초성 칩 바로 아래. 0.5면 빈 종이 한가운데에 뜬다.
    return Offset(_start + index * _spacing, height * 0.42 + wave * 34);
  }

  void _leave() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    GoRouter.of(context).go(AppRoutes.classroomKorean);
  }

  GamificationRepository? get _wallet {
    final container = lessonContainerOf(context);
    if (container == null) return null;
    try {
      return container.read(gamificationRepositoryProvider);
    } on Object {
      return null;
    }
  }

  /// 묶음·복습·오답·동음이의어·3·4학년 단계를 열 때마다 파란별 1개.
  /// 지갑이 없으면 그대로 연다. 고른 학년의 트리 이용권이 있으면 파란별을 빼지 않는다.
  /// 각 초성 가지의 처음 무료 묶음과 3·4학년 1·2단계([free])는 파란별을 빼지 않는다.
  /// 3·4학년 칸에서는 다른 학년 트리 이용권으로 면제하지 않는다.
  Future<bool> _takeBlue({
    required String labelKo,
    required String contentId,
    bool free = false,
  }) async {
    final container = lessonContainerOf(context);
    if (container == null) return true;
    if (free) return true;
    if (!_grade12 && !_grade34 && !_expressions && !_nonfiction && _ownsBandPass(_band)) return true;
    // 별관 1·2학년 어휘(초성): 초등 어휘 학년 이용권(초등 고학년)이 있으면 3단계 이후 파란별 1개를 면제한다.
    if (_grade12 &&
        _ownsBandPass(KoreanVocabularyTrainingBand.elementary5to6)) {
      return true;
    }
    final wallet = container.read(gamificationRepositoryProvider);
    const cost = StarEconomy.koreanVocabularyAttemptCost;
    if (wallet.blueStars < cost) {
      _tellNeedBlue();
      return false;
    }
    final ok = await wallet.spendStars(
      StarKind.blue,
      cost,
      category: StarLedgerCategory.other,
      labelKo: labelKo,
      contentId: contentId,
    );
    if (!mounted) return false;
    if (!ok) {
      _tellNeedBlue();
      return false;
    }
    container.invalidate(gamificationRepositoryProvider);
    setState(() {});
    return true;
  }

  void _tellNeedBlue() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('파란별이 부족해.')));
  }

  bool _ownsBandPass(KoreanVocabularyTrainingBand band) {
    final container = lessonContainerOf(context);
    if (container == null) return false;
    try {
      return container
          .read(lessonMasteryStoreProvider)
          .ownsKoreanVocabularyTree(band);
    } on Object {
      return false;
    }
  }

  bool _isUnitOpen(KoreanVocabularyTreeUnit unit) =>
      KoreanVocabularyUnlock.isUnitOpen(
        band: _band,
        unit: unit,
        stars: _stars,
        directUnlocks: _directUnlocks,
        unlockAll: _unlockAll,
        passOwned: _ownsBandPass(_band),
      );

  /// 잠긴 묶음을 탭했을 때. 앞 묶음을 먼저 풀거나, 만능별로 바로 열 수 있다.
  Future<void> _askUnlockUnit(KoreanVocabularyTreeUnit unit) async {
    final cost = KoreanVocabularyUnlock.directUnlockCost(
      _band,
      (_unitsByBand[_band] ?? const []).length,
    );
    final stageId = KoreanVocabularyHomework.stageId(_band, unit);
    final red = _wallet?.redStars ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('묶음 바로 열기'),
        content: Text(
          '${unit.initial} ${unit.index - 1}번 묶음에서 별 2개를 얻으면 이 묶음이 열려요.\n'
          '순서대로 풀지 않고 바로 열려면 만능별 $cost개가 필요해요.\n\n'
          '현재 보유: 만능별 $red개',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            key: const ValueKey('korean-vocab-unlock-confirm'),
            onPressed: red < cost
                ? null
                : () => Navigator.of(dialogContext).pop(true),
            child: Text('만능별 $cost개로 열기'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final container = lessonContainerOf(context);
    if (container == null) return;
    final wallet = container.read(gamificationRepositoryProvider);
    final spent = await wallet.spendStars(
      StarKind.red,
      cost,
      category: StarLedgerCategory.other,
      labelKo: '국어 어휘 묶음 바로 해금',
      contentId: stageId,
    );
    if (!mounted) return;
    if (!spent) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('만능별이 부족해요.')));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await ContentProgression.addDirectUnlock(prefs, stageId);
    container.read(cloudSyncServiceProvider).pushTreePasses().ignore();
    container.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    setState(() => _directUnlocks = ContentProgression.directUnlockIds(prefs));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${unit.initial} ${unit.index}번 묶음을 열었어요.')),
    );
  }

  /// 고른 학년의 트리 이용권을 만능별로 산다. 이용권이 있으면 이 학년에서
  /// 묶음·복습 등을 열 때 드는 파란별 1개가 들지 않는다.
  Future<void> _buyBandPass() async {
    final container = lessonContainerOf(context);
    if (container == null) return;
    final band = _band;
    final store = container.read(lessonMasteryStoreProvider);
    if (store.ownsKoreanVocabularyTree(band)) {
      setState(() {});
      return;
    }
    final cost = band.treePassRedCost;
    final red = container.read(gamificationRepositoryProvider).redStars;
    final buy = await showLearningPassConfirmation(
      context,
      title: '${band.title} 학습 자유이용권',
      details: '만능별 $cost개로 ${band.title} 학습 자유이용권을 열어요.\n'
          '이용권이 있으면 이 학년의 모든 묶음이 순서 없이 바로 열려요.\n'
          '묶음·복습·오답노트·동음이의어를 열 때 드는 파란별 1개도 들지 않아요.\n\n'
          '현재 보유: 만능별 $red개',
      confirmLabel: '만능별 $cost개로 열기',
      cancelLabel: '취소',
      canConfirm: red >= cost,
      confirmKey: const ValueKey('korean-vocab-tree-pass-confirm'),
      paper: SocialStudyChrome.paperCard,
      ink: SocialStudyChrome.ink,
      accent: SocialStudyChrome.seal,
      line: SocialStudyChrome.line,
    );
    if (buy != true || !mounted) return;
    final wallet = container.read(gamificationRepositoryProvider);
    final ok = await store.purchaseKoreanVocabularyTree(band, wallet);
    if (ok) container.read(cloudSyncServiceProvider).pushTreePasses().ignore();
    container.invalidate(gamificationRepositoryProvider);
    container.invalidate(lessonMasteryStoreProvider);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? '${band.title} 학습 자유이용권을 열었어요.' : '만능별이 부족해요.'),
      ),
    );
  }

  Widget _bandPassAction() {
    if (_ownsBandPass(_band)) {
      return const Padding(
        key: ValueKey('korean-vocab-tree-pass-owned'),
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(
          '학습 자유이용권 이용 중',
          style: TextStyle(
            color: SocialStudyChrome.inkSoft,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }
    return TextButton(
      key: const ValueKey('korean-vocab-tree-pass'),
      onPressed: _buyBandPass,
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        foregroundColor: SocialStudyChrome.seal,
      ),
      child: Text(
        '학습 자유이용권 · 만능별 ${_band.treePassRedCost}',
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
    );
  }

  Future<void> _openHomonyms() async {
    final loaded = _loaded;
    if (loaded == null) return;
    final groups = KoreanVocabularyTrainingRepository.homonymGroups(loaded);
    if (groups.isEmpty) return;
    final ok = await _takeBlue(
      labelKo: '국어 어휘 동음이의어',
      contentId: 'korean-vocab-homonym',
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanHomonymTrainingScreen(groups: groups),
      ),
    );
  }

  Future<void> _openReview({required bool wrongOnly}) async {
    final loaded = _loaded;
    if (loaded == null) return;
    final ok = await _takeBlue(
      labelKo: wrongOnly ? '국어 어휘 오답노트' : '국어 어휘 복습',
      contentId: wrongOnly ? 'korean-vocab-wrong' : 'korean-vocab-review',
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            KoreanVocabularyReviewScreen(entries: loaded, wrongOnly: wrongOnly),
      ),
    );
  }

  Future<void> _openUnit(KoreanVocabularyTreeUnit unit) async {
    final stageId = KoreanVocabularyHomework.stageId(_band, unit);
    if (!_isUnitOpen(unit)) {
      await _askUnlockUnit(unit);
      return;
    }
    final ok = await _takeBlue(
      labelKo: '국어 어휘 묶음',
      contentId: stageId,
      free: KoreanVocabularyUnlock.isFreeUnit(unit),
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanVocabularyUnitScreen(band: _band, unit: unit),
      ),
    );
    if (!mounted) return;
    await _loadStars();
    await _loadFavorites();
  }

  bool _isAssessmentOpen(KoreanVocabularyTreeAssessment assessment) {
    if (_unlockAll || _ownsBandPass(_band)) return true;
    final branch = _visible;
    if (branch.isEmpty) return false;
    final lastStageId = KoreanVocabularyHomework.stageId(_band, branch.last);
    return (_stars[lastStageId] ?? 0) >= 2;
  }

  Future<void> _openAssessment(
    KoreanVocabularyTreeAssessment assessment,
  ) async {
    if (!_isAssessmentOpen(assessment)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${assessment.initial} 가지의 마지막 묶음에서 별 2개 이상을 얻으면 총괄평가가 열려요.',
          ),
        ),
      );
      return;
    }
    final stageId = KoreanVocabularyHomework.assessmentStageId(
      _band,
      assessment.initial,
    );
    final ok = await _takeBlue(labelKo: '국어 어휘 총괄평가', contentId: stageId);
    if (!ok || !mounted) return;
    final fallback = [
      for (final entry in _loaded ?? const <KoreanVocabularyTrainingEntry>[])
        if (entry.band == _band) entry,
    ];
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanVocabularyQuizScreen(
          band: _band,
          entries: assessment.entries,
          fallbackEntries: fallback,
          title: '${_band.title} · ${assessment.scopeLabel} 총괄평가',
          onFinished: (correct, total) {
            unawaited(
              KoreanVocabularyStars.recordPractice(
                stageId: stageId,
                correct: correct,
                total: total,
              ),
            );
          },
        ),
      ),
    );
    if (!mounted) return;
    await _loadStars();
  }

  Future<void> _openExpression(KoreanExpressionMethod method) async {
    final ok = await _takeBlue(labelKo: '국어 표현 방법', contentId: method.stageId);
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanExpressionMethodScreen(method: method),
      ),
    );
    if (!mounted) return;
    await _loadStars();
  }

  Future<void> _openNonfiction(KoreanNonfictionTerm term) async {
    final ok = await _takeBlue(labelKo: '국어 비문학 어휘', contentId: term.stageId);
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanNonfictionTermScreen(term: term),
      ),
    );
    if (!mounted) return;
    await _loadStars();
  }

  bool _isNonfictionAssessmentOpen(KoreanNonfictionField field) {
    if (_unlockAll) return true;
    if (field.terms.isEmpty) return false;
    return (_stars[field.terms.last.stageId] ?? 0) >= 2;
  }

  Future<void> _openNonfictionAssessment(
    KoreanNonfictionField field,
    KoreanNonfictionAssessment assessment,
  ) async {
    if (!_isNonfictionAssessmentOpen(field)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${field.title} 트리의 마지막 용어에서 별 2개 이상을 얻으면 총괄평가가 열려요.'),
        ),
      );
      return;
    }
    final ok = await _takeBlue(
      labelKo: '국어 비문학 어휘 총괄평가',
      contentId: assessment.term.stageId,
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KoreanNonfictionPracticeScreen(
          term: assessment.term,
          title: '${assessment.scopeLabel} 총괄평가',
          questionLimit: 10,
        ),
      ),
    );
    if (!mounted) return;
    await _loadStars();
  }

  Widget _expressionTrail() {
    final methods = KoreanExpressionMethods.all;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = math.max(constraints.maxHeight, _minMapHeight);
        final width = _mapWidth(methods.length);
        final points = [
          for (var i = 0; i < methods.length; i++) _point(i, height),
        ];
        return PannableMapViewport(
          horizontalController: _scrollController,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(width, height),
                  painter: _VocabRoutePainter(points: points),
                ),
                Positioned(
                  left: 16,
                  top: 10,
                  child: Text(
                    '문법적 표현 · ${KoreanExpressionMethods.units.length}가지',
                    style: const TextStyle(
                      color: SocialStudyChrome.seal,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                for (var i = 0; i < methods.length; i++)
                  Positioned(
                    left: points[i].dx - _nodeWidth / 2,
                    top: points[i].dy - 46,
                    child: _ExpressionNode(
                      nodeKey: 'korean-expr-node-${methods[i].id}',
                      name: methods[i].name,
                      stageId: methods[i].stageId,
                      index: i + 1,
                      stars: _stars[methods[i].stageId],
                      onTap: () => _openExpression(methods[i]),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openGrade12Album() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AnnexGrade12VocabAlbumScreen(),
      ),
    );
  }

  Future<void> _openGrade12Level(AnnexGrade12VocabLevel level) async {
    if (!Grade12ChosungVocab.isLevelOpen(level.number, _stars)) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('아직 잠긴 단계'),
          content: const Text('바로 앞 단계를 통과하면 이 단계가 열려요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('확인'),
            ),
          ],
        ),
      );
      return;
    }
    final ok = await _takeBlue(
      labelKo: '1·2학년 어휘',
      contentId: Grade12ChosungVocab.stageIdForLevel(level.number),
      free: Grade12ChosungVocab.isBlueStarFree(level.number),
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Grade12VocabStudyScreen(
          levelNumber: level.number,
          onFinished: (correct, total, collectedIds) async {
            await KoreanVocabularyStars.recordPractice(
              stageId: Grade12ChosungVocab.stageIdForLevel(level.number),
              correct: correct,
              total: total,
            );
            if (collectedIds.isNotEmpty) {
              await AnnexGrade12VocabAlbum.add(collectedIds);
            }
          },
        ),
      ),
    );
    if (!mounted) return;
    await _loadStars();
  }

  Widget _grade12Trail() {
    return Grade12SteppingTrail(
      levels: AnnexGrade12Vocab.playableLevels,
      stars: _stars,
      onTapLevel: _openGrade12Level,
      sourceLine: AnnexGrade12Vocab.sourceLine,
    );
  }

  Future<void> _openGrade34Album() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const Grade34VocabAlbumScreen(),
      ),
    );
  }

  Future<void> _openGrade34Level(Grade34VocabLevel level) async {
    if (!Grade34Vocab.isLevelOpen(level.number, _stars)) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('아직 잠긴 단계'),
          content: const Text('바로 앞 단계를 통과하면 이 단계가 열려요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('확인'),
            ),
          ],
        ),
      );
      return;
    }
    final ok = await _takeBlue(
      labelKo: '3·4학년 어휘',
      contentId: Grade34Vocab.stageIdForLevel(level.number),
      free: Grade34Vocab.isBlueStarFree(level.number),
    );
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Grade34VocabPlayScreen(
          levelNumber: level.number,
          onFinished: (correct, total, collectedIds) async {
            await KoreanVocabularyStars.recordPractice(
              stageId: Grade34Vocab.stageIdForLevel(level.number),
              correct: correct,
              total: total,
            );
            if (collectedIds.isNotEmpty) {
              await Grade34VocabAlbum.add(collectedIds);
            }
          },
        ),
      ),
    );
    if (!mounted) return;
    await _loadStars();
  }

  Widget _grade34Trail() {
    final levels = Grade34Vocab.playableLevels;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: levels.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == levels.length) {
          return Text(
            Grade34Vocab.sourceLine,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontSize: 11,
              height: 1.35,
            ),
          );
        }
        final level = levels[index];
        final open = Grade34Vocab.isLevelOpen(level.number, _stars);
        final stageId = Grade34Vocab.stageIdForLevel(level.number);
        final stars = _stars[stageId];
        final count = level.questionEntries.length;
        return Material(
          color: SocialStudyChrome.paperCard,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            key: ValueKey('korean-vocab-grade34-level-${level.number}'),
            borderRadius: BorderRadius.circular(14),
            onTap: () => _openGrade34Level(level),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: open
                        ? SocialStudyChrome.seal
                        : SocialStudyChrome.paperDeep,
                    foregroundColor: open
                        ? Colors.white
                        : SocialStudyChrome.inkSoft,
                    child: Text(
                      '${Grade34Vocab.displayIndexOf(level.number)}',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          grade34VocabDisplayTitle(level.title),
                          style: const TextStyle(
                            color: SocialStudyChrome.ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${level.subtitle} 낱말 $count개',
                          style: const TextStyle(
                            color: SocialStudyChrome.inkSoft,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!open)
                    const Icon(Icons.lock_outline_rounded, color: SocialStudyChrome.inkSoft)
                  else if (stars != null)
                    Text(
                      '★' * stars.clamp(0, 3),
                      style: const TextStyle(
                        color: Color(0xFFE0A51B),
                        fontWeight: FontWeight.w900,
                      ),
                    )
                  else
                    const Icon(
                      Icons.play_arrow_rounded,
                      color: SocialStudyChrome.seal,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _nonfictionTrail() {

    final field = KoreanNonfictionVocabulary.fieldOf(_fieldId);
    final terms = field.terms;
    final assessment = KoreanNonfictionVocabulary.assessmentOf(_fieldId);
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = math.max(constraints.maxHeight, _minMapHeight);
        final width = _mapWidth(terms.length + 1);
        final points = [
          for (var i = 0; i < terms.length + 1; i++) _point(i, height),
        ];
        return PannableMapViewport(
          horizontalController: _scrollController,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(width, height),
                  painter: _VocabRoutePainter(points: points),
                ),
                Positioned(
                  left: 16,
                  top: 10,
                  child: Text(
                    '비문학 어휘 · ${field.title} · ${terms.length}개',
                    style: const TextStyle(
                      color: SocialStudyChrome.seal,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                for (var i = 0; i < terms.length; i++)
                  Positioned(
                    left: points[i].dx - _nodeWidth / 2,
                    top: points[i].dy - 46,
                    child: _ExpressionNode(
                      nodeKey: 'korean-nfic-node-${terms[i].id}',
                      name: terms[i].word,
                      stageId: terms[i].stageId,
                      index: i + 1,
                      stars: _stars[terms[i].stageId],
                      maxLines: 2,
                      onTap: () => _openNonfiction(terms[i]),
                    ),
                  ),
                Positioned(
                  left: points[terms.length].dx - _nodeWidth / 2,
                  top: points[terms.length].dy - 46,
                  child: _AssessmentNode(
                    stageId: assessment.term.stageId,
                    subtitle: assessment.isCombined
                        ? '${assessment.scopeLabel} 통합 · ${assessment.termCount}개 범위'
                        : '${assessment.termCount}개 범위',
                    stars: _stars[assessment.term.stageId],
                    locked: !_isNonfictionAssessmentOpen(field),
                    onTap: () => _openNonfictionAssessment(field, assessment),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _loadError != null || _loaded == null) {
      return _loadingScaffold();
    }
    final units = _visible;
    final assessment = _visibleAssessment;
    final initials = _initials;
    final homonymCount = KoreanVocabularyTrainingRepository.homonymGroups(
      _loaded!,
    ).length;
    final wallet = _wallet;
    final blue = wallet?.blueStars ?? 0;
    final red = wallet?.redStars ?? 0;
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(
            painter: KoreanVocabularyPaperPainter(),
            child: SizedBox.expand(),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: '뒤로',
                            onPressed: _leave,
                            icon: const Icon(Icons.arrow_back_rounded),
                            color: SocialStudyChrome.ink,
                            style: IconButton.styleFrom(
                              backgroundColor: SocialStudyChrome.paperCard,
                              side: const BorderSide(
                                color: SocialStudyChrome.line,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.scope.screenTitle,
                                  style: TextStyle(
                                    color: SocialStudyChrome.ink,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Text(
                                  _grade12
                                      ? '1·2학년 어휘 · 초성 한글카드'
                                      : _grade34
                                      ? '3·4학년 어휘'
                                      : _nonfiction
                                      ? '비문학 어휘 · ${KoreanNonfictionVocabulary.fieldOf(_fieldId).title}'
                                      : _expressions
                                      ? '문법적 표현'
                                      : '${_band.title} · $_initial',
                                  style: const TextStyle(
                                    color: SocialStudyChrome.inkSoft,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _VocabWalletChip(red: red, blue: blue),
                          const SizedBox(width: 4),
                          if (_grade12)
                            IconButton(
                              key: const ValueKey('korean-vocab-grade12-album'),
                              tooltip: '낱말 도감',
                              onPressed: _openGrade12Album,
                              icon: const Icon(Icons.menu_book_rounded),
                              color: SocialStudyChrome.seal,
                              style: IconButton.styleFrom(
                                backgroundColor: SocialStudyChrome.paperCard,
                                side: const BorderSide(
                                  color: SocialStudyChrome.line,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                          else if (_grade34)
                            IconButton(
                              key: const ValueKey('korean-vocab-grade34-album'),
                              tooltip: '낱말 도감',
                              onPressed: _openGrade34Album,
                              icon: const Icon(Icons.menu_book_rounded),
                              color: SocialStudyChrome.seal,
                              style: IconButton.styleFrom(
                                backgroundColor: SocialStudyChrome.paperCard,
                                side: const BorderSide(
                                  color: SocialStudyChrome.line,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                          else
                            IconButton(
                            key: const ValueKey('korean-vocab-favorites'),
                            tooltip: '즐겨찾기한 낱말 보기',
                            onPressed: _openFavorites,
                            icon: Icon(
                              _favoriteIds.isEmpty
                                  ? Icons.star_border_rounded
                                  : Icons.star_rounded,
                            ),
                            color: SocialStudyChrome.seal,
                            style: IconButton.styleFrom(
                              backgroundColor: SocialStudyChrome.paperCard,
                              side: const BorderSide(
                                color: SocialStudyChrome.line,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 4,
                          children: [
                            if (_grade12)
                              TextButton(
                                key: const ValueKey('korean-vocab-grade12-album-link'),
                                onPressed: _openGrade12Album,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  foregroundColor: SocialStudyChrome.seal,
                                ),
                                child: const Text(
                                  '낱말 도감',
                                  style: TextStyle(fontWeight: FontWeight.w900),
                                ),
                              )
                            else if (_grade34)
                              TextButton(
                                key: const ValueKey('korean-vocab-grade34-album-link'),
                                onPressed: _openGrade34Album,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  foregroundColor: SocialStudyChrome.seal,
                                ),
                                child: const Text(
                                  '낱말 도감',
                                  style: TextStyle(fontWeight: FontWeight.w900),
                                ),
                              )
                            else ...[
                            if (!_expressions && !_nonfiction)
                              _bandPassAction(),
                            TextButton(
                              key: const ValueKey('korean-vocab-review'),
                              onPressed: () => _openReview(wrongOnly: false),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: SocialStudyChrome.seal,
                              ),
                              child: const Text(
                                '종합 복습훈련',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                            ),
                            TextButton(
                              key: const ValueKey('korean-vocab-wrong-note'),
                              onPressed: () => _openReview(wrongOnly: true),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: SocialStudyChrome.seal,
                              ),
                              child: const Text(
                                '오답노트',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                            ),
                            if (homonymCount > 0)
                              TextButton(
                                onPressed: _openHomonyms,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: Text('동음이의어 $homonymCount'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      if (widget.scope.showsElementary) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _VocabChip(
                          key: const ValueKey('korean-vocab-grade12'),
                          label: '1·2학년 어휘',
                          selected: _grade12,
                          onTap: _selectGrade12,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _VocabChip(
                          key: const ValueKey('korean-vocab-grade34'),
                          label: '3·4학년 어휘',
                          selected: _grade34,
                          onTap: _selectGrade34,
                        ),
                      ),
                      ],
                      for (final band in KoreanVocabularyTrainingBand.values)
                        if (widget.scope.includesBand(band))
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _VocabChip(
                            label: band.title,
                            selected:
                                !_grade12 &&
                                !_grade34 &&
                                !_expressions &&
                                !_nonfiction &&
                                band == _band,
                            onTap: () => _selectBand(band),
                          ),
                        ),
                      if (widget.scope.showsSecondary) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _VocabChip(
                          key: const ValueKey('korean-vocab-expressions'),
                          label: '문법적 표현',
                          selected: _expressions,
                          onTap: _selectExpressions,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _VocabChip(
                          key: const ValueKey('korean-vocab-nonfiction'),
                          label: '비문학 어휘',
                          selected: _nonfiction,
                          onTap: _selectNonfiction,
                        ),
                      ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                if (_nonfiction) ...[
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (final field in KoreanNonfictionVocabulary.fields)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _VocabChip(
                              key: ValueKey('korean-nfic-field-${field.id}'),
                              label: field.title,
                              selected: field.id == _fieldId,
                              onTap: () => _selectField(field.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                ] else if (!_expressions && !_grade34 && !_grade12) ...[
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (final initial in initials)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _VocabChip(
                              key: ValueKey('korean-vocab-initial-$initial'),
                              label: initial,
                              selected: initial == _initial,
                              onTap: () => _selectInitial(initial),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Expanded(
                  child: _grade12
                      ? _grade12Trail()
                      : _grade34
                      ? _grade34Trail()
                      : _nonfiction
                      ? _nonfictionTrail()
                      : _expressions
                      ? _expressionTrail()
                      : units.isEmpty
                      ? const Center(
                          child: Text(
                            '이 학년의 어휘를 준비하고 있어요.',
                            style: TextStyle(
                              color: SocialStudyChrome.inkSoft,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final height = math.max(
                              constraints.maxHeight,
                              _minMapHeight,
                            );
                            final nodeCount =
                                units.length + (assessment == null ? 0 : 1);
                            final width = _mapWidth(nodeCount);
                            final points = [
                              for (var i = 0; i < nodeCount; i++)
                                _point(i, height),
                            ];
                            return PannableMapViewport(
                              horizontalController: _scrollController,
                              child: SizedBox(
                                width: width,
                                height: height,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    CustomPaint(
                                      size: Size(width, height),
                                      painter: _VocabRoutePainter(
                                        points: points,
                                      ),
                                    ),
                                    for (var i = 0; i < units.length; i++)
                                      Positioned(
                                        left: points[i].dx - _nodeWidth / 2,
                                        top: points[i].dy - 46,
                                        child: _VocabNode(
                                          stageId:
                                              KoreanVocabularyHomework.stageId(
                                                _band,
                                                units[i],
                                              ),
                                          unit: units[i],
                                          stars:
                                              _stars[KoreanVocabularyHomework.stageId(
                                                _band,
                                                units[i],
                                              )],
                                          locked: !_isUnitOpen(units[i]),
                                          onTap: () => _openUnit(units[i]),
                                        ),
                                      ),
                                    if (assessment != null)
                                      Positioned(
                                        left:
                                            points[units.length].dx -
                                            _nodeWidth / 2,
                                        top: points[units.length].dy - 46,
                                        child: _AssessmentNode(
                                          stageId:
                                              KoreanVocabularyHomework.assessmentStageId(
                                                _band,
                                                assessment.initial,
                                              ),
                                          subtitle: assessment.isCombined
                                              ? '${assessment.scopeLabel} 통합 · ${assessment.entries.length}개 범위'
                                              : '${assessment.entries.length}개 범위',
                                          stars:
                                              _stars[KoreanVocabularyHomework.assessmentStageId(
                                                _band,
                                                assessment.initial,
                                              )],
                                          locked: !_isAssessmentOpen(
                                            assessment,
                                          ),
                                          onTap: () =>
                                              _openAssessment(assessment),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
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

  Widget _loadingScaffold() {
    final failed = _loadError != null;
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      body: SafeArea(
        child: Center(
          child: failed
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '어휘 자료를 불러오지 못했어.',
                      style: TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _loading = true;
                          _loadError = null;
                        });
                        _load();
                      },
                      child: const Text('다시 시도'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(color: SocialStudyChrome.seal),
        ),
      ),
    );
  }
}

class _VocabWalletChip extends StatelessWidget {
  const _VocabWalletChip({required this.red, required this.blue});

  final int red;
  final int blue;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('korean-vocab-wallet'),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const RainbowStarIcon(size: 16),
            const SizedBox(width: 2),
            Text(
              '만능별 $red',
              key: const ValueKey('korean-vocab-omni-count'),
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.star_rounded, size: 16, color: Color(0xFF38BDF8)),
            const SizedBox(width: 2),
            Text(
              '파란별 $blue',
              key: const ValueKey('korean-vocab-blue-count'),
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VocabChip extends StatelessWidget {
  const _VocabChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SocialStudyChrome.seal : SocialStudyChrome.paperCard,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SocialStudyChrome.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _VocabNode extends StatelessWidget {
  const _VocabNode({
    required this.stageId,
    required this.unit,
    required this.stars,
    required this.onTap,
    this.locked = false,
  });

  final String stageId;
  final KoreanVocabularyTreeUnit unit;
  final int? stars;
  final VoidCallback onTap;

  /// 앞 묶음을 풀기 전이라 잠긴 묶음. 탭하면 만능별로 바로 여는 창이 뜬다.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final played = stars != null;
    final filled = stars ?? 0;
    final letter = played ? SocialStudyChrome.gradeLetter(filled) : null;
    const accent = SocialStudyChrome.seal;
    return SizedBox(
      key: ValueKey('korean-vocab-node-$stageId'),
      width: _KoreanVocabularyTreeScreenState._nodeWidth,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              SizedBox(
                width: _KoreanVocabularyTreeScreenState._nodeWidth,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (letter != null)
                      OverflowBox(
                        maxWidth: 130,
                        maxHeight: 110,
                        child: Text(
                          letter,
                          key: ValueKey('korean-vocab-grade-$stageId'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: accent.withValues(alpha: 0.42),
                            fontSize: 100,
                            fontWeight: FontWeight.w900,
                            height: 0.8,
                          ),
                        ),
                      ),
                    Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SocialStudyChrome.paperCard.withValues(
                          alpha: 0.62,
                        ),
                        border: Border.all(color: accent, width: 3),
                      ),
                      child: locked
                          ? Icon(
                              Icons.lock_rounded,
                              key: ValueKey('korean-vocab-lock-$stageId'),
                              color: accent.withValues(alpha: 0.6),
                              size: 24,
                            )
                          : Text(
                              '${unit.index}',
                              style: const TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            ),
                    ),
                    Positioned(
                      top: 0,
                      child: Row(
                        key: ValueKey('korean-vocab-stars-$stageId'),

                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Icon(
                              i < filled
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 13,
                              color: const Color(0xFFE0A106),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${unit.entries.length}개',
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssessmentNode extends StatelessWidget {
  const _AssessmentNode({
    required this.stageId,
    required this.subtitle,
    required this.stars,
    required this.locked,
    required this.onTap,
  });

  final String stageId;
  final String subtitle;
  final int? stars;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final filled = stars ?? 0;
    final letter = stars == null ? null : SocialStudyChrome.gradeLetter(filled);
    const accent = Color(0xFFB7791F);
    return SizedBox(
      key: ValueKey('korean-vocab-assessment-$stageId'),
      width: _KoreanVocabularyTreeScreenState._nodeWidth,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              SizedBox(
                width: _KoreanVocabularyTreeScreenState._nodeWidth,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (letter != null)
                      OverflowBox(
                        maxWidth: 130,
                        maxHeight: 110,
                        child: Text(
                          letter,
                          key: ValueKey('korean-vocab-grade-$stageId'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: accent.withValues(alpha: 0.38),
                            fontSize: 100,
                            fontWeight: FontWeight.w900,
                            height: 0.8,
                          ),
                        ),
                      ),
                    Container(
                      width: 66,
                      height: 66,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SocialStudyChrome.paperCard.withValues(
                          alpha: 0.82,
                        ),
                        border: Border.all(color: accent, width: 3),
                      ),
                      child: locked
                          ? Icon(
                              Icons.lock_rounded,
                              key: ValueKey(
                                'korean-vocab-assessment-lock-$stageId',
                              ),
                              color: accent.withValues(alpha: 0.65),
                            )
                          : const Icon(
                              Icons.workspace_premium_rounded,
                              color: accent,
                              size: 30,
                            ),
                    ),
                    Positioned(
                      top: 0,
                      child: Row(
                        key: ValueKey('korean-vocab-stars-$stageId'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Icon(
                              i < filled
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 13,
                              color: const Color(0xFFE0A106),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                '총괄평가',
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpressionNode extends StatelessWidget {
  const _ExpressionNode({
    required this.nodeKey,
    required this.name,
    required this.stageId,
    required this.index,
    required this.stars,
    required this.onTap,
    this.maxLines = 1,
  });

  final String nodeKey;
  final String name;
  final String stageId;
  final int index;
  final int? stars;
  final VoidCallback onTap;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final played = stars != null;
    final filled = stars ?? 0;
    final letter = played ? SocialStudyChrome.gradeLetter(filled) : null;
    const accent = SocialStudyChrome.seal;
    return SizedBox(
      key: ValueKey(nodeKey),
      width: _KoreanVocabularyTreeScreenState._nodeWidth,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              SizedBox(
                width: _KoreanVocabularyTreeScreenState._nodeWidth,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (letter != null)
                      OverflowBox(
                        maxWidth: 130,
                        maxHeight: 110,
                        child: Text(
                          letter,
                          key: ValueKey('korean-vocab-grade-$stageId'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: accent.withValues(alpha: 0.42),
                            fontSize: 100,
                            fontWeight: FontWeight.w900,
                            height: 0.8,
                          ),
                        ),
                      ),
                    Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SocialStudyChrome.paperCard.withValues(
                          alpha: 0.62,
                        ),
                        border: Border.all(color: accent, width: 3),
                      ),
                      child: Text(
                        '$index',
                        style: const TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      child: Row(
                        key: ValueKey('korean-vocab-stars-$stageId'),
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            Icon(
                              i < filled
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 13,
                              color: const Color(0xFFE0A106),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VocabRoutePainter extends CustomPainter {
  const _VocabRoutePainter({required this.points});

  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final point = points[i];
      final control = Offset(
        (previous.dx + point.dx) / 2,
        (previous.dy + point.dy) / 2,
      );
      path.quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = SocialStudyChrome.seal.withValues(alpha: 0.38),
    );
  }

  @override
  bool shouldRepaint(covariant _VocabRoutePainter oldDelegate) =>
      oldDelegate.points != points;
}
