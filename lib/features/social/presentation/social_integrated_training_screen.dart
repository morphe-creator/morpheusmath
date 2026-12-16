import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/star_recharge_entry_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/pannable_map_viewport.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/features/history/data/history_concept_notes.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/history/data/history_world_exam.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/history/presentation/history_wrong_note_screen.dart';
import 'package:morpheusmath/features/history/presentation/history_concept_note_save.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/social_assessment.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/data/social_manuscript_files.dart';
import 'package:morpheusmath/features/social/presentation/social_assessment_dialog.dart';
import 'package:morpheusmath/features/social/presentation/social_manuscript_save.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/social/sim_room/sim_room_screen.dart';
import 'package:morpheusmath/features/social/presentation/widgets/study_lock_dialog.dart';

/// 사회학습소 맵. 통합사회1·2의 영역을 자료 지도처럼 가로로 잇는다.
class SocialIntegratedTrainingScreen extends StatefulWidget {
  const SocialIntegratedTrainingScreen({super.key, this.world = false});

  /// true이면 같은 틀로 중등 세계사(HST3-) 학습 지도를 보여 준다.
  /// 통합사회 교재 칩·평가 표식은 숨기고, 이용권·나가기 경로를 세계사로 바꾼다.
  final bool world;

  @override
  State<SocialIntegratedTrainingScreen> createState() =>
      _SocialIntegratedTrainingScreenState();
}

