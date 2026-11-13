import 'package:morpheusmath/core/content_download/content_download_policy.dart';

part 'social_packed_manuscripts.dart';

/// 단원에 연결된 원고 PDF·Word. 화면의 개념·문항은 Dart를 읽고, 파일은 저장용 원고다.
class SocialManuscriptFile {
  const SocialManuscriptFile({
    required this.label,
    required this.assetPath,
    required this.fileName,
  });

  final String label;
  final String assetPath;
  final String fileName;
}

const socialManuscripts = <String, List<SocialManuscriptFile>>{
  'INT1-01': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-01_개념.pdf',
      fileName: 'INT1-01_통합적관점_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-01_문제은행.pdf',
      fileName: 'INT1-01_통합적관점_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-01_실전문제.pdf',
      fileName: 'INT1-01_통합적관점_실전문제.pdf',
    ),
  ],
  'INT1-02': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-02_개념.pdf',
      fileName: 'INT1-02_행복의의미와기준_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-02_문제은행.pdf',
      fileName: 'INT1-02_행복의의미와기준_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-02_실전문제.pdf',
      fileName: 'INT1-02_행복의의미와기준_실전문제.pdf',
    ),
  ],
  'INT1-03': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-03_개념.pdf',
      fileName: 'INT1-03_행복의조건_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-03_문제은행.pdf',
      fileName: 'INT1-03_행복의조건_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-03_실전문제.pdf',
      fileName: 'INT1-03_행복의조건_실전문제.pdf',
    ),
  ],
  'INT1-04': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-04_개념.pdf',
      fileName: 'INT1-04_자연환경과인간생활_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-04_문제은행.pdf',
      fileName: 'INT1-04_자연환경과인간생활_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-04_실전문제.pdf',
      fileName: 'INT1-04_자연환경과인간생활_실전문제.pdf',
    ),
  ],
  'INT1-05': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-05_개념.pdf',
      fileName: 'INT1-05_자연관_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-05_문제은행.pdf',
      fileName: 'INT1-05_자연관_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-05_실전문제.pdf',
      fileName: 'INT1-05_자연관_실전문제.pdf',
    ),
  ],
  'INT1-06': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-06_개념.pdf',
      fileName: 'INT1-06_환경문제와생태시민_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-06_문제은행.pdf',
      fileName: 'INT1-06_환경문제와생태시민_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-06_실전문제.pdf',
      fileName: 'INT1-06_환경문제와생태시민_실전문제.pdf',
    ),
  ],
  'INT1-07': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-07_개념.pdf',
      fileName: 'INT1-07_문화권과문화변동_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-07_문제은행.pdf',
      fileName: 'INT1-07_문화권과문화변동_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-07_실전문제.pdf',
      fileName: 'INT1-07_문화권과문화변동_실전문제.pdf',
    ),
  ],
  'INT1-08': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-08_개념.pdf',
      fileName: 'INT1-08_문화상대주의와보편윤리_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-08_문제은행.pdf',
      fileName: 'INT1-08_문화상대주의와보편윤리_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-08_실전문제.pdf',
      fileName: 'INT1-08_문화상대주의와보편윤리_실전문제.pdf',
    ),
  ],
  'INT1-09': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-09_개념.pdf',
      fileName: 'INT1-09_다문화사회_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-09_문제은행.pdf',
      fileName: 'INT1-09_다문화사회_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-09_실전문제.pdf',
      fileName: 'INT1-09_다문화사회_실전문제.pdf',
    ),
  ],
  'INT1-10': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-10_개념.pdf',
      fileName: 'INT1-10_산업화도시화_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-10_문제은행.pdf',
      fileName: 'INT1-10_산업화도시화_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-10_실전문제.pdf',
      fileName: 'INT1-10_산업화도시화_실전문제.pdf',
    ),
  ],
  'INT1-11': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-11_개념.pdf',
      fileName: 'INT1-11_교통과생활양식_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-11_문제은행.pdf',
      fileName: 'INT1-11_교통과생활양식_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-11_실전문제.pdf',
      fileName: 'INT1-11_교통과생활양식_실전문제.pdf',
    ),
  ],
  'INT1-12': [
    SocialManuscriptFile(
      label: '개념 정리',
      assetPath: 'assets/social/int1/INT1-12_개념.pdf',
      fileName: 'INT1-12_지역공간변화_개념.pdf',
    ),
    SocialManuscriptFile(
      label: '연습문제',
      assetPath: 'assets/social/int1/INT1-12_문제은행.pdf',
      fileName: 'INT1-12_지역공간변화_문제은행.pdf',
    ),
    SocialManuscriptFile(
      label: '실전문제',
      assetPath: 'assets/social/int1/INT1-12_실전문제.pdf',
      fileName: 'INT1-12_지역공간변화_실전문제.pdf',
    ),
  ],
};

List<SocialManuscriptFile> socialManuscriptsFor(String unitId) {
  return socialManuscripts[unitId] ??
      socialInt2Manuscripts[unitId] ??
      const [];
}

List<SocialManuscriptFile> socialWordManuscriptsFor(String unitId) {
  return socialWordManuscripts[unitId] ?? const [];
}

const _socialKindIds = <String, String>{
  '개념': 'concept',
  '문제은행': 'bank',
  '실전문제': 'exam',
};

/// 서버 파일(Storage). assets/social/int1/INT1-01_개념.pdf
/// → content/social/int1/INT1-01/INT1-01_concept.pdf
ContentFile? socialManuscriptContent(SocialManuscriptFile file) {
  final m = RegExp(
    r'^assets/social/(int[12])/((?:INT[12])-\d{2})_(.+)\.(pdf|docx)$',
  ).firstMatch(file.assetPath);
  if (m == null) return null;
  final kind = _socialKindIds[m.group(3)];
  if (kind == null) return null;
  final unit = m.group(2)!;
  final ext = m.group(4)!;
  final fileId = '${unit}_$kind';
  return ContentFile(
    fileId: fileId,
    ext: ext,
    remotePath: 'content/social/${m.group(1)}/$unit/$fileId.$ext',
    displayName: file.fileName,
    title: '$unit ${file.label}',
  );
}
