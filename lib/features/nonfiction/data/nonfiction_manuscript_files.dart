/// 비문학 훈련소(서양철학) 단원 원고.
/// 원본 Word: docs/nonfiction/철학계보/서양철학/ (번들 제외, 서버에서만 받는다)
/// 서버 경로: content/nonfiction/western/{unitId}/{unitId}_unit.{pdf|docx}
library;

import 'package:morpheusmath/core/content_download/content_download_policy.dart';

class NonfictionManuscriptFile {
  const NonfictionManuscriptFile({
    required this.unitId,
    required this.displayStem,
    required this.sourceRelPath,
    this.remoteBranch = 'western',
  });

  final String unitId;

  /// 기기에 저장할 이름에서 확장자를 뺀 부분. 예: 고대-1_탈레스
  final String displayStem;

  /// 저장소 안 원본 Word 상대 경로.
  final String sourceRelPath;
  final String remoteBranch;

  String get sourceRoot => remoteBranch == 'eastern'
      ? nonfictionEasternManuscriptSourceRoot
      : nonfictionManuscriptSourceRoot;

  String displayName(String ext) => '$displayStem.$ext';
}

const nonfictionManuscriptSourceRoot = 'docs/nonfiction/철학계보/서양철학';
const nonfictionEasternManuscriptSourceRoot = 'docs/nonfiction/철학계보/동양철학';