class _SocialIntegratedTrainingScreenState
    extends State<SocialIntegratedTrainingScreen> {
  late final ScrollController _scrollController;
  var _book = SocialBook.int2;

  static const double _nodeSpacing = 136;
  static const double _zoneGap = 168;
  static const double _pathAmplitude = 42;
  static const double _mapStartPadding = 96;
  static const double _mapEndPadding = 150;

  List<SocialIntegratedArea> get _areas =>
      widget.world ? historyWorldAreas : _book.areas;

  String get _labelKo => widget.world ? historyWorldLabelKo : _book.labelKo;

  String get _mapSubtitle =>
      widget.world ? historyWorldMapSubtitle : _book.mapSubtitle;

  String get _leaveRoute =>
      widget.world ? AppRoutes.historyWorldClassroom : AppRoutes.classroomSocial;

  List<SocialIntegratedUnit> get _orderedUnits => [
    for (final area in _areas) ...area.units,
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  LessonMasteryStore? get _store {
    final container = lessonContainerOf(context);
    if (container == null) return null;
    try {
      return container.read(lessonMasteryStoreProvider);
    } on Object {
      return null;
    }
  }

  LessonTrack get _bookTrack => widget.world
      ? LessonTrack.historyWorld
      : _book == SocialBook.int1
      ? LessonTrack.socialInt1
      : LessonTrack.socialInt2;

  bool get _passOwned => _store?.ownsSocialTree(_bookTrack) ?? false;

  bool _bookHasPackedFiles(List<SocialManuscriptFile> Function(String) lookup) {
    for (final area in _areas) {
      for (final unit in area.units) {
        if (lookup(unit.id).isNotEmpty) return true;
      }
    }
    return false;
  }

  bool get _bookHasLearningPdf => _bookHasPackedFiles(socialManuscriptsFor);

  bool get _bookHasLearningWord =>
      _bookHasPackedFiles(socialWordManuscriptsFor);

  bool _canTakeManuscript(SocialIntegratedUnit unit) {
    final store = _store;
    if (store == null) return true;
    if (unit.number <= StarEconomy.freeLessonChapterCount) return true;
    return socialTreeOwned(store, unit.id);
  }

  void _openManuscripts(
    BuildContext dialogContext,
    SocialIntegratedUnit unit, {
    required bool word,
  }) {
    if (!_canTakeManuscript(unit)) {
      _tell('학습 자유이용권을 열면 이 단원의 학습 PDF와 Word를 받을 수 있어요.');
      return;
    }
    showSocialManuscriptSheet(
      dialogContext,
      unitTitle: unit.title,
      bookLabel: _labelKo,
      files: word
          ? socialWordManuscriptsFor(unit.id)
          : socialManuscriptsFor(unit.id),
      word: word,
    );
  }

  int? _bestStars(String unitId, LessonStage stage) =>
      _store?.bestStars(socialTrackOf(unitId), unitId, stage);

  bool _unitCleared(SocialIntegratedUnit unit) {
    if (unit.examQuestions.isNotEmpty) {
      final stars = _bestStars(unit.id, LessonStage.exam);
      return stars != null && LessonStarPolicy.canEnterNextConcept(stars);
    }
    final stars = _bestStars(unit.id, LessonStage.practice);
    return stars != null && LessonStarPolicy.canEnterNextConcept(stars);
  }

  SocialIntegratedUnit? _previousGatedUnit(SocialIntegratedUnit unit) {
    final index = _orderedUnits.indexWhere((item) => item.id == unit.id);
    if (index <= 0) return null;
    for (var i = index - 1; i >= 0; i--) {
      if (_orderedUnits[i].hasQuestions) return _orderedUnits[i];
    }
    return null;
  }

  String _lockedUnitMessage(SocialIntegratedUnit unit) {
    final previous = _previousGatedUnit(unit);
    if (previous == null) {
      return '이전 단원을 별 2개 이상으로 클리어하면 다음 단원이 열려요.';
    }

    final conceptStars = _bestStars(previous.id, LessonStage.concept) ?? 0;
    if (previous.practiceQuestions.isNotEmpty &&
        !LessonStarPolicy.canEnterPractice(conceptStars)) {
      return conceptStars == 0
          ? '이전 단원의 개념 정리를 먼저 클리어해야 해요. 그다음 연습문제를 별 2개 이상으로 클리어해 주세요.'
          : '이전 단원의 개념 정리는 완료했어요. 다음 단원으로 가려면 연습문제를 풀어 별 2개 이상을 받아야 해요.';
    }

    final practiceStars = _bestStars(previous.id, LessonStage.practice) ?? 0;
    if (previous.examQuestions.isNotEmpty &&
        !LessonStarPolicy.canEnterExam(practiceStars)) {
      return '이전 단원의 연습문제를 별 2개 이상으로 클리어해야 실전문제를 풀 수 있어요. 실전문제까지 클리어하면 다음 단원이 열려요.';
    }

    final finalStars = previous.examQuestions.isNotEmpty
        ? _bestStars(previous.id, LessonStage.exam) ?? 0
        : practiceStars;
    if (!LessonStarPolicy.canEnterNextConcept(finalStars)) {
      return previous.examQuestions.isNotEmpty
          ? '이전 단원의 실전문제를 별 2개 이상으로 클리어해야 다음 단원이 열려요.'
          : '이전 단원의 연습문제를 별 2개 이상으로 클리어해야 다음 단원이 열려요.';
    }
    return '이전 단원을 별 2개 이상으로 클리어하면 다음 단원이 열려요.';
  }

  bool _isUnitUnlocked(SocialIntegratedUnit unit) {
    final store = _store;
    final container = lessonContainerOf(context);
    final units = _orderedUnits;
    final index = units.indexWhere((item) => item.id == unit.id);
    if (index < 0) return false;
    // 위젯 테스트처럼 학습 컨테이너가 없는 경우에는 기존 콘텐츠 화면의
    // 독립 렌더링을 허용한다. 실제 앱은 main.dart의 ProviderScope를 반드시 사용한다.
    if (store == null || container == null) return true;
    final prefs = container.read(sharedPreferencesProvider);
    // 관리자·선생님 도구 권한은 학습 순서를 건너뛰지 않는다. 순서 예외는
    // 사용자가 명시적으로 산 트리 이용권 또는 개별 해금뿐이다.
    if (_passOwned ||
        ContentProgression.isDirectlyUnlocked(prefs, unit.id)) {
      return true;
    }
    if (index <= 0) return index == 0;
    for (var i = index - 1; i >= 0; i--) {
      if (!units[i].hasQuestions) continue;
      return _unitCleared(units[i]);
    }
    return true;
  }

  void _selectBook(SocialBook book) {
    if (_book == book) return;
    setState(() => _book = book);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  bool _practiceOpen(SocialIntegratedUnit unit) {
    if (unit.practiceQuestions.isEmpty) return false;
    if (_passOwned) return true;
    return LessonStarPolicy.canEnterPractice(
      _bestStars(unit.id, LessonStage.concept) ?? 0,
    );
  }

  bool _examOpen(SocialIntegratedUnit unit) {
    if (unit.examQuestions.isEmpty) return false;
    if (_passOwned) return true;
    return LessonStarPolicy.canEnterExam(
      _bestStars(unit.id, LessonStage.practice) ?? 0,
    );
  }

  void _tell(String message) {
    StudyLockDialog.show(
      context,
      message: message,
      confirmLabel: '확인',
    );
  }

  String get _packageLine {
    final parts = <String>[
      if (_bookHasLearningPdf) '학습 PDF',
      if (_bookHasLearningWord) 'Word',
    ];
    if (parts.isEmpty) return '';
    final names = parts.length == 2 ? '${parts[0]}와 ${parts[1]}' : parts.single;
    return '$names 파일을 포함한 패키지입니다.\n';
  }

  String _passPitch({required int cost, required int red}) {
    final freeFiles = _bookHasLearningPdf || _bookHasLearningWord
        ? '1단원과 2단원은 이용권 없이도 하늘별이 차감되지 않고, PDF와 Word를 받을 수 있습니다.\n'
        : '1단원과 2단원은 이용권 없이도 하늘별이 차감되지 않습니다.\n';
    return '만능별 $cost개로 $_labelKo 학습 자유이용권을 엽니다.\n'
        '$_packageLine'
        '${widget.world ? '이 트리' : '이 책'}의 문제를 이용할 때 하늘별이 차감되지 않습니다.\n'
        '개념 별, 연습 별 개수와 상관없이 연습문제와 실전문제로 들어갈 수 있습니다.\n'
        '$freeFiles\n'
        '가지고 있는 만능별: $red개';
  }

  String _passStatusMessage(String lead) {
    final files = _packageLine.isEmpty ? '' : ' 학습 PDF와 Word 파일을 받을 수 있어요.';
    return '$lead '
        '문제를 이용할 때 하늘별이 차감되지 않고, '
        '연습문제와 실전문제는 별 개수와 상관없이 열립니다.$files';
  }

  String get _passOwnedMessage =>
      _passStatusMessage('$_labelKo 학습 자유이용권을 이용 중이에요.');

  String get _passOpenedMessage =>
      _passStatusMessage('$_labelKo 학습 자유이용권을 열었어요.');

  Future<void> _buyTree() async {
    final container = lessonContainerOf(context);
    if (container == null) return;
    final store = container.read(lessonMasteryStoreProvider);
    if (store.ownsSocialTree(_bookTrack)) {
      _tell(_passOwnedMessage);
      return;
    }
    final cost = widget.world
        ? StarEconomy.curriculumTreePassRedCost
        : StarEconomy.socialTreePassRedCost;
    final red = container.read(gamificationRepositoryProvider).redStars;
    final buy = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: SocialStudyChrome.paperCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SocialStudyChrome.line),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 440,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$_labelKo 학습 자유이용권',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      _passPitch(cost: cost, red: red),
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: TextButton.styleFrom(
                          foregroundColor: SocialStudyChrome.ink,
                        ),
                        child: const Text('닫기'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('social-tree-confirm'),
                        onPressed: () => Navigator.pop(ctx, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: SocialStudyChrome.seal,
                          foregroundColor: Colors.white,
                        ),
                        child: Text('만능별 $cost개'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (buy != true || !mounted) return;
    var wallet = container.read(gamificationRepositoryProvider);
    if (wallet.redStars < cost) {
      // 공용 충전 · 광고 · 교환 창으로 바로 채울 수 있게 한다.
      final filled = await showStarRechargeSheet(
        context,
        kind: StarKind.red,
        needed: cost,
      );
      if (!mounted) return;
      if (!filled ||
          container.read(gamificationRepositoryProvider).redStars < cost) {
        _tell('만능별이 부족합니다. 광고보기 또는 상점에서 충전하세요.');
        return;
      }
    }
    wallet = container.read(gamificationRepositoryProvider);
    // 로그인한 계정인데 서버에 닿지 않으면 이용권이 이 기기에만 저장된다. 먼저 알리고 선택하게 한다.
    final cloud = container.read(cloudSyncServiceProvider);
    if (cloud.isCloudAvailable && !await cloud.isServerReachable()) {
      if (!mounted) return;
      final goOn = await _confirmOfflinePurchase();
      if (goOn != true || !mounted) return;
    }
    final ok = await store.purchaseSocialTree(_bookTrack, wallet);
    container.invalidate(gamificationRepositoryProvider);
    container.invalidate(lessonMasteryStoreProvider);
    // 이용권을 계정(Firestore)에 올린다. 실패해도 기기에 남고 다음 동기화 때 다시 올린다.
    if (ok) cloud.pushTreePasses().ignore();
    if (!mounted) return;
    setState(() {});
    _tell(ok ? _passOpenedMessage : '구매에 실패했습니다. 다시 시도해 주세요.');
  }

  Future<bool?> _confirmOfflinePurchase() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: SocialStudyChrome.paperCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SocialStudyChrome.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '인터넷(와이파이) 연결을 확인해 주세요. 연결되지 않은 상태로 구매하면 다른 기기에서는 이용권이 보이지 않을 수 있어요.',
                key: ValueKey('social-tree-offline-warning'),
                style: TextStyle(
                  color: SocialStudyChrome.ink,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: TextButton.styleFrom(
                        foregroundColor: SocialStudyChrome.ink,
                      ),
                      child: const Text('취소'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('social-tree-offline-continue'),
                      onPressed: () => Navigator.pop(ctx, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: SocialStudyChrome.seal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('계속 구매'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<double> _zoneStarts() {
    final starts = <double>[];
    var x = _mapStartPadding;
    for (final area in _areas) {
      starts.add(x);
      x += math.max(area.units.length, 1) * _nodeSpacing + _zoneGap;
    }
    return starts;
  }

  double get _mapWidth {
    final starts = _zoneStarts();
    if (starts.isEmpty) return 400;
    final last = _areas.last;
    final base =
        starts.last +
        math.max(last.units.length, 1) * _nodeSpacing +
        _mapEndPadding;
    return base + (_nodeSpacing + 28) * 2 + 80;
  }

  Offset _nodePoint(int areaIndex, int localIndex, double height) {
    final x = _zoneStarts()[areaIndex] + localIndex * _nodeSpacing;
    final wave = math.sin(localIndex * 0.7 + areaIndex * 0.4 + 0.3);
    return Offset(x, height * 0.54 + wave * _pathAmplitude);
  }

  List<Offset> _allPoints(double height) {
    final points = <Offset>[];
    for (var z = 0; z < _areas.length; z++) {
      for (var i = 0; i < _areas[z].units.length; i++) {
        points.add(_nodePoint(z, i, height));
      }
    }
    return points;
  }

  /// 중간평가는 책의 분기 단원 사이, 기말·통합평가는 마지막 단원 뒤에 둔다.
  Map<SocialAssessmentKind, Offset> _assessmentMarks(double height) {
    // 세계사 트리는 아직 중간·기말·통합평가가 없다.
    if (widget.world) return const {};
    final points = _allPoints(height);
    final leftNumber = socialAssessmentMidtermLast(_book);
    final rightNumber = leftNumber + 1;
    Offset? left;
    Offset? right;
    Offset? tail;
    var index = 0;
    for (final area in _areas) {
      for (final unit in area.units) {
        if (index >= points.length) break;
        if (unit.number == leftNumber) left = points[index];
        if (unit.number == rightNumber) right = points[index];
        tail = points[index];
        index += 1;
      }
    }
    if (left == null || right == null || tail == null) return const {};
    final step = _nodeSpacing + 28;
    return {
      SocialAssessmentKind.midterm: Offset(
        (left.dx + right.dx) / 2,
        (left.dy + right.dy) / 2,
      ),
      SocialAssessmentKind.finalExam: Offset(tail.dx + step, height * 0.50),
      SocialAssessmentKind.integrated: Offset(
        tail.dx + step * 2,
        height * 0.58,
      ),
    };
  }

  List<Offset> _pathPoints(double height) {
    final points = _allPoints(height);
    final marks = _assessmentMarks(height);
    if (marks.length < 3) return points;
    final splitAt = socialAssessmentMidtermLast(_book) + 1;
    var insertAt = points.length;
    var index = 0;
    for (final area in _areas) {
      for (final unit in area.units) {
        if (unit.number == splitAt) insertAt = index;
        index += 1;
      }
    }
    return [
      ...points.take(insertAt),
      marks[SocialAssessmentKind.midterm]!,
      ...points.skip(insertAt),
      marks[SocialAssessmentKind.finalExam]!,
      marks[SocialAssessmentKind.integrated]!,
    ];
  }

  Color _accentOf(SocialIntegratedUnit unit) {
    for (final area in _areas) {
      if (area.title == unit.areaTitle) return Color(area.accentValue);
    }
    return SocialStudyChrome.seal;
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_leaveRoute);
    }
  }

  void _openNotes(SocialIntegratedUnit unit) {
    Navigator.of(context).pop();
    context.push('${socialRouteBaseOf(unit.id)}/notes?unit=${unit.id}').then((
      _,
    ) {
      if (mounted) setState(() {});
    });
  }

  void _openLayer(SocialIntegratedUnit unit, SocialProblemLayer layer) {
    Navigator.of(context).pop();
    context
        .push(
          '${socialRouteBaseOf(unit.id)}/quiz?unit=${unit.id}&layer=${layer.name}',
        )
        .then((_) {
          if (mounted) setState(() {});
        });
  }

  void _openAssessment(SocialAssessmentKind kind) {
    showSocialAssessmentDialog(
      context: context,
      book: _book,
      kind: kind,
      blueStars: _blueStars,
      onStart: (layer, unitIds, count) {
        final uri = Uri(
          path: '${AppRoutes.socialIntegrated}/quiz',
          queryParameters: {
            'assessment': kind.id,
            'layer': layer.name,
            'units': unitIds.join(','),
            'count': '$count',
          },
        );
        context.push(uri.toString()).then((_) {
          if (mounted) setState(() {});
        });
      },
    );
  }

  int get _blueStars {
    final container = lessonContainerOf(context);
    if (container == null) return 0;
    try {
      return container.read(gamificationRepositoryProvider).blueStars;
    } on Object {
      return 0;
    }
  }

  int get _redStars {
    final container = lessonContainerOf(context);
    if (container == null) return 0;
    try {
      return container.read(gamificationRepositoryProvider).redStars;
    } on Object {
      return 0;
    }
  }

  void _showUnit(SocialIntegratedUnit unit) {
    if (!_isUnitUnlocked(unit)) {
      _tell(_lockedUnitMessage(unit));
      return;
    }
    final accent = _accentOf(unit);
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xFF2A241C).withValues(alpha: 0.46),
      builder: (ctx) {
        return Dialog(
          backgroundColor: SocialStudyChrome.paperCard,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 28,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: SocialStudyChrome.line),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          '${unit.number}단원 · ${unit.areaTitle}',
                          key: ValueKey('social-unit-area-${unit.id}'),
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (socialWordManuscriptsFor(unit.id).isNotEmpty)
                        // Word는 선생님 구독·관리자만(canUseTeacherTools). 학생은 PDF만.
                        Builder(
                          builder: (c) => _canSeeWordButton(c)
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: _ManuscriptReceiveButton(
                                    buttonKey: 'social-word-${unit.id}',
                                    label: 'Word 파일받기',
                                    icon: Icons.description_outlined,
                                    onPressed: () =>
                                        _openManuscripts(ctx, unit, word: true),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      if (socialManuscriptsFor(unit.id).isNotEmpty) ...[
                        const SizedBox(width: 6),
                        _ManuscriptReceiveButton(
                          buttonKey: 'social-pdf-${unit.id}',
                          label: 'PDF 파일받기',
                          icon: Icons.picture_as_pdf_outlined,
                          onPressed: () =>
                              _openManuscripts(ctx, unit, word: false),
                        ),
                      ],
                      if (widget.world && historyHasConceptNote(unit.id))
                        Builder(
                          builder: (c) => _hasProviderScope(c)
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: _HistoryWorldPdfButton(unit: unit),
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_bestStars(unit.id, LessonStage.concept) != null) ...[
                    AchievementStarRow(
                      stars: _bestStars(unit.id, LessonStage.concept)!,
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    unit.title,
                    key: ValueKey('social-unit-title-${unit.id}'),
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                  ),
                  if (unit.curriculumTitle != unit.title) ...[
                    const SizedBox(height: 6),
                    Text(
                      unit.curriculumTitle,
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    unit.subtitle,
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _UnitLaunchRow(
                    notesReady: unit.hasNotes,
                    practiceCount: unit.practiceQuestions.length,
                    examCount: unit.examQuestions.length,
                    onNotes: unit.hasNotes ? () => _openNotes(unit) : null,
                    onPractice: unit.practiceQuestions.isEmpty
                        ? null
                        : () {
                            if (!_practiceOpen(unit)) {
                              _tell('연습문제로 가려면 개념문제에서 별 2개 이상이 필요해요.');
                              return;
                            }
                            _openLayer(unit, SocialProblemLayer.practice);
                          },
                    onExam: unit.examQuestions.isEmpty
                        ? null
                        : () {
                            if (!_examOpen(unit)) {
                              _tell('실전문제로 가려면 연습문제 정답률 90% 이상이 필요해요.');
                              return;
                            }
                            _openLayer(unit, SocialProblemLayer.exam);
                          },
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: SocialStudyChrome.inkSoft,
                    ),
                    child: const Text('닫기'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(_leaveRoute);
      },
      child: Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(
              painter: _AtlasPaperPainter(),
              child: SizedBox.expand(),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AtlasHeader(
                    onBack: _leave,
                    title: widget.world ? '역사학습소' : '사회학습소',
                    backTooltip: widget.world ? '세계사 교실' : '사회 교실',
                    subtitle: _mapSubtitle,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.world) ...[
                          HistoryWrongNoteHeaderButton(
                            classroom: HistoryWrongClassroom.world,
                            foreground: SocialStudyChrome.seal,
                            background: SocialStudyChrome.paperCard,
                            side: const BorderSide(
                              color: SocialStudyChrome.line,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            key: const ValueKey('history-world-exam-open'),
                            onPressed: () => context.push(
                              AppRoutes.curriculumExam,
                              extra: HistoryWorldExam.setupArgs(),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: SocialStudyChrome.seal,
                              backgroundColor: SocialStudyChrome.paperCard,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              side: const BorderSide(
                                color: SocialStudyChrome.line,
                              ),
                            ),
                            child: const Text(
                              '모의시험',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        // [sail_merchant_20261203] 사회 통합 시뮬레이션룸 입구
                        if (!widget.world) ...[
                          TextButton.icon(
                            key: const ValueKey('social-simroom-open'),
                            onPressed: () => Navigator.of(context).push(SocialSimRoomScreen.route()),
                            style: TextButton.styleFrom(
                              foregroundColor: SocialStudyChrome.seal,
                              backgroundColor: SocialStudyChrome.paperCard,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              side: const BorderSide(color: SocialStudyChrome.line),
                            ),
                            icon: const Icon(Icons.sailing_rounded, size: 16),
                            label: const Text(
                              '시뮬레이션룸',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        TextButton(
                          key: const ValueKey('social-tree-buy'),
                          onPressed: _buyTree,
                          style: TextButton.styleFrom(
                            foregroundColor: SocialStudyChrome.seal,
                            backgroundColor: SocialStudyChrome.paperCard,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            side: const BorderSide(
                              color: SocialStudyChrome.line,
                            ),
                          ),
                          child: Text(
                            _passOwned ? '이용권 이용 중' : '학습 자유이용권',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _SocialWalletChip(blue: _blueStars, red: _redStars),
                      ],
                    ),
                  ),
                  if (!widget.world)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 16, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final book in SocialBook.values) ...[
                            if (book != SocialBook.values.first)
                              const SizedBox(width: 6),
                            _BookChip(
                              book: book,
                              selected: book == _book,
                              onTap: () => _selectBook(book),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final height = math.max(constraints.maxHeight, 320.0);
                        final points = _pathPoints(height);
                        final starts = _zoneStarts();
                        final marks = _assessmentMarks(height);
                        return PannableMapViewport(
                          horizontalController: _scrollController,
                          horizontalPhysics: const BouncingScrollPhysics(),
                          child: SizedBox(
                            width: _mapWidth,
                            height: height,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  size: Size(_mapWidth, height),
                                  painter: _RoutePainter(
                                    nodeCount: points.length,
                                    xForIndex: (i) => points[i].dx,
                                    yForIndex: (i) => points[i].dy,
                                  ),
                                ),
                                for (var z = 0; z < _areas.length; z++)
                                  Positioned(
                                    left: starts[z] - 24,
                                    top: 8,
                                    child: _AreaBanner(area: _areas[z]),
                                  ),
                                for (var z = 0; z < _areas.length; z++)
                                  for (
                                    var i = 0;
                                    i < _areas[z].units.length;
                                    i++
                                  )
                                    Positioned(
                                      left: _nodePoint(z, i, height).dx - 58,
                                      top: _nodePoint(z, i, height).dy - 46,
                                      child: _UnitNode(
                                        unit: _areas[z].units[i],
                                        accent: Color(_areas[z].accentValue),
                                        unlocked: _isUnitUnlocked(
                                          _areas[z].units[i],
                                        ),
                                        stars: _bestStars(
                                          _areas[z].units[i].id,
                                          LessonStage.concept,
                                        ),
                                        onTap: () =>
                                            _showUnit(_areas[z].units[i]),
                                      ),
                                    ),
                                for (final entry in marks.entries)
                                  Positioned(
                                    left: entry.value.dx - 54,
                                    top: entry.value.dy - 22,
                                    child: _AssessmentMark(
                                      kind: entry.key,
                                      onTap: () => _openAssessment(entry.key),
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
      ),
    );
  }
}

class _BookChip extends StatelessWidget {
  const _BookChip({
    required this.book,
    required this.selected,
    required this.onTap,
  });

  final SocialBook book;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      key: ValueKey(
        book == SocialBook.int1 ? 'social-book-int1' : 'social-book-int2',
      ),
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: selected ? Colors.white : SocialStudyChrome.ink,
        backgroundColor: selected
            ? SocialStudyChrome.seal
            : SocialStudyChrome.paperCard,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: SocialStudyChrome.line),
      ),
      child: Text(
        book.labelKo,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

class _AtlasHeader extends StatelessWidget {
  const _AtlasHeader({
    required this.onBack,
    required this.title,
    required this.backTooltip,
    required this.subtitle,
    required this.trailing,
  });

  final VoidCallback onBack;
  final String title;
  final String backTooltip;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: backTooltip,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: SocialStudyChrome.ink,
            style: IconButton.styleFrom(
              backgroundColor: SocialStudyChrome.paperCard,
              side: const BorderSide(color: SocialStudyChrome.line),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _AreaBanner extends StatelessWidget {
  const _AreaBanner({required this.area});

  final SocialIntegratedArea area;

  @override
  Widget build(BuildContext context) {
    final accent = Color(area.accentValue);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SocialStudyChrome.paperCard.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.45)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                SocialStudyChrome.areaIcon(area.id),
                color: accent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      area.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      area.subtitle,
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManuscriptReceiveButton extends StatelessWidget {
  const _ManuscriptReceiveButton({
    required this.buttonKey,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String buttonKey;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8EFE2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: const BorderSide(color: SocialStudyChrome.seal, width: 1.1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey(buttonKey),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(7, 5, 8, 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: SocialStudyChrome.seal),
              const SizedBox(width: 3),
              Text(
                label,
                style: const TextStyle(
                  color: SocialStudyChrome.seal,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitLaunchRow extends StatelessWidget {
  const _UnitLaunchRow({
    required this.notesReady,
    required this.practiceCount,
    required this.examCount,
    required this.onNotes,
    required this.onPractice,
    required this.onExam,
  });

  final bool notesReady;
  final int practiceCount;
  final int examCount;
  final VoidCallback? onNotes;
  final VoidCallback? onPractice;
  final VoidCallback? onExam;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _PopupAction(
            title: '개념 정리',
            detail: notesReady ? null : '준비 중',
            color: SocialStudyChrome.seal,
            onPressed: onNotes,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PopupAction(
            title: '연습문제',
            detail: practiceCount > 0 ? '($practiceCount)' : '준비 중',
            color: SocialStudyChrome.peace,
            onPressed: onPractice,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PopupAction(
            title: '실전문제',
            detail: examCount > 0 ? '($examCount)' : '준비 중',
            color: SocialStudyChrome.justice,
            onPressed: onExam,
          ),
        ),
      ],
    );
  }
}

class _PopupAction extends StatelessWidget {
  const _PopupAction({
    required this.title,
    required this.detail,
    required this.color,
    required this.onPressed,
  });

  final String title;
  final String? detail;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        disabledBackgroundColor: SocialStudyChrome.paperDeep,
        disabledForegroundColor: SocialStudyChrome.inkSoft,
        minimumSize: const Size(0, 64),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          if (detail != null)
            Text(
              detail!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

class _SocialWalletChip extends StatelessWidget {
  const _SocialWalletChip({required this.blue, required this.red});

  final int blue;
  final int red;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('social-wallet'),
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
            const Icon(Icons.star_rounded, size: 16, color: Color(0xFF38BDF8)),
            const SizedBox(width: 2),
            Text(
              '하늘별 $blue',
              key: const ValueKey('social-blue-count'),
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.auto_awesome_rounded,
              size: 15,
              color: SocialStudyChrome.seal,
            ),
            const SizedBox(width: 2),
            Text(
              '만능별 $red',
              key: const ValueKey('social-red-count'),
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

class _UnitNode extends StatelessWidget {
  const _UnitNode({
    required this.unit,
    required this.accent,
    required this.unlocked,
    required this.stars,
    required this.onTap,
  });

  final SocialIntegratedUnit unit;
  final Color accent;
  final bool unlocked;
  final int? stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final open = unit.hasQuestions && unlocked;
    final ring = open ? accent : SocialStudyChrome.line;
    final played = stars != null;
    final filled = stars ?? 0;
    final letter = played ? SocialStudyChrome.gradeLetter(filled) : null;
    return SizedBox(
      key: ValueKey('social-unit-${unit.id}'),
      width: 116,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              SizedBox(
                width: 116,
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
                          key: ValueKey('social-grade-${unit.id}'),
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
                      key: ValueKey('social-node-circle-${unit.id}'),
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SocialStudyChrome.paperCard.withValues(
                          alpha: open ? 0.62 : 1,
                        ),
                        border: Border.all(color: ring, width: open ? 3 : 1.5),
                      ),
                      child: open
                          ? Text(
                              '${unit.number}',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                              ),
                            )
                          : const Icon(
                              Icons.lock_outline_rounded,
                              color: SocialStudyChrome.inkSoft,
                              size: 24,
                            ),
                    ),
                    if (open)
                      Positioned(
                        top: 0,
                        child: Row(
                          key: ValueKey('social-node-stars-${unit.id}'),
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
                unit.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: open
                      ? SocialStudyChrome.ink
                      : SocialStudyChrome.inkSoft,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssessmentMark extends StatelessWidget {
  const _AssessmentMark({required this.kind, required this.onTap});

  final SocialAssessmentKind kind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: ValueKey('social-assess-${kind.id}'),
      width: 108,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 108,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: SocialStudyChrome.paperCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SocialStudyChrome.seal, width: 2.5),
            ),
            child: Text(
              kind.labelKo,
              style: const TextStyle(
                color: SocialStudyChrome.seal,
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AtlasPaperPainter extends CustomPainter {
  const _AtlasPaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = SocialStudyChrome.paper,
    );
    final rule = Paint()
      ..color = SocialStudyChrome.line.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var y = 22.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    final globe = Paint()
      ..color = SocialStudyChrome.seal.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final center = Offset(size.width * 0.82, size.height * 0.42);
    final radius = math.min(size.width, size.height) * 0.22;
    canvas.drawCircle(center, radius, globe);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: radius * 0.72, height: radius * 2),
      globe,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      globe,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.nodeCount,
    required this.xForIndex,
    required this.yForIndex,
  });

  final int nodeCount;
  final double Function(int index) xForIndex;
  final double Function(int index) yForIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCount < 2) return;
    final path = Path();
    for (var i = 0; i < nodeCount; i++) {
      final point = Offset(xForIndex(i), yForIndex(i));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        final previous = Offset(xForIndex(i - 1), yForIndex(i - 1));
        final control = Offset(
          (previous.dx + point.dx) / 2,
          (previous.dy + point.dy) / 2,
        );
        path.quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
      }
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
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.nodeCount != nodeCount;
}

/// Word 받기 버튼은 선생님 구독·관리자에게만 보인다.
/// ProviderScope가 없으면(저장소 없는 위젯 테스트) [_canTakeManuscript]처럼 막지 않는다.
/// 실제 앱은 항상 ProviderScope 안에서 돈다.
bool _canSeeWordButton(BuildContext context) {
  final ProviderContainer c;
  try {
    c = ProviderScope.containerOf(context, listen: false);
  } on StateError {
    return true;
  }
  final email =
      c.read(googleAccountProvider)?.email ??
      c.read(googleAuthServiceProvider).currentAccount?.email;
  return TeacherEntitlement.canUseTeacherTools(
    email,
    c.read(sharedPreferencesProvider),
  );
}

/// ProviderScope가 없으면(저장소 없는 위젯 테스트) 서버 받기 버튼을 그리지 않는다.
/// 실제 앱은 항상 ProviderScope 안에서 돈다.
bool _hasProviderScope(BuildContext context) {
  try {
    ProviderScope.containerOf(context, listen: false);
    return true;
  } on StateError {
    return false;
  }
}

/// 중등 세계사 단원 개념정리 PDF 받기(처음은 무료, 다시 받기는 노랑별).
class _HistoryWorldPdfButton extends ConsumerWidget {
  const _HistoryWorldPdfButton({required this.unit});

  final SocialIntegratedUnit unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ManuscriptReceiveButton(
      buttonKey: 'history-world-pdf-${unit.id}',
      label: 'PDF 파일받기',
      icon: Icons.picture_as_pdf_outlined,
      onPressed: () =>
          showHistoryConceptNoteDialog(context, ref, levelId: unit.id),
    );
  }
}
