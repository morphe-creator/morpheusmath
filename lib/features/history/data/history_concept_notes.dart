/// 고등한국사 단원 개념정리 Word (워드 받기).
/// 원본: docs/history/concept_notes/고등한국사 (PDF는 같은 폴더의 pdf/, 번들 제외)
library;

import 'package:morpheusmath/core/content_download/content_download_policy.dart';

const historyConceptNoteAssetDir = 'docs/history/concept_notes/고등한국사';

/// zone id(hs-311 등) → 파일 이름.
const historyConceptNoteFiles = <String, String>{
  'hs-111': 'HST1-111_선사와_초기_국가_개념정리.docx',
  'hs-112': 'HST1-112_중앙_집권_국가_개념정리.docx',
  'hs-113': 'HST1-113_삼국_통일_개념정리.docx',
  'hs-114': 'HST1-114_신분과_경제_개념정리.docx',
  'hs-121': 'HST1-121_종교와_사상_개념정리.docx',
  'hs-131': 'HST1-131_고려의_통치_개념정리.docx',
  'hs-132': 'HST1-132_전기_대외_관계_개념정리.docx',
  'hs-133': 'HST1-133_무신과_몽골_개념정리.docx',
  'hs-134': 'HST1-134_원_간섭기_개념정리.docx',
  'hs-141': 'HST1-141_고려의_사회_개념정리.docx',
  'hs-142': 'HST1-142_고려의_종교와_사상_개념정리.docx',
  'hs-143': 'HST1-143_고려의_문화_개념정리.docx',
  'hs-151': 'HST1-151_조선의_통치_체제_개념정리.docx',
  'hs-152': 'HST1-152_사림의_성장과_붕당_개념정리.docx',
  'hs-153': 'HST1-153_조선의_대외_관계_개념정리.docx',
  'hs-154': 'HST1-154_양_난_이후_세계관의_변화_개념정리.docx',
  'hs-155': 'HST1-155_양_난_이후_정치_운영_개념정리.docx',
  'hs-161': 'HST1-161_신분제와_향촌_사회_개념정리.docx',
  'hs-162': 'HST1-162_상품_화폐_경제와_신분_동요_개념정리.docx',
  'hs-211': 'HST1-211_흥선_대원군의_개혁_개념정리.docx',
  'hs-221': 'HST1-221_강화도_조약과_불평등_조약_개념정리.docx',
  'hs-222': 'HST1-222_개화_정책의_추진과_반발_개념정리.docx',
  'hs-223': 'HST1-223_갑신정변과_열강의_각축_개념정리.docx',
  'hs-231': 'HST1-231_동학_농민_운동_개념정리.docx',
  'hs-232': 'HST1-232_갑오개혁과_을미개혁_개념정리.docx',
  'hs-233': 'HST1-233_독립_협회_개념정리.docx',
  'hs-234': 'HST1-234_대한_제국과_광무개혁_개념정리.docx',
  'hs-241': 'HST1-241_일본의_국권_침탈_개념정리.docx',
  'hs-242': 'HST1-242_항일_의병_개념정리.docx',
  'hs-243': 'HST1-243_애국_계몽_운동_개념정리.docx',
  'hs-244': 'HST1-244_독도와_간도_개념정리.docx',
  'hs-251': 'HST1-251_열강의_경제_침탈_개념정리.docx',
  'hs-252': 'HST1-252_경제적_구국_운동_개념정리.docx',
  'hs-261': 'HST1-261_근대_문물의_수용_개념정리.docx',
  'hs-311': 'HST1-311_1910년대_무단_통치_개념정리.docx',
  'hs-312': 'HST1-312_1920년대_민족_분열_통치_개념정리.docx',
  'hs-321': 'HST1-321_1910년대_국내외_민족_운동_개념정리.docx',
  'hs-322': 'HST1-322_3-1_운동_개념정리.docx',
  'hs-323': 'HST1-323_대한민국_임시_정부_개념정리.docx',
  'hs-331': 'HST1-331_무장_독립_투쟁과_의열_투쟁_개념정리.docx',
  'hs-332': 'HST1-332_실력_양성_운동_개념정리.docx',
  'hs-333': 'HST1-333_민족_유일당_운동_개념정리.docx',
  'hs-341': 'HST1-341_도시와_농촌의_변화_개념정리.docx',
  'hs-342': 'HST1-342_다양한_사상의_수용과_대중_운동_개념정리.docx',
  'hs-343': 'HST1-343_다양한_문예_활동과_민족_문화_수호_운동_개념정리.docx',
  'hs-351': 'HST1-351_1930년대_식민지_지배_정책_개념정리.docx',
  'hs-361': 'HST1-361_만주에서의_항일_투쟁_개념정리.docx',
  'hs-362': 'HST1-362_중국_관내에서의_항일_투쟁_개념정리.docx',
  'hs-411': 'HST1-411_광복과_국가_건설_개념정리.docx',
  'hs-412': 'HST1-412_통일_정부_수립을_둘러싼_갈등_개념정리.docx',
  'hs-421': 'HST1-421_대한민국_정부의_수립_과정_개념정리.docx',
  'hs-422': 'HST1-422_식민지_잔재_청산_노력_개념정리.docx',
  'hs-431': 'HST1-431_6-25_전쟁_개념정리.docx',
  'hs-441': 'HST1-441_4-19_혁명_개념정리.docx',
  'hs-442': 'HST1-442_박정희_정부의_성립과_유신_체제_개념정리.docx',
  'hs-443': 'HST1-443_5-18_민주화_운동_개념정리.docx',
  'hs-451': 'HST1-451_경제_발전의_성과와_문제점_개념정리.docx',
  'hs-452': 'HST1-452_사회-문화의_변화_개념정리.docx',
  'hs-453': 'HST1-453_6월_민주_항쟁과_민주주의의_발전_개념정리.docx',
  'hs-461': 'HST1-461_외환_위기와_사회_변화_개념정리.docx',
  'hs-471': 'HST1-471_남북_화해와_동아시아_평화를_위한_노력_개념정리.docx',
};

