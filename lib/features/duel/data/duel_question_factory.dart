import 'dart:math';

import 'revised_duel_electives.dart';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/duel/data/duel_korean_vocabulary_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_word_question_factory.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_pending.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';

/// 선택한 단원들에서 대결 문항 목록을 한 번 고정한다.
///
/// - [seed]로 단원별 문항 순서·보기 위치·작문 카드 순서를 정한다(방 문서에 저장).
/// - 여러 단원은 번갈아(round-robin) 뽑고, id·내용이 같은 문항은 한 번만 쓴다.
/// - 각 과목 연습문제 화면과 같은 방식으로 낸다.
///   · 영문법: 문법학습소 연습과 같은 종류(작문만 / 해석만 / 작문 8 : 해석 2),
///     같은 카드(정답 + 다른 정답 단어 + 뱅크의 함정 카드), 같은 채점.
///     해석 객관식 보기는 방 씨앗으로 섞는다(O/X 제외).
///   · 과학: 과학 연습처럼 보기를 섞는다(대결은 방 씨앗으로).
///   · 국어 문법·역사: 연습 뱅크가 이미 정답 위치를 고르게 돌려 두었으므로 그대로.
///   · 수학: 4지선다(대결 전용 오답 생성).
///   · 영단어: 단어장 객관식처럼 한국어 뜻에 영어 단어 4개.
/// - 자산이 없는 그림·사진·도표·지도·사료 참조만 뺀다.
///   경로가 있는 과학·역사 그림과 수학 도형·그래프는 남긴다.
class DuelQuestionFactory {
  DuelQuestionFactory._();

  /// 작문 N개마다 해석 객관식 1개(연습의 작문 8 : 해석 2와 같은 비율).
  static const grammarBuildsPerChoice = 4;

  static final _figureWords = RegExp(r'그림(?!자)|사진|도표|지도(?!자)|사료');

  /// 역사는 조문의 ‘지도(指導·地圖)’를 살리되, 그림 참조·‘사료’ 표기만 뺀다.
  static final _historyNeedFigure = RegExp(
    r'다음\s*(그림|사진|도표|지도)|위\s*(그림|사진|도표|지도)|사료',
  );
  static final _space = RegExp(r'\s+');

  static List<DuelQuestion> build({
    required HomeworkSubject subject,
    required List<String> stageIds,
    int count = StarEconomy.duelDefaultQuestionCount,
    int seed = 0,
    List<WordTheme> wordThemes = const [],
    List<KoreanVocabularyTrainingEntry> koreanVocabularyEntries = const [],
    DuelAnswerMode answerMode = DuelAnswerMode.choice,
  }) {
    final stages = <String>[];
    for (final id in stageIds) {
      if (!stages.contains(id)) stages.add(id);
    }
    final pools = <List<DuelQuestion>>[
      for (var i = 0; i < stages.length; i++)
        _fromStage(
          subject,
          stages[i],
          Random(seed * 31 + i * 7919 + 17),
          count,
          wordThemes,
          koreanVocabularyEntries,
        ),
    ];
    if (DuelAnswerMode.effective(subject, answerMode).isHandwriting) {
      _keepWritable(subject, pools);
    }
    final finalRng = Random(seed + 104729);
    final cursors = List<int>.filled(pools.length, 0);
    final seenIds = <String>{};
    final seenContent = <String>{};
    final out = <DuelQuestion>[];
    var progressed = true;
    while (out.length < count && progressed) {
      progressed = false;
      for (var p = 0; p < pools.length && out.length < count; p++) {
        final pool = pools[p];
        while (cursors[p] < pool.length) {
          final q = pool[cursors[p]++];
          if (!seenIds.add(q.id)) continue;
          if (!seenContent.add(contentKey(q))) continue;
          final finalized = _finalize(q, finalRng, shufflesChoices(subject, q));
          if (finalized == null) continue;
          out.add(finalized);
          progressed = true;
          break;
        }
      }
    }
    return out;
  }

  /// 필기 대결: 한 낱말로 쓸 수 있고, 같은 뜻에 다른 정답이 없는 문항만 남긴다.
  static void _keepWritable(
    HomeworkSubject subject,
    List<List<DuelQuestion>> pools,
  ) {
    final ambiguous = DuelWrittenAnswer.ambiguousIds(pools.expand((p) => p));
    for (var i = 0; i < pools.length; i++) {
      pools[i] = [
        for (final q in pools[i])
          if (DuelWrittenAnswer.usable(q, subject) && !ambiguous.contains(q.id))
            q,
      ];
    }
  }

  /// 내용 중복 판정 키.
  static String contentKey(DuelQuestion q) {
    String norm(String s) => s.toLowerCase().replaceAll(_space, '');
    if (q.isBuild) {
      return 'b:${norm(q.accepted.isEmpty ? q.gloss : q.accepted.first)}';
    }
    return 'c:${norm(q.prompt)}|${norm(q.sentence)}|${norm(q.answerLabel)}';
  }

