import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/concept_txt/concept_route.dart';

const _sample = '''
# 통합사회2 · 시험
@교과 통합사회2
@unit INT2-99
@tree 고1-통합사회2-99
@title 시험

## 인트로
질문: 무엇일까요?

## Step 1 표와 그래프
호롱: 표를 봐요.
표: 세 특징
| 특징 | 질문 |
|---|---|
| 보편성 | 누구에게? |
| 천부성 | 왜? |
호롱: 막대그래프예요.
그래프: 막대 | 연도별 수(건)
- 2020 = 12
- 2021 = 15
호롱: 꺾은선그래프예요.
그래프: 꺾은선 | 변화
- 단위: 명
- 눈금: 5
- 1월 = 10
- 2월 = 20
호롱: 원그래프예요.
그래프: 원 | 비율(%)
- 가 = 40
- 나 = 60
호롱: 사진이에요.
그림: INT2-99-F01 | 지도
라벨: 30, 40, 서울
물음: 보편성은 누구에게 적용되나요?
보기: 모든 사람 | 국민만
정답: 모든 사람
반응 국민만: 아니에요.
''';

SocialTxtResult _run(String text) => convertSocialConceptTxt(
      text,
      assetExists: (p) => p == 'assets/social/int2/INT2-99_F01.webp',
      assetDirs: const {'assets/social/int2/'},
    );

List<int> _errorLines(SocialTxtResult r) => [for (final i in r.issues) if (i.error) i.line];

void main() {
  test('교과 판단: 머리말 → @tree → @unit', () {
    expect(detectConceptRoute('@교과 통합사회2\n@unit INT2-01').subject, ConceptSubject.social);
    expect(detectConceptRoute('@교과: 통합과학1\n@unit X').subject, ConceptSubject.science);
    expect(detectConceptRoute('@교과 수학(미적분)\n@unit h2-limit').subject, ConceptSubject.math);
    final tree = detectConceptRoute('@unit INT2-01\n@tree 고1-통합사회2-01');
    expect(tree.subject, ConceptSubject.social);
    expect(tree.inferredFrom, '@tree');
    final unit = detectConceptRoute('@unit h2-limit\n@tree h2-limit-1');
    expect(unit.subject, ConceptSubject.math);
    expect(unit.inferredFrom, '@unit');
  });

  test('표 · 그래프 · 사진 블록을 그림 줄로 바꾸고 앱 파서가 읽는다', () {
    final r = _run(_sample);
    expect(r.issues, isEmpty, reason: r.issues.join('\n'));
    expect(r.converted, contains('그림: table:특징;질문,보편성;누구에게?,천부성;왜? | 세 특징'));
    expect(r.converted, contains('그림: bar:2020=12,2021=15 | 연도별 수(건)'));
    expect(r.converted, contains('그림: linegraph:1월=10,2월=20,unit=명,step=5 | 변화'));
    expect(r.converted, contains('그림: pie:가=40,나=60 | 비율(%)'));
    expect(r.converted, contains('그림: ext:soc_img:assets/social/int2/INT2-99_F01.webp,30:40:서울 | 지도'));
    expect(r.converted, isNot(contains('@교과')));
    expect(r.figures, 5);
    expect(r.prompts, 1);
    expect(r.steps, 2);
  });

  test('오류는 줄 번호와 함께 모두 알린다', () {
    final bad = _sample
        .replaceFirst('| 천부성 | 왜? |', '| 천부성 |') // 16줄: 칸 수
        .replaceFirst('- 2021 = 15', '- 2021 = 1.5') // 20줄: 정수 아님
        .replaceFirst('- 나 = 60', '- 나 = 50') // 28줄(그래프 머리): 원그래프 합 ≠ 100
        .replaceFirst('호롱: 사진이에요.', '은설: 사진이에요.\n주의: 모르는 태그') // 31·32줄 (아래로 한 줄 밀림)
        .replaceFirst('INT2-99-F01', 'INT2-99-F02') // 33줄: 파일 없음 + 한 장면 그림 두 개
        .replaceFirst('보기: 모든 사람 | 국민만\n', ''); // 35줄: 물음에 보기 없음
    final r = _run(bad);
    expect(r.ok, isFalse);
    expect(r.converted, isEmpty);
    final lines = _errorLines(r);
    expect(lines, containsAll([16, 20, 28, 31, 32, 33, 35]), reason: r.issues.join('\n'));
  });

  test('docs/social_concepts 의 사회 원고는 오류 · 경고 0', () {
    final dir = Directory('docs/social_concepts');
    final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.txt')).toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final r = convertSocialConceptTxt(f.readAsStringSync(), assetExists: (p) => File(p).existsSync());
      expect(r.issues, isEmpty, reason: '${f.path}\n${r.issues.join('\n')}');
      expect(r.steps, greaterThan(1));
    }
  });
}
