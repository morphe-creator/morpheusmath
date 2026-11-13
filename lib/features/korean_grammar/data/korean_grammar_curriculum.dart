import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 문법 맵에 붙이는 교과 자리.
///
/// 2022 개정 중학교 문법은 1~3학년군 성취기준이라 학기를 국가가 정하지 않는다.
/// 한 출판사의 학기를 적으면 다른 교과서 학교와 어긋나므로,
/// 중학교 내용은 `중1~3학년`, 고1 공통국어는 `고1학년`,
/// 선택 과목 화법과 언어에서 깊어지는 내용은 `고2~3학년`으로 적는다.
class KoreanGrammarPlacement {
  const KoreanGrammarPlacement({required this.bracket, required this.note});

  /// 노드 제목 대괄호 안. 예: 중1~3학년
  final String bracket;

  /// 대화창에 보이는 한 줄. 성취기준과 학기가 교과서마다 다른 점을 적는다.
  final String note;
}

/// `개념.자음의 체계[중1~3학년]`처럼 종류와 교과 자리를 한 줄로 붙인다.
String koreanGrammarNodeCaption(ScienceLevel level) {
  final place = koreanGrammarPlacementOf(level.id);
  return '${level.kindLabelKo}.${level.titleKo}[${place.bracket}]';
}

KoreanGrammarPlacement koreanGrammarPlacementOf(String levelId) {
  final topic = KoreanGrammarForest.topicIdOf(levelId);
  return _byTopic[topic] ??
      const KoreanGrammarPlacement(
        bracket: '중1~3학년',
        note: '중학교 1~3학년군에서 다루고, 학기는 교과서마다 다릅니다.',
      );
}

/// 별관 초등 카드 제목. 문법학습소 학년별에는 올리지 않는다.
String koreanElementaryNodeCaption(KoreanElementaryTopic topic) {
  final bracket = switch (topic.gradeBand) {
    KoreanElementaryGradeBand.grade1to2 => '초1~2학년',
    KoreanElementaryGradeBand.grade3to4 => '초3~4학년',
  };
  return '개념.${topic.title}[$bracket]';
}

const _middlePhoneme = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '2022 개정 [9국04-01] 중학교 1~3학년군. 학기는 교과서마다 다릅니다.',
);

const _middlePhonemeChange = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '음운 변동은 중학교 음운 단원에서 시작하고, 고1 공통국어에서 규칙으로 다시 다룹니다. 학기는 교과서마다 다릅니다.',
);

const _middleWordBuild = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '2022 개정 [9국04-02] 단어의 짜임. 중학교 1~3학년군이며 학기는 교과서마다 다릅니다.',
);

const _highImmediate = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note: '새말 형성은 중학교 [9국04-02]에 있고, 직접구성의 갈래는 고등학교 선택 과목 화법과 언어에서 다룹니다.',
);

const _middleVocab = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '어휘의 체계는 중학교 1~3학년군에서 다루고, 학기는 교과서마다 다릅니다.',
);

const _middlePos = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '2022 개정 [9국04-03] 품사. 중학교 1~3학년군이며 학기는 교과서마다 다릅니다.',
);

const _middleSentence = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '2022 개정 [9국04-04] 문장의 짜임. 중학교 1~3학년군이며 학기는 교과서마다 다릅니다.',
);

const _highEnding = KoreanGrammarPlacement(
  bracket: '고1학년',
  note: '종결·높임·시제는 고1 공통국어의 문법 요소에서 다룹니다. 학기는 학교마다 다릅니다.',
);

const _middleVoice = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '피동과 인용은 2022 개정 [9국04-05] 중학교 1~3학년군입니다. 사동·부정·중의는 고1 공통국어에서 더 다룹니다.',
);

const _middleQuote = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '2022 개정 [9국04-05] 인용 표현. 중학교 1~3학년군이며 학기는 교과서마다 다릅니다.',
);

const _middleDiscourse = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '담화는 2015 개정 [9국04-07] 중학교에서 다루고, 2022 개정에서는 화법과 고등 선택 과목으로 이어집니다.',
);

