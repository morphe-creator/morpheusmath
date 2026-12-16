import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/domain/new_social_assessment.dart';

/// Only explicitly reviewed banks are exposed. Legacy and incomplete banks
/// are not silently used as a substitute for the revised practical stages.
abstract final class SocialReviewedExamBank {
  // Only units with a validated three-question practice section are exposed.
  static const dataPracticeUnits = <String>{
    'INT1-01',
    'INT1-02',
    'INT1-03',
    'INT1-04',
    'INT1-05',
    'INT1-06',
    'INT1-07',
    'INT1-08',
    'INT1-09',
    'INT1-10',
    'INT1-11',
    'INT1-12',
    'INT2-01',
    'INT2-02',
    'INT2-03',
    'INT2-04',
    'INT2-05',
    'INT2-06',
    'INT2-07',
    'INT2-08',
    'INT2-09',
    'INT2-10',
    'INT2-11',
    'INT2-12',
    'INT2-13',
    'INT2-14',
    'INT2-15',
    'INT2-16',
    'INT2-07B',
  };
  static const assetByUnit = {
    'INT1-11': 'assets/social/int1/INT1-11_exam_v2.json',
    'INT1-12': 'assets/social/int1/INT1-12_exam_v2.json',
    'INT2-14': 'assets/social/int2/INT2-14_exam_v2.json',
    'INT2-15': 'assets/social/int2/INT2-15_exam_v2.json',
    'INT2-16': 'assets/social/int2/INT2-16_exam_v2.json',
    'INT1-09': 'assets/social/int1/INT1-09_exam_v2.json',
    'INT1-10': 'assets/social/int1/INT1-10_exam_v2.json',
    'INT2-12': 'assets/social/int2/INT2-12_exam_v2.json',
    'INT2-13': 'assets/social/int2/INT2-13_exam_v2.json',
    'INT1-07': 'assets/social/int1/INT1-07_exam_v2.json',
    'INT1-08': 'assets/social/int1/INT1-08_exam_v2.json',
    'INT2-10': 'assets/social/int2/INT2-10_exam_v2.json',
    'INT2-11': 'assets/social/int2/INT2-11_exam_v2.json',
    'INT1-01': 'assets/social/int1/INT1-01_exam_v2.json',
    'INT1-02': 'assets/social/int1/INT1-02_exam_v2.json',
    'INT1-05': 'assets/social/int1/INT1-05_exam_v2.json',
    'INT1-06': 'assets/social/int1/INT1-06_exam_v2.json',
    'INT1-03': 'assets/social/int1/INT1-03_exam_v2.json',
    'INT1-04': 'assets/social/int1/INT1-04_exam_v2.json',
    'INT2-01': 'assets/social/int2/INT2-01_exam_v2.json',
    'INT2-02': 'assets/social/int2/INT2-02_exam_v2.json',
    'INT2-03': 'assets/social/int2/INT2-03_exam_v2.json',
    'INT2-04': 'assets/social/int2/INT2-04_exam_v2.json',
    'INT2-05': 'assets/social/int2/INT2-05_exam_v2.json',
    'INT2-06': 'assets/social/int2/INT2-06_exam_v2.json',
    'INT2-07': 'assets/social/int2/INT2-07_exam_v2.json',
    'INT2-07B': 'assets/social/int2/INT2-07B_exam_v2.json',
    'INT2-08': 'assets/social/int2/INT2-08_exam_v2.json',
    'INT2-09': 'assets/social/int2/INT2-09_exam_v2.json',
  };

  /// 한 번 풀 문항을 [count]개 고른다. 같은 [round]면 같은 문항이 나오고,
  /// 고른 문항은 문제은행에 적힌 순서(쉬운 것 → 어려운 것)를 지킨다.
  static List<SciencePredictItem> roundItems(
    List<SciencePredictItem> items, {
    required int count,
    required int round,
  }) {
    if (items.length <= count) return items;
    final ranked = [...items.indexed]
      ..sort(
        (a, b) => Object.hash(a.$2.id, round).compareTo(
          Object.hash(b.$2.id, round),
        ),
      );
    final picked = ranked.take(count).map((e) => e.$1).toList()..sort();
    return List.unmodifiable([for (final i in picked) items[i]]);
  }

  static Future<List<SciencePredictItem>> load(
    String unitId,
    NewSocialAssessmentKind kind, {
    AssetBundle? bundle,
    bool dataPractice = false,
  }) async {
    final path = assetByUnit[unitId];
    if (path == null) return const [];
    final source = await (bundle ?? rootBundle).loadString(path);
    return parse(source, unitId, kind, dataPractice: dataPractice);
  }

