import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_album.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_concept_levels.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_pronunciation.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_album_screen.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_play_screen.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/hangul_level_list_screen.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_sub_levels.dart';
import 'package:morpheusmath/features/korean/presentation/korean_dictation_start_dialog.dart';
import 'package:morpheusmath/features/korean/presentation/korean_dictation_word_quiz_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_pronunciation_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_vocabulary_stats_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_wrong_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_situation_speech_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_word_choice_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_word_choice_levels.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_elementary_topic_screen.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';

/// 한글학습소 첫 화면.
///
/// 활동 판을 먼저 보여 주고, 활동을 누르면 그 활동의 단계 목록을 연다.
/// 1단계는 늘 열려 있고, 앞 단계를 80% 이상 맞히면 다음 단계가 열린다.
/// 틀린문제·개념 진행 저장은 예전 레벨 식별자(preschool, grade1, grade2)를
/// 그대로 써서 기존 기록과 이어진다.
/// 3~4학년군 주제는 이 교실에 넣지 않는다.
class KoreanHangulLearningScreen extends StatefulWidget {
  const KoreanHangulLearningScreen({super.key});

  @override
  State<KoreanHangulLearningScreen> createState() =>
      _KoreanHangulLearningScreenState();
}

/// 단계 화면에 넘길 예전 레벨 식별자. 틀린문제·개념 진행 기록에 쓴다.
String _legacyAgeFor(String activity, int level) {
  return switch (activity) {
    KoreanHangulActivity.concept => level <= 4 ? 'grade1' : 'grade2',
    KoreanHangulActivity.pronounce =>
      level <= 2
          ? 'preschool'
          : level <= 4
          ? 'grade1'
          : 'grade2',
    // 받아쓰기는 목록 번호(1, 2-1, 2-2 …)를 원래 단계(1~5)로 바꿔 본다.
    KoreanHangulActivity.dictation => switch (KoreanDictationSubLevels.stageAt(
      level,
    ).level) {
      <= 1 => 'preschool',
      <= 3 => 'grade1',
      _ => 'grade2',
    },
    KoreanHangulActivity.word =>
      level <= 1
          ? 'preschool'
          : level <= 2
          ? 'grade1'
          : 'grade2',
    _ => level <= 2 ? 'grade1' : 'grade2',
  };
}

const _speechLevels = <HangulLevelSpec>[
  HangulLevelSpec(title: '인사와 고마운 말', subtitle: '만나면 인사하고, 도움을 받으면 고맙다고 말해요.'),
  HangulLevelSpec(title: '상대에 맞는 말', subtitle: '누구에게 어떤 상황에서 말하는지 살펴 골라요.'),
  HangulLevelSpec(title: '심화 상황', subtitle: '사과·부탁·위로처럼 조금 더 어려운 상황이에요.'),
];

