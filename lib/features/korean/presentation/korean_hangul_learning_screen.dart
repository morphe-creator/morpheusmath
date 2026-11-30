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
import 'package:morpheusmath/features/korean/data/grade_vocab_display_title.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_pronunciation.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/data/korean_sentence_dictation_bank.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_album_screen.dart';
import 'package:morpheusmath/features/korean/presentation/annex_grade12_vocab_play_screen.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/hangul_level_list_screen.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_sub_levels.dart';
import 'package:morpheusmath/features/korean/presentation/korean_dictation_word_quiz_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_pronunciation_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_vocabulary_stats_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_wrong_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_sequential_dictation_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_situation_speech_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_word_choice_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_word_choice_levels.dart';
import 'package:morpheusmath/features/korean_grammar/presentation/korean_elementary_topic_screen.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';


/// 한글학습소 첫 화면.
///
/// 1·2학년 한글 길을 위에서 아래로 보여 준다.
/// 활동 사이의 잠금은 없고, 각 활동 안에서는 앞 단계를 80% 이상 맞히면
/// 다음 단계가 열린다.
/// 개념학습(이론 설명) 화면은 이 길에서 열지 않는다. 저장 키 'concept'와
/// 개념 자료 파일은 기존 기록·이용권 동기화를 위해 그대로 둔다.
/// 틀린문제 저장은 예전 레벨 식별자(preschool, grade1, grade2)를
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
    KoreanHangulActivity.sentenceDictation =>
      level <= 4
          ? 'grade1'
          : 'grade2',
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

/// 글자 놀이: 자음·모음 문자카드만 연다(설명 페이지와 문제 없음).
KoreanElementaryTopicScreen hangulLetterPlayScreen() {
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

  // ── 소리 듣기 ─────────────────────────────────────────────

  void _openPronunciation() {
    const activity = KoreanHangulActivity.pronounce;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '소리 듣기',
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

  // ── 받아쓰기 낱말 ──────────────────────────────────────────

  void _openDictation() {
    const activity = KoreanHangulActivity.dictation;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '받아쓰기 낱말',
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

  void _openSpeech() {
    const activity = KoreanHangulActivity.speech;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '상황에 맞는 말',
        description: '말을 듣고 그 상황에 어울리는 대답을 골라요.',
        icon: Icons.forum_rounded,
        levels: _speechLevels,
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
            HangulLevelSpec(
              title: annexGrade12VocabDisplayTitle(level.title),
              subtitle: level.subtitle,
            ),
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

  // ── 문장 받아쓰기 ────────────────────────────────────────

  void _openSentenceDictation() {
    const activity = KoreanHangulActivity.sentenceDictation;
    const count = KoreanHangulActivity.annexSentenceDictationLevelCount;
    _openActivity(
      HangulLevelListScreen(
        activityId: activity,
        title: '문장 받아쓰기',
        description:
            '짧은 문장을 듣고 알맞은 말을 골라요. 1단계는 2어절이고, 이 길에서는 $count단계까지 열려 있어요.',
        icon: Icons.short_text_rounded,
        levels: [
          for (var level = 1; level <= count; level++)
            HangulLevelSpec(
              title: '${KoreanSentenceDictationBank.eojeolCount(level)}어절 문장',
              subtitle:
                  '한 단계 ${KoreanSequentialDictationScreen.hangulRoundSize}문제예요.',
            ),
        ],
        onOpenLevel: (level) => _pushLevel(
          KoreanSequentialDictationScreen(
            sentenceLevel: level,
            wrongAgeId: _legacyAgeFor(activity, level),
            roundSize: KoreanSequentialDictationScreen.hangulRoundSize,
            onFinished: _recorder(activity, level),
          ),
        ),
      ),
    );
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

  List<_PathGroupSpec> _groups() => [
    _PathGroupSpec(
      number: 1,
      title: '소리 듣기',
      ageHint: '6~7세',
      nextHint: '글자 놀이',
      doors: [
        _DoorSpec(
          _doorLabel('소리 듣기', KoreanHangulActivity.pronounce),
          Icons.hearing_rounded,
          _openPronunciation,
          filled: true,
          doorKey: const Key('hangul-door-pronounce'),
        ),
      ],
    ),
    _PathGroupSpec(
      number: 2,
      title: '글자 놀이',
      ageHint: '6~7세',
      nextHint: '받아쓰기 낱말',
      doors: [
        _DoorSpec(
          '글자 놀이',
          Icons.extension_rounded,
          () => _pushLevel(hangulLetterPlayScreen()),
          doorKey: const Key('hangul-door-letter-play'),
        ),
      ],
    ),
    _PathGroupSpec(
      number: 3,
      title: '받아쓰기 낱말',
      ageHint: '1학년부터',
      nextHint: '낱말 익히기',
      doors: [
        _DoorSpec(
          _doorLabel('받아쓰기 낱말', KoreanHangulActivity.dictation),
          Icons.menu_book_rounded,
          _openDictation,
          doorKey: const Key('hangul-door-dictation'),
        ),
      ],
    ),
    _PathGroupSpec(
      number: 4,
      title: '낱말 익히기',
      ageHint: '1~2학년',
      nextHint: '문장',
      doors: [
        _DoorSpec(
          _doorLabel('낱말찾기', KoreanHangulActivity.word),
          Icons.search_rounded,
          _openWordChoice,
          doorKey: const Key('hangul-door-word'),
        ),
        _DoorSpec(
          _doorLabel('1·2학년 어휘', KoreanHangulActivity.annexVocab),
          Icons.auto_stories_rounded,
          _openAnnexVocab,
          doorKey: const Key('hangul-door-annex_vocab'),
        ),
      ],
    ),
    _PathGroupSpec(
      number: 5,
      title: '문장',
      ageHint: '2학년 무렵',
      nextHint: '틀린문제·어휘 통계',
      doors: [
        _DoorSpec(
          _doorLabel('문장 받아쓰기', KoreanHangulActivity.sentenceDictation),
          Icons.short_text_rounded,
          _openSentenceDictation,
          doorKey: const Key('hangul-door-sentence_dictation'),
        ),
        _DoorSpec(
          _doorLabel('상황에 맞는 말', KoreanHangulActivity.speech),
          Icons.forum_rounded,
          _openSpeech,
          doorKey: const Key('hangul-door-speech'),
        ),
      ],
    ),
    _PathGroupSpec(
      number: 6,
      title: '도구',
      doors: [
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
      ],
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
                final wide = useSideBySideLearningLayout(
                  context,
                  constraints.maxWidth,
                );
                final card = const _UnitCard(
                  title: '1·2학년 한글 길',
                  subtitle:
                      '위에서부터 차례로 해 보면 좋아요. 활동마다 80% 이상 맞히면 다음 단계가 열려요.',
                  example: '소리 듣기 → 글자 놀이 → 받아쓰기 → 낱말 → 문장',
                );
                final board = _PathBoard(groups: _groups());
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
  });

  final String title;
  final String subtitle;
  final String example;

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
        child: short ? body : SingleChildScrollView(child: body),
      ),
    );
  }
}

/// 한글 길 활동 묶음의 추천 나이. 틀린문제 저장용 예전 레벨 식별자
/// (preschool → 6~7세, grade1 → 1학년, grade2 → 2학년)와 어긋나지 않게
/// 각 묶음의 첫 단계 기준으로 적는다. 도구 묶음은 표시하지 않는다.
const hangulPathAgeHints = <String, String>{
  '소리 듣기': '6~7세',
  '글자 놀이': '6~7세',
  '받아쓰기 낱말': '1학년부터',
  '낱말 익히기': '1~2학년',
  '문장': '2학년 무렵',
};

class _PathGroupSpec {
  const _PathGroupSpec({
    required this.number,
    required this.title,
    required this.doors,
    this.ageHint,
    this.nextHint,
  });

  final int number;
  final String title;

  /// 작은 「추천 나이」 표시. 없으면 표시하지 않는다.
  final String? ageHint;
  final String? nextHint;
  final List<_DoorSpec> doors;
}

class _PathBoard extends StatelessWidget {
  const _PathBoard({required this.groups});

  final List<_PathGroupSpec> groups;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: const Key('hangul-path-board'),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _PathGroupCard(spec: groups[index]),
    );
  }
}