  /// 보기를 방 씨앗으로 섞을지.
  /// - 객관식 보기는 모든 과목에서 방(세션)마다 새로 섞는다. 같은 방 안에서는
  ///   씨앗이 같아 참가자 모두 같은 순서를 보고, 정답 위치(correctIndex)는
  ///   섞은 뒤 다시 계산한다. 정답 위치를 외워서 맞히지 못하게 하기 위함이다.
  /// - 예외: O/X 사회 문항은 보기가 두 개뿐이라 O, X 순서를 고정한다.
  /// - 연습 뱅크·워크시트의 원래 보기 순서(데이터)는 바꾸지 않는다.
  static bool shufflesChoices(HomeworkSubject subject, DuelQuestion q) =>
      subject == HomeworkSubject.social ? !_isOx(q.options) : true;
  static bool _isOx(List<String> options) =>
      options.length == 2 && options[0] == 'O' && options[1] == 'X';

  /// 객관식 보기를 정리(필요하면 섞기)하고, 작문 카드 순서를 섞는다.
  static DuelQuestion? _finalize(DuelQuestion q, Random rng, bool shuffle) {
    if (q.isBuild) {
      if (q.cards.isEmpty || q.accepted.isEmpty) return null;
      return q.copyWith(cards: [...q.cards]..shuffle(rng));
    }
    if (q.correctIndex < 0 || q.correctIndex >= q.options.length) return null;
    final correct = q.options[q.correctIndex].trim();
    final options = <String>[correct];
    for (var i = 0; i < q.options.length; i++) {
      final o = q.options[i].trim();
      if (i == q.correctIndex || o.isEmpty || options.contains(o)) continue;
      options.add(o);
    }
    if (options.length < 2) return null;
    if (shuffle) {
      options.shuffle(rng);
    } else {
      // 원래 순서 유지(중복·빈 보기만 제거).
      options
        ..clear()
        ..addAll(_dedupeKeepOrder(q.options));
      if (!options.contains(correct)) return null;
    }
    return q.copyWith(options: options, correctIndex: options.indexOf(correct));
  }

  static List<String> _dedupeKeepOrder(List<String> raw) {
    final out = <String>[];
    for (final o in raw) {
      final t = o.trim();
      if (t.isNotEmpty && !out.contains(t)) out.add(t);
    }
    return out;
  }

  static List<DuelQuestion> _fromStage(
    HomeworkSubject subject,
    String stageId,
    Random rng,
    int count,
    List<WordTheme> wordThemes,
    List<KoreanVocabularyTrainingEntry> koreanVocabularyEntries,
  ) {
    try {
      final list = <DuelQuestion>[
        ...switch (subject) {
          HomeworkSubject.grammar => _fromGrammar(stageId, rng),
          HomeworkSubject.korean => _choices(koreanItemsFor(stageId)),
          HomeworkSubject.koreanVocab =>
            DuelKoreanVocabularyQuestionFactory.build(
              stageId: stageId,
              entries: koreanVocabularyEntries,
              rng: rng,
            ),
          HomeworkSubject.science =>
            RevisedDuelElectives.itemsFor(subject, stageId) ??
            _choices(scienceItemsFor(stageId)),
          HomeworkSubject.math => DuelMathQuestionFactory.build(
            stageId,
            generateCount: min(60, max(24, count + 10)),
            rng: rng,
          ),
          HomeworkSubject.history => _choices(historyItemsFor(stageId)),
          HomeworkSubject.social =>
            RevisedDuelElectives.itemsFor(subject, stageId) ??
            _socialChoices(socialItemsFor(stageId)),
          // 비문학은 숙제 전용(대결 과목 아님).
          HomeworkSubject.nonfiction => const <DuelQuestion>[],
          HomeworkSubject.word => DuelWordQuestionFactory.build(
            stageId: stageId,
            rng: rng,
            themes: wordThemes,
          ),
        },
      ];
      if (subject != HomeworkSubject.grammar) list.shuffle(rng);
      return list;
    } catch (_) {
      return const [];
    }
  }

  // ---------------------------------------------------------------- 영문법

  /// 선택한 단원 id(-P, -T, 접미사 없음)에서 연습 뱅크를 찾는다.
  static List<GrammarPracticeItem> grammarBankFor(String stageId) {
    final candidates = <String>[
      stageId,
      if (stageId.endsWith('-T'))
        '${stageId.substring(0, stageId.length - 2)}-P',
      if (!stageId.endsWith('-P') && !stageId.endsWith('-T')) '$stageId-P',
    ];
    for (final id in candidates) {
      final bank = practiceBankFor(id);
      if (bank.isNotEmpty) return bank;
    }
    return const [];
  }