class _KoreanHangulLearningScreenState
    extends State<KoreanHangulLearningScreen> {
  KoreanHangulLevelProgress? _progress;

  /// 단계 화면이 결과를 알려 주면 저장이 끝날 때까지 이 값을 기다린다.
  Future<void>? _pendingRecord;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final progress = _progress ?? await KoreanHangulLevelProgress.load();
    if (!mounted) return;
    setState(() => _progress = progress);
  }

  void _back() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(AppRoutes.childrenLearning);
    }
  }

  /// 단계 화면에 넘길 결과 콜백.
  void Function(int correct, int total) _recorder(String activity, int level) {
    return (correct, total) {
      _pendingRecord = () async {
        final progress = _progress ?? await KoreanHangulLevelProgress.load();
        _progress = progress;
        await progress.record(
          activity: activity,
          level: level,
          correct: correct,
          total: total,
        );
      }();
    };
  }

  /// 단계 화면을 열고, 닫힌 뒤 결과 저장까지 기다린다.
  Future<void> _pushLevel(Widget screen) async {
    _pendingRecord = null;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    final pending = _pendingRecord;
    if (pending != null) await pending;
    _pendingRecord = null;
  }

  Future<void> _openActivity(Widget levelList) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => levelList));
    if (!mounted) return;
    setState(() {});
  }

  // ── 개념학습 ──────────────────────────────────────────────

  /// 개념학습 목록의 글자 놀이: 문자카드만 연다.
  KoreanElementaryTopicScreen _letterPlayScreen() {
    final topic = _topicById('EL12-SOUND-01');
    return KoreanElementaryTopicScreen(
      topic: topic,
      titleText: '글자 놀이',
      conceptPages: const [],
      interactiveCards: _cards(topic, const ['가', '나', '모', '밥', '집', '공']),
      commonMistakes: const [],
      conceptQuestions: const [],
      practiceQuestions: const [],
      showPracticeTab: false,
      spacious: true,
      wrongAgeId: 'preschool',
      wrongSource: KoreanHangulWrongSource.concept,
    );
  }

  /// 개념학습 [level]단계(1~6). 저장된 진도 숫자가 범위를 넘어도 마지막 단계를 연다.
  KoreanElementaryTopicScreen _conceptLevelScreen(
    int level, {
    void Function(int correct, int total)? onFinished,
  }) {
    final levels = KoreanHangulConceptLevels.levels;
    final index = (level - 1).clamp(0, levels.length - 1);
    final spec = levels[index];
    final topic = _topicById(spec.topicId);
    return KoreanElementaryTopicScreen(
      topic: topic,
      titleText: spec.title,
      conceptPages: spec.pages,
      interactiveCards: _cards(topic, spec.cardResults),
      commonMistakes: spec.mistakes,
      // 한 번 열 때마다 탭별로 문제 은행에서 10문제를 섞어 낸다.
      conceptQuestions: KoreanHangulConceptLevels.session(spec.concepts),
      practiceQuestions: KoreanHangulConceptLevels.session(spec.practices),
      showPracticeTab: true,
      spacious: true,
      wrongAgeId: _legacyAgeFor(KoreanHangulActivity.concept, index + 1),
      wrongSource: KoreanHangulWrongSource.concept,
      onFinished: onFinished,
    );
  }

  void _openConcept() {
    const activity = KoreanHangulActivity.concept;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '개념학습',
        description: '글자와 소리, 낱말과 문장, 문장 부호를 차례로 배워요.',
        icon: Icons.menu_book_rounded,
        levels: [
          for (final item in KoreanHangulConceptLevels.levels)
            HangulLevelSpec(title: item.title, subtitle: item.subtitle),
        ],
        extras: [
          HangulLevelExtra(
            label: '글자 놀이',
            icon: Icons.extension_rounded,
            extraKey: const Key('hangul-extra-letter-play'),
            onTap: () => _pushLevel(_letterPlayScreen()),
          ),
        ],
        onOpenLevel: (level) => _pushLevel(
          _conceptLevelScreen(level, onFinished: _recorder(activity, level)),
        ),
      ),
    );
  }

  // ── 발음 연습 ─────────────────────────────────────────────

  void _openPronunciation() {
    const activity = KoreanHangulActivity.pronounce;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '발음 연습',
        description: '소리를 듣고 같은 글자를 골라요. 한 판은 최대 12문제예요.',
        icon: Icons.hearing_rounded,
        levels: [
          for (var i = 0; i < KoreanHangulPronunciation.stageCount; i++)
            HangulLevelSpec(
              title: KoreanHangulPronunciation.stageTitles[i],
              subtitle: KoreanHangulPronunciation.stageSubtitles[i],
            ),
        ],
        onOpenLevel: (level) => _pushLevel(
          KoreanHangulPronunciationScreen(
            level: level <= 2
                ? KoreanHangulLearningLevel.preschool
                : level <= 4
                ? KoreanHangulLearningLevel.grade1
                : KoreanHangulLearningLevel.grade2,
            stage: level,
            wrongAgeId: _legacyAgeFor(activity, level),
            onFinished: _recorder(activity, level),
          ),
        ),
      ),
    );
  }

  // ── 받아쓰기 ──────────────────────────────────────────────

  void _openDictation() {
    const activity = KoreanHangulActivity.dictation;
    const count = KoreanDictationSubLevels.wordLevelCount;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '받아쓰기',
        description:
            '낱말을 듣고 맞는 글자를 찾아요. 2단계부터는 20문제씩 2-1, 2-2처럼 작은 단계로 나뉘어요.',
        icon: Icons.menu_book_rounded,
        levels: [
          for (final stage in KoreanDictationSubLevels.stages)
            HangulLevelSpec(
              label: stage.label,
              title: KoreanDictationLevel.values[stage.level - 1].title
                  .split(' · ')
                  .last,
              subtitle:
                  KoreanDictationSubLevels.subtitleFor(
                    stage.level,
                    stage.subLevel,
                  ) ??
                  KoreanDictationLevel.values[stage.level - 1].description,
            ),
        ],
        extras: [
          HangulLevelExtra(
            label: '문장 받아쓰기',
            icon: Icons.short_text_rounded,
            extraKey: const Key('hangul-extra-sentence-dictation'),
            onTap: () => openKoreanDictation(
              context,
              maxWordLevel: count,
              maxSentenceLevel: 12,
              wrongAgeId: 'grade2',
              oneSyllableCatalog: true,
            ),
          ),
        ],
        onOpenLevel: (level) => _pushLevel(
          KoreanDictationWordQuizScreen(
            level: KoreanDictationLevel.values[KoreanDictationSubLevels.stageAt(
                  level,
                ).level -
                1],
            subLevel: KoreanDictationSubLevels.stageAt(level).subLevel,
            stageLabel: KoreanDictationSubLevels.stageAt(level).label,
            wrongAgeId: _legacyAgeFor(activity, level),
            oneSyllableCatalog: true,
            onFinished: _recorder(activity, level),
          ),
        ),
      ),
    );
  }

  // ── 낱말찾기 ──────────────────────────────────────────────

  void _openWordChoice() {
    const activity = KoreanHangulActivity.word;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '낱말찾기',
        description: '설명을 읽고 비슷한 낱말 가운데 맞는 낱말을 찾아요.',
        icon: Icons.search_rounded,
        levels: [
          for (var i = 0; i < KoreanWordChoiceLevels.levelCount; i++)
            HangulLevelSpec(
              title: KoreanWordChoiceLevels.titles[i],
              subtitle: KoreanWordChoiceLevels.subtitles[i],
            ),
        ],
        onOpenLevel: (level) => _pushLevel(
          KoreanWordChoiceScreen(
            level: level,
            wrongAgeId: _legacyAgeFor(activity, level),
            onFinished: _recorder(activity, level),
          ),
        ),
      ),
    );
  }

  // ── 상황에 맞는 말 ────────────────────────────────────────

  KoreanElementaryTopicScreen _speechConceptScreen() {
    final topic = _topicById('EL12-EXPR-01');
    return KoreanElementaryTopicScreen(
      topic: topic,
      titleText: '상황에 맞는 말',
      subtitleText: '상대와 상황에 맞는 말을 골라 봐요.',
      conceptPages: [
        KoreanElementaryGrammar.greetingPage,
        KoreanElementaryGrammar.thanksPage,
        ..._pages(topic, const [
          '상황을 먼저 살펴봐',
          '상대에 맞게 말해 봐',
          '부탁과 감사의 말을 함께 써 봐',
          '인사말도 때와 장소에 따라 달라',
          '말투와 표정도 함께 살펴봐',
        ]),
      ],
      showPracticeTab: true,
      conceptQuestions: KoreanElementaryGrammar.questionsForTopic(topic.id),
      practiceQuestions: KoreanElementaryGrammar.practiceForTopic(topic.id),
      wrongAgeId: 'grade2',
      wrongSource: KoreanHangulWrongSource.speech,
      situationLevel: KoreanHangulLearningLevel.grade2,
    );
  }

  void _openSpeech() {
    const activity = KoreanHangulActivity.speech;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '상황에 맞는 말',
        description: '말을 듣고 그 상황에 어울리는 대답을 골라요.',
        icon: Icons.forum_rounded,
        levels: _speechLevels,
        extras: [
          HangulLevelExtra(
            label: '개념 배우기',
            icon: Icons.lightbulb_outline_rounded,
            extraKey: const Key('hangul-extra-speech-concept'),
            onTap: () => _pushLevel(_speechConceptScreen()),
          ),
        ],
        onOpenLevel: (level) => _pushLevel(
          KoreanSituationSpeechScreen(
            level: level == 1
                ? KoreanHangulLearningLevel.grade1
                : KoreanHangulLearningLevel.grade2,
            advanced: level == 3,
            wrongAgeId: _legacyAgeFor(activity, level),
            onFinished: _recorder(activity, level),
          ),
        ),
      ),
    );
  }

  // ── 1·2학년 어휘 ─────────────────────────────────────────

  void _openAnnexVocab() {
    const activity = KoreanHangulActivity.annexVocab;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: AnnexGrade12Vocab.doorLabel,
        description:
            '짧은 놀이로 생활 낱말의 뜻과 소리를 익혀요. 한 판은 6문항이고, 처음부터 기초와 학교 단계가 열려 있어요.',
        icon: Icons.auto_stories_rounded,
        footer: AnnexGrade12Vocab.sourceLine,
        levels: [
          for (final level in AnnexGrade12Vocab.playableLevels)
            HangulLevelSpec(title: level.title, subtitle: level.subtitle),
        ],
        extras: [
          HangulLevelExtra(
            label: '낱말 도감',
            icon: Icons.menu_book_outlined,
            extraKey: const Key('hangul-extra-annex-vocab-album'),
            onTap: () => _pushLevel(const AnnexGrade12VocabAlbumScreen()),
          ),
        ],
        onOpenLevel: (display) => _pushLevel(
          AnnexGrade12VocabPlayScreen(
            levelNumber: AnnexGrade12Vocab.levelNumberForDisplay(display),
            onFinished: (correct, total, collected) {
              _pendingRecord = _recordAnnex(
                display: display,
                correct: correct,
                total: total,
                collectedIds: collected,
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _recordAnnex({
    required int display,
    required int correct,
    required int total,
    required List<String> collectedIds,
  }) async {
    await AnnexGrade12VocabAlbum.add(collectedIds);
    final progress = _progress ?? await KoreanHangulLevelProgress.load();
    _progress = progress;
    const activity = KoreanHangulActivity.annexVocab;
    final before = progress.clearedLevel(activity);
    await progress.record(
      activity: activity,
      level: display,
      correct: correct,
      total: total,
    );
    if (!mounted) return;
    if (progress.clearedLevel(activity) <= before) return;
    try {
      final stars = ProviderScope.containerOf(context, listen: false)
          .read(gamificationRepositoryProvider);
      await stars.addStars(
        StarKind.yellow,
        1,
        category: StarLedgerCategory.other,
        labelKo: '1·2학년 어휘 단계 통과',
        contentId: '$activity:$display',
      );
    } catch (_) {
      // 별 지갑이 없는 테스트 환경에서는 진도만 남긴다.
    }
  }

  // ── 단계 없는 활동 ────────────────────────────────────────

  void _openWrong() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const KoreanHangulWrongScreen()),
    );
  }

  void _openVocabularyStats() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const KoreanHangulVocabularyStatsScreen(),
      ),
    );
  }

  String _doorLabel(String label, String activity) {
    final progress = _progress;
    if (progress == null) return label;
    final total = KoreanHangulActivity.levelCount(activity);
    return '$label · ${progress.clearedLevel(activity)}/$total';
  }

  List<_DoorSpec> _doors() => [
    _DoorSpec(
      _doorLabel('개념학습', KoreanHangulActivity.concept),
      Icons.play_arrow_rounded,
      _openConcept,
      filled: true,
      doorKey: const Key('hangul-door-concept'),
    ),
    _DoorSpec(
      _doorLabel('발음 연습', KoreanHangulActivity.pronounce),
      Icons.hearing_rounded,
      _openPronunciation,
      doorKey: const Key('hangul-door-pronounce'),
    ),
    _DoorSpec(
      _doorLabel('받아쓰기', KoreanHangulActivity.dictation),
      Icons.menu_book_rounded,
      _openDictation,
      doorKey: const Key('hangul-door-dictation'),
    ),
    _DoorSpec(
      _doorLabel('낱말찾기', KoreanHangulActivity.word),
      Icons.search_rounded,
      _openWordChoice,
      doorKey: const Key('hangul-door-word'),
    ),
    _DoorSpec(
      _doorLabel('상황에 맞는 말', KoreanHangulActivity.speech),
      Icons.forum_rounded,
      _openSpeech,
      doorKey: const Key('hangul-door-speech'),
    ),
    _DoorSpec(
      _doorLabel('1·2학년 어휘', KoreanHangulActivity.annexVocab),
      Icons.auto_stories_rounded,
      _openAnnexVocab,
      doorKey: const Key('hangul-door-annex_vocab'),
    ),
    _DoorSpec(
      '틀린문제',
      Icons.replay_rounded,
      _openWrong,
      doorKey: const Key('hangul-door-wrong'),
    ),
    _DoorSpec(
      '어휘 통계',
      Icons.bar_chart_rounded,
      _openVocabularyStats,
      doorKey: const Key('hangul-door-vocab-stats'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('초등 한글학습소'),
        leading: IconButton(
          tooltip: '어린이 학습소로 돌아가기',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _back,
        ),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            tooltip: '설정',
            onPressed: () => showElementarySoundSettings(context),
            icon: const Icon(Icons.settings_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: () => context.go(AppRoutes.main),
              icon: const Icon(Icons.home_rounded, size: 19),
              label: const Text('본관으로'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF12345B),
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
        backgroundColor: const Color(0xFFEAF8FF),
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'assets/image/hangul/hangul_classroom_landscape.webp',
            ),
            fit: BoxFit.cover,
            opacity: 0.88,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF75D1F5), Color(0xFFFFEBC8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = useSideBySideLearningLayout(context, constraints.maxWidth);
                final card = _UnitCard(
                  title: '활동을 골라 봐',
                  subtitle: '활동마다 단계가 있어요. 80% 이상 맞히면 다음 단계가 열려요.',
                  example: 'ㄱ  +  ㅏ  =  가',
                  scroll: wide,
                );
                final board = _DoorBoard(scroll: !wide, doors: _doors());
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: card),
                      const SizedBox(width: 12),
                      Expanded(flex: 7, child: board),
                    ],
                  );
                }
                return Column(
                  children: [
                    card,
                    const SizedBox(height: 8),
                    Expanded(child: board),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

KoreanElementaryTopic _topicById(String id) {
  return KoreanElementaryGrammar.topics.firstWhere((topic) => topic.id == id);
}
class _UnitCard extends StatelessWidget {
  const _UnitCard({
    required this.title,
    required this.subtitle,
    required this.example,
    required this.scroll,
  });

  final String title;
  final String subtitle;
  final String example;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 520;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: const Color(0xFF12345B),
            fontSize: short ? 16 : 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (!short) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF294966), height: 1.35),
          ),
        ],
        SizedBox(height: short ? 6 : 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFDDF3FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Text(
              example,
              maxLines: short ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF20517C),
                fontSize: short ? 14 : 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white),
      ),
      child: Padding(
        padding: EdgeInsets.all(short ? 8 : 12),
        child: scroll ? SingleChildScrollView(child: body) : body,
      ),
    );
  }
}

