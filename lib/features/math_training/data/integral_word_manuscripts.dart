/// 적분 부정적분 단원 Word 원고(파일 그대로 받기용).
///
/// 원본은 `docs/math_operations/levels/고등/적분`의 브랜드 최종본이며,
/// 자산 파일은 바이트가 같다. 파일 내용을 바꾸지 않는다.
library;

class IntegralWordManuscript {
  const IntegralWordManuscript({
    required this.levelId,
    required this.assetFileName,
    required this.displayName,
  });

  final String levelId;
  final String assetFileName;
  final String displayName;

  String get assetPath => '$integralWordManuscriptAssetDir/$assetFileName';
}

const integralWordManuscriptAssetDir = 'assets/math_docs/integral';

/// 신판 26단원 진도에서 부정적분 구간(Word 01~06).
///
/// 07 `정적분의 뜻`부터는 정적분 구간이라 이번 시범에는 넣지 않는다.
const Map<String, IntegralWordManuscript> integralWordManuscripts = {
  'H-INT-01': IntegralWordManuscript(
    levelId: 'H-INT-01',
    assetFileName: 'H-INT-01.docx',
    displayName: '적분1_부정적분의_뜻.docx',
  ),
  'H-INT-02': IntegralWordManuscript(
    levelId: 'H-INT-02',
    assetFileName: 'H-INT-02.docx',
    displayName: '적분2_다항함수의_부정적분.docx',
  ),
  'H-INT-03': IntegralWordManuscript(
    levelId: 'H-INT-03',
    assetFileName: 'H-INT-03.docx',
    displayName: '적분3_부정적분의_성질.docx',
  ),
  'H-INT-13': IntegralWordManuscript(
    levelId: 'H-INT-13',
    assetFileName: 'H-INT-13.docx',
    displayName: '적분4_도함수로_함수_구하기.docx',
  ),
  'H-INT-14': IntegralWordManuscript(
    levelId: 'H-INT-14',
    assetFileName: 'H-INT-14.docx',
    displayName: '적분5_관계식_구간식으로_함수_구하기.docx',
  ),
  'H-INT-14-1': IntegralWordManuscript(
    levelId: 'H-INT-14-1',
    assetFileName: 'H-INT-14-1.docx',
    displayName: '적분6_부정적분과_함수_결정_심화.docx',
  ),
};

class IntegralWordManuscripts {
  IntegralWordManuscripts._();

  static bool has(String levelId) =>
      integralWordManuscripts.containsKey(levelId);

  static IntegralWordManuscript? of(String levelId) =>
      integralWordManuscripts[levelId];

  static String? assetPath(String levelId) => of(levelId)?.assetPath;

  static String? displayName(String levelId) => of(levelId)?.displayName;
}
