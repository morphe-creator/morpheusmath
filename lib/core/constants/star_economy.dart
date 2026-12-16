import 'package:flutter/material.dart';

/// 별 종류
/// - [red]: **만능별** (공용 충전, IAP·광고). 하늘·노랑으로 교환.
///   저장 키·enum 값은 레거시 호환으로 `red` 유지. UI는 무지개 만능별.
/// - [blue]: 비-API 학습 (연산·단어장·3단·사회·영문법·국어문법·역사·과학). 하늘색.
/// - [yellow]: API 사용 (영어 지문 생산소 등).
enum StarKind {
  red,
  blue,
  yellow;

  String get labelKo => switch (this) {
    StarKind.red => '만능 별',
    StarKind.blue => '하늘 별',
    StarKind.yellow => '노랑 별',
  };

  String get shortKo => switch (this) {
    StarKind.red => '만능',
    StarKind.blue => '하늘',
    StarKind.yellow => '노랑',
  };

  /// 테두리·단색 강조용 (만능별은 보라 계열 대표색; 아이콘은 무지개).
  Color get color => switch (this) {
    StarKind.red => const Color(0xFFA855F7),
    StarKind.blue => const Color(0xFF38BDF8),
    StarKind.yellow => const Color(0xFFFBBF24),
  };

  bool get isOmni => this == StarKind.red;
}

/// 3색 별 경제 상수.
abstract final class StarEconomy {
  /// 신규 사용자: 만능별은 충전·교환용, 학습은 하늘·노랑으로 시작.
  static const initialRedStars = 5;
  static const initialBlueStars = 50;
  static const initialYellowStars = 30;

  /// 예전 스타터팩 V2(하늘 0·노랑 0 계정 보충) 지급량. 기존 계정에 소급 적용하지 않도록 고정.
  static const legacyStarterPackBlueStars = 5;
  static const legacyStarterPackYellowStars = 10;

  /// 레거시 호환 이름 (초기 만능별).
  static const initialWalletStars = initialRedStars;

  /// 교환: 만능 1 → 하늘 3
  static const redToBlueRate = 3;

  /// 교환: 만능 1 → 노랑 1
  static const redToYellowRate = 1;

  /// 상점 만능별 교환 단위.
  static const exchangeRedAmounts = [1, 5, 10, 100];

  /// [redAmount] 만능을 [target]으로 바꿀 때 받는 개수.
  static int redExchangeYield(StarKind target, int redAmount) {
    return switch (target) {
      StarKind.blue => redAmount * redToBlueRate,
      StarKind.yellow => redAmount * redToYellowRate,
      StarKind.red => 0,
    };
  }

  /// 버튼·선반에 쓰는 짧은 비율. 예: `만능 5 → 하늘 15`
  static String exchangeRatioShort(StarKind target, int redAmount) {
    return '만능 $redAmount → ${target.shortKo} ${redExchangeYield(target, redAmount)}';
  }

  /// 확인 팝업 본문.
  static String exchangeConfirmBody(StarKind target, int redAmount) {
    return '이 비율로 교환할까?\n'
        '만능 $redAmount개 → ${target.labelKo} ${redExchangeYield(target, redAmount)}개';
  }

  /// 학습대전 입장권 초기 지급.
  static const initialDuelTickets = 5;

  /// 준비완료 1회당 대결권.
  static const duelReadyTicketCost = 1;

  /// 학습대결 준비 1회당 노랑 별 소모량.
  static const duelReadyYellowStarCost = 3;

  /// 온라인 학습대결 1판(준비완료)당 노랑 별 소모량. 1등은 판이 끝나면 돌려받는다.
  static const duelOnlineReadyYellowStarCost = 1;

  /// 대기 슬롯 수 (카트 대기방처럼).
  static const duelMaxPlayers = 8;

  /// 초대 무응답이면 부재 처리 (초).
  static const duelInviteTimeoutSec = 60;

  /// 대결 문항 수 기본.
  static const duelDefaultQuestionCount = 20;

  /// 광고 1회 → 만능 2
  static const adRewardRedStars = 2;

  /// 수학 연산 레슨 1회 (하늘 별, A/S 시 환급).
  static const lessonAttemptCost = 1;

  /// 국어 어휘학습소 콘텐츠 1회 진입 (하늘 별). 학년 트리 이용권이 있으면 면제.
  static const koreanVocabularyAttemptCost = 1;

  /// 개념학습 진입 비용 (과학 등 하늘별 학습).
  static const conceptLessonCost = 3;

