import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:morpheusmath/features/social/data/social_concept_sources.g.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'career_preview_asset_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('통합사회2 네 차시의 마지막 표와 인구 피라미드 그림이 앱 원고에 연결된다', () async {
    for (final id in ['INT2-05', 'INT2-06', 'INT2-10', 'INT2-15']) {
      final raw = socialConceptSources[id]!;
      final plan = socialConceptPlan(id)!;
      expect(plan.steps.last.title, contains('마지막 정리'), reason: id);
      expect(
        raw.substring(raw.lastIndexOf('## Step ')),
        contains('그림: table:'),
        reason: id,
      );
    }
    const image = 'assets/social/int2/INT2-15_F02.webp';
    final raw = socialConceptSources['INT2-15']!;
    expect(raw, contains('ext:soc_img:$image'));
    expect(raw, contains('여자 비중이 남자보다 2%p 크다'));
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('- assets/social/int2/'),
    );
    final bytes = File(image).readAsBytesSync();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 768);
    expect(frame.image.height, 768);
    frame.image.dispose();
    codec.dispose();
  });

  test('INT1-02 실전2: 6점 이하를 세고 평균과 따로 비교한다', () {
    final file = File('assets/social/int1/INT1-02_exam_v2.json');
    final raw = file.readAsStringSync();
    final document = jsonDecode(raw) as Map<String, dynamic>;
    final entry = document.values
        .whereType<List<dynamic>>()
        .expand((a) => a)
        .whereType<Map<String, dynamic>>()
        .singleWhere((q) => q['id'] == 'INT1-02-R2-05');
    final pieces = RegExp(r'[0-9]+(?:·[0-9]+){4}')
        .allMatches(entry['source'] as String)
        .map((m) => m[0]!.split('·').map(int.parse).toList())
        .toList();
    final sums = pieces.map((r) => r.reduce((a, b) => a + b));
    expect(sums, [34, 34]);
    expect(pieces.map((r) => r.where((i) => i <= 6).length), [2, 2]);
    expect(
      (entry['choices'] as List)[entry['correctIndex'] as int],
      contains('두 반 모두 2명'),
    );
    expect(entry['why'], contains('6·6점의 2명'));
  });

  test('현재 고등 사회 9과목 125차시의 수업과 평가를 파싱한다', () async {
    useCareerSourceAssetsIfRequested();
    const courses = {
      '세계사': 13,
      '사회와 문화': 15,
      '동아시아 역사 기행': 12,
      '경제': 12,
      socialEthicsCourse: 17,
      socialLawPreviewCourse: 13,
      socialPoliticsPreviewCourse: 16,
      socialKoreanGeographyPreviewCourse: 15,
      socialUrbanFuturePreviewCourse: 12,
    };
    var recorded = 0;
    final missing = <String>[];
    for (final e in courses.entries) {
      final catalog = await loadSocialElectiveCatalog(rootBundle, e.key);
      expect(catalog, hasLength(e.value), reason: e.key);
      for (final c in catalog) {
        try {
          final unit = await loadSocialElectiveUnit(rootBundle, e.key, c.id);
          if (unit.plan.unitId != c.id) missing.add('${c.id}: 원고 ID');
          for (final stage in [
            PracticeStage.ox,
            PracticeStage.evidence,
            PracticeStage.practicalOne,
            PracticeStage.practicalTwo,
          ]) {
            if (unit.items(stage).isEmpty) missing.add('${c.id}: $stage 문항 없음');
          }
          recorded++;
        } on FormatException catch (e) {
          missing.add('${c.id}: ${e.message}');
        }
      }
      print('${e.key}: ${catalog.length}차시');
    }
    expect(missing, isEmpty);
    expect(recorded, 125);
  });
}
