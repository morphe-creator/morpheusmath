/// 국어 문법학습소에 반영한 Word 원고.
/// 원본: docs/korean_grammar/applied_manuscripts
library;

const koreanGrammarManuscriptAssetDir =
    'docs/korean_grammar/applied_manuscripts';

/// topicId → 자산 상대 경로 (내용정리 또는 총괄평가).
const koreanGrammarManuscriptRelPaths = <String, String>{
  'KG-PH-01': 'KG-PH/KG-PH-01_음운과_음절_내용정리.docx',
  'KG-PH-02': 'KG-PH/KG-PH-02_자음의_체계_내용정리.docx',
  'KG-PH-03': 'KG-PH/KG-PH-03_모음의_체계_내용정리.docx',
  'KG-PH-04': 'KG-PH/KG-PH-04_음운_변동의_네_갈래_내용정리.docx',
  'KG-PH-05': 'KG-PH/KG-PH-05_교체_내용정리.docx',
  'KG-PH-06': 'KG-PH/KG-PH-06_탈락_첨가_축약_내용정리.docx',
  'KG-PH-R1': 'KG-PH/KG-PH_1단원_총괄평가_1세트.docx',
  'KG-PH-R2': 'KG-PH/KG-PH_1단원_총괄평가_2세트.docx',
  'KG-WD-01': 'KG-WD/KG-WD-01_형태소_내용정리.docx',
  'KG-WD-02': 'KG-WD/KG-WD-02_어근과_접사_어간과_어미_내용정리.docx',
  'KG-WD-03': 'KG-WD/KG-WD-03_단일어와_복합어_내용정리.docx',
  'KG-WD-04': 'KG-WD/KG-WD-04_합성어의_갈래와_직접구성_내용정리.docx',
  'KG-WD-05': 'KG-WD/KG-WD-05_한_단어가_가지는_뜻_내용정리.docx',
  'KG-WD-06': 'KG-WD/KG-WD-06_단어_사이의_의미_관계_내용정리.docx',
  'KG-WD-07': 'KG-WD/KG-WD-07_품사의_기준_체언과_용언_내용정리.docx',
  'KG-WD-08': 'KG-WD/KG-WD-08_수식언_조사_어종_내용정리.docx',
  'KG-WD-R1': 'KG-WD/KG-WD_2단원_총괄평가_1세트.docx',
  'KG-WD-R2': 'KG-WD/KG-WD_2단원_총괄평가_2세트.docx',
  'KG-ST-01': 'KG-ST/KG-ST-01_문장의_주성분_내용정리.docx',
  'KG-ST-02': 'KG-ST/KG-ST-02_부속_성분과_독립어_내용정리.docx',
  'KG-ST-03': 'KG-ST/KG-ST-03_문장의_짜임_내용정리.docx',
  'KG-ST-04': 'KG-ST/KG-ST-04_종결_높임_시제_내용정리.docx',
  'KG-ST-05': 'KG-ST/KG-ST-05_피동_사동_부정_중의_내용정리.docx',
  'KG-ST-06': 'KG-ST/KG-ST-06_인용_표현_내용정리.docx',
  'KG-ST-R1': 'KG-ST/KG-ST_3단원_총괄평가_1세트.docx',
  'KG-ST-R2': 'KG-ST/KG-ST_3단원_총괄평가_2세트.docx',
  'KG-DC-01': 'KG-DC/KG-DC-01_담화와_발화_상황_내용정리.docx',
  'KG-DC-02': 'KG-DC/KG-DC-02_지시_대용_접속_생략_내용정리.docx',
  'KG-DC-03': 'KG-DC/KG-DC-03_담화의_종류와_표현_내용정리.docx',
  'KG-DC-R1': 'KG-DC/KG-DC_4단원_총괄평가_1세트.docx',
  'KG-DC-R2': 'KG-DC/KG-DC_4단원_총괄평가_2세트.docx',
  'KG-OR-01': 'KG-OR/KG-OR-01_한글_맞춤법의_두_축_내용정리.docx',
  'KG-OR-02': 'KG-OR/KG-OR-02_사이시옷_두음_준말_내용정리.docx',
  'KG-OR-03': 'KG-OR/KG-OR-03_띄어쓰기_내용정리.docx',
  'KG-OR-04': 'KG-OR/KG-OR-04_표준어_외래어_로마자_내용정리.docx',
  'KG-OR-R1': 'KG-OR/KG-OR_5단원_총괄평가_1세트.docx',
  'KG-OR-R2': 'KG-OR/KG-OR_5단원_총괄평가_2세트.docx',
  'KG-HS-01': 'KG-HS/KG-HS-01_시대와_자료_내용정리.docx',
  'KG-HS-02': 'KG-HS/KG-HS-02_중세의_음운과_표기_내용정리.docx',
  'KG-HS-03': 'KG-HS/KG-HS-03_중세의_단어와_문장_내용정리.docx',
  'KG-HS-04': 'KG-HS/KG-HS-04_근대_국어의_변화_내용정리.docx',
  'KG-HS-R1': 'KG-HS/KG-HS_6단원_총괄평가_1세트.docx',
  'KG-HS-R2': 'KG-HS/KG-HS_6단원_총괄평가_2세트.docx',
};

bool koreanGrammarHasManuscript(String levelId) =>
    koreanGrammarManuscriptAssetPath(levelId) != null;

String? koreanGrammarManuscriptAssetPath(String levelId) {
  final topic = _topicId(levelId);
  final rel = koreanGrammarManuscriptRelPaths[topic];
  if (rel == null) return null;
  return '$koreanGrammarManuscriptAssetDir/$rel';
}

String? koreanGrammarManuscriptFileName(String levelId) {
  final rel = koreanGrammarManuscriptRelPaths[_topicId(levelId)];
  if (rel == null) return null;
  return rel.split('/').last;
}

String _topicId(String levelId) {
  if (levelId.endsWith('-T') ||
      levelId.endsWith('-P') ||
      levelId.endsWith('-A')) {
    return levelId.substring(0, levelId.length - 2);
  }
  return levelId;
}