  /// 철학 단계별 독해 학습 진입 비용 (파랑별/하늘별).
  static const stagedReadingStage1To3BlueCost = 5;
  static const stagedReadingMiddleBlueCost = 7;
  static const nonfictionHighBlueCost = 9;

  /// 연습문제 진입 비용 (과학 등 하늘별 학습).
  static const practiceLessonCost = 3;

  /// 사회·영어 문법·역사·국어 문법 개념 정리 1회 (하늘 별).
  /// 만능 1개와 같은 값이다.
  static const blueConceptEntryCost = 9;

  /// 같은 과목 연습문제 1회 (하늘 별). 만능 1개와 같은 값이다.
  static const bluePracticeEntryCost = 3;

  /// 통합사회 중간평가·기말평가 1회 (하늘 별). 열 때마다 빠진다.
  static const socialAssessmentBlueCost = 9;

  /// 이 번호까지는 별을 빼지 않는다. 1챕터·2챕터.
  static const freeLessonChapterCount = 2;

  /// 통합사회1 또는 통합사회2 트리자유이용권 1권 (만능별).
  ///
  /// 연 책의 문제를 이용할 때 하늘 별을 빼지 않고, 그 책에 연결된 학습 PDF와 Word를 받는다.
  /// 1단원과 2단원 파일은 이용권 없이도 받는다.
  static const socialTreePassRedCost = 500;

  static const nonfictionTreePassRedCost = socialTreePassRedCost;

  /// 수학 스킬트리 전체를 구매한다고 가정할 때의 가격 기준.
  /// 현재 수학에는 전체 트리 이용권 버튼이 없지만, 개별 레벨 해금가를
  /// 계산할 때 기존 트리 이용권 가격대와 맞추기 위한 기준값이다.
  static const mathTreePassRedCost = socialTreePassRedCost;

  /// 수학·단어·과학처럼 트리 전체 이용권이 별도로 없는 맵의 가격 기준.
  static const curriculumTreePassRedCost = socialTreePassRedCost;

  /// 중등한국사(HST2-) 트리자유이용권 1권 (만능별).
  static const historyFoundationTreeRedCost = 500;

  /// 고등한국사(HST1-) 트리자유이용권 1권 (만능별).
  static const historyStandardTreeRedCost = 700;

  /// 영어 문법 트리 이용권 (만능별). 문장의 뼈대, 수식어구, 응용표현.
  static const englishGrammarCoreTreeRedCost = 400;
  static const englishGrammarModifiersTreeRedCost = 300;
  static const englishGrammarApplicationsTreeRedCost = 200;

  /// 국어 어휘학습소 학년별 트리 이용권 (만능별).
  /// 이용권을 가진 학년에서는 묶음·복습 등을 열 때마다 드는 파란별 1개를 면제한다.
  static const koreanVocabularyElementaryTreeRedCost = 150;
  static const koreanVocabularyMiddle1TreeRedCost = 200;
  static const koreanVocabularyMiddle2TreeRedCost = 230;
  static const koreanVocabularyMiddle3TreeRedCost = 260;
  static const koreanVocabularyHigh1TreeRedCost = 300;
  static const koreanVocabularyHigh2TreeRedCost = 330;
  static const koreanVocabularyHigh3TreeRedCost = 350;

  /// 초등 학습소·중등 수학학습소 개념 보기 1회 (하늘 별).
  /// 해당 소단원 트리 이용권이 있거나, 이미 본 개념을 다시 보면 면제.
  static const elemLabConceptBlueCost = 5;

  /// 같은 학습소의 연습·연산 연습·총괄평가 1회 (하늘 별).
  /// 해당 소단원 트리 이용권이 있으면 면제. 이미 통과한 연습·총괄평가는 다시 풀 때도 면제.
  static const elemLabPracticeBlueCost = 3;

  /// 수학학습소 소단원(ElemTree) 트리 이용권 (만능별).
  /// 그 소단원의 개념·연습·연산 연습·총괄평가에서 하늘 별을 빼지 않는다.
  /// 학년 전체 이용권(어휘 150~350, 사회 500)보다 작은 단위라 값을 낮췄다.
  static int elemLabTreePassRedCost(int grade) {
    if (grade <= 2) return 20;
    if (grade <= 4) return 25;
    if (grade <= 6) return 30;
    return 40;
  }

  /// 영어 지문 한 문장의 어휘만 다시 만들 때 (노랑 별). 실패하면 돌려준다.
  static const vocabReanalysisYellowCost = 1;