const List<NonfictionManuscriptFile> nonfictionManuscripts = [
  NonfictionManuscriptFile(
    unitId: 'PH-AN-01',
    displayStem: '고대-1_탈레스',
    sourceRelPath: '01_고대/고대-1_탈레스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-AN-02',
    displayStem: '고대-2_헤라클레이토스와_파르메니데스',
    sourceRelPath: '01_고대/고대-2_헤라클레이토스와_파르메니데스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-AN-03',
    displayStem: '고대-3_소크라테스',
    sourceRelPath: '01_고대/고대-3_소크라테스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-AN-04',
    displayStem: '고대-4_플라톤',
    sourceRelPath: '01_고대/고대-4_플라톤.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-AN-05',
    displayStem: '고대-5_아리스토텔레스',
    sourceRelPath: '01_고대/고대-5_아리스토텔레스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-AN-06',
    displayStem: '고대-6_에피쿠로스와_스토아',
    sourceRelPath: '01_고대/고대-6_에피쿠로스와_스토아.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-AN-07',
    displayStem: '고대-7_고대총정리',
    sourceRelPath: '01_고대/고대-7_고대총정리.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-ME-01',
    displayStem: '중세-1_아우구스티누스',
    sourceRelPath: '02_중세/중세-1_아우구스티누스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-ME-02',
    displayStem: '중세-2_안셀무스',
    sourceRelPath: '02_중세/중세-2_안셀무스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-ME-03',
    displayStem: '중세-3_아벨라르와_보편논쟁',
    sourceRelPath: '02_중세/중세-3_아벨라르와_보편논쟁.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-ME-04',
    displayStem: '중세-4_토마스_아퀴나스',
    sourceRelPath: '02_중세/중세-4_토마스_아퀴나스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-ME-05',
    displayStem: '중세-5_오컴',
    sourceRelPath: '02_중세/중세-5_오컴.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-ME-06',
    displayStem: '중세-6_중세총정리',
    sourceRelPath: '02_중세/중세-6_중세총정리.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-MO-01',
    displayStem: '근대-1_베이컨',
    sourceRelPath: '03_근대/근대-1_베이컨.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-MO-02',
    displayStem: '근대-2_데카르트',
    sourceRelPath: '03_근대/근대-2_데카르트.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-MO-03',
    displayStem: '근대-3_스피노자와_라이프니츠',
    sourceRelPath: '03_근대/근대-3_스피노자와_라이프니츠.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-MO-04',
    displayStem: '근대-4_로크',
    sourceRelPath: '03_근대/근대-4_로크.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-MO-05',
    displayStem: '근대-5_버클리와_흄',
    sourceRelPath: '03_근대/근대-5_버클리와_흄.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-MO-06',
    displayStem: '근대-6_칸트',
    sourceRelPath: '03_근대/근대-6_칸트.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-MO-07',
    displayStem: '근대-7_근대총정리',
    sourceRelPath: '03_근대/근대-7_근대총정리.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-CO-01',
    displayStem: '현대-1_헤겔',
    sourceRelPath: '04_현대/현대-1_헤겔.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-CO-02',
    displayStem: '현대-2_마르크스',
    sourceRelPath: '04_현대/현대-2_마르크스.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-CO-03',
    displayStem: '현대-3_니체',
    sourceRelPath: '04_현대/현대-3_니체.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-CO-04',
    displayStem: '현대-4_키르케고르와_사르트르',
    sourceRelPath: '04_현대/현대-4_키르케고르와_사르트르.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-CO-05',
    displayStem: '현대-5_비트겐슈타인과_분석철학',
    sourceRelPath: '04_현대/현대-5_비트겐슈타인과_분석철학.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-CO-06',
    displayStem: '현대-6_현대총정리',
    sourceRelPath: '04_현대/현대-6_현대총정리.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-OV-01',
    displayStem: '총괄-1_기본',
    sourceRelPath: '05_총괄/총괄-1_기본.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-OV-02',
    displayStem: '총괄-2_중급',
    sourceRelPath: '05_총괄/총괄-2_중급.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-OV-03',
    displayStem: '총괄-3_실전모의',
    sourceRelPath: '05_총괄/총괄-3_실전모의.docx',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EA-01',
    displayStem: '동양고대-1_공자',
    sourceRelPath: '01_고대/동양고대-1_검수개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EA-02',
    displayStem: '동양고대-2_맹자와_순자',
    sourceRelPath: '01_고대/동양고대-2_검수개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EA-03',
    displayStem: '동양고대-3_노자와_장자',
    sourceRelPath: '01_고대/동양고대-3_검수개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EA-04',
    displayStem: '동양고대-4_묵자와_한비자',
    sourceRelPath: '01_고대/동양고대-4_검수개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EA-05',
    displayStem: '동양고대-5_인도_고대철학과_불교의_출발',
    sourceRelPath: '01_고대/동양고대-5_검수개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EA-06',
    displayStem: '동양고대-6_초기_불교의_핵심_사상',
    sourceRelPath: '01_고대/동양고대-6_검수개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EA-07',
    displayStem: '동양고대-7_고대_동양철학_총정리',
    sourceRelPath: '01_고대/동양고대-7_검수개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-01',
    displayStem: '동양중세-1_대승불교의_전개',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-1_대승불교의_전개_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-02',
    displayStem: '동양중세-2_유식_사상과_동아시아_불교',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-2_유식_사상과_동아시아_불교_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-03',
    displayStem: '동양중세-3_원효와_의상',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-3_원효와_의상_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-04',
    displayStem: '동양중세-4_의천과_지눌',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-4_의천과_지눌_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-05',
    displayStem: '동양중세-5_성리학의_형성과_주희',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-5_성리학의_형성과_주희_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-06',
    displayStem: '동양중세-6_왕수인의_양명학',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-6_왕수인의_양명학_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-07',
    displayStem: '동양중세-7_이황과_사단칠정론',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-7_이황과 사단칠정론_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-08',
    displayStem: '동양중세-8_이이의_이기론과_수양',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-8_이이의 이기론과 수양_학습원고_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-09',
    displayStem: '동양중세-9_조선후기_예학과_호락논쟁',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-9_조선후기_예학과_호락논쟁_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-10',
    displayStem: '동양중세-10_중세_동양철학_총정리',
    sourceRelPath: '02_중세/기존_중세편_개정v2/동양중세-10_중세_동양철학_총정리_개정v2.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-11',
    displayStem: '동양중세-11_남명_조식',
    sourceRelPath: '02_중세/추가보충_v3/보충-1_남명_조식_경과의.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-12',
    displayStem: '동양중세-12_하곡_정제두',
    sourceRelPath: '02_중세/추가보충_v3/보충-2_하곡_정제두_양지와실천.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EM-13',
    displayStem: '동양중세-13_다산_정약용',
    sourceRelPath: '02_중세/추가보충_v3/보충-3_다산_정약용_선택과덕.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EK-01',
    displayStem: '동양근대-1_조선후기_실학',
    sourceRelPath: '03_근대/동양근대-1_조선후기_실학.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EK-02',
    displayStem: '동양근대-2_동학의_출발',
    sourceRelPath: '03_근대/동양근대-2_동학의_출발.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EK-03',
    displayStem: '동양근대-3_동학의_발전_인내천',
    sourceRelPath: '03_근대/동양근대-3_동학의_발전_인내천.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EK-04',
    displayStem: '동양근대-4_위정척사와_개화사상',
    sourceRelPath: '03_근대/동양근대-4_위정척사와_개화사상.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EK-05',
    displayStem: '동양근대-5_증산사상과_민족종교',
    sourceRelPath: '03_근대/동양근대-5_증산사상과_민족종교.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EK-06',
    displayStem: '동양근대-6_원불교와_소태산',
    sourceRelPath: '03_근대/동양근대-6_원불교와_소태산.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EK-07',
    displayStem: '동양근대-7_근대총정리',
    sourceRelPath: '03_근대/동양근대-7_근대총정리.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EC-01',
    displayStem: '동양현대-1_현대신유학',
    sourceRelPath: '04_현대/동양현대-1_현대신유학.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EC-02',
    displayStem: '동양현대-2_니시다와_교토학파',
    sourceRelPath: '04_현대/동양현대-2_니시다와_교토학파.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EC-03',
    displayStem: '동양현대-3_함석헌과_박종홍',
    sourceRelPath: '04_현대/동양현대-3_함석헌과_박종홍.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EC-04',
    displayStem: '동양현대-4_자아관계공동체',
    sourceRelPath: '04_현대/동양현대-4_자아관계공동체.docx',
    remoteBranch: 'eastern',
  ),
  NonfictionManuscriptFile(
    unitId: 'PH-EC-05',
    displayStem: '동양현대-5_현대총정리',
    sourceRelPath: '04_현대/동양현대-5_현대총정리.docx',
    remoteBranch: 'eastern',
  ),
];

NonfictionManuscriptFile? nonfictionManuscriptFor(String unitId) {
  for (final file in nonfictionManuscripts) {
    if (file.unitId == unitId) return file;
  }
  return null;
}

bool nonfictionHasManuscript(String unitId) =>
    nonfictionManuscriptFor(unitId) != null;

/// 서버 파일(Storage). content/nonfiction/western/PH-AN-01/PH-AN-01_unit.pdf
ContentFile? nonfictionManuscriptContent(String unitId, String ext) {
  if (ext != 'pdf' && ext != 'docx') return null;
  final file = nonfictionManuscriptFor(unitId);
  if (file == null) return null;
  final fileId = '${file.unitId}_unit';
  return ContentFile(
    fileId: fileId,
    ext: ext,
    remotePath:
        'content/nonfiction/${file.remoteBranch}/${file.unitId}/$fileId.$ext',
    displayName: file.displayName(ext),
    title: file.displayStem.replaceAll('_', ' '),
  );
}