const _highSpeechAct = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note: '화행과 공손성은 고등학교 선택 과목 화법과 언어에서 다룹니다. 학년과 학기는 학교 선택에 따라 다릅니다.',
);

const _middleSpell = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '2022 개정 [9국04-06] 한글 맞춤법. 중학교 1~3학년군이며 학기는 교과서마다 다릅니다.',
);

const _highRoman = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note: '표준어와 맞춤법 원리는 중학교 [9국04-06]에 있고, 로마자 표기는 고등학교 어문 규정에서 다룹니다.',
);

const _highHistory = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note:
      '한글 창제 원리는 2015 중학교 [9국04-08]에도 있고, 중세·근대 국어의 음운과 문장은 고등학교 선택 과목에서 다룹니다.',
);

const _reviewPhoneme = KoreanGrammarPlacement(
  bracket: '중1~3학년',
  note: '1단원 음운 전체를 확인합니다. 자리는 중학교 1~3학년군이고 학기는 교과서마다 다릅니다.',
);

const _reviewWord = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note: '2단원은 중학교 단어·품사에서 시작해 직접구성은 고2~3학년 선택 과목 깊이까지 포함합니다.',
);

const _reviewSentence = KoreanGrammarPlacement(
  bracket: '고1학년',
  note: '3단원은 중학교 문장의 짜임에서 시작해 종결·높임·시제는 고1 공통국어까지 포함합니다.',
);

const _reviewDiscourse = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note: '4단원은 중학교 담화에서 시작해 화행은 고2~3학년 선택 과목까지 포함합니다.',
);

const _reviewSpell = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note: '5단원은 중학교 맞춤법에서 시작해 로마자 표기는 고등학교 어문 규정까지 포함합니다.',
);

const _reviewHistory = KoreanGrammarPlacement(
  bracket: '고2~3학년',
  note: '6단원 국어사를 확인합니다. 중세·근대의 음운과 문장은 고등학교 선택 과목에서 다룹니다.',
);

const Map<String, KoreanGrammarPlacement> _byTopic = {
  'KG-PH-01': _middlePhoneme,
  'KG-PH-02': _middlePhoneme,
  'KG-PH-03': _middlePhoneme,
  'KG-PH-04': _middlePhonemeChange,
  'KG-PH-05': _middlePhonemeChange,
  'KG-PH-06': _middlePhonemeChange,
  'KG-PH-R1': _reviewPhoneme,
  'KG-PH-R2': _reviewPhoneme,
  'KG-WD-01': _middleWordBuild,
  'KG-WD-02': _middleWordBuild,
  'KG-WD-03': _middleWordBuild,
  'KG-WD-04': _highImmediate,
  'KG-WD-05': _middleVocab,
  'KG-WD-06': _middleVocab,
  'KG-WD-07': _middlePos,
  'KG-WD-08': _middlePos,
  'KG-WD-R1': _reviewWord,
  'KG-WD-R2': _reviewWord,
  'KG-ST-01': _middleSentence,
  'KG-ST-02': _middleSentence,
  'KG-ST-03': _middleSentence,
  'KG-ST-04': _highEnding,
  'KG-ST-05': _middleVoice,
  'KG-ST-06': _middleQuote,
  'KG-ST-R1': _reviewSentence,
  'KG-ST-R2': _reviewSentence,
  'KG-DC-01': _middleDiscourse,
  'KG-DC-02': _middleDiscourse,
  'KG-DC-03': _highSpeechAct,
  'KG-DC-R1': _reviewDiscourse,
  'KG-DC-R2': _reviewDiscourse,
  'KG-OR-01': _middleSpell,
  'KG-OR-02': _middleSpell,
  'KG-OR-03': _middleSpell,
  'KG-OR-04': _highRoman,
  'KG-OR-R1': _reviewSpell,
  'KG-OR-R2': _reviewSpell,
  'KG-HS-01': _highHistory,
  'KG-HS-02': _highHistory,
  'KG-HS-03': _highHistory,
  'KG-HS-04': _highHistory,
  'KG-HS-R1': _reviewHistory,
  'KG-HS-R2': _reviewHistory,
};
