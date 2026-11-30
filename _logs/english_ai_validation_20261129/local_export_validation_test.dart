
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/insertion_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/reorder_quiz_utils.dart';
import 'package:morpheusmath/features/english/services/english_problem_set_exporter.dart';

/// 로컬 조립·Word 내보내기만 검증한다. AI 생성 경로는 이 파일이 호출하지 않는다.
/// 지문 JSON은 _logs/english_ai_validation_20261129/passages.json (커밋 금지).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final outDir = Directory(' _logs/english_ai_validation_20261129'.trim());
  late List<Map<String, dynamic>> fixtures;

  setUpAll(() {
    final f = File('${outDir.path}/passages.json');
    expect(f.existsSync(), isTrue, reason: '내부 검증 지문 JSON이 필요합니다.');
    fixtures = (jsonDecode(f.readAsStringSync()) as List).cast<Map<String, dynamic>>();
    expect(fixtures, hasLength(3));
  });

  test('세 지문 로컬 세트 내보내기: 오염 없음, 저작권, 정답 1개, 위치 분산', () async {
    const marker = 'ZZZMUTATIONTOKEN';
    final insertionPositions = <int>[];
    final report = StringBuffer();

    for (final raw in fixtures) {
      final title = raw['title'] as String;
      final text = raw['text'] as String;
      final id = raw['id'] as String;
      final passage = EnglishPassage(id: id, title: title, text: text);
      final sentences = passage.sentences;
      expect(sentences.length, greaterThanOrEqualTo(5), reason: id);

      final trapIndex = 1;
      final original = sentences[trapIndex];
      final wrong = '$original $marker';
      final grammarQ = {
        'question': GrammarQuizUtils.defaultQuestion,
        'displayPassage':
            '① ${sentences[0]}\n② $wrong\n③ ${sentences[2]}\n④ ${sentences[3]}\n⑤ ${sentences[4]}',
        'errorPhrase': marker,
        'correctPhrase': original.split(' ').first,
        'originalSentence': original,
        'wrongSentence': wrong,
        'trapSentenceIndex': trapIndex,
        'correctIndex': 1,
        'explanation': '검증용 가짜 문법 문항이다.',
      };

      final file = await EnglishProblemSetExporter.exportSelected(
        passage: passage,
        selectedKeys: const [
          'grammar',
          'reorder',
          'insertion',
          'irrelevant_sentence',
        ],
        problemSets: {
          'grammar': [grammarQ],
          'reorder': [
            {'question': 'reorder', 'index': 0},
          ],
          'insertion': [
            {'question': 'insertion', 'index': 0},
          ],
          'irrelevant_sentence': [
            {'question': 'irrelevant', 'index': 0},
          ],
        },
        includeAnswers: true,
        directory: outDir,
        fileName: '${id}_로컬검증_문제지.docx',
      );

      final xml = _docxText(file);
      expect(xml.contains('모페스쿨'), isTrue, reason: '$id 저작권 문구 없음');

      // 문법 세트와 해설을 제외한 본문(순서·삽입·무관)에 변형 표지가 있으면 오염.
      final set2 = RegExp(r'SET\s+2').firstMatch(xml);
      final answersAt = xml.indexOf('정답');
      if (set2 != null && answersAt > set2.start) {
        final mid = xml.substring(set2.start, answersAt);
        expect(
          mid.contains(marker),
          isFalse,
          reason: '$id: 문법 이후 세트 본문에 변형 표지가 섞였습니다.\n$mid',
        );
      }

      final answers = RegExp(r'SET\s+\d+\s+[^:]+:\s+([^\n<]+)').allMatches(xml).toList();
      expect(answers, isNotEmpty, reason: '$id 정답란 없음');
      for (final m in answers) {
        final body = m.group(1)!.trim();
        expect(body, isNotEmpty, reason: '$id 빈 정답: ${m.group(0)}');
      }

      final insertMaps = InsertionQuizUtils.generateCompositeMaps(sentences, maxCount: 4);
      for (final q in insertMaps) {
        final ci = (q['correctIndex'] as num?)?.toInt();
        expect(ci, isNotNull);
        expect(ci! >= 0 && ci <= 4, isTrue, reason: '$id 삽입 정답 범위');
        insertionPositions.add(ci);
      }
      final reorderMaps = ReorderQuizUtils.generateCompositeMaps(sentences);
      for (final q in reorderMaps) {
        final ci = (q['correctIndex'] as num?)?.toInt();
        expect(ci, isNotNull);
        expect(ci! >= 0 && ci <= 4, isTrue);
      }

      report.writeln('${raw['grade']} $id sentences=${sentences.length} '
          'docx=${file.path} insertN=${insertMaps.length} reorderN=${reorderMaps.length}');
    }

    // 세 지문을 합쳐 삽입 정답이 한 칸에만 몰리지 않는지 확인
    if (insertionPositions.length >= 3) {
      expect(insertionPositions.toSet().length, greaterThan(1),
          reason: '삽입 정답 위치가 한곳만: $insertionPositions');
    }

    File('${outDir.path}/local_export_report.txt')
        .writeAsStringSync(report.toString(), encoding: utf8);
  });
}

String _docxText(File file) {
  final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
  final bytes = archive.findFile('word/document.xml')!.content as List<int>;
  final xml = utf8.decode(bytes);
  // 태그 제거해 본문만
  return xml.replaceAll(RegExp(r'<[^>]+>'), ' ').replaceAll(RegExp(r'\s+'), ' ');
}
