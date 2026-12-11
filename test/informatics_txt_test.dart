import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_concept_txt.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';

const concept = '''
# 정보 · 네트워크의 이해
@교과 정보
@unit INF-01
@tree 고1-정보-01
@title 네트워크의 이해
## 인트로
질문: 연결 상태는 왜 다를까요?
호롱: 직접 확인해 봐요.
## Step 1 네트워크
호롱: 기기들이 연결돼 있어요.
물음: 연결을 무엇이라고 할까요?
보기: 네트워크 | 스크린
정답: 네트워크
풀이: 기기들이 연결된 구조예요.
''';

String question(String id, String stage, String source) =>
    '''
@문항 $id
단계: $stage
자료: $source
질문: 표시가 가장 큰 곳을 고르세요.
보기: 복도
보기: 운동장
보기: 정문
보기: 교실
보기: 뒤뜰
정답: 1
해설: 표에서 복도가 가장 큽니다.
''';

final practice =
    '''
@unit INF-01
@concept자료 -
@자료 INF01-A
제목: 구역별 연결 수
그래프: 막대
행: 구역 | 대수
행: 복도 | 4
행: 정문 | 2
@자료 INF01-Z
제목: 주말 측정
본문: 복도 9대, 뒤뜰 3대
@문항 INF01-O01
단계: OX
자료: -
질문: 열쇠를 받고, 비밀번호를 공개하고, 연결을 확인한다.
보기: 열쇠를 받고
보기: 비밀번호를 공개하고
보기: 연결을 확인한다
정답: X
오류구절: 2
교정: 비밀번호를 보호하고
해설: 비밀번호는 공개하지 않아요.
${question('INF01-E01', '자료해석', 'INF01-A')}
${question('INF01-P01', '실전1', 'INF01-A')}
${question('INF01-P02', '실전2', 'INF01-Z')}
''';

void main() {
  test(
    'existing dialogue parser yields the actual Informatics unit and tree',
    () {
      final parsed = parseInformaticsConcept(concept);
      expect(parsed.lesson.unitId, 'INF-01');
      expect(parsed.lesson.treeId, '고1-정보-01');
      expect(parsed.lesson.plan!.steps, hasLength(2));
      expect(parsed.warnings, isEmpty);
    },
  );

  test('accepts BOM/CRLF, a graph and four separate question pools', () {
    final parsed = parseInformaticsPractice(
      '\uFEFF${practice.replaceAll('\n', '\r\n')}',
      expectedUnit: 'INF-01',
    );
    expect(parsed.sources['INF01-A']?.graph, '막대');
    expect(parsed.sources['INF01-A']?.rows.last, ['정문', '2']);
    expect(parsed.pool(InformaticsPracticeStage.ox).single.errorClause, 2);
    expect(
      parsed.pool(InformaticsPracticeStage.practicalTwo).single.sourceId,
      'INF01-Z',
    );
    expect(InformaticsPracticeStage.values.map((s) => parsed.pool(s).length), [
      1,
      1,
      1,
      1,
    ]);
  });

  test('rejects a question used as a selectable OX clause', () {
    final broken = practice.replaceAll('비밀번호를 공개하고', '비밀번호를 공개할까요?');
    expect(
      () => parseInformaticsPractice(broken),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'diagnostic',
          contains('INF01-O01'),
        ),
      ),
    );
  });

  test('clause slices must be exact, unique, and non-overlapping', () {
    expect(
      () => parseInformaticsPractice(
        practice.replaceFirst('보기: 열쇠를 받고', '보기: 열쇠를 잃고'),
      ),
      throwsFormatException,
    );
    expect(
      () => parseInformaticsPractice(
        practice.replaceFirst('보기: 열쇠를 받고', '보기: 연결을'),
      ),
      throwsFormatException,
    );
    expect(
      () =>
          parseInformaticsPractice(practice.replaceFirst('오류구절: 2', '오류구절: 4')),
      throwsFormatException,
    );
  });

  test('practical two sources cannot be reused in a prior pool or concept', () {
    expect(
      () => parseInformaticsPractice(
        practice.replaceFirst('@concept자료 -', '@concept자료 INF01-Z'),
      ),
      throwsFormatException,
    );
    expect(
      () => parseInformaticsPractice(
        practice.replaceFirst('자료: INF01-Z', '자료: INF01-A'),
      ),
      throwsFormatException,
    );
    expect(
      () => parseInformaticsPractice(
        practice.replaceFirst('자료: INF01-Z', '자료: MISSING'),
      ),
      throwsFormatException,
    );
  });

  test('checks the unit ID and checks WebP reference against the caller', () {
    expect(
      () => parseInformaticsPractice(practice, expectedUnit: 'INF-02'),
      throwsFormatException,
    );
    final withImage = practice.replaceFirst(
      '제목: 주말 측정',
      '제목: 주말 측정\n이미지: assets/informatics/network.webp',
    );
    expect(
      () => parseInformaticsPractice(withImage, imageExists: (_) => false),
      throwsFormatException,
    );
    expect(
      parseInformaticsPractice(
        withImage,
        imageExists: (_) => true,
      ).sources['INF01-Z']?.image,
      endsWith('.webp'),
    );
    expect(
      () => parseInformaticsPractice(withImage.replaceFirst('.webp', '.png')),
      throwsFormatException,
    );
  });
}