  static List<SciencePredictItem> parse(
    String source,
    String unitId,
    NewSocialAssessmentKind kind, {
    bool dataPractice = false,
  }) {
    final document = jsonDecode(source);
    final key = dataPractice ? 'dataPractice' : kind.name;
    // 자료해석 3 → 6, 실전 10 → 20문항(문제은행 확장, 2026-12-16).
    final allowedCounts = dataPractice ? const {3, 6} : const {10, 20};
    final rows = document is Map ? document[key] : null;
    if (rows is! List || !allowedCounts.contains(rows.length)) {
      throw FormatException(
        '활동에 필요한 문항은 ${allowedCounts.join(' 또는 ')}개입니다.',
      );
    }
    final ids = <String>{};
    final result = <SciencePredictItem>[];
    for (final row in rows) {
      if (row is! Map) throw const FormatException('문항 형식이 잘못되었습니다.');
      String requiredText(String key) {
        final value = row[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
        throw FormatException('필수 항목 누락: $key');
      }

      final id = requiredText('id');
      if (!id.startsWith('$unitId-') || !ids.add(id)) {
        throw FormatException('단원 번호가 다르거나 중복된 문항: $id');
      }
      final choices = row['choices'];
      final correct = row['correctIndex'];
      final reasons = row['wrongReasons'];
      // Formative practice may show a question-level rationale; exams carry option-level reasons.
      final allowItemExplanationOnly = dataPractice;
      if (choices is! List ||
          choices.length != 5 ||
          choices.any((v) => v is! String || v.trim().isEmpty) ||
          choices.cast<String>().map((v) => v.trim()).toSet().length != 5 ||
          correct is! int ||
          correct < 0 ||
          correct > 4) {
        throw FormatException('보기·정답·오답 자료가 잘못되었습니다: $id');
      }
      List<String?>? feedback;
      if (reasons == null && allowItemExplanationOnly) {
        feedback = null;
      } else {
        if (reasons is! List ||
            reasons.length != 5 ||
            reasons.any((v) => v != null && v is! String)) {
          throw FormatException('오답 자료 형식 오류: $id');
        }
        feedback = List.unmodifiable(reasons.cast<String?>());
        for (var i = 0; i < feedback.length; i++) {
          final blank = (feedback[i]?.trim().isEmpty ?? true);
          if (blank != (i == correct)) {
            throw FormatException('보기와 피드백 대응 오류: $id');
          }
        }
      }
      final image = row['imageAsset'];
      if (image != null &&
          (image is! String ||
              !RegExp(
                r'^assets/social/int[12]/[A-Za-z0-9_-]+\.webp$',
              ).hasMatch(image))) {
        throw FormatException('검수되지 않은 자료 경로: $id');
      }
      final prompt = requiredText('prompt');
      final source = row['source'];
      if (source != null && source is! String) {
        throw FormatException('지문 형식 오류: $id');
      }
      final passage = (source as String?)?.trim() ?? '';
      final tables = <ScienceTheoryTable>[];
      final rawTables = row['tables'];
      if (rawTables != null) {
        if (rawTables is! List) throw FormatException('표 형식 오류: $id');
        for (final rawTable in rawTables) {
          if (rawTable is! List || rawTable.length < 2) {
            throw FormatException('표에는 제목 행과 본문 행이 필요해요: $id');
          }
          final cells = <List<String>>[];
          for (final line in rawTable) {
            if (line is! List ||
                line.length < 2 ||
                line.any((x) => x is! String || x.trim().isEmpty) ||
                (cells.isNotEmpty && line.length != cells.first.length)) {
              throw FormatException('표의 셀과 열 수를 검토해 주세요: $id');
            }
            cells.add(List.unmodifiable(line.cast<String>()));
          }
          tables.add(
            ScienceTheoryTable(
              headers: cells.first,
              rows: cells.skip(1).toList(growable: false),
            ),
          );
        }
      }
      // A keyed combination is unusable unless each referenced statement
      // was actually supplied to the student.
      final isStatementCombination = choices.every(
        (v) => RegExp(r'^[ㄱㄴㄷㄹㅁ,\s·]+$').hasMatch((v as String).trim()),
      );
      if (isStatementCombination) {
        final visible = [
          passage,
          prompt,
          for (final table in tables) ...table.headers,
          for (final table in tables)
            for (final cells in table.rows) ...cells,
        ].join('\n');
        final markers = RegExp(r'[ㄱㄴㄷㄹㅁ]');
        final requiredMarkers = {
          for (final choice in choices)
            for (final match in markers.allMatches(choice as String))
              match.group(0)!,
        };
        final visibleMarkers = RegExp(
          r'^\s*([ㄱㄴㄷㄹㅁ])(?:[.．:)]|\s|$)',
          multiLine: true,
        ).allMatches(visible).map((match) => match.group(1)!).toSet();
        if (!visibleMarkers.containsAll(requiredMarkers)) {
          throw FormatException('조합형 보기의 판단 진술이 누락됐습니다: $id');
        }
      }
      if (kind == NewSocialAssessmentKind.csatStyle &&
          passage.isEmpty &&
          image == null &&
          tables.isEmpty) {
        throw FormatException('실전2에 독립 자료가 없습니다: $id');
      }
      result.add(
        SciencePredictItem(
          id: id,
          question: passage.isEmpty ? prompt : '$passage\n\n$prompt',
          tables: List.unmodifiable(tables),
          choices: List.unmodifiable(choices.cast<String>()),
          correctIndex: correct,
          why: requiredText('why'),
          wrongReasons: feedback,
          imageAsset: image as String?,
          keepChoiceOrder: true,
        ),
      );
    }
    return List.unmodifiable(result);
  }
}
