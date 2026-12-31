/// 5층 오른쪽 문 — 「제2외국어관」 메인 허브.
///
/// 일본어 학습소(가나 입문 · 기초 어휘·회화 · JLPT 대비)와 한자 학습소(부수·획순·한일 비교)를
/// 모페스쿨 공용 2단 스플릿 워크북 템플릿([UnitSelectSplitView])으로 일관되게 구성한다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_progress.dart';
import 'package:morpheusmath/features/second_language/presentation/kana_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/reading_quiz_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/sentence_study_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/vocab_practice_screen.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/kana_script_guide_dialog.dart';
import 'package:morpheusmath/templates/unit_select/unit_select_split_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SecondLanguageSegmentId {
  intro('1단계 · 입문'),
  school('2단계 · 기초'),
  kanji('한자'),
  jlpt('3단계 · 실전');

  const SecondLanguageSegmentId(this.label);
  final String label;
}

class _RoadmapUnit {
  const _RoadmapUnit({
    required this.unit,
    required this.ready,
    required this.completed,
    this.locked = false,
  });

  final UnitSelectUnit unit;
  final bool ready;
  final bool completed;
  final bool locked;
}

class SecondLanguageHubScreen extends StatefulWidget {
  const SecondLanguageHubScreen({super.key, this.repository});

  static const route = '/classroom/second-language';

  final SecondLanguageRepository? repository;

  @override
  State<SecondLanguageHubScreen> createState() =>
      _SecondLanguageHubScreenState();
}

class _SecondLanguageHubScreenState extends State<SecondLanguageHubScreen> {
  SecondLanguageSegmentId _segment = SecondLanguageSegmentId.intro;
  String? _selectedUnitId;
  bool _developer = false;
  /// 개발자 계정이 「잠금해제」 칩을 꺼서 학생에게 보이는 순차 잠금을 미리 볼 때만 true.
  bool _previewStudentLocks = false;

  /// 개발자 계정은 칩을 누르지 않아도 처음부터 모든 단원이 열려 있다.
  bool get _sequenceUnlocked => _developer && !_previewStudentLocks;
  late final Future<SecondLanguageCatalog> _catalogFuture;

  @override
  void initState() {
    super.initState();
    _catalogFuture = (widget.repository ?? SecondLanguageRepository())
        .loadCatalog();
    _checkDeveloper();
  }

