/// 서버 개념정리·원고 파일 받기 규칙 (과목 공통, 순수 로직).
///
/// - 학생은 PDF만, 선생님 구독(또는 관리자)은 Word도 받는다.
/// - 같은 파일을 처음 받을 때는 무료.
/// - 서버 파일이 바뀌었으면(해시가 다름) 다시 받아도 무료.
/// - 같은 파일을 다시 받으면 노랑별 [redownloadYellowCost]개.
/// - 기기 캐시가 있고 해시가 맞으면 내려받지 않고 바로 연다.
library;

/// 다시 받기 비용(노랑별).
const int redownloadYellowCost = 2;

/// 서버에 올라간 파일 하나.
class ContentFile {
  const ContentFile({
    required this.fileId,
    required this.ext,
    required this.remotePath,
    required this.displayName,
    required this.title,
  });

  /// 예: HST1-111_concept
  final String fileId;

  /// 'pdf' 또는 'docx'
  final String ext;

  /// 예: content/history/h1/hs-111/HST1-111_concept.pdf
  final String remotePath;

  /// 기기에 저장할 한글 파일 이름.
  final String displayName;

  /// 화면에 보이는 제목.
  final String title;

  /// Firestore 기록 문서 id. 형식별로 따로 센다.
  String get recordId => '${fileId}_$ext';

  bool get isWord => ext == 'docx';
}

/// Firestore users/{uid}/contentDownloads/{recordId} 기록.
class ContentDownloadRecord {
  const ContentDownloadRecord({
    required this.sha,
    required this.count,
    required this.paidCount,
  });

  /// 마지막으로 받은 파일의 sha256.
  final String sha;
  final int count;
  final int paidCount;
}

enum ContentDownloadAction {
  /// 캐시가 맞으므로 바로 연다(무료, 기록 변경 없음).
  openCache,

  /// 처음 받기(무료).
  freeFirst,

  /// 서버 파일이 바뀌어 다시 받기(무료).
  freeRevised,

  /// 같은 파일 다시 받기(노랑별 차감).
  paidRedownload,
}

extension ContentDownloadActionX on ContentDownloadAction {
  bool get needsDownload => this != ContentDownloadAction.openCache;
  int get yellowCost =>
      this == ContentDownloadAction.paidRedownload ? redownloadYellowCost : 0;
}

/// 받을 수 있는 형식. 학생은 PDF만.
List<String> allowedContentExts({required bool isTeacher}) =>
    isTeacher ? const ['pdf', 'docx'] : const ['pdf'];

/// 무엇을 할지 정한다.
/// [cachedSha]: 기기 캐시에 있는 파일의 sha(없으면 null).
/// [serverSha]: 서버 파일의 sha.
/// [record]: 이 사용자의 기록(없으면 null).
ContentDownloadAction decideContentDownload({
  required String serverSha,
  String? cachedSha,
  ContentDownloadRecord? record,
}) {
  if (cachedSha != null && cachedSha == serverSha) {
    return ContentDownloadAction.openCache;
  }
  if (record == null) return ContentDownloadAction.freeFirst;
  if (record.sha != serverSha) return ContentDownloadAction.freeRevised;
  return ContentDownloadAction.paidRedownload;
}
