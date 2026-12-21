import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/mid_social_v2_adapter.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('중등 사회 20개 단원 개념 확인 원 정답을 유지하고 학습지로 출력', (tester) async {
    await tester.runAsync(() async {
      await loadAppFonts();
      final adapter = MidSocialV2Adapter();
      for (final id in ['중사1-01', '중사1-02', '중사1-03', '중사1-04', '중사1-05', '중사1-06', '중사1-07', '중사1-08', '중사1-09', '중사1-10', '중사2-01', '중사2-02', '중사2-03', '중사2-04', '중사2-05', '중사2-06', '중사2-07', '중사2-08', '중사2-09', '중사2-10']) {
        final unit = adapter.units.singleWhere((x) => x.id == id);
        final raw = MidSocialCourses.all
            .expand((x) => x.units)
            .singleWhere((x) => x.code == id);
        final originals = raw.steps.map((s) => s.check).nonNulls.toList();
        final checks = unit.sources.first;
        expect(checks.capacity, 5);
        final problems = [
          for (var i = 0; i < checks.capacity; i++) checks.problemAt(i),
        ];
        for (var i = 0; i < problems.length; i++) {
          final q = problems[i], before = originals[i];
          expect(q.choices[q.answerIndex!], before.choices[before.answer]);
          expect(q.choices.toSet().length, 5);
          expect(q.choices, containsAll(before.choices));
        }
        if (id == '중사1-01') {
          expect(problems[2].choices, containsAll(['일본 도쿄', '미국 뉴욕']));
          expect(problems[2].choices, isNot(contains('관계적 위치')));
        }
        if (id == '중사1-02') {
          expect(problems[0].choices, contains('기압과 풍속'));
          expect(problems[0].choices, isNot(contains('늘어난 빙하')));
        }
        if (id == '중사1-06') {
          expect(problems[2].choices, containsAll(['태풍', '온대 저기압']));
          expect(problems[2].choices, isNot(contains('나무가 너무 많아서')));
        }
        if (id == '중사1-07') {
          expect(problems[1].choices, containsAll(['공유성', '전체성']));
        }
        if (id == '중사1-08') {
          expect(problems[3].choices, contains('문화의 세대 전승'));
        }
        if (id == '중사1-09') {
          expect(originals[3].ask, contains('인구 이동이 없고'));
          expect(problems[3].choices[problems[3].answerIndex!], '빠르게 늘어난다');
        }
        if (id == '중사1-10') {
          expect(problems[0].choices, isNot(contains('천연가스')));
          expect(problems[2].choices, contains('산업 단지의 외곽 이전'));
        }
        if (id == '중사2-01') {
          expect(problems[2].choices, containsAll(['청구권', '평등권']));
        }
        if (id == '중사2-02') {
          expect(originals[3].ask, contains('정원'));
          expect(originals[3].hint, contains('대통령이 9명 모두를 임명'));
          expect(problems[3].choices[problems[3].answerIndex!], '9명');
        }
        if (id == '중사2-03') {
          expect(originals[0].ask, contains('정책 결정 전에'));
          expect(problems[0].choices, contains('정책 집행 단계'));
        }
        if (id == '중사2-04') {
          expect(problems[2].choices, contains('세 가지 편익을 모두 더한 6만 원'));
          expect(problems[2].choices[problems[2].answerIndex!], '영화의 편익 2만 원');
        }
        if (id == '중사2-05') {
          expect(originals[1].ask, startsWith('다른 조건이 같을 때'));
          expect(originals[2].ask, startsWith('다른 조건이 같을 때'));
          expect(problems[4].choices, contains('수요는 그대로이고 같은 수요곡선 위에서만 이동'));
        }
        if (id == '중사2-06') {
          expect(originals[3].ask, contains('예금 이자'));
          expect(problems[4].choices, contains('구조적 실업'));
        }
        if (id == '중사2-07') {
          expect(originals[4].ask, startsWith('다른 조건이 같고'));
          expect(problems[1].choices[problems[1].answerIndex!], '다른 상품을 포기하는 양이 상대적으로 적은 것');
        }
        if (id == '중사2-08') {
          expect(originals[1].ask, contains('법정대리인'));
          expect(problems[1].choices[problems[1].answerIndex!], '원칙적으로 취소할 수 있다');
        }
        if (id == '중사2-09') {
          expect(problems[4].choices, contains('세대 간 상승 이동'));
          expect(problems[4].choices[problems[4].answerIndex!], '세대 내 상승 이동');
        }
        if (id == '중사2-10') {
          expect(originals[2].ask, contains('국내 문제를 직접'));
          expect(originals[2].hint, contains('국제 연합'));
          expect(problems[3].choices, contains('경제 사회 이사회'));
          expect(problems[3].choices[problems[3].answerIndex!], '총회');
        }
        final request = WorksheetRequest(
          unit: unit,
          format: WorksheetFormat.pdf,
          composition: WorksheetComposition.problemsOnly,
          examPaper: true,
          includeAnswers: true,
        );
        final pdf = await WorksheetExporter.render(
          request,
          fonts: pdfFonts(),
          problems: problems,
        );
        expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
        final dir = Platform.environment['MID_SOCIAL_PRINT_QA'];
        if (dir != null) await File('$dir/$id.pdf').writeAsBytes(pdf);
      }
    });
  });
}