class _DoorBoard extends StatelessWidget {
  const _DoorBoard({required this.scroll, required this.doors});

  final bool scroll;
  final List<_DoorSpec> doors;

  @override
  Widget build(BuildContext context) {
    if (scroll) {
      return ListView.separated(
        itemCount: doors.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _DoorTile(spec: doors[index]),
      );
    }
    final rows = <List<_DoorSpec>>[];
    for (var index = 0; index < doors.length; index += 2) {
      rows.add(doors.sublist(index, (index + 2).clamp(0, doors.length)));
    }
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    if (tablet) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var row = 0; row < rows.length; row++) ...[
              if (row > 0) const SizedBox(height: 12),
              Row(
                children: [
                  for (var column = 0; column < rows[row].length; column++) ...[
                    if (column > 0) const SizedBox(width: 12),
                    Expanded(
                      child: _DoorTile(spec: rows[row][column], tablet: true),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      );
    }
    return Column(
      children: [
        for (var row = 0; row < rows.length; row++) ...[
          if (row > 0) const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                for (var column = 0; column < rows[row].length; column++) ...[
                  if (column > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _DoorTile(spec: rows[row][column], expand: true),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _DoorSpec {
  const _DoorSpec(
    this.label,
    this.icon,
    this.onTap, {
    this.filled = false,
    this.doorKey,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;
  final Key? doorKey;
}

class _DoorTile extends StatelessWidget {
  const _DoorTile({
    required this.spec,
    this.expand = false,
    this.tablet = false,
  });

  final _DoorSpec spec;
  final bool expand;
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    final style = spec.filled
        ? FilledButton.styleFrom(
            backgroundColor: const Color(0xFF287BC1),
            foregroundColor: Colors.white,
            minimumSize: Size(0, tablet ? 104 : 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.symmetric(
              horizontal: tablet ? 16 : 8,
              vertical: tablet ? 14 : 6,
            ),
            textStyle: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: tablet ? 20 : null,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tablet ? 28 : 20),
            ),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF173D67),
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            side: const BorderSide(color: Color(0xFF9ED7F2), width: 2),
            minimumSize: Size(0, tablet ? 104 : 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.symmetric(
              horizontal: tablet ? 16 : 8,
              vertical: tablet ? 14 : 6,
            ),
            textStyle: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: tablet ? 20 : null,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tablet ? 28 : 20),
            ),
          );
    final button = spec.filled
        ? FilledButton.icon(
            key: spec.doorKey,
            onPressed: spec.onTap,
            icon: Icon(spec.icon, size: tablet ? 26 : 18),
            label: Text(
              spec.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            style: style,
          )
        : OutlinedButton.icon(
            key: spec.doorKey,
            onPressed: spec.onTap,
            icon: Icon(spec.icon, size: tablet ? 26 : 18),
            label: Text(
              spec.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            style: style,
          );
    final decorated = tablet
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              button,
              Positioned(
                right: 10,
                top: 7,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: spec.filled
                      ? Colors.white.withValues(alpha: 0.72)
                      : const Color(0xFF9ED7F2),
                ),
              ),
            ],
          )
        : button;
    if (!expand) return decorated;
    return SizedBox.expand(child: decorated);
  }
}


List<KoreanElementaryConceptPage> _pages(
  KoreanElementaryTopic topic,
  List<String> titles,
) {
  return [
    for (final title in titles)
      topic.conceptPages.firstWhere((page) => page.title == title),
  ];
}

List<KoreanJamoAssemblyCard> _cards(
  KoreanElementaryTopic topic,
  List<String> results,
) {
  return [
    for (final result in results)
      topic.interactiveCards.firstWhere((card) => card.result == result),
  ];
}