  /// 문법학습소 연습(samplePracticeFor)과 같은 종류 규칙.
  /// - 작문 전용 단원: 작문 → 없으면 문장완성 → 없으면 해석
  /// - 개념이해 캡스톤: 해석 객관식만
  /// - 나머지: 작문·문장완성 4 : 해석 1 (연습의 8 : 2)
  static List<DuelQuestion> _fromGrammar(String stageId, Random rng) {
    final bank = grammarBankFor(stageId);
    final levelId = _grammarLevelIdFor(stageId);
    List<GrammarPracticeItem> ofKind(GrammarPracticeKind kind) => [
      for (final item in bank)
        if (item.kind == kind) item,
    ]..shuffle(rng);

    List<DuelQuestion> buildsOf(List<GrammarPracticeItem> items) => [
      for (final item in items) ?grammarBuildQuestion(item),
    ];
    List<DuelQuestion> choicesOf(List<GrammarPracticeItem> items) => [
      for (final item in balanceGrammarPracticeItemsForDisplay(items))
        ?grammarChoiceQuestion(item, alreadyBalanced: true),
    ];

    if (grammarInterpretOnlyIds.contains(levelId)) {
      return choicesOf(ofKind(GrammarPracticeKind.interpret));
    }
    if (grammarPracticeIsComposeOnly(levelId)) {
      final composed = buildsOf(ofKind(GrammarPracticeKind.compose));
      if (composed.isNotEmpty) return composed;
      final completed = buildsOf(ofKind(GrammarPracticeKind.complete));
      if (completed.isNotEmpty) return completed;
      return choicesOf(ofKind(GrammarPracticeKind.interpret));
    }
    final builds = [
      ...buildsOf(ofKind(GrammarPracticeKind.compose)),
      ...buildsOf(ofKind(GrammarPracticeKind.complete)),
    ];
    final choices = choicesOf(ofKind(GrammarPracticeKind.interpret));
    if (builds.isEmpty) return choices;
    final out = <DuelQuestion>[];
    var b = 0;
    var c = 0;
    while (b < builds.length) {
      for (var k = 0; k < grammarBuildsPerChoice && b < builds.length; k++) {
        out.add(builds[b++]);
      }
      if (c < choices.length) out.add(choices[c++]);
    }
    return out;
  }

  static String _grammarLevelIdFor(String stageId) {
    if (stageId.endsWith('-T')) {
      return '${stageId.substring(0, stageId.length - 2)}-P';
    }
    if (practiceBankFor(stageId).isNotEmpty) return stageId;
    if (practiceBankFor('$stageId-P').isNotEmpty) return '$stageId-P';
    return stageId;
  }

  /// 문법학습소 해석 문항 → 대결 객관식. 보기 순서는 연습과 같이 balancedForDisplay.
  static DuelQuestion? grammarChoiceQuestion(
    GrammarPracticeItem raw, {
    bool alreadyBalanced = false,
  }) {
    if (raw.kind != GrammarPracticeKind.interpret) return null;
    final item = alreadyBalanced ? raw : raw.balancedForDisplay();
    if (item.options.length < 2 ||
        item.correctIndex < 0 ||
        item.correctIndex >= item.options.length) {
      return null;
    }
    return DuelQuestion(
      id: item.id,
      prompt: item.prompt,
      sentence: item.sentence,
      options: item.options,
      correctIndex: item.correctIndex,
      gloss: item.koreanGloss.trim(),
    );
  }

  /// 문법학습소 작문·문장완성 문항 → 대결 작문 카드 문항.
  /// 카드 = 연습과 같은 poolWords(정답 단어 + 다른 정답에만 있는 단어 + 함정 카드).
  /// 섞는 순서는 [build]가 방 씨앗으로 정한다.
  static DuelQuestion? grammarBuildQuestion(GrammarPracticeItem item) {
    if (!item.isBuild || item.correctWords.isEmpty) return null;
    final accepted = <String>[];
    for (final words in item.allAcceptedWordLists) {
      final s = words.join(' ').trim();
      if (s.isNotEmpty && !accepted.contains(s)) accepted.add(s);
    }
    if (accepted.isEmpty) return null;
    final traps = item.distractors.take(3).toList();
    return DuelQuestion(
      id: item.id,
      type: DuelQuestionType.build,
      prompt: item.prompt.trim().isEmpty
          ? '한글로 주어진 말을 영어 문장으로 만드세요.'
          : item.prompt.trim(),
      sentence: '',
      options: const [],
      correctIndex: 0,
      gloss: item.koreanGloss.trim(),
      cards: [...item.correctWords, ...item.alternatePoolTokens, ...traps],
      accepted: accepted,
    );
  }

  // ------------------------------------------------------------ 국어·과학

  static final Set<String> _pendingQuestions = {
    for (final item in koreanGrammarPendingPractice('_')) item.question,
  };

