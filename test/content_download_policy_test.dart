import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/content_download/content_download_policy.dart';
import 'package:morpheusmath/features/history/data/history_concept_notes.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';

void main() {
  const sha = 'aaa';
  const rec = ContentDownloadRecord(sha: sha, count: 1, paidCount: 0);

  test('처음 받기는 무료', () {
    final a = decideContentDownload(serverSha: sha);
    expect(a, ContentDownloadAction.freeFirst);
    expect(a.yellowCost, 0);
    expect(a.needsDownload, isTrue);
  });

  test('같은 파일 다시 받기는 노랑별 2개', () {
    final a = decideContentDownload(serverSha: sha, record: rec);
    expect(a, ContentDownloadAction.paidRedownload);
    expect(a.yellowCost, redownloadYellowCost);
    expect(redownloadYellowCost, 2);
  });

  test('서버 파일이 바뀌면 다시 받기도 무료', () {
    final a = decideContentDownload(serverSha: 'bbb', record: rec);
    expect(a, ContentDownloadAction.freeRevised);
    expect(a.yellowCost, 0);
  });

  test('캐시 해시가 맞으면 내려받지 않고 연다', () {
    final a = decideContentDownload(serverSha: sha, cachedSha: sha, record: rec);
    expect(a, ContentDownloadAction.openCache);
    expect(a.needsDownload, isFalse);
    expect(a.yellowCost, 0);
  });

  test('캐시가 옛 파일이면 캐시를 쓰지 않는다', () {
    final a = decideContentDownload(serverSha: 'bbb', cachedSha: sha, record: rec);
    expect(a, ContentDownloadAction.freeRevised);
  });

  test('학생은 PDF만, 선생님은 Word도', () {
    expect(allowedContentExts(isTeacher: false), ['pdf']);
    expect(allowedContentExts(isTeacher: true), containsAll(['pdf', 'docx']));
  });

  test('고등한국사 서버 경로', () {
    final f = historyConceptNoteContent('HST1-111-01-T', 'pdf')!;
    expect(f.remotePath, 'content/history/h1/hs-111/HST1-111_concept.pdf');
    expect(f.recordId, 'HST1-111_concept_pdf');
    expect(f.displayName, 'HST1-111_선사와_초기_국가_개념정리.pdf');
    final w = historyConceptNoteContent('hs-471', 'docx')!;
    expect(w.isWord, isTrue);
    expect(w.remotePath, 'content/history/h1/hs-471/HST1-471_concept.docx');
    expect(historyConceptNoteContent('HST2-611-01-T', 'pdf'), isNull);
  });

  test('중등 세계사 서버 경로는 PDF만, 55개 단원 모두 있다', () {
    final f = historyConceptNoteContent('HST3-111', 'pdf')!;
    expect(f.remotePath, 'content/history/h3/hw-111/HST3-111_concept.pdf');
    expect(f.fileId, 'HST3-111_concept');
    expect(f.recordId, 'HST3-111_concept_pdf');
    expect(f.isWord, isFalse);
    expect(f.displayName, startsWith('HST3-111_'));
    expect(f.displayName, endsWith('.pdf'));
    // 'HST3-711-01-T' 같은 하위 아이디도 같은 단원으로 본다.
    expect(
      historyConceptNoteContent('HST3-732-01-T', 'pdf')?.remotePath,
      'content/history/h3/hw-732/HST3-732_concept.pdf',
    );
    // 학생에게도 선생님에게도 Word는 없다.
    expect(historyConceptNoteContent('HST3-111', 'docx'), isNull);
    expect(historyWorldConceptNoteContent('HST3-111', 'docx'), isNull);
    expect(historyHasConceptNote('HST3-111'), isTrue);
    expect(historyHasConceptNote('HST3-999'), isFalse);
    expect(historyConceptNoteContent('HST3-999', 'pdf'), isNull);

    final units = historyWorldUnits;
    expect(units, hasLength(55));
    expect(historyWorldConceptNoteFiles, hasLength(55));
    final paths = <String>{};
    for (final unit in units) {
      final c = historyConceptNoteContent(unit.id, 'pdf');
      expect(c, isNotNull, reason: unit.id);
      expect(c!.remotePath, startsWith('content/history/h3/hw-'));
      expect(c.remotePath, endsWith('.pdf'));
      expect(c.displayName, startsWith('${unit.id}_'));
      paths.add(c.remotePath);
    }
    expect(paths, hasLength(55));
  });
}