  /// 서울 날짜의 첫 로그인 (하늘 별). 만능 1개와 같은 값이다.
  static const dailyLoginBlueReward = 3;

  /// 로비 시간 보상. 0부터 [lobbyRollSpan] 미만이고, 0만 노랑 별이다.
  static const lobbyBlueWeight = 10;
  static const lobbyYellowWeight = 1;
  static const lobbyRollSpan = lobbyBlueWeight + lobbyYellowWeight;

  /// 서버 굴림과 같다. 0이면 노랑 별, 그 외는 하늘 별.
  static StarKind lobbyStarKind(int roll) =>
      roll <= 0 ? StarKind.yellow : StarKind.blue;

  /// 단어장·3단 테스트 1회 (하늘 별, A/S 시 환급).
  static const wordTestAttemptCost = lessonAttemptCost;

  // --- 영어 프리미엄 (노랑 별) ---
  static const passageFullAnalysis = 10;

  /// 빠른 AI 분석소 1회 (노랑 별). 기능마다 따로 조절한다.
  static const quickEnglishAnalysis = 20;
  static const quickNonfictionAnalysis = 30;

  /// AI 지문 추출(사진 → 지문) 1회 시도당 노랑 별 1개 (영어·국어 공통, 실패해도 환급 없음).
  static const passageAiExtract = 1;

  /// 국어 비문학 분석: 문장(시행) 1개당 노랑 별 1개.
  static const koreanPassageAnalysisPerSegment = 1;

  /// 국어 AI 문제 유형 1개 생성(또는 재생성)당 노랑 별 5개.
  static const koreanAiProblemTypeGenerate = 5;

  /// 문제 이의제기 AI 판정 1회당 노랑 별 1개.
  static const questionComplaintReview = 1;

  /// 지문 최대 문장 수 (이어붙이기·저장·전체 분석).
  static const passageMaxSentences = 30;

  /// 문제 생산 권장 문장 수. 이보다 길면 앞부분만으로 문제를 만든다.
  static const passageRecommendedSentences = 15;

  /// 이어붙이기: 추가 문장 [passageAppendSentencesPerStar]개당 노랑 별 1개.
  static const passageAppendSentencesPerStar = 10;

  static int passageAppendStarCost(int addedSentences) {
    if (addedSentences <= 0) return 0;
    return (addedSentences + passageAppendSentencesPerStar - 1) ~/
        passageAppendSentencesPerStar;
  }

  static const aiTranslation = 1;
  static const mlTranslation = 0;
  static const aiProblemTypeGenerate = 2;
  static const aiVocabExtract = 2;
  static const examAttempt = 1;

  /// 영어 AI 문제 세트 1회(이미 만든 DB로 푸는 문제·종합·실전·오답 재풀이) 하늘 별 비용.
  /// 노랑 별은 지문 DB를 처음 받아올 때(첫 생성) 한 번만 쓰고, 이후 세트는 하늘 별을 쓴다.
  /// 만점이면 같은 수를 환급한다. 값만 바꾸면 전체에 반영된다.
  static const englishAiSetBlueCost = lessonAttemptCost;

  /// 범위 종합 모의시험 노랑별. 문항 2개당 1개 (10→5, 20→10, 30→15).
  static const rangeExamQuestionsPerYellow = 2;

  static int rangeExamYellowCost(int questionCount) {
    if (questionCount <= 0) return 0;
    return (questionCount + rangeExamQuestionsPerYellow - 1) ~/
        rangeExamQuestionsPerYellow;
  }

  /// 상담 대화 1회 (레거시 노랑 별). 새 상담은 상담신청서를 쓴다.
  static const counselChat = 1;

  /// 상담신청서 1장 = 만능별 1.
  static const counselFormOmniCost = 1;

  /// AI 오답노트 1회 분석 (노랑 별).
  static const aiWrongNoteAnalysis = 1;

  /// 영어 문법학습소 Word 받기 1회 (노랑 별).
  static const englishGrammarWordExport = 5;

  /// 종합 유형 시험 최소 문항 수.
  static const compositeExamMinQuestions = 10;

  /// 상점 패키지 별(만능) 충전량 배율.
  static const shopStarMultiplier = 1.5;

  /// 학습계획 마법사 단원 진단. 과목별 최초 1회 무료, 그다음 노랑별.
  static const studyPlanUnitDiagnosticYellowCost = 10;
}