  Future<void> _checkDeveloper() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted && AdminConfig.isAdminFromPrefs(prefs)) {
        setState(() => _developer = true);
      }
    } catch (_) {
      // Standalone previews do not always install local account storage.
    }
  }

  Color get _accent => switch (_segment) {
    SecondLanguageSegmentId.intro => const Color(0xFF2B6CB0),
    SecondLanguageSegmentId.school => const Color(0xFF0F766E),
    SecondLanguageSegmentId.kanji => const Color(0xFF8B4513),
    SecondLanguageSegmentId.jlpt => const Color(0xFF6B21A8),
  };

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.lobbyFloor5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UnitSelectPalette.paper,
      appBar: AppBar(
        backgroundColor: SecondLanguageChrome.paper,
        foregroundColor: SecondLanguageChrome.ink,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
        actionsIconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
        titleTextStyle: SecondLanguageChrome.titleStyle,
        leading: IconButton(
          key: const ValueKey('second-lang-back'),
          tooltip: '5층으로 돌아가기',
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          '제2외국어관 · 일본어 · 한자',
          style: SecondLanguageChrome.titleStyle,
        ),
        actions: [
          if (_developer)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: FilterChip(
                key: const ValueKey('second-lang-bypass'),
                visualDensity: VisualDensity.compact,
                avatar: Icon(
                  _sequenceUnlocked
                      ? Icons.lock_open_rounded
                      : Icons.lock_outline_rounded,
                  size: 16,
                  color: _sequenceUnlocked
                      ? Colors.white
                      : SecondLanguageChrome.ink,
                ),
                label: const Text('잠금해제'),
                labelStyle: TextStyle(
                  fontSize: 12,
                  color: _sequenceUnlocked
                      ? Colors.white
                      : SecondLanguageChrome.ink,
                  fontWeight: FontWeight.w700,
                ),
                backgroundColor: SecondLanguageChrome.paperDeep,
                selectedColor: SecondLanguageChrome.seal,
                checkmarkColor: Colors.white,
                side: const BorderSide(color: SecondLanguageChrome.line),
                selected: _sequenceUnlocked,
                onSelected: (value) =>
                    setState(() => _previewStudentLocks = !value),
              ),
            ),
          IconButton(
            key: const ValueKey('second-lang-script-guide'),
            tooltip: '히라가나·가타카나 왜 두 문자일까?',
            color: SecondLanguageChrome.ink,
            onPressed: () => showKanaTwoScriptsGuideDialog(context),
            icon: const Icon(Icons.auto_stories_outlined),
          ),
          FutureBuilder<SecondLanguageCatalog>(
            future: _catalogFuture,
            builder: (context, snapshot) {
              final catalog = snapshot.data;
              return IconButton(
                tooltip: '가나 도감',
                icon: const Icon(Icons.collections_bookmark_outlined),
                color: SecondLanguageChrome.ink,
                onPressed: catalog == null
                    ? null
                    : () => _showKanaCollection(context, catalog.kanaUnits),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<SecondLanguageCatalog>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '제2외국어관 단원 데이터를 불러오지 못했어요.',

                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final catalog = snapshot.data!;
          final roadmap = _buildRoadmap(context, catalog);
          _registerPasses(roadmap);
          final units = roadmap[_segment]!;
          final ready = roadmap.values
              .expand((entries) => entries)
              .where((entry) => entry.ready)
              .toList(growable: false);
          final completeCount = ready.where((entry) => entry.completed).length;

          return UnitSelectSplitView(
                  accentColor: _accent,
                  segments: [
                    for (final seg in SecondLanguageSegmentId.values)
                      UnitSelectSegment(id: seg, label: seg.label),
                  ],
                  selectedSegment: _segment,
                  onSegmentChanged: (seg) {
                    if (seg is SecondLanguageSegmentId) {
                      setState(() {
                        _segment = seg;
                        _selectedUnitId = null;
                      });
                    }
                  },
                  selectedUnitId: _selectedUnitId,
                  listTitle: _segment.label,
                  listMeta:
                      '${units.where((entry) => entry.completed).length}/${units.where((entry) => entry.ready).length} 완료',
                  legend: switch (_segment) {
                    SecondLanguageSegmentId.intro => '가나 모양·발음부터 기초 인사와 숫자까지',
                    SecondLanguageSegmentId.school => '중·고등 교과서 일본어 문형과 회화',
                    SecondLanguageSegmentId.kanji => '기초 한자 32단원 · 부수·획순·한일 비교',
                    SecondLanguageSegmentId.jlpt => '급수별 영역 훈련·통합 모의고사',
                  },
                  units: [
                    for (var i = 0; i < units.length; i++)
                      _displayTile(units[i], i + 1),
                  ],
                  actions: [
                    _compactProgress(
                      context,
                      roadmap,
                      completeCount,
                      ready.length,
                    ),
                  ],
                  onRefresh: () => setState(() {}),
                );
        },
      ),
    );
  }

  Map<SecondLanguageSegmentId, List<_RoadmapUnit>> _buildRoadmap(
    BuildContext context,
    SecondLanguageCatalog catalog,
  ) {
    bool isDone(String id, String part) =>
        SecondLanguageProgress.isDone(context, id, part);
    bool studyOrQuiz(String id) =>
        isDone(id, SecondLanguageProgress.partStudy) ||
        isDone(id, SecondLanguageProgress.partQuiz);

    final kana = [
      for (final unit in catalog.kanaUnits)
        _RoadmapUnit(
          unit: _kanaUnitTile(context, unit),
          ready: unit.isReady,
          completed: unit.reviewWords.length >= 4
              ? SecondLanguageProgress.bossStars(
                      SecondLanguageProgress.scoreOf(
                        context,
                        '${unit.id}_boss',
                        SecondLanguageProgress.partQuiz,
                      ),
                    ) >
                    0
              : studyOrQuiz(unit.id),
        ),
    ];
    final vocab = [
      for (final unit in catalog.vocabUnits)
        _RoadmapUnit(
          unit: _vocabUnitTile(context, unit),
          ready: unit.isReady,
          completed: studyOrQuiz(unit.id),
        ),
    ];
    final school = vocab
        .where((entry) => entry.unit.id.startsWith('school_'))
        .toList();
    final kanji = [
      for (final unit in catalog.kanjiUnits)
        _RoadmapUnit(
          unit: _kanjiUnitTile(context, unit),
          ready: unit.isReady,
          completed: studyOrQuiz(unit.id),
        ),
    ];
    final intro = [
      ...kana,
      ...vocab.where((entry) => !entry.unit.id.startsWith('school_')),
    ];
    // 「2단계 · 기초」는 교과서 문형 단원만, 기초 한자는 별도 「한자」 탭에 둔다.
    var nextOpen = true;

    /// 이미 완료한 단원 뒤의 미완료 단원부터 잠근다.
    /// [continueChain]이 false면 그 목록의 첫 단원부터 새로 순서를 센다.
    List<_RoadmapUnit> applySequence(
      List<_RoadmapUnit> entries, {
      bool continueChain = true,
    }) {
      if (!continueChain) nextOpen = true;
      return [
        for (final entry in entries)
          (() {
            final locked = entry.ready && !nextOpen && !_sequenceUnlocked;
            if (entry.ready && !entry.completed) nextOpen = false;
            return _RoadmapUnit(
              unit: entry.unit,
              ready: entry.ready,
              completed: entry.completed,
              locked: locked,
            );
          })(),
      ];
    }

    return {
      SecondLanguageSegmentId.intro: applySequence(intro),
      SecondLanguageSegmentId.school: applySequence(school),
      // 한자 탭은 기초 문형 진도와 별개로 첫 단원부터 순서대로 연다.
      SecondLanguageSegmentId.kanji: applySequence(kanji, continueChain: false),
      SecondLanguageSegmentId.jlpt: [
        for (final track in catalog.jlptTracks)
          _RoadmapUnit(
            unit: _jlptTrackTile(context, track),
            ready: track.isReady && track.questions.isNotEmpty,
            completed: isDone(track.id, SecondLanguageProgress.partQuiz),
          ),
      ],
    };
  }

  /// 단계 탭과 같은 줄 오른쪽에 들어가는 콤팩트 진도 + 이어서 하기.
  Widget _compactProgress(
    BuildContext context,
    Map<SecondLanguageSegmentId, List<_RoadmapUnit>> roadmap,
    int completed,
    int total,
  ) {
    (SecondLanguageSegmentId, _RoadmapUnit)? next;
    findNext:
    for (final segment in SecondLanguageSegmentId.values) {
      for (final entry in roadmap[segment]!) {
        if (entry.ready &&
            !entry.completed &&
            !entry.locked &&
            entry.unit.stages.isNotEmpty) {
          next = (segment, entry);
          break findNext;
        }
      }
    }
    final target = next;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: target == null
              ? '전체 진척도 $completed/$total'
              : '전체 진척도 $completed/$total · 다음: ${target.$2.unit.title}',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : completed / total,
                    minHeight: 6,
                    color: _accent,
                    backgroundColor: UnitSelectPalette.segment,
                    semanticsLabel: '전체 단원 진척도',
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$completed/$total',
                key: const ValueKey('second-lang-progress-text'),
                style: const TextStyle(
                  color: UnitSelectPalette.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        FilledButton.icon(
          key: const ValueKey('second-lang-continue'),
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            backgroundColor: _accent,
          ),
          onPressed: target == null
              ? null
              : () => _continueCourse(context, target.$1, target.$2.unit),
          icon: const Icon(Icons.play_arrow_rounded, size: 18),
          label: const Text('이어서 하기'),
        ),
      ],
    );
  }

  Future<void> _continueCourse(
    BuildContext context,
    SecondLanguageSegmentId segment,
    UnitSelectUnit unit,
  ) async {
    setState(() {
      _segment = segment;
      _selectedUnitId = unit.id;
    });
    final nextStage = unit.stages.firstWhere(
      (stage) => !stage.completed,
      orElse: () => unit.stages.last,
    );
    await nextStage.onOpen(context);
    if (mounted) setState(() {});
  }

  /// 단원 id → 그 단원이 속한 이용권. 목록을 읽을 때 채운다.
  final Map<String, LearningPassSubject> _passOfUnit = {};

  void _registerPasses(
    Map<SecondLanguageSegmentId, List<_RoadmapUnit>> roadmap,
  ) {
    Map<String, String> titles(SecondLanguageSegmentId seg) => {
      for (final e in roadmap[seg]!)
        if (e.ready) e.unit.id: e.unit.title,
    };
    final passes = japanesePasses(
      intro: titles(SecondLanguageSegmentId.intro),
      school: titles(SecondLanguageSegmentId.school),
      kanji: titles(SecondLanguageSegmentId.kanji),
      jlpt: titles(SecondLanguageSegmentId.jlpt),
    );
    final segs = [
      SecondLanguageSegmentId.intro,
      SecondLanguageSegmentId.school,
      SecondLanguageSegmentId.kanji,
      SecondLanguageSegmentId.jlpt,
    ];
    for (final (i, seg) in segs.indexed) {
      LearningPassCatalog.register(passes[i]);
      for (final e in roadmap[seg]!) {
        _passOfUnit[e.unit.id] = passes[i];
      }
    }
  }

  /// 맛보기 단원(입문 앞 2단원, 나머지 앞 1단원)은 바로 열고,
  /// 이후 단원은 단원 이용권이나 전단원 이용권이 있어야 연다.
  Future<bool> _gateUnit(BuildContext ctx, String unitId) async {
    final pass = _passOfUnit[unitId];
    if (pass == null || !pass.containsUnit(unitId)) return true;
    final started =
        SecondLanguageProgress.isDone(
          ctx,
          unitId,
          SecondLanguageProgress.partStudy,
        ) ||
        SecondLanguageProgress.isDone(
          ctx,
          unitId,
          SecondLanguageProgress.partQuiz,
        );
    return ensureLearningPassUnit(
      ctx,
      subject: pass,
      unitId: unitId,
      started: started,
      accent: _accent,
    );
  }

  UnitSelectUnit _displayTile(_RoadmapUnit entry, int number) {
    final unit = entry.unit;
    return UnitSelectUnit(
      id: unit.id,
      number: number,
      title: unit.title,
      eyebrow: entry.locked ? '잠김 · 앞 단원 완료 후 학습 가능' : unit.eyebrow,
      summary: unit.summary,
      stages: entry.locked
          ? [
              for (final stage in unit.stages)
                UnitSelectStage(
                  id: stage.id,
                  title: stage.title,
                  description: '앞 단원을 먼저 완료하면 열려요.',
                  icon: Icons.lock_outline,
                  completed: false,
                  statusLabel: '잠김',
                  tone: UnitSelectChipTone.todo,
                  onOpen: (ctx) async {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('앞 단원을 먼저 완료해 주세요.')),
                    );
                  },
                ),
            ]
          : [
              for (final stage in unit.stages)
                UnitSelectStage(
                  id: stage.id,
                  title: stage.title,
                  description: stage.description,
                  icon: stage.icon,
                  completed: stage.completed,
                  statusLabel: stage.statusLabel,
                  tone: stage.tone,
                  onOpen: (ctx) async {
                    if (!await _gateUnit(ctx, unit.id) || !ctx.mounted) return;
                    await stage.onOpen(ctx);
                  },
                ),
            ],
    );
  }

  Future<void> _showKanaCollection(
    BuildContext context,
    List<KanaUnit> kanaUnits,
  ) async {
    final ready = kanaUnits.where((unit) => unit.isReady).toList();
    final stars = <String, int>{
      for (final unit in ready)
        unit.id: SecondLanguageProgress.bossStars(
          SecondLanguageProgress.scoreOf(
            context,
            '${unit.id}_boss',
            SecondLanguageProgress.partQuiz,
          ),
        ),
    };
    bool collected(KanaUnit unit) => unit.reviewWords.length >= 4
        ? stars[unit.id]! > 0
        : SecondLanguageProgress.isDone(
                context,
                unit.id,
                SecondLanguageProgress.partStudy,
              ) ||
              SecondLanguageProgress.isDone(
                context,
                unit.id,
                SecondLanguageProgress.partQuiz,
              );

    final count = ready
        .where(collected)
        .fold(0, (sum, unit) => sum + unit.characters.length);
    final total = ready.fold(0, (sum, unit) => sum + unit.characters.length);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('가나 도감 · $count/$total자'),
        content: SizedBox(
          width: 480,
          height: 300,
          child: ListView(
            children: [
              const Text('보스가 있는 행은 별을 하나 이상 획득하면 수집돼요.'),
              const SizedBox(height: 8),
              for (final script in KanaScript.values) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    script.labelKo,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                for (final unit in ready.where((unit) => unit.script == script))
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      collected(unit) ? Icons.check_circle : Icons.lock_outline,
                      color: collected(unit)
                          ? _accent
                          : UnitSelectPalette.inkSoft,
                    ),
                    title: Text(
                      unit.characters.map((entry) => entry.char).join('  '),
                    ),
                    subtitle: Text(collected(unit) ? '수집 완료' : '아직 미수집'),
                    trailing: stars[unit.id]! > 0
                        ? Text(List.filled(stars[unit.id]!, '★').join())
                        : null,
                  ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  UnitSelectUnit _kanaUnitTile(BuildContext context, KanaUnit unit) {
    final studyStatus = SecondLanguageProgress.statusOf(
      context,
      unit.id,
      SecondLanguageProgress.partStudy,
      unit.isReady ? '학습 가능' : '확장 예정',
    );
    final quizStatus = SecondLanguageProgress.statusOf(
      context,
      unit.id,
      SecondLanguageProgress.partQuiz,
      unit.isReady ? '풀이 가능' : '확장 예정',
    );

    final boss = SecondLanguageRepository.buildKanaBossQuiz(unit);
    return UnitSelectUnit(
      id: unit.id,
      number: unit.number,
      title: unit.title,
      eyebrow: '${unit.script.labelKo} · ${unit.characters.length}자',
      summary: unit.summary,
      stages: [
        UnitSelectStage(
          id: '${unit.id}-study',
          title: '쓰기 · 듣기 · 말하기 학습',
          description: '획순 따라쓰기, 원어민 TTS(1.0x/0.65x), 녹음 발음 비교를 한 번에 익혀요.',
          icon: Icons.draw_rounded,
          completed: studyStatus == '학습 완료',
          statusLabel: studyStatus,
          tone: studyStatus == '학습 완료'
              ? UnitSelectChipTone.done
              : UnitSelectChipTone.todo,
          onOpen: (ctx) async {
            if (!unit.isReady) {
              _showComingSoon(ctx, unit.title);
              return;
            }
            await Navigator.of(ctx).push<bool>(
              MaterialPageRoute(builder: (_) => KanaStudyScreen(unit: unit)),
            );
          },
        ),
        UnitSelectStage(
          id: '${unit.id}-quiz',
          title: '읽기 · 듣기 퀴즈',
          description: '글자↔발음 매칭과 기초 단어 읽기를 4지선다로 점검해요.',
          icon: Icons.quiz_outlined,
          completed: quizStatus.startsWith('최고 '),
          statusLabel: quizStatus,
          tone: quizStatus.startsWith('최고 ')
              ? UnitSelectChipTone.score
              : UnitSelectChipTone.todo,
          onOpen: (ctx) async {
            if (!unit.isReady) {
              _showComingSoon(ctx, unit.title);
              return;
            }
            final items = SecondLanguageRepository.buildKanaQuiz(unit);
            await Navigator.of(ctx).push<bool>(
              MaterialPageRoute(
                builder: (_) => ReadingQuizScreen(
                  title: '${unit.title} · 읽기 퀴즈',
                  unitId: unit.id,
                  items: items,
                  accentColor: const Color(0xFF2B6CB0),
                ),
              ),
            );
          },
        ),
        if (unit.isReady && boss.isNotEmpty)
          _extraQuizStage(
            context,
            unitId: '${unit.id}_boss',
            title: '단어 읽기 미니 보스',
            description: '지금까지 배운 글자로 단어를 읽어 봐요.',
            items: boss,
            bossMode: true,
            accentColor: const Color(0xFF2B6CB0),
          ),
        if (unit.isReady && unit.questions.isNotEmpty)
          _extraQuizStage(
            context,
            unitId: '${unit.id}_twins',
            title: '쌍둥이 글자 집중 미션',
            description: '닮은 글자의 모양과 획 방향을 구분해요.',
            items: unit.questions,
            comparisonCards: unit.comparisonCards,
            accentColor: const Color(0xFF2B6CB0),
          ),
      ],
    );
  }

  UnitSelectUnit _kanjiUnitTile(BuildContext context, KanjiUnit unit) {
    final studyStatus = SecondLanguageProgress.statusOf(
      context,
      unit.id,
      SecondLanguageProgress.partStudy,
      unit.isReady ? '학습 가능' : '확장 예정',
    );
    final quizStatus = SecondLanguageProgress.statusOf(
      context,
      unit.id,
      SecondLanguageProgress.partQuiz,
      unit.isReady ? '풀이 가능' : '확장 예정',
    );

    return UnitSelectUnit(
      id: unit.id,
      number: unit.number,
      title: unit.title,
      eyebrow: '한자 학습소 · ${unit.entries.length}자',
      summary: unit.summary,
      stages: [
        UnitSelectStage(
          id: '${unit.id}-study',
          title: '부수 · 획순 · 한일 비교 학습',
          description: '한국 한자 훈음과 일본 음독·훈독을 비교하며 획순 따라쓰기와 발음을 익혀요.',
          icon: Icons.menu_book_rounded,
          completed: studyStatus == '학습 완료',
          statusLabel: studyStatus,
          tone: studyStatus == '학습 완료'
              ? UnitSelectChipTone.done
              : UnitSelectChipTone.todo,
          onOpen: (ctx) async {
            if (!unit.isReady) {
              _showComingSoon(ctx, unit.title);
              return;
            }
            await Navigator.of(ctx).push<bool>(
              MaterialPageRoute(builder: (_) => KanjiStudyScreen(unit: unit)),
            );
          },
        ),
        UnitSelectStage(
          id: '${unit.id}-quiz',
          title: '한자 읽기 · 훈독 퀴즈',
          description: '훈음과 일본 대표 훈독을 4지선다로 확인해요.',
          icon: Icons.quiz_outlined,
          completed: quizStatus.startsWith('최고 '),
          statusLabel: quizStatus,
          tone: quizStatus.startsWith('최고 ')
              ? UnitSelectChipTone.score
              : UnitSelectChipTone.todo,
          onOpen: (ctx) async {
            if (!unit.isReady) {
              _showComingSoon(ctx, unit.title);
              return;
            }
            final items = SecondLanguageRepository.buildKanjiQuiz(unit);
            await Navigator.of(ctx).push<bool>(
              MaterialPageRoute(
                builder: (_) => ReadingQuizScreen(
                  title: '${unit.title} · 한자 퀴즈',
                  unitId: unit.id,
                  items: items,
                  accentColor: const Color(0xFF8B4513),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  String _vocabCourseLabel(VocabConversationUnit unit) {
    if (!unit.id.startsWith('school_')) return '입문 회화';
    final match = RegExp(r'^school_ja_(\d+)$').firstMatch(unit.id);
    final idx = match != null ? int.tryParse(match.group(1)!) : null;
    if (idx != null && idx >= 7) return '고등 일본어';
    return '중등 생활 일본어';
  }

  UnitSelectUnit _vocabUnitTile(
    BuildContext context,
    VocabConversationUnit unit,
  ) {
    final studyStatus = SecondLanguageProgress.statusOf(
      context,
      unit.id,
      SecondLanguageProgress.partStudy,
      unit.isReady ? '학습 가능' : '확장 예정',
    );
    return UnitSelectUnit(
      id: unit.id,
      number: unit.number,
      title: unit.title,
      eyebrow:
          '${_vocabCourseLabel(unit)} · ${unit.words.length}표현',
      summary: unit.summary,
      stages: [
        UnitSelectStage(
          id: '${unit.id}-speak',
          title: unit.hasStepLesson
              ? '상황 대화 · 문형 · 문장 조합 Step 학습'
              : unit.conceptCards.isEmpty
              ? '듣고 따라 말하기'
              : '개념 정리 · 듣고 따라 말하기',
          description: '원어민 TTS와 내 녹음 발음을 비교하며 회화 표현을 연습해요.',
          icon: Icons.record_voice_over_rounded,
          completed: studyStatus == '학습 완료',
          statusLabel: studyStatus,
          tone: studyStatus == '학습 완료'
              ? UnitSelectChipTone.done
              : UnitSelectChipTone.todo,
          onOpen: (ctx) async {
            if (!unit.isReady) {
              _showComingSoon(ctx, unit.title);
              return;
            }
            await Navigator.of(ctx).push<bool>(
              MaterialPageRoute(
                builder: (_) => unit.hasStepLesson
                    ? SentenceStudyScreen(unit: unit)
                    : VocabPracticeScreen(unit: unit),
              ),
            );
          },
        ),
        if (unit.isReady && unit.questions.isNotEmpty)
          _extraQuizStage(
            context,
            unitId: unit.id,
            title: '표현 · 문형 확인 퀴즈',
            description: '배운 표현과 문형을 4지선다로 확인해요.',
            items: unit.questions,
            accentColor: const Color(0xFF0F766E),
          ),
      ],
    );
  }

  UnitSelectStage _extraQuizStage(
    BuildContext context, {
    required String unitId,
    required String title,
    required String description,
    required List<ReadingQuizItem> items,
    required Color accentColor,
    bool bossMode = false,
    List<LanguageGuideCard> comparisonCards = const [],
  }) {
    final status = SecondLanguageProgress.statusOf(
      context,
      unitId,
      SecondLanguageProgress.partQuiz,
      '풀이 가능',
    );
    final completed = bossMode
        ? SecondLanguageProgress.bossStars(
                SecondLanguageProgress.scoreOf(
                  context,
                  unitId,
                  SecondLanguageProgress.partQuiz,
                ),
              ) >
              0
        : status.startsWith('최고 ');
    return UnitSelectStage(
      id: '$unitId-quiz',
      title: title,
      description: description,
      icon: Icons.quiz_outlined,
      completed: completed,
      statusLabel: status,
      tone: completed ? UnitSelectChipTone.score : UnitSelectChipTone.todo,
      onOpen: (ctx) async {
        await Navigator.of(ctx).push<bool>(
          MaterialPageRoute(
            builder: (_) => ReadingQuizScreen(
              title: title,
              unitId: unitId,
              items: items,
              accentColor: accentColor,
              bossMode: bossMode,
              comparisonCards: comparisonCards,
            ),
          ),
        );
      },
    );
  }

  UnitSelectUnit _jlptTrackTile(BuildContext context, JlptLevelTrack track) {
    final quizStatus = SecondLanguageProgress.statusOf(
      context,
      track.id,
      SecondLanguageProgress.partQuiz,
      track.isReady ? '풀이 가능' : '확장 예정',
    );
    return UnitSelectUnit(
      id: track.id,
      number: track.number,
      title: track.title,
      eyebrow: 'JLPT ${track.level} · ${track.questions.length}문항',
      summary: track.summary,
      stages: [
        UnitSelectStage(
          id: '${track.id}-quiz',
          title: 'JLPT ${track.level} 실전 퀴즈',
          description: track.summary,
          icon: Icons.school_rounded,
          completed: quizStatus.startsWith('최고 '),
          statusLabel: quizStatus,
          tone: quizStatus.startsWith('최고 ')
              ? UnitSelectChipTone.score
              : UnitSelectChipTone.todo,
          onOpen: (ctx) async {
            if (!track.isReady || track.questions.isEmpty) {
              _showComingSoon(ctx, track.title);
              return;
            }
            await Navigator.of(ctx).push<bool>(
              MaterialPageRoute(
                builder: (_) => ReadingQuizScreen(
                  title: track.title,
                  unitId: track.id,
                  items: track.questions,
                  accentColor: const Color(0xFF6B21A8),
                  horongGuide: track.horongGuide,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _showComingSoon(BuildContext context, String title) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('"$title" 단원은 순차 확장 예정입니다.')));
  }
}
