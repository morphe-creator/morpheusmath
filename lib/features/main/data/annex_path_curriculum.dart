import 'package:morpheusmath/features/korean/data/korean_situation_speech.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/main/data/annex_path_progress.dart';

/// 레벨 안 만나기(②)에서 보여 주는 연상·획순 카드.
class AnnexMeetCard {
  const AnnexMeetCard({
    required this.symbol,
    required this.title,
    required this.speech,
    required this.visualCue,
    this.equationCue,
    this.strokeHints = const [],
  });

  final String symbol;
  final String title;
  final String speech;
  final String visualCue;
  final String? equationCue;
  final List<String> strokeHints;
}

/// 레벨 안 놀이 퀴즈(④) 및 미니 보스 문항.
class AnnexQuizQuestion {
  const AnnexQuizQuestion({
    required this.id,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.hint,
    required this.sourceLevel,
    this.visualCue,
    this.audioText,
  });

  final String id;
  final String prompt;
  final List<String> choices;
  final String answer;
  final String hint;
  final int sourceLevel;
  final String? visualCue;
  final String? audioText;

  String get spokenPrompt => audioText ?? prompt;
}

/// 한글 길 / 숫자 길의 한 레벨 정의.
class AnnexLevelSpec {
  const AnnexLevelSpec({
    required this.path,
    required this.level,
    required this.nodeLabel,
    required this.title,
    required this.introScene,
    required this.introVisual,
    required this.meetCards,
    required this.traceTargets,
    required this.traceUsesDrawing,
    required this.questions,
  });

  final AnnexPathKind path;
  final int level;
  final String nodeLabel;
  final String title;
  final String introScene;
  final String introVisual;
  final List<AnnexMeetCard> meetCards;
  final List<String> traceTargets;
  final bool traceUsesDrawing;
  final List<AnnexQuizQuestion> questions;
}

/// 별관 학습소 한글 길(Lv.1~10)과 숫자 길(Lv.1~7) 커리큘럼.
class AnnexPathCurriculum {
  AnnexPathCurriculum._();

  static List<AnnexLevelSpec> levelsFor(AnnexPathKind path) =>
      path == AnnexPathKind.hangul ? hangulLevels : numberLevels;

  static AnnexLevelSpec levelOf(AnnexPathKind path, int level) {
    final list = levelsFor(path);
    return list[(level - 1).clamp(0, list.length - 1)];
  }

  /// 미니 보스 문항(1: 한글 Lv.1~4 혼합 8문항, 2: 한글 Lv.5~8 혼합 8문항).
  static List<AnnexQuizQuestion> miniBossQuestions(int bossIndex) {
    final levels = bossIndex == 1 ? [1, 2, 3, 4] : [5, 6, 7, 8];
    final result = <AnnexQuizQuestion>[];
    for (final lv in levels) {
      final spec = levelOf(AnnexPathKind.hangul, lv);
      result.addAll(spec.questions.take(2));
    }
    return result;
  }