class _PathGroupCard extends StatelessWidget {
  const _PathGroupCard({required this.spec});

  final _PathGroupSpec spec;

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).height < 520;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF9ED7F2), width: 2),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(10, short ? 8 : 10, 10, short ? 8 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: short ? 13 : 15,
                  backgroundColor: const Color(0xFF287BC1),
                  child: Text(
                    '${spec.number}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: short ? 13 : 14,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    spec.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF12345B),
                      fontWeight: FontWeight.w900,
                      fontSize: short ? 15 : 17,
                    ),
                  ),
                ),
                if (spec.ageHint != null) ...[
                  const SizedBox(width: 6),
                  _AgeHintTag(
                    key: Key('hangul-age-hint-${spec.number}'),
                    text: spec.ageHint!,
                  ),
                ],
              ],
            ),
            SizedBox(height: short ? 6 : 8),
            for (var i = 0; i < spec.doors.length; i++) ...[
              if (i > 0) SizedBox(height: short ? 6 : 8),
              _DoorTile(spec: spec.doors[i]),
            ],
            if (spec.nextHint != null) ...[
              SizedBox(height: short ? 6 : 8),
              Text(
                '다음에 하면 좋아요 · ${spec.nextHint}',
                style: const TextStyle(
                  color: Color(0xFF52708C),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 학습지 여백에 붙인 작은 「추천 나이」 표시.
class _AgeHintTag extends StatelessWidget {
  const _AgeHintTag({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paper,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: Text(
        '추천 $text',
        maxLines: 1,
        style: const TextStyle(
          color: SocialStudyChrome.inkSoft,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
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
  const _DoorTile({required this.spec});

  final _DoorSpec spec;

  @override
  Widget build(BuildContext context) {
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final style = spec.filled
        ? FilledButton.styleFrom(
            backgroundColor: const Color(0xFF287BC1),
            foregroundColor: Colors.white,
            minimumSize: Size(0, tablet ? 56 : 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.symmetric(
              horizontal: tablet ? 16 : 10,
              vertical: tablet ? 10 : 8,
            ),
            textStyle: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: tablet ? 18 : 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tablet ? 22 : 16),
            ),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF173D67),
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            side: const BorderSide(color: Color(0xFF9ED7F2), width: 2),
            minimumSize: Size(0, tablet ? 56 : 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.symmetric(
              horizontal: tablet ? 16 : 10,
              vertical: tablet ? 10 : 8,
            ),
            textStyle: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: tablet ? 18 : 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tablet ? 22 : 16),
            ),
          );
    if (spec.filled) {
      return FilledButton.icon(
        key: spec.doorKey,
        onPressed: spec.onTap,
        icon: Icon(spec.icon, size: tablet ? 24 : 18),
        label: Text(
          spec.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        style: style,
      );
    }
    return OutlinedButton.icon(
      key: spec.doorKey,
      onPressed: spec.onTap,
      icon: Icon(spec.icon, size: tablet ? 24 : 18),
      label: Text(
        spec.label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
      style: style,
    );
  }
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