  /// 아직 원고가 없는 국어 문법 별(자리표시 문항)인지.
  static bool isKoreanPlaceholder(List<SciencePredictItem> items) =>
      items.isNotEmpty &&
      items.every((item) => _pendingQuestions.contains(item.question));

  static List<SciencePredictItem> koreanItemsFor(String stageId) {
    final items = KoreanGrammarPractice.forLevelId(stageId);
    if (isKoreanPlaceholder(items)) return const [];
    return [
      for (final item in items)
        if (usablePredict(item)) item,
    ];
  }

  /// 역사 연습(HistoryPractice)과 같은 문항·같은 보기 순서.
  static List<SciencePredictItem> historyItemsFor(String stageId) {
    var items = const <SciencePredictItem>[];
    try {
      items = HistoryPractice.forLevelId(stageId);
    } catch (_) {}
    return [
      for (final item in items)
        if (usableHistory(item)) item,
    ];
  }

  /// 통합사회 단원에서 개념·연습·실전 문항을 하나의 대결용 선택형 풀로 합친다.
  /// 대결에서는 특정 학습 단계의 잠금 조건을 다시 적용하지 않고,
  /// 선택한 단원에 실제 등록된 문항만 사용한다.
  /// 해설은 풀기 전에 보이는 「한글 뜻」 칸에 넣지 않는다. 지문만 문장 칸에 둔다.
  static List<SocialQuestion> socialItemsFor(String stageId) {
    // 중등 사회①·② 단원(`ms1-01` …): 5지선다를 4지선다로 줄인 문항(보기 중복 없음·정답 검증).
    if (RevisedSocial3F.owns(stageId)) return RevisedSocial3F.itemsFor(stageId);
    final unit = socialIntegratedById(stageId);
    if (unit == null) return const [];
    final seen = <String>{};
    return [
      for (final question in [
        ...unit.practiceQuestions,
        ...unit.examQuestions,
        ...unit.conceptQuestions,
      ])
        if (seen.add(question.id)) question,
    ];
  }

  static List<DuelQuestion> _socialChoices(List<SocialQuestion> items) => [
    for (final item in items)
      if (item.choices.length >= 2 &&
          item.answerIndex >= 0 &&
          item.answerIndex < item.choices.length)
        DuelQuestion(
          id: item.id,
          prompt: item.prompt,
          sentence: item.source ?? '',
          options: item.choices,
          correctIndex: item.answerIndex,
        ),
  ];

  static List<SciencePredictItem> scienceItemsFor(String stageId) {
    // 중등 과학 학습소(새 23단원) 단원: 개념대화 · 분류 · 심화 글 문항.
    if (RevisedScience3F.owns(stageId)) {
      return [
        for (final item in RevisedScience3F.itemsFor(stageId))
          if (usablePredict(item)) item,
      ];
    }
    var items = const <SciencePredictItem>[];
    try {
      items = PhysicsCurriculumPractice.forLevelId(stageId);
    } catch (_) {}
    if (items.isEmpty) {
      try {
        items = PhysicsCurriculumPractice.forTopic(stageId);
      } catch (_) {}
    }
    return [
      for (final item in items)
        if (usablePredict(item)) item,
    ];
  }

  /// 객관식이고, 그림이 있으면 경로가 있고, 그림이 없으면 글만으로 풀 수 있는지.
  static bool usablePredict(SciencePredictItem item) {
    if (item.choices.length < 2) return false;
    if (item.correctIndex < 0 || item.correctIndex >= item.choices.length) {
      return false;
    }
    final hasArt =
        (item.imageAsset != null && item.imageAsset!.isNotEmpty) ||
        (item.sceneAsset != null && item.sceneAsset!.isNotEmpty);
    if (hasArt) return true;
    return !_figureWords.hasMatch(item.question);
  }

  static bool usableHistory(SciencePredictItem item) {
    if (item.choices.length < 2) return false;
    if (item.correctIndex < 0 || item.correctIndex >= item.choices.length) {
      return false;
    }
    final hasArt =
        (item.imageAsset != null && item.imageAsset!.isNotEmpty) ||
        (item.sceneAsset != null && item.sceneAsset!.isNotEmpty);
    if (hasArt) return true;
    return !_historyNeedFigure.hasMatch(item.question);
  }

  static List<DuelQuestion> _choices(List<SciencePredictItem> items) => [
    for (final item in items)
      DuelQuestion(
        id: item.id,
        prompt: item.choices.first.startsWith('O ·')
            ? '다음 문장의 옳고 그름을 판단하세요.\n${item.question}'
            : item.question,
        sentence: '',
        options: item.choices,
        correctIndex: item.correctIndex,
        imageAsset: item.imageAsset ?? '',
        sceneAsset: item.sceneAsset ?? '',
      ),
  ];
}