/// 'HST1-311-01-T' / 'HST1-311-01' / 'hs-311' → 'hs-311'. 모르면 null.
String? historyConceptNoteZoneOf(String id) {
  if (id.startsWith('hs-')) return id;
  final m = RegExp(r'^HST1-(\d{3})').firstMatch(id);
  return m == null ? null : 'hs-${m.group(1)}';
}

String? historyConceptNoteFileName(String id) {
  final zone = historyConceptNoteZoneOf(id);
  return zone == null ? null : historyConceptNoteFiles[zone];
}

String? historyConceptNoteAssetPath(String id) {
  final name = historyConceptNoteFileName(id);
  return name == null ? null : '$historyConceptNoteAssetDir/$name';
}

bool historyHasConceptNote(String id) =>
    historyConceptNoteFileName(id) != null ||
    historyWorldConceptNoteCodeOf(id) != null;

/// 서버 파일(Storage). 경로: content/history/h1/{zone}/HST1-xxx_concept.{pdf|docx}
ContentFile? historyConceptNoteContent(String id, String ext) {
  if (id.startsWith('HST3-')) return historyWorldConceptNoteContent(id, ext);
  final zone = historyConceptNoteZoneOf(id);
  final name = historyConceptNoteFileName(id);
  if (zone == null || name == null) return null;
  final code = name.substring(0, 8); // HST1-111
  final fileId = '${code}_concept';
  return ContentFile(
    fileId: fileId,
    ext: ext,
    remotePath: 'content/history/h1/$zone/$fileId.$ext',
    displayName: name.replaceAll(RegExp(r'\.docx$'), '.$ext'),
    title: name.replaceAll('_개념정리.docx', '').replaceAll('_', ' '),
  );
}