  static final List<AnnexLevelSpec> hangulLevels = [
    // Lv.1 소리 놀이
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 1,
      nodeLabel: '소리',
      title: '소리 놀이',
      introScene: '호롱이랑 동물과 물건의 소리를 귀 기울여 들어 볼까요?',
      introVisual: '🐶 🐱 🚗 ☎️',
      meetCards: [
        AnnexMeetCard(symbol: '멍멍', title: '강아지 소리', speech: '강아지는 멍멍 짖어요.', visualCue: '🐶', equationCue: '🐶 = 멍멍'),
        AnnexMeetCard(symbol: '야옹', title: '고양이 소리', speech: '고양이는 야옹 울어요.', visualCue: '🐱', equationCue: '🐱 = 야옹'),
        AnnexMeetCard(symbol: '빵빵', title: '자동차 소리', speech: '자동차는 빵빵 달려요.', visualCue: '🚗', equationCue: '🚗 = 빵빵'),
        AnnexMeetCard(symbol: '따르릉', title: '전화기 소리', speech: '전화기는 따르릉 울려요.', visualCue: '☎️', equationCue: '☎️ = 따르릉'),
      ],
      traceTargets: ['멍멍', '야옹', '빵빵'],
      traceUsesDrawing: false,
      questions: [
        AnnexQuizQuestion(id: 'H1-1', prompt: '음메! 어떤 동물 소리일까요?', visualCue: '🔊 음메', choices: ['🐄 소', '🐱 고양이', '🚗 자동차'], answer: '🐄 소', hint: '소는 음메 하고 울어요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'H1-2', prompt: '멍멍! 어떤 동물 소리일까요?', visualCue: '🔊 멍멍', choices: ['🐶 강아지', '🦆 오리', '🚂 기차'], answer: '🐶 강아지', hint: '강아지가 멍멍 짖어요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'H1-3', prompt: '야옹! 어떤 동물 소리일까요?', visualCue: '🔊 야옹', choices: ['🐱 고양이', '🐸 개구리', '🐶 강아지'], answer: '🐱 고양이', hint: '고양이가 야옹 울어요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'H1-4', prompt: '빵빵! 어떤 탈것 소리일까요?', visualCue: '🔊 빵빵', choices: ['🚗 자동차', '☎️ 전화기', '🐄 소'], answer: '🚗 자동차', hint: '자동차 경적이 빵빵 울려요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'H1-5', prompt: '개굴개굴! 어떤 동물 소리일까요?', visualCue: '🔊 개굴개굴', choices: ['🐸 개구리', '🐱 고양이', '🐶 강아지'], answer: '🐸 개구리', hint: '개구리가 개굴개굴 노래해요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'H1-6', prompt: '느! 소리에 맞는 글자를 골라요.', visualCue: '🔊 느', audioText: '느', choices: ['ㄴ', 'ㅁ', 'ㄱ'], answer: 'ㄴ', hint: '니은은 느 소리가 나요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'H1-7', prompt: '그! 소리에 맞는 글자를 골라요.', visualCue: '🔊 그', audioText: '그', choices: ['ㄱ', 'ㄴ', 'ㅅ'], answer: 'ㄱ', hint: '기역은 그 소리가 나요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'H1-8', prompt: '므! 소리에 맞는 글자를 골라요.', visualCue: '🔊 므', audioText: '므', choices: ['ㅁ', 'ㄱ', 'ㅇ'], answer: 'ㅁ', hint: '미음은 므 소리가 나요.', sourceLevel: 1),
      ],
    ),
    // Lv.2 모음
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 2,
      nodeLabel: 'ㅏ',
      title: '모음',
      introScene: '나무 가지처럼 뻗은 모음 친구들을 만나 볼까요?',
      introVisual: '🌳 → ㅏ',
      meetCards: [
        AnnexMeetCard(symbol: 'ㅏ', title: '아 (가지 뻗은 나무)', speech: '오른쪽으로 가지가 뻗은 나무처럼 아!', visualCue: '🌳', equationCue: '🌳 = ㅏ', strokeHints: ['1. 위에서 아래로 길게', '2. 가운데에서 오른쪽으로']),
        AnnexMeetCard(symbol: 'ㅗ', title: '오 (솟은 새싹)', speech: '땅 위로 새싹이 쏙 솟은 모양 오!', visualCue: '🌱', equationCue: '🌱 = ㅗ', strokeHints: ['1. 위에서 아래로 짧게', '2. 왼쪽에서 오른쪽으로 길게']),
        AnnexMeetCard(symbol: 'ㅜ', title: '우 (내린 뿌리)', speech: '땅 아래로 뿌리가 내린 모양 우!', visualCue: '🪴', equationCue: '🪴 = ㅜ', strokeHints: ['1. 왼쪽에서 오른쪽으로 길게', '2. 가운데에서 아래로 짧게']),
        AnnexMeetCard(symbol: 'ㅣ', title: '이 (곧은 기둥)', speech: '곧게 선 기둥 모양 이!', visualCue: '🪵', equationCue: '🪵 = ㅣ', strokeHints: ['1. 위에서 아래로 곧게']),
      ],
      traceTargets: ['ㅏ', 'ㅗ', 'ㅜ'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'H2-1', prompt: '가지가 오른쪽으로 뻗은 나무 모양 모음은?', visualCue: '🌳', choices: ['ㅏ', 'ㅓ', 'ㅗ'], answer: 'ㅏ', hint: 'ㅏ는 오른쪽으로 가지가 뻗었어요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'H2-2', prompt: '땅 위로 새싹이 솟은 모양 모음은?', visualCue: '🌱', choices: ['ㅗ', 'ㅜ', 'ㅡ'], answer: 'ㅗ', hint: 'ㅗ는 위로 쏙 올라왔어요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'H2-3', prompt: '땅 아래로 뿌리가 내린 모양 모음은?', visualCue: '🪴', choices: ['ㅜ', 'ㅗ', 'ㅏ'], answer: 'ㅜ', hint: 'ㅜ는 아래로 내려가요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'H2-4', prompt: '아! 소리에 맞는 모음을 골라요.', visualCue: '🔊 아', audioText: '아', choices: ['ㅏ', 'ㅜ', 'ㅡ'], answer: 'ㅏ', hint: '입을 크게 벌리면 아!', sourceLevel: 2),
        AnnexQuizQuestion(id: 'H2-5', prompt: '어! 소리에 맞는 모음을 골라요.', visualCue: '🔊 어', audioText: '어', choices: ['ㅓ', 'ㅏ', 'ㅗ'], answer: 'ㅓ', hint: 'ㅓ는 왼쪽으로 가지가 있어요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'H2-6', prompt: '오! 소리에 맞는 모음을 골라요.', visualCue: '🔊 오', audioText: '오', choices: ['ㅗ', 'ㅜ', 'ㅣ'], answer: 'ㅗ', hint: '입술을 동그랗게 오!', sourceLevel: 2),
        AnnexQuizQuestion(id: 'H2-7', prompt: '으! 소리에 맞는 모음을 골라요.', visualCue: '🔊 으', audioText: '으', choices: ['ㅡ', 'ㅣ', 'ㅏ'], answer: 'ㅡ', hint: '누운 막대 모양은 ㅡ예요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'H2-8', prompt: '이! 소리에 맞는 모음을 골라요.', visualCue: '🔊 이', audioText: '이', choices: ['ㅣ', 'ㅡ', 'ㅓ'], answer: 'ㅣ', hint: '곧게 선 기둥 모양은 ㅣ예요.', sourceLevel: 2),
      ],
    ),
    // Lv.3 자음
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 3,
      nodeLabel: 'ㄱ',
      title: '자음',
      introScene: '주변 모양을 닮은 자음 친구들을 만나 볼까요?',
      introVisual: '⛰️ → ㅅ',
      meetCards: [
        AnnexMeetCard(symbol: 'ㄱ', title: '기역 (그)', speech: '기역! 꺾인 모서리 모양이에요.', visualCue: '📐', equationCue: '📐 = ㄱ', strokeHints: ['1. 오른쪽으로 긋고 아래로 내려요']),
        AnnexMeetCard(symbol: 'ㄴ', title: '니은 (느)', speech: '니은! 구석 모양을 닮았어요.', visualCue: '🪑', equationCue: '🪑 = ㄴ', strokeHints: ['1. 아래로 내리고 오른쪽으로 꺾어요']),
        AnnexMeetCard(symbol: 'ㅁ', title: '미음 (므)', speech: '미음! 네모난 입 모양이에요.', visualCue: '🖼️', equationCue: '🖼️ = ㅁ', strokeHints: ['1. 왼쪽 세로', '2. 위 가로·오른쪽 세로', '3. 아래 가로']),
        AnnexMeetCard(symbol: 'ㅅ', title: '시옷 (스)', speech: '시옷! 뾰족한 산 모양이에요.', visualCue: '⛰️', equationCue: '⛰️ = ㅅ', strokeHints: ['1. 왼쪽으로 비스듬히', '2. 오른쪽으로 비스듬히']),
      ],
      traceTargets: ['ㄱ', 'ㄴ', 'ㅁ'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'H3-1', prompt: '산 모양을 닮은 자음은?', visualCue: '⛰️', choices: ['ㅅ', 'ㅁ', 'ㅇ'], answer: 'ㅅ', hint: 'ㅅ은 뾰족한 산을 닮았어요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'H3-2', prompt: '네모난 액자 모양을 닮은 자음은?', visualCue: '🖼️', choices: ['ㅁ', 'ㅇ', 'ㄱ'], answer: 'ㅁ', hint: 'ㅁ은 네모 모양이에요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'H3-3', prompt: '동그라미 모양을 닮은 자음은?', visualCue: '⭕', choices: ['ㅇ', 'ㅁ', 'ㄴ'], answer: 'ㅇ', hint: 'ㅇ은 동그란 모양이에요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'H3-4', prompt: '기역! 그 소리가 나는 자음은?', visualCue: '🔊 기역', choices: ['ㄱ', 'ㄴ', 'ㄷ'], answer: 'ㄱ', hint: '기역은 ㄱ이에요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'H3-5', prompt: '니은! 느 소리가 나는 자음은?', visualCue: '🔊 니은', choices: ['ㄴ', 'ㄱ', 'ㅅ'], answer: 'ㄴ', hint: '니은은 ㄴ이에요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'H3-6', prompt: '디귿! 드 소리가 나는 자음은?', visualCue: '🔊 디귿', choices: ['ㄷ', 'ㅁ', 'ㅂ'], answer: 'ㄷ', hint: '디귿은 ㄷ이에요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'H3-7', prompt: '비읍! 브 소리가 나는 자음은?', visualCue: '🔊 비읍', choices: ['ㅂ', 'ㅁ', 'ㅈ'], answer: 'ㅂ', hint: '비읍은 ㅂ이에요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'H3-8', prompt: '지읒! 즈 소리가 나는 자음은?', visualCue: '🔊 지읒', choices: ['ㅈ', 'ㅅ', 'ㄱ'], answer: 'ㅈ', hint: '지읒은 ㅈ이에요.', sourceLevel: 3),
      ],
    ),
    // Lv.4 글자 만들기
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 4,
      nodeLabel: '가',
      title: '글자 만들기',
      introScene: '자음 조각과 모음 조각이 만나면 어떤 글자가 될까요?',
      introVisual: 'ㄱ + ㅏ = 가',
      meetCards: [
        AnnexMeetCard(symbol: '가', title: 'ㄱ + ㅏ = 가', speech: '기역과 아가 만나면 가!', visualCue: '🎒', equationCue: 'ㄱ + ㅏ = 가'),
        AnnexMeetCard(symbol: '나', title: 'ㄴ + ㅏ = 나', speech: '니은과 아가 만나면 나!', visualCue: '🦋', equationCue: 'ㄴ + ㅏ = 나'),
        AnnexMeetCard(symbol: '모', title: 'ㅁ + ㅗ = 모', speech: '미음과 오가 만나면 모!', visualCue: '👒', equationCue: 'ㅁ + ㅗ = 모'),
      ],
      traceTargets: ['가', '나', '모'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'H4-1', prompt: 'ㄱ 과 ㅏ 를 합치면 어떤 글자일까요?', visualCue: 'ㄱ + ㅏ = ?', choices: ['가', '고', '구'], answer: '가', hint: 'ㄱ과 ㅏ가 만나면 가예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'H4-2', prompt: 'ㄴ 과 ㅏ 를 합치면 어떤 글자일까요?', visualCue: 'ㄴ + ㅏ = ?', choices: ['나', '노', '누'], answer: '나', hint: 'ㄴ과 ㅏ가 만나면 나예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'H4-3', prompt: 'ㅁ 과 ㅗ 를 합치면 어떤 글자일까요?', visualCue: 'ㅁ + ㅗ = ?', choices: ['모', '무', '마'], answer: '모', hint: 'ㅁ과 ㅗ가 만나면 모예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'H4-4', prompt: 'ㅅ 과 ㅗ 를 합치면 어떤 글자일까요?', visualCue: 'ㅅ + ㅗ = ?', choices: ['소', '사', '수'], answer: '소', hint: 'ㅅ과 ㅗ가 만나면 소예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'H4-5', prompt: '「가」를 조각으로 나누면?', visualCue: '가 = ? + ?', choices: ['ㄱ + ㅏ', 'ㄴ + ㅏ', 'ㄱ + ㅗ'], answer: 'ㄱ + ㅏ', hint: '가는 ㄱ과 ㅏ로 이루어졌어요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'H4-6', prompt: '모! 들은 글자를 골라요.', visualCue: '🔊 모', audioText: '모', choices: ['모', '무', '마'], answer: '모', hint: 'ㅁ 아래에 ㅗ가 있어요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'H4-7', prompt: '바! 들은 글자를 골라요.', visualCue: '🔊 바', audioText: '바', choices: ['바', '보', '부'], answer: '바', hint: 'ㅂ과 ㅏ가 만나면 바예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'H4-8', prompt: '두! 들은 글자를 골라요.', visualCue: '🔊 두', audioText: '두', choices: ['두', '도', '다'], answer: '두', hint: 'ㄷ 아래에 ㅜ가 있어요.', sourceLevel: 4),
      ],
    ),
    // Lv.5 받침 맛보기
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 5,
      nodeLabel: '밥',
      title: '받침 맛보기',
      introScene: '글자 아래에 받침이 내려앉으면 끝소리가 달라져요.',
      introVisual: '바 + ㅂ = 밥',
      meetCards: [
        AnnexMeetCard(symbol: '밥', title: '바 + ㅂ = 밥', speech: '바 아래에 비읍 받침이 오면 밥!', visualCue: '🍚', equationCue: '바 + ㅂ = 밥'),
        AnnexMeetCard(symbol: '집', title: '지 + ㅂ = 집', speech: '지 아래에 비읍 받침이 오면 집!', visualCue: '🏠', equationCue: '지 + ㅂ = 집'),
        AnnexMeetCard(symbol: '공', title: '고 + ㅇ = 공', speech: '고 아래에 이응 받침이 오면 공!', visualCue: '⚽', equationCue: '고 + ㅇ = 공'),
      ],
      traceTargets: ['밥', '집', '공'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'H5-1', prompt: '밥! 들은 글자를 골라요.', visualCue: '🍚 🔊 밥', audioText: '밥', choices: ['밥', '바', '방'], answer: '밥', hint: '입술을 닫는 ㅂ 받침이 있어요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'H5-2', prompt: '간! 들은 글자를 골라요.', visualCue: '🔊 간', audioText: '간', choices: ['간', '가', '강'], answer: '간', hint: '가 아래에 ㄴ 받침이 있어요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'H5-3', prompt: '다 아래에 ㄹ 받침을 넣으면?', visualCue: '다 + ㄹ = ?', choices: ['달', '단', '답'], answer: '달', hint: '밤하늘에 뜨는 달이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'H5-4', prompt: '고 아래에 ㅇ 받침을 넣으면?', visualCue: '고 + ㅇ = ?', choices: ['공', '곰', '곳'], answer: '공', hint: '동그란 공이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'H5-5', prompt: '집! 들은 글자를 골라요.', visualCue: '🏠 🔊 집', audioText: '집', choices: ['집', '지', '진'], answer: '집', hint: '지 아래에 ㅂ 받침이 있어요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'H5-6', prompt: '「밥」과 같은 받침이 있는 글자는?', visualCue: '밥 ↔ ?', choices: ['집', '공', '달'], answer: '집', hint: '밥과 집 모두 ㅂ 받침이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'H5-7', prompt: '「곰」에서 받침은 어떤 자음인가요?', visualCue: '🐻 곰', choices: ['ㅁ', 'ㅇ', 'ㅂ'], answer: 'ㅁ', hint: '고 아래에 ㅁ이 받침이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'H5-8', prompt: '「문」에서 받침은 어떤 자음인가요?', visualCue: '🚪 문', choices: ['ㄴ', 'ㄹ', 'ㅁ'], answer: 'ㄴ', hint: '무 아래에 ㄴ이 받침이에요.', sourceLevel: 5),
      ],
    ),
    // Lv.6 낱말 읽기 1
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 6,
      nodeLabel: '나비',
      title: '낱말 읽기 1',
      introScene: '글자 두 개가 만나 예쁜 낱말이 되었어요. 함께 읽어 볼까요?',
      introVisual: '🦋 나 · 비',
      meetCards: [
        AnnexMeetCard(symbol: '나비', title: '나 + 비', speech: '나, 비! 팔랑팔랑 나비예요.', visualCue: '🦋', equationCue: '나 + 비 = 나비'),
        AnnexMeetCard(symbol: '나무', title: '나 + 무', speech: '나, 무! 푸른 나무예요.', visualCue: '🌳', equationCue: '나 + 무 = 나무'),
        AnnexMeetCard(symbol: '모자', title: '모 + 자', speech: '모, 자! 머리에 쓰는 모자예요.', visualCue: '👒', equationCue: '모 + 자 = 모자'),
      ],
      traceTargets: ['나비', '나무', '모자'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'H6-1', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '🦋', choices: ['나비', '나무', '모자'], answer: '나비', hint: '날개가 예쁜 나비예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'H6-2', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '🌳', choices: ['나무', '나비', '바나나'], answer: '나무', hint: '나와 무가 만나 나무예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'H6-3', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '👒', choices: ['모자', '사자', '오리'], answer: '모자', hint: '머리에 쓰는 모자예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'H6-4', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '🦆', choices: ['오리', '우리', '모자'], answer: '오리', hint: '꽥꽥 우는 오리예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'H6-5', prompt: '「사자」의 첫 글자는 무엇일까요?', visualCue: '🦁 🔊 사자', audioText: '사자', choices: ['사', '자', '소'], answer: '사', hint: '사자의 첫 글자는 사예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'H6-6', prompt: '「포도」의 첫 글자는 무엇일까요?', visualCue: '🍇 🔊 포도', audioText: '포도', choices: ['포', '도', '보'], answer: '포', hint: '포도의 첫 글자는 포예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'H6-7', prompt: '「구두」를 바르게 만든 카드는?', visualCue: '👞', choices: ['구 + 두', '고 + 도', '구 + 무'], answer: '구 + 두', hint: '구와 두가 만나 구두예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'H6-8', prompt: '「치마」를 바르게 만든 카드는?', visualCue: '👗', choices: ['치 + 마', '차 + 마', '치 + 바'], answer: '치 + 마', hint: '치와 마가 만나 치마예요.', sourceLevel: 6),
      ],
    ),
    // Lv.7 낱말 읽기 2
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 7,
      nodeLabel: '수박',
      title: '낱말 읽기 2',
      introScene: '이번에는 받침이 들어 있는 낱말을 읽어 볼까요?',
      introVisual: '🍉 수 · 박',
      meetCards: [
        AnnexMeetCard(symbol: '수박', title: '수 + 박', speech: '시원한 수박! 박에 기역 받침이 있어요.', visualCue: '🍉', equationCue: '수 + 박 = 수박'),
        AnnexMeetCard(symbol: '가방', title: '가 + 방', speech: '학교 가는 가방! 방에 이응 받침이 있어요.', visualCue: '🎒', equationCue: '가 + 방 = 가방'),
        AnnexMeetCard(symbol: '우산', title: '우 + 산', speech: '비 올 때 쓰는 우산! 산에 니은 받침이 있어요.', visualCue: '☂️', equationCue: '우 + 산 = 우산'),
      ],
      traceTargets: ['수박', '가방', '우산'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'H7-1', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '🍉', choices: ['수박', '수건', '박수'], answer: '수박', hint: '여름 과일 수박이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'H7-2', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '🎒', choices: ['가방', '가면', '방석'], answer: '가방', hint: '책을 넣는 가방이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'H7-3', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '☂️', choices: ['우산', '우유', '산책'], answer: '우산', hint: '비를 막아 주는 우산이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'H7-4', prompt: '그림에 맞는 낱말을 골라요.', visualCue: '✏️', choices: ['연필', '연못', '필통'], answer: '연필', hint: '글씨를 쓰는 연필이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'H7-5', prompt: '「수박」의 「박」에는 어떤 받침이 있나요?', visualCue: '🍉 수바 + ?', choices: ['ㄱ', 'ㄴ', 'ㅁ'], answer: 'ㄱ', hint: '바 아래에 ㄱ이 오면 박이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'H7-6', prompt: '「가방」의 「방」에는 어떤 받침이 있나요?', visualCue: '🎒 가바 + ?', choices: ['ㅇ', 'ㅂ', 'ㄴ'], answer: 'ㅇ', hint: '바 아래에 ㅇ이 오면 방이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'H7-7', prompt: '「책상」! 들은 낱말을 골라요.', visualCue: '🔊 책상', audioText: '책상', choices: ['책상', '책방', '식탁'], answer: '책상', hint: '공부하는 책상이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'H7-8', prompt: '「사탕」! 들은 낱말을 골라요.', visualCue: '🍬 🔊 사탕', audioText: '사탕', choices: ['사탕', '사과', '설탕'], answer: '사탕', hint: '달콤한 사탕이에요.', sourceLevel: 7),
      ],
    ),
    // Lv.8 낱말 쓰기
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 8,
      nodeLabel: '사과',
      title: '낱말 쓰기',
      introScene: '들은 낱말을 카드로 만들고 손으로 직접 써 볼까요?',
      introVisual: '🍎 [사] [과]',
      meetCards: [
        AnnexMeetCard(symbol: '사과', title: '사 + 과', speech: '빨간 사과! 사, 과 두 글자예요.', visualCue: '🍎', equationCue: '사 + 과 = 사과'),
        AnnexMeetCard(symbol: '토끼', title: '토 + 끼', speech: '깡총깡총 토끼! 토, 끼 두 글자예요.', visualCue: '🐰', equationCue: '토 + 끼 = 토끼'),
        AnnexMeetCard(symbol: '구름', title: '구 + 름', speech: '하늘의 구름! 름에 미음 받침이 있어요.', visualCue: '☁️', equationCue: '구 + 름 = 구름'),
      ],
      traceTargets: ['사과', '토끼', '구름'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'H8-1', prompt: '사과! 바른 음절 카드를 골라요.', visualCue: '🍎 🔊 사과', audioText: '사과', choices: ['사 + 과', '사 + 가', '소 + 과'], answer: '사 + 과', hint: '사 뒤에 과가 와요.', sourceLevel: 8),
        AnnexQuizQuestion(id: 'H8-2', prompt: '바나나! 바른 낱말을 골라요.', visualCue: '🍌 🔊 바나나', audioText: '바나나', choices: ['바나나', '바나라', '파나나'], answer: '바나나', hint: '바, 나, 나 세 글자예요.', sourceLevel: 8),
        AnnexQuizQuestion(id: 'H8-3', prompt: '구름! 빈 받침에 들어갈 자음은?', visualCue: '☁️ 구르 + ?', choices: ['ㅁ', 'ㄴ', 'ㅇ'], answer: 'ㅁ', hint: '구름의 름에는 ㅁ 받침이에요.', sourceLevel: 8),
        AnnexQuizQuestion(id: 'H8-4', prompt: '하늘! 빈 받침에 들어갈 자음은?', visualCue: '🌤️ 하느 + ?', choices: ['ㄹ', 'ㄴ', 'ㄱ'], answer: 'ㄹ', hint: '하늘의 늘에는 ㄹ 받침이에요.', sourceLevel: 8),
        AnnexQuizQuestion(id: 'H8-5', prompt: '별님! 들은 낱말을 골라요.', visualCue: '⭐ 🔊 별님', audioText: '별님', choices: ['별님', '별빛', '달님'], answer: '별님', hint: '별과 님이 만나 별님이에요.', sourceLevel: 8),
        AnnexQuizQuestion(id: 'H8-6', prompt: '학교! 들은 낱말을 골라요.', visualCue: '🏫 🔊 학교', audioText: '학교', choices: ['학교', '학고', '하교'], answer: '학교', hint: '학에 ㄱ 받침이 있어요.', sourceLevel: 8),
        AnnexQuizQuestion(id: 'H8-7', prompt: '친구! 들은 낱말을 골라요.', visualCue: '🤝 🔊 친구', audioText: '친구', choices: ['친구', '치구', '친고'], answer: '친구', hint: '친에 ㄴ 받침이 있어요.', sourceLevel: 8),
        AnnexQuizQuestion(id: 'H8-8', prompt: '동생! 들은 낱말을 골라요.', visualCue: '🧒 🔊 동생', audioText: '동생', choices: ['동생', '동상', '도생'], answer: '동생', hint: '동과 생 모두 ㅇ 받침이에요.', sourceLevel: 8),
      ],
    ),
    // Lv.9 짧은 문장
    const AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 9,
      nodeLabel: '문',
      title: '짧은 문장',
      introScene: '낱말을 차례로 이어 짧은 문장을 읽어 볼까요?',
      introVisual: '👶 🍎 아기가 사과를 먹어요',
      meetCards: [
        AnnexMeetCard(symbol: '아기가 사과를 먹어요', title: '3어절 문장', speech: '아기가, 사과를, 먹어요.', visualCue: '👶🍎'),
        AnnexMeetCard(symbol: '나는 집에 가요', title: '3어절 문장', speech: '나는, 집에, 가요.', visualCue: '🚶🏠'),
        AnnexMeetCard(symbol: '강아지가 멍멍 짖어요', title: '3어절 문장', speech: '강아지가, 멍멍, 짖어요.', visualCue: '🐶🔊'),
      ],
      traceTargets: ['아기가 사과를 먹어요', '나는 집에 가요'],
      traceUsesDrawing: false,
      questions: [
        AnnexQuizQuestion(id: 'H9-1', prompt: '그림에 맞는 문장을 골라요.', visualCue: '👶 🍎', choices: ['아기가 사과를 먹어요', '아기가 모자를 써요', '아기가 공을 차요'], answer: '아기가 사과를 먹어요', hint: '아기가 맛있는 사과를 먹고 있어요.', sourceLevel: 9),
        AnnexQuizQuestion(id: 'H9-2', prompt: '나는 ___ 가요. 빈칸에 알맞은 말은?', visualCue: '🚶 🏠', choices: ['집에', '사과를', '노래'], answer: '집에', hint: '어디로 가는지 골라 봐요.', sourceLevel: 9),
        AnnexQuizQuestion(id: 'H9-3', prompt: '어절을 바르게 이어 놓은 문장은?', visualCue: '나비가 / 날아요', choices: ['나비가 날아요', '날아요 나비가', '나비가 먹어요'], answer: '나비가 날아요', hint: '누가 + 무엇을 해요 순서예요.', sourceLevel: 9),
        AnnexQuizQuestion(id: 'H9-4', prompt: '강아지가 ___ 짖어요. 빈칸에 알맞은 말은?', visualCue: '🐶 🔊', choices: ['멍멍', '야옹', '빵빵'], answer: '멍멍', hint: '강아지는 멍멍 짖어요.', sourceLevel: 9),
        AnnexQuizQuestion(id: 'H9-5', prompt: '엄마가 밥을 ___. 빈칸에 알맞은 말은?', visualCue: '👩‍🍳 🍚', choices: ['지어요', '날아요', '달려요'], answer: '지어요', hint: '밥을 지어요라고 해요.', sourceLevel: 9),
        AnnexQuizQuestion(id: 'H9-6', prompt: '그림에 맞는 문장을 골라요.', visualCue: '🌧️ ☂️', choices: ['비가 내려요', '눈이 녹아요', '해가 떠요'], answer: '비가 내려요', hint: '하늘에서 비가 내려요.', sourceLevel: 9),
        AnnexQuizQuestion(id: 'H9-7', prompt: '친구가 공을 ___. 빈칸에 알맞은 말은?', visualCue: '🧒 ⚽', choices: ['차요', '먹어요', '자요'], answer: '차요', hint: '발로 공을 차요.', sourceLevel: 9),
        AnnexQuizQuestion(id: 'H9-8', prompt: '어절을 바르게 이어 놓은 문장은?', visualCue: '동생이 / 웃어요', choices: ['동생이 웃어요', '웃어요 동생이', '동생이 내려요'], answer: '동생이 웃어요', hint: '동생이 활짝 웃어요.', sourceLevel: 9),
      ],
    ),
    // Lv.10 생활 말 (상황에 맞는 말 1단계 재사용)
    AnnexLevelSpec(
      path: AnnexPathKind.hangul,
      level: 10,
      nodeLabel: '인사',
      title: '생활 말',
      introScene: '만나고 헤어질 때, 고마울 때 알맞은 인사말을 골라 볼까요?',
      introVisual: '👋 안녕! · 고마워!',
      meetCards: const [
        AnnexMeetCard(symbol: '안녕!', title: '만날 때 인사', speech: '친구를 만나면 반갑게 안녕!', visualCue: '👋'),
        AnnexMeetCard(symbol: '고마워.', title: '고마울 때', speech: '도와주면 따뜻하게 고마워.', visualCue: '💛'),
        AnnexMeetCard(symbol: '괜찮아.', title: '사과를 들을 때', speech: '친구가 미안해하면 괜찮아.', visualCue: '🤝'),
      ],
      traceTargets: const ['안녕!', '고마워.', '잘 먹겠습니다.'],
      traceUsesDrawing: false,
      questions: _buildLv10SituationQuestions(),
    ),
  ];

  static List<AnnexQuizQuestion> _buildLv10SituationQuestions() {
    final bank = KoreanSituationSpeech.questionsFor(
      KoreanHangulLearningLevel.grade1,
    );
    return bank.take(10).map((q) {
      final distractors = q.choices.where((c) => c != q.answer).take(2).toList();
      return AnnexQuizQuestion(
        id: 'H10-${q.id}',
        prompt: '${q.speakerLabel} "${q.line}"',
        visualCue: '💬 "${q.line}"',
        audioText: '${q.speakerLabel} ${q.line}',
        choices: [q.answer, ...distractors],
        answer: q.answer,
        hint: q.explanation,
        sourceLevel: 10,
      );
    }).toList(growable: false);
  }

  static const List<AnnexLevelSpec> numberLevels = [
    // Lv.1 숫자와 친해지기 (1~5)
    AnnexLevelSpec(
      path: AnnexPathKind.number,
      level: 1,
      nodeLabel: '1~5',
      title: '숫자와 친해지기',
      introScene: '사과를 하나씩 세면서 숫자 1부터 5까지 친해져 볼까요?',
      introVisual: '🍎🍎🍎 = 3',
      meetCards: [
        AnnexMeetCard(symbol: '1', title: '하나 (1)', speech: '사과가 한 개, 숫자 일!', visualCue: '🍎', equationCue: '🍎 = 1'),
        AnnexMeetCard(symbol: '2', title: '둘 (2)', speech: '사과가 두 개, 숫자 이!', visualCue: '🍎🍎', equationCue: '🍎🍎 = 2'),
        AnnexMeetCard(symbol: '3', title: '셋 (3)', speech: '사과가 세 개, 숫자 삼!', visualCue: '🍎🍎🍎', equationCue: '🍎🍎🍎 = 3'),
        AnnexMeetCard(symbol: '4', title: '넷 (4)', speech: '사과가 네 개, 숫자 사!', visualCue: '🍎🍎🍎🍎', equationCue: '🍎×4 = 4'),
        AnnexMeetCard(symbol: '5', title: '다섯 (5)', speech: '사과가 다섯 개, 숫자 오!', visualCue: '🍎🍎🍎🍎🍎', equationCue: '🍎×5 = 5'),
      ],
      traceTargets: ['1', '2', '3'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'N1-1', prompt: '사과는 모두 몇 개일까요?', visualCue: '🍎🍎🍎', choices: ['3', '2', '4'], answer: '3', hint: '하나, 둘, 셋! 3개예요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'N1-2', prompt: '별은 모두 몇 개일까요?', visualCue: '⭐⭐⭐⭐⭐', choices: ['5', '4', '3'], answer: '5', hint: '하나씩 세면 5개예요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'N1-3', prompt: '숫자 2와 같은 개수 그림은?', visualCue: '2', choices: ['🍌🍌', '🍌', '🍌🍌🍌'], answer: '🍌🍌', hint: '바나나가 두 개 있어요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'N1-4', prompt: '숫자 4와 같은 개수 그림은?', visualCue: '4', choices: ['🍓🍓🍓🍓', '🍓🍓', '🍓🍓🍓'], answer: '🍓🍓🍓🍓', hint: '딸기가 네 개 있어요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'N1-5', prompt: '개구리는 몇 마리일까요?', visualCue: '🐸', choices: ['1', '2', '3'], answer: '1', hint: '개구리가 한 마리 있어요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'N1-6', prompt: '오리는 몇 마리일까요?', visualCue: '🦆🦆', choices: ['2', '1', '4'], answer: '2', hint: '오리가 두 마리 있어요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'N1-7', prompt: '1, 2, ▢, 4. 빈칸에 들어갈 숫자는?', visualCue: '1  2  ▢  4', choices: ['3', '5', '1'], answer: '3', hint: '2 다음에는 3이 와요.', sourceLevel: 1),
        AnnexQuizQuestion(id: 'N1-8', prompt: '3, 4, ▢. 빈칸에 들어갈 숫자는?', visualCue: '3  4  ▢', choices: ['5', '2', '1'], answer: '5', hint: '4 다음에는 5가 와요.', sourceLevel: 1),
      ],
    ),
    // Lv.2 1부터 10까지 세기
    AnnexLevelSpec(
      path: AnnexPathKind.number,
      level: 2,
      nodeLabel: '1~10',
      title: '1부터 10까지 세기',
      introScene: '손가락 열 개처럼 1부터 10까지 차근차근 세어 볼까요?',
      introVisual: '1 · 2 · 3 · … · 10',
      meetCards: [
        AnnexMeetCard(symbol: '6', title: '여섯 (6)', speech: '다섯에 하나 더하면 여섯, 6!', visualCue: '●●●●● ●'),
        AnnexMeetCard(symbol: '7', title: '일곱 (7)', speech: '다섯에 둘 더하면 일곱, 7!', visualCue: '●●●●● ●●'),
        AnnexMeetCard(symbol: '8', title: '여덟 (8)', speech: '다섯에 셋 더하면 여덟, 8!', visualCue: '●●●●● ●●●'),
        AnnexMeetCard(symbol: '10', title: '열 (10)', speech: '다섯이 두 줄이면 열, 10!', visualCue: '●●●●● ●●●●●'),
      ],
      traceTargets: ['6', '7', '8'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'N2-1', prompt: '개구리는 모두 몇 마리일까요?', visualCue: '🐸🐸🐸🐸🐸 🐸🐸', choices: ['7', '6', '8'], answer: '7', hint: '다섯 마리에 두 마리가 더 있어요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'N2-2', prompt: '4, 5, ▢, 7. 빠진 숫자는?', visualCue: '4  5  ▢  7', choices: ['6', '8', '3'], answer: '6', hint: '5 다음에는 6이에요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'N2-3', prompt: '7, 8, ▢, 10. 빠진 숫자는?', visualCue: '7  8  ▢  10', choices: ['9', '6', '7'], answer: '9', hint: '8 다음에는 9예요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'N2-4', prompt: '별은 모두 몇 개일까요?', visualCue: '⭐⭐⭐⭐⭐ ⭐⭐⭐', choices: ['8', '7', '9'], answer: '8', hint: '다섯 개와 세 개면 8개예요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'N2-5', prompt: '사과는 모두 몇 개일까요?', visualCue: '🍎🍎🍎🍎🍎 🍎', choices: ['6', '5', '7'], answer: '6', hint: '다섯 개에 한 개 더하면 6개예요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'N2-6', prompt: '9 다음에는 어떤 숫자가 올까요?', visualCue: '9 → ▢', choices: ['10', '8', '7'], answer: '10', hint: '아홉 다음은 열, 10이에요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'N2-7', prompt: '구슬은 모두 몇 개일까요?', visualCue: '🔵🔵🔵🔵🔵 🔵🔵🔵🔵', choices: ['9', '8', '10'], answer: '9', hint: '다섯 개와 네 개면 9개예요.', sourceLevel: 2),
        AnnexQuizQuestion(id: 'N2-8', prompt: '작은 수부터 바르게 늘어놓은 것은?', visualCue: '순서 맞추기', choices: ['6, 7, 8', '8, 6, 7', '7, 8, 6'], answer: '6, 7, 8', hint: '6, 7, 8 순서로 커져요.', sourceLevel: 2),
      ],
    ),
    // Lv.3 많다, 적다, 같다
    AnnexLevelSpec(
      path: AnnexPathKind.number,
      level: 3,
      nodeLabel: '비교',
      title: '많다, 적다, 같다',
      introScene: '어느 쪽이 더 많고 적은지 눈으로 비교해 볼까요?',
      introVisual: '🍎🍎🍎 vs 🍎🍎',
      meetCards: [
        AnnexMeetCard(symbol: '많다', title: '더 많은 쪽', speech: '사과 4개가 사과 2개보다 더 많아요.', visualCue: '🍎🍎🍎🍎 > 🍎🍎'),
        AnnexMeetCard(symbol: '적다', title: '더 적은 쪽', speech: '사과 2개가 사과 4개보다 더 적어요.', visualCue: '🍎🍎 < 🍎🍎🍎🍎'),
        AnnexMeetCard(symbol: '같다', title: '수가 같아요', speech: '사과 3개와 사과 3개는 개수가 같아요.', visualCue: '🍎🍎🍎 = 🍎🍎🍎'),
      ],
      traceTargets: ['많다', '적다', '같다'],
      traceUsesDrawing: false,
      questions: [
        AnnexQuizQuestion(id: 'N3-1', prompt: '더 큰 수를 골라요.', visualCue: '5  vs  3', choices: ['5', '3', '같아요'], answer: '5', hint: '5가 3보다 더 커요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'N3-2', prompt: '더 적은 쪽을 골라요.', visualCue: '🍓🍓  vs  🍓🍓🍓🍓', choices: ['🍓🍓 (2개)', '🍓🍓🍓🍓 (4개)', '같아요'], answer: '🍓🍓 (2개)', hint: '2개가 4개보다 적어요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'N3-3', prompt: '두 수의 크기는 어떤가요?', visualCue: '6  vs  6', choices: ['같아요', '왼쪽이 커요', '오른쪽이 커요'], answer: '같아요', hint: '둘 다 6이라서 같아요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'N3-4', prompt: '더 많은 쪽을 골라요.', visualCue: '⭐×7  vs  ⭐×4', choices: ['⭐×7', '⭐×4', '같아요'], answer: '⭐×7', hint: '7이 4보다 많아요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'N3-5', prompt: '더 작은 수를 골라요.', visualCue: '8  vs  5', choices: ['5', '8', '같아요'], answer: '5', hint: '5가 8보다 작아요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'N3-6', prompt: '9와 6 중 더 큰 수는?', visualCue: '9  vs  6', choices: ['9', '6', '같아요'], answer: '9', hint: '9가 6보다 3만큼 더 커요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'N3-7', prompt: '사과 3개와 배 3개는 어떤가요?', visualCue: '🍎🍎🍎  vs  🍐🍐🍐', choices: ['수가 같아요', '사과가 많아요', '배가 많아요'], answer: '수가 같아요', hint: '둘 다 3개로 같아요.', sourceLevel: 3),
        AnnexQuizQuestion(id: 'N3-8', prompt: '가장 큰 수를 골라요.', visualCue: '2,  7,  4', choices: ['7', '4', '2'], answer: '7', hint: '2, 4, 7 중 7이 가장 커요.', sourceLevel: 3),
      ],
    ),
    // Lv.4 모양과 위치 놀이
    AnnexLevelSpec(
      path: AnnexPathKind.number,
      level: 4,
      nodeLabel: '모양',
      title: '모양과 위치 놀이',
      introScene: '동그라미, 세모, 네모와 위·아래 위치를 찾아볼까요?',
      introVisual: '⭕ 🔺 🟦',
      meetCards: [
        AnnexMeetCard(symbol: '⭕', title: '동그라미', speech: '시계와 공처럼 둥근 동그라미예요.', visualCue: '⚽'),
        AnnexMeetCard(symbol: '🔺', title: '세모', speech: '지붕과 산처럼 뾰족한 세모예요.', visualCue: '⛰️'),
        AnnexMeetCard(symbol: '🟦', title: '네모', speech: '창문과 책처럼 반듯한 네모예요.', visualCue: '📘'),
      ],
      traceTargets: ['○', '△', '□'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'N4-1', prompt: '동그라미 모양을 닮은 물건은?', visualCue: '⭕', choices: ['⚽ 공', '📘 책', '📐 삼각자'], answer: '⚽ 공', hint: '공은 둥근 동그라미예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'N4-2', prompt: '세모 모양을 닮은 것은?', visualCue: '🔺', choices: ['🍕 피자 조각', '⚽ 공', '🖼️ 액자'], answer: '🍕 피자 조각', hint: '피자 조각은 뾰족한 세모예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'N4-3', prompt: '네모 모양을 닮은 물건은?', visualCue: '🟦', choices: ['📘 책', '⚽ 공', '🍦 콘'], answer: '📘 책', hint: '책은 반듯한 네모예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'N4-4', prompt: '변이 3개인 모양은?', visualCue: '🔺', choices: ['세모', '네모', '동그라미'], answer: '세모', hint: '세모는 뾰족한 꼭짓점이 3개예요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'N4-5', prompt: '책상 위에 공이 있어요. 공은 어디에 있나요?', visualCue: '⚽ 위 · 🪑', choices: ['위', '아래', '뒤'], answer: '위', hint: '책상 위에 올려져 있어요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'N4-6', prompt: '나무 아래에 강아지가 있어요. 강아지는 어디에 있나요?', visualCue: '🌳 아래 · 🐶', choices: ['아래', '위', '안'], answer: '아래', hint: '나무 밑, 아래에 있어요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'N4-7', prompt: '상자 안에 고양이가 있어요. 고양이는 어디에 있나요?', visualCue: '📦🐱', choices: ['안', '밖', '위'], answer: '안', hint: '상자 속에 들어가 있어요.', sourceLevel: 4),
        AnnexQuizQuestion(id: 'N4-8', prompt: '동그라미, 세모, 동그라미, ▢. 다음 모양은?', visualCue: '⭕ 🔺 ⭕ ▢', choices: ['🔺 세모', '⭕ 동그라미', '🟦 네모'], answer: '🔺 세모', hint: '동그라미와 세모가 번갈아 나와요.', sourceLevel: 4),
      ],
    ),
    // Lv.5 가르기와 모으기 (신규, 10칸 판)
    AnnexLevelSpec(
      path: AnnexPathKind.number,
      level: 5,
      nodeLabel: '가르기',
      title: '가르기와 모으기',
      introScene: '사과를 두 접시에 나눠 담고 10칸 판을 채워 볼까요?',
      introVisual: '5 = 2 + 3 · 10칸 판',
      meetCards: [
        AnnexMeetCard(symbol: '5 = 2 + 3', title: '5 가르기', speech: '다섯은 둘과 셋으로 가를 수 있어요.', visualCue: '🍎🍎 | 🍎🍎🍎'),
        AnnexMeetCard(symbol: '3 + 4 = 7', title: '모으기', speech: '셋과 넷을 모으면 일곱이 돼요.', visualCue: '🔵🔵🔵 + 🔵🔵🔵🔵 = 7'),
        AnnexMeetCard(symbol: '7 + 3 = 10', title: '10 만들기', speech: '10칸 판에 7개가 있으면 3개를 더 채워 10이 돼요.', visualCue: '🔵🔵🔵🔵🔵 / 🔵🔵⬜⬜⬜'),
      ],
      traceTargets: ['다섯은 둘과 셋', '일곱과 셋은 열'],
      traceUsesDrawing: false,
      questions: [
        AnnexQuizQuestion(id: 'N5-1', prompt: '5를 2와 무엇으로 가를까요?', visualCue: '5 = 2 + ▢', choices: ['3', '2', '4'], answer: '3', hint: '2와 3을 모으면 5예요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'N5-2', prompt: '3과 4를 모으면 얼마일까요?', visualCue: '3 + 4 = ▢', choices: ['7', '6', '8'], answer: '7', hint: '3에서 4만큼 더 세면 7이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'N5-3', prompt: '10칸 판에 7개가 채워졌어요. 10을 만들려면 몇 개가 더 필요할까요?', visualCue: '7 + ▢ = 10', choices: ['3', '2', '4'], answer: '3', hint: '빈칸이 3칸 남았어요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'N5-4', prompt: '10칸 판에 6개가 있어요. 10을 만들려면?', visualCue: '6 + ▢ = 10', choices: ['4', '3', '5'], answer: '4', hint: '6과 4를 모으면 10이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'N5-5', prompt: '6을 1과 무엇으로 가를까요?', visualCue: '6 = 1 + ▢', choices: ['5', '4', '6'], answer: '5', hint: '1과 5를 모으면 6이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'N5-6', prompt: '8을 5와 무엇으로 가를까요?', visualCue: '8 = 5 + ▢', choices: ['3', '2', '4'], answer: '3', hint: '5와 3을 모으면 8이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'N5-7', prompt: '10칸 판에 8개가 있어요. 10을 만들려면?', visualCue: '8 + ▢ = 10', choices: ['2', '3', '1'], answer: '2', hint: '8에 2를 더하면 10이에요.', sourceLevel: 5),
        AnnexQuizQuestion(id: 'N5-8', prompt: '4와 5를 모으면 얼마일까요?', visualCue: '4 + 5 = ▢', choices: ['9', '8', '10'], answer: '9', hint: '4와 5를 모으면 9예요.', sourceLevel: 5),
      ],
    ),
    // Lv.6 10보다 큰 수 (신규)
    AnnexLevelSpec(
      path: AnnexPathKind.number,
      level: 6,
      nodeLabel: '11~20',
      title: '10보다 큰 수',
      introScene: '10개 묶음 막대 하나와 낱개를 합쳐 11부터 20까지 알아봐요.',
      introVisual: '[10] + ●●●● = 14',
      meetCards: [
        AnnexMeetCard(symbol: '12', title: '10묶음 1개 + 낱개 2개', speech: '십과 이가 만나 십이, 열둘이에요.', visualCue: '[10] + ●● = 12'),
        AnnexMeetCard(symbol: '14', title: '10묶음 1개 + 낱개 4개', speech: '십과 사가 만나 십사, 열넷이에요.', visualCue: '[10] + ●●●● = 14'),
        AnnexMeetCard(symbol: '20', title: '10묶음 2개', speech: '10묶음이 두 개면 이십, 스물이에요.', visualCue: '[10] + [10] = 20'),
      ],
      traceTargets: ['11', '14', '20'],
      traceUsesDrawing: true,
      questions: [
        AnnexQuizQuestion(id: 'N6-1', prompt: '10묶음 1개와 낱개 4개는 얼마일까요?', visualCue: '[10] + ●●●●', choices: ['14', '13', '15'], answer: '14', hint: '10과 4가 만나면 14예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'N6-2', prompt: '16 바로 다음에 오는 수는?', visualCue: '16 → ▢', choices: ['17', '15', '18'], answer: '17', hint: '16보다 1 큰 수는 17이에요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'N6-3', prompt: '12, 13, ▢, 15. 빠진 수는?', visualCue: '12  13  ▢  15', choices: ['14', '16', '11'], answer: '14', hint: '13 다음에는 14예요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'N6-4', prompt: '10묶음 1개와 낱개 7개는 얼마일까요?', visualCue: '[10] + 7', choices: ['17', '16', '18'], answer: '17', hint: '10과 7이 만나면 17이에요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'N6-5', prompt: '19 바로 앞에 오는 수는?', visualCue: '▢ ← 19', choices: ['18', '20', '17'], answer: '18', hint: '19보다 1 작은 수는 18이에요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'N6-6', prompt: '10묶음 2개는 얼마일까요?', visualCue: '[10] + [10]', choices: ['20', '12', '10'], answer: '20', hint: '10이 두 개면 20이에요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'N6-7', prompt: '10묶음 1개와 낱개 1개는 얼마일까요?', visualCue: '[10] + ●', choices: ['11', '12', '10'], answer: '11', hint: '10보다 1 큰 수는 11이에요.', sourceLevel: 6),
        AnnexQuizQuestion(id: 'N6-8', prompt: '15와 18 중 더 큰 수는?', visualCue: '15  vs  18', choices: ['18', '15', '같아요'], answer: '18', hint: '18이 15보다 3만큼 커요.', sourceLevel: 6),
      ],
    ),
    // Lv.7 더하기·빼기 맛보기 (신규)
    AnnexLevelSpec(
      path: AnnexPathKind.number,
      level: 7,
      nodeLabel: '＋－',
      title: '더하기·빼기 맛보기',
      introScene: '그림을 모으면 더하기, 덜어 내면 빼기가 돼요.',
      introVisual: '🍎🍎🍎 + 🍎🍎 = 5',
      meetCards: [
        AnnexMeetCard(symbol: '3 + 2 = 5', title: '더하기는 모으기', speech: '삼 더하기 이는 오! 사과 3개와 2개를 모으면 5개예요.', visualCue: '🍎🍎🍎 + 🍎🍎 = 5'),
        AnnexMeetCard(symbol: '5 − 2 = 3', title: '빼기는 덜어 내기', speech: '오 빼기 이는 삼! 사과 5개에서 2개를 덜어 내면 3개예요.', visualCue: '🍎🍎🍎🍎🍎 − 🍎🍎 = 3'),
      ],
      traceTargets: ['삼 더하기 이는 오', '오 빼기 이는 삼'],
      traceUsesDrawing: false,
      questions: [
        AnnexQuizQuestion(id: 'N7-1', prompt: '사과 3개와 2개를 모으면 모두 몇 개일까요?', visualCue: '3 + 2 = ▢', choices: ['5', '4', '6'], answer: '5', hint: '3에서 2를 더 세면 5예요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'N7-2', prompt: '사과 5개에서 2개를 먹었어요. 몇 개 남았을까요?', visualCue: '5 − 2 = ▢', choices: ['3', '2', '4'], answer: '3', hint: '5에서 2를 덜어 내면 3이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'N7-3', prompt: '사과 4개에 2개를 더 받았어요. 알맞은 식은?', visualCue: '🍎×4  +  🍎×2', choices: ['4 + 2 = 6', '4 − 2 = 2', '4 + 1 = 5'], answer: '4 + 2 = 6', hint: '더 받았으니까 더하기(+) 식이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'N7-4', prompt: '풍선 6개 중 3개가 날아갔어요. 몇 개 남았을까요?', visualCue: '6 − 3 = ▢', choices: ['3', '2', '4'], answer: '3', hint: '6에서 3을 빼면 3이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'N7-5', prompt: '5 + 4 는 얼마일까요?', visualCue: '5 + 4 = ▢', choices: ['9', '8', '10'], answer: '9', hint: '5와 4를 모으면 9예요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'N7-6', prompt: '8 − 3 은 얼마일까요?', visualCue: '8 − 3 = ▢', choices: ['5', '4', '6'], answer: '5', hint: '8에서 3을 빼면 5예요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'N7-7', prompt: '병아리 7마리 중 2마리가 집으로 갔어요. 알맞은 식은?', visualCue: '🐥×7  −  🐥×2', choices: ['7 − 2 = 5', '7 + 2 = 9', '7 − 3 = 4'], answer: '7 − 2 = 5', hint: '집으로 갔으니까 빼기(−) 식이에요.', sourceLevel: 7),
        AnnexQuizQuestion(id: 'N7-8', prompt: '6 + 4 는 얼마일까요?', visualCue: '6 + 4 = ▢', choices: ['10', '9', '8'], answer: '10', hint: '6과 4를 모으면 10이에요.', sourceLevel: 7),
      ],
    ),
  ];
}