/// 중등 세계사(HST3-) 단원 개념정리 PDF. 학생은 PDF만 받는다(Word 없음).
/// 원본: docs/history/concept_notes/중등세계사/pdf (번들 제외, 서버에서만 받는다)
const historyWorldConceptNoteFiles = <String, String>{
  'HST3-111': 'HST3-111_역사의_의미와_역사_학습의_목적_개념정리.pdf',
  'HST3-121': 'HST3-121_역사_탐구의_절차와_사료_개념정리.pdf',
  'HST3-211': 'HST3-211_인류의_출현과_선사_문화_개념정리.pdf',
  'HST3-212': 'HST3-212_메소포타미아·이집트_문명_개념정리.pdf',
  'HST3-213': 'HST3-213_인더스·황허_문명_개념정리.pdf',
  'HST3-221': 'HST3-221_페르시아_제국의_발전_개념정리.pdf',
  'HST3-222': 'HST3-222_그리스_세계의_형성과_발전_개념정리.pdf',
  'HST3-223': 'HST3-223_알렉산드로스_제국과_헬레니즘_개념정리.pdf',
  'HST3-224': 'HST3-224_로마_제국과_크리스트교_개념정리.pdf',
  'HST3-231': 'HST3-231_춘추_전국_시대와_제자백가_개념정리.pdf',
  'HST3-232': 'HST3-232_진·한_통일_제국_개념정리.pdf',
  'HST3-233': 'HST3-233_인도의_통일_제국과_유라시아_교류_개념정리.pdf',
  'HST3-311': 'HST3-311_위진_남북조와_수·당의_성립_개념정리.pdf',
  'HST3-312': 'HST3-312_동아시아_문화권의_형성_개념정리.pdf',
  'HST3-321': 'HST3-321_굽타_왕조와_힌두교의_발전_개념정리.pdf',
  'HST3-322': 'HST3-322_이슬람교와_이슬람_제국의_성립_개념정리.pdf',
  'HST3-323': 'HST3-323_서유럽·동유럽_사회의_형성_개념정리.pdf',
  'HST3-331': 'HST3-331_서유럽_봉건_질서와_교회_개념정리.pdf',
  'HST3-332': 'HST3-332_십자군_전쟁과_중세_도시의_성장_개념정리.pdf',
  'HST3-333': 'HST3-333_르네상스_개념정리.pdf',
  'HST3-411': 'HST3-411_송의_성장과_북방_민족_개념정리.pdf',
  'HST3-412': 'HST3-412_몽골_제국의_건설_개념정리.pdf',
  'HST3-413': 'HST3-413_유라시아·인도양_교역권과_문화_교류_개념정리.pdf',
  'HST3-421': 'HST3-421_명·청과_동아시아_질서_개념정리.pdf',
  'HST3-422': 'HST3-422_명·청대의_경제_발전과_문화_교류_개념정리.pdf',
  'HST3-423': 'HST3-423_일본_막부_정권의_성립과_변화_개념정리.pdf',
  'HST3-424': 'HST3-424_무굴_제국과_인도·이슬람_문화_개념정리.pdf',
  'HST3-431': 'HST3-431_오스만_제국의_성장_개념정리.pdf',
  'HST3-432': 'HST3-432_신항로_개척과_유럽_사회의_변화_개념정리.pdf',
  'HST3-433': 'HST3-433_종교_개혁과_재정·군사_국가의_등장_개념정리.pdf',
  'HST3-511': 'HST3-511_미국_혁명_개념정리.pdf',
  'HST3-512': 'HST3-512_프랑스_혁명_개념정리.pdf',
  'HST3-513': 'HST3-513_국민_국가의_형성과_라틴_아메리카의_독립_개념정리.pdf',
  'HST3-521': 'HST3-521_영국에서_시작된_산업_혁명_개념정리.pdf',
  'HST3-522': 'HST3-522_산업_사회의_형성과_사회_문제_개념정리.pdf',
  'HST3-523': 'HST3-523_제국주의_열강의_침략_개념정리.pdf',
  'HST3-531': 'HST3-531_서아시아·인도의_국민_국가_건설_운동_개념정리.pdf',
  'HST3-532': 'HST3-532_중국의_개항과_국민_국가_건설_운동_개념정리.pdf',
  'HST3-533': 'HST3-533_일본의_국민_국가_건설과_제국주의화_개념정리.pdf',
  'HST3-534': 'HST3-534_조선의_국민_국가_건설_운동_개념정리.pdf',
  'HST3-611': 'HST3-611_제1차_세계_대전과_국제_질서_개념정리.pdf',
  'HST3-612': 'HST3-612_러시아_혁명_개념정리.pdf',
  'HST3-613': 'HST3-613_민주주의의_확대와_대공황·전체주의_개념정리.pdf',
  'HST3-614': 'HST3-614_제2차_세계_대전_개념정리.pdf',
  'HST3-621': 'HST3-621_전쟁_범죄와_인권_유린_개념정리.pdf',
  'HST3-622': 'HST3-622_인권_회복과_평화를_위한_노력_개념정리.pdf',
  'HST3-631': 'HST3-631_동아시아와_인도의_민족_운동_개념정리.pdf',
  'HST3-632': 'HST3-632_서아시아와_아프리카의_민족_운동_개념정리.pdf',
  'HST3-711': 'HST3-711_냉전_체제의_수립과_전개_개념정리.pdf',
  'HST3-712': 'HST3-712_제3_세계의_형성과_냉전의_동요_개념정리.pdf',
  'HST3-713': 'HST3-713_냉전_체제의_붕괴와_유럽_연합_개념정리.pdf',
  'HST3-721': 'HST3-721_탈권위주의_운동과_사회_운동의_확산_개념정리.pdf',
  'HST3-722': 'HST3-722_노동자의_권리_보호와_환경·평화_운동_개념정리.pdf',
  'HST3-731': 'HST3-731_세계화와_신자유주의_개념정리.pdf',
  'HST3-732': 'HST3-732_분쟁·난민·빈곤·질병_개념정리.pdf',
};

/// 'HST3-711' / 'HST3-711-01-T' → 'HST3-711'. 개념정리가 없으면 null.
String? historyWorldConceptNoteCodeOf(String id) {
  final m = RegExp(r'^HST3-(\d{3})').firstMatch(id);
  if (m == null) return null;
  final code = 'HST3-${m.group(1)}';
  return historyWorldConceptNoteFiles.containsKey(code) ? code : null;
}

/// 서버 파일(Storage). 경로: content/history/h3/hw-{번호}/HST3-xxx_concept.pdf
/// 중등 세계사는 PDF만 있다. 'docx'를 물으면 null.
ContentFile? historyWorldConceptNoteContent(String id, String ext) {
  if (ext != 'pdf') return null;
  final code = historyWorldConceptNoteCodeOf(id);
  if (code == null) return null;
  final name = historyWorldConceptNoteFiles[code]!;
  final fileId = '${code}_concept';
  return ContentFile(
    fileId: fileId,
    ext: ext,
    remotePath: 'content/history/h3/hw-${code.substring(5)}/$fileId.$ext',
    displayName: name,
    title: name.replaceAll('_개념정리.pdf', '').replaceAll('_', ' '),
  );
}
