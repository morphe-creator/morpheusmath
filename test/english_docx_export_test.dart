import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/services/english_analysis_docx_exporter.dart';
import 'package:morpheusmath/features/english/services/english_docx_builder.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/english/services/english_problem_set_exporter.dart';


String _docXml(File file) {
  final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
  return utf8.decode(archive.findFile('word/document.xml')!.content as List<int>);
}

String _partXml(File file, String name) {
  final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
  return utf8.decode(archive.findFile(name)!.content as List<int>);
}

EnglishPassage _samplePassage() => EnglishPassage(
      id: 'exam-sample',
      title: 'Cats and Dogs',
      text:
          'Hello world. This is a test. Cats sleep often at night. Dogs run fast in parks. Birds fly high above trees. Fish swim deep under water.',
      koreanTranslations: const ['안녕 세계.', '이것은 시험이다.'],
    );

Map<String, dynamic> _sampleBanks() => <String, dynamic>{
      'title_ko': {
        'good': [
          {'title': '좋은 제목', 'reason': '주제'},
        ],
        'bad': [
          {'title': '나쁜 제목1'},
        ],
      },
      'grammar': {
        'pool': [
          {
            'sentenceIndex': 2,
            'wrongSentence': 'Cats sleeps often at night.',
            'errorPhrase': 'sleeps',
            'correctPhrase': 'sleep',
            'explanation': '주어가 복수이므로 sleep이 맞다.',
          },
        ],
        'questions': [
          {
            'question': 'Find the error',
            'displayPassage': '① Cats sleeps often at night.',
            'correctIndex': 0,
            'options': ['①', '②', '③', '④', '⑤'],
            'explanation': '주어가 복수이므로 sleep이 맞다.',
          },
        ],
      },
    };

void main() {
  final tmp = Directory.systemTemp;
  test('EnglishDocxBuilder escapes XML special characters', () {
    expect(EnglishDocxBuilder.escape('a < b & c > "d"'), contains('&lt;'));
    expect(EnglishDocxBuilder.escape('a < b & c > "d"'), contains('&amp;'));
    expect(EnglishDocxBuilder.escape('a < b & c > "d"'), contains('&gt;'));
  });

  test('availableProblemSets filters empty / analysis banks', () {
    final banks = <String, dynamic>{
      'analysis': {
        'passageSummary': {'overallSummary': '요약'},
      },
      'grammar': {
        'pool': [
          {
            'sentenceIndex': 0,
            'wrongSentence': 'Hello worlds.',
            'errorPhrase': 'worlds',
            'correctPhrase': 'world',
          },
        ],
        'questions': [
          {
            'question': 'Find the error',
            'displayPassage': '① Hello worlds.',
            'correctIndex': 0,
            'options': ['①', '②', '③', '④', '⑤'],
          },
        ],
      },
      'title': {
        'good': [
          {'title': 'Good Title'},
        ],
        'bad': [
          {'title': 'Bad 1'},
          {'title': 'Bad 2'},
          {'title': 'Bad 3'},
        ],
      },
      'empty_list': <dynamic>[],
    };

    final available = EnglishProblemSetExporter.availableProblemSets(
      banks,
      sentences: const ['Hello world.'],
    );
    expect(available.containsKey('analysis'), isFalse);
    expect(available.containsKey('grammar'), isTrue);
    expect(available.containsKey('title'), isTrue);
    expect(available.containsKey('empty_list'), isFalse);
  });

  test('exportSelected writes TF + set layout docx', () async {
    final passage = EnglishPassage(
      id: 't1',
      title: 'Sample Passage',
      text:
          'Hello world. This is a test. Cats sleep often at night. Dogs run fast in parks. Birds fly high above trees. Fish swim deep under water.',
      koreanTranslations: const ['안녕 세계.', '이것은 시험이다.'],
    );

    final banks = <String, dynamic>{
      'title_ko': {
        'good': [
          {'title': '좋은 제목', 'reason': '주제'},
        ],
        'bad': [
          {'title': '나쁜 제목1'},
          {'title': '나쁜 제목2'},
        ],
      },
      'content_ko': {
        'correct': [
          {'text': '세계는 인사한다.', 'explanation': '일치'},
        ],
        'incorrect': [
          {'text': '고양이가 달린다.', 'explanation': '불일치'},
        ],
      },
      'grammar': {
        'pool': [
          {
            'sentenceIndex': 2,
            'wrongSentence': 'Cats sleeps often at night.',
            'errorPhrase': 'sleeps',
            'correctPhrase': 'sleep',
            'explanation': '주어 Cats는 복수이므로 sleep이 맞습니다.',
          },
        ],
        'questions': [
          {
            'question': '다음 글의 밑줄 친 부분 중, 문법상 옳지 않은 것은?',
            'displayPassage':
                '①Hello world.\n②This is a test.\n③Cats sleeps often at night.\n④Dogs run fast in parks.\n⑤Birds fly high above trees.',
            'passageSpans': [
              {'t': 'Hello world.', 'u': false, 'm': '①'},
              {'t': '\n', 'u': false},
              {'t': 'This is a test.', 'u': false, 'm': '②'},
              {'t': '\n', 'u': false},
              {'t': 'Cats ', 'u': false},
              {'t': 'sleeps', 'u': true, 'm': '③'},
              {'t': ' often at night.', 'u': false},
              {'t': '\n', 'u': false},
              {'t': 'Dogs run fast in parks.', 'u': false, 'm': '④'},
              {'t': '\n', 'u': false},
              {'t': 'Birds fly high above trees.', 'u': false, 'm': '⑤'},
            ],
            'correctIndex': 2,
            'options': ['①', '②', '③', '④', '⑤'],
            'errorPhrase': 'sleeps',
            'correctPhrase': 'sleep',
            'explanation': '주어 Cats는 복수이므로 sleep이 맞습니다.',
          },
        ],
      },
    };

    final file = await EnglishProblemSetExporter.exportSelected(
      passage: passage,
      selectedKeys: const [
        'title_ko',
        'content_ko',
        'grammar',
        'reorder',
        'insertion',
        'word_arrangement',
        'irrelevant_sentence',
      ],
      banks: banks,
      includeAnswers: true,
      directory: tmp,
    );

    expect(await file.exists(), isTrue);
    expect(await file.length(), greaterThan(1500));
    expect(file.path.endsWith('.docx'), isTrue);

    // OOXML 본문에 밑줄(<w:u>)과 해설 섹션이 포함되는지 확인
    final bytes = await file.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    final docXml = utf8.decode(
      archive.findFile('word/document.xml')!.content as List<int>,
    );
    expect(docXml, contains('<w:u w:val="single"/>'));
    expect(docXml, contains('해설'));
    expect(docXml, contains('sleeps'));
    expect(docXml, contains('복수'));
  });

  test('exportSelected twoColumnExam emits sectPr cols', () async {
    final passage = EnglishPassage(
      id: 't2',
      title: 'Two Column Sample',
      text:
          'Hello world. This is a test. Cats sleep often at night. Dogs run fast in parks. Birds fly high above trees. Fish swim deep under water.',
      koreanTranslations: const ['안녕 세계.', '이것은 시험이다.'],
    );

    final banks = <String, dynamic>{
      'title_ko': {
        'good': [
          {'title': '좋은 제목', 'reason': '주제'},
        ],
        'bad': [
          {'title': '나쁜 제목1'},
        ],
      },
    };

    final file = await EnglishProblemSetExporter.exportSelected(
      passage: passage,
      selectedKeys: const ['title_ko'],
      banks: banks,
      includeAnswers: true,
      layout: LayoutMode.twoColumnExam,
      directory: tmp,
    );

    expect(await file.exists(), isTrue);
    final bytes = await file.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    final docXml = utf8.decode(
      archive.findFile('word/document.xml')!.content as List<int>,
    );
    expect(docXml, contains('<w:cols w:num="2"'));
    expect(docXml, contains('w:val="continuous"'));
    expect(docXml, isNot(contains('<w:cols w:num="2" w:space="720"')));
  });

  test('writePassageSpans emits underline runs', () async {
    final doc = EnglishDocxBuilder(title: 'underline_test');
    doc.writePassageSpans([
      {'t': 'She ', 'u': false},
      {'t': 'go', 'u': true, 'm': '①'},
      {'t': ' home.', 'u': false},
    ]);
    final file = await doc.save(
      fileName: 'underline_span_test.docx',
      directory: tmp,
    );
    final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
    final xml = utf8.decode(
      archive.findFile('word/document.xml')!.content as List<int>,
    );
    expect(xml, contains('<w:u w:val="single"/>'));
    expect(xml, contains('go'));
    expect(xml, contains('①'));
  });

  test('local types appear when passage is long enough', () {
    final sents = [
      'One two three four five six.',
      'Alpha beta gamma delta epsilon zeta.',
      'The quick brown fox jumps over.',
      'Lazy dogs sleep under the warm sun.',
      'Birds fly high above the green trees.',
      'Fish swim deep under cold blue water.',
    ];
    final available = EnglishProblemSetExporter.availableProblemSets(
      {},
      sentences: sents,
    );
    expect(available.containsKey('reorder'), isTrue);
    expect(available.containsKey('insertion'), isTrue);
    expect(available.containsKey('word_arrangement'), isTrue);
    expect(available.containsKey('irrelevant_sentence'), isTrue);
    expect(EnglishProblemSetExporter.formatHint('reorder'), contains('순서'));
  });

  test('analysis exporter writes ordered study guide', () async {
    final passage = EnglishPassage(
      id: 't2',
      title: 'Concept Guide',
      text: 'Cats sleep often.',
      koreanTranslations: const ['고양이는 자주 잔다.'],
    );

    final file = await EnglishAnalysisDocxExporter.export(
      passage: passage,
      sentences: const ['Cats sleep often.'],
      koreanTranslations: const ['고양이는 자주 잔다.'],
      analyses: {
        0: {
          'vocab': [
            {
              'word': 'sleep',
              'meaning': '자다',
              'synonyms': [
                {'word': 'rest', 'meaning': '쉬다'},
              ],
            },
          ],
          'grammar': [
            {
              'pattern': '현재 시제',
              'analysis': '일반적 사실',
            },
          ],
          'directReading': [
            {'chunk': 'Cats', 'translation': '고양이들은'},
            {'chunk': 'sleep often', 'translation': '자주 잔다'},
          ],
        },
      },
      passageSummary: {
        'overallSummary': '고양이의 습성에 대한 짧은 문장.',
        'keyGrammar': [
          {'pattern': '현재시제', 'description': '습관·사실'},
        ],
        'sentenceSummaries': [
          {'index': 1, 'summary': '고양이는 자주 잔다.'},
        ],
      },
      directory: tmp,
    );

    expect(await file.exists(), isTrue);
    expect(await file.length(), greaterThan(500));
    expect(file.path.contains('개념학습'), isTrue);
  });


  test('two-column exam has cover, continuous numbers, circled choices, notice', () async {
    expect(EnglishProblemSetExporter.firstExamItemNumber, 1);
    final file = await EnglishProblemSetExporter.exportSelected(
      passage: _samplePassage(),
      selectedKeys: const ['title_ko', 'grammar'],
      banks: _sampleBanks(),
      includeAnswers: true,
      layout: LayoutMode.twoColumnExam,
      directory: tmp,
      fileName: 'exam_layout_check.docx',
    );
    final docXml = _docXml(file);
    expect(docXml, contains('학년도 모페스쿨 실전 모의평가'));
    expect(docXml, contains('영어 영역'));
    expect(docXml, contains('반'));
    expect(docXml, contains('①'));
    expect(docXml, contains('정답 및 해설'));
    expect(docXml, contains(MorpheClosingNotice.brandLine));
    expect(docXml, contains('이 자료 다시 보기:'));
    expect(docXml, contains('영어문제 제작소'));
    expect(docXml, contains('>1. '));
    expect(docXml, isNot(contains(RegExp(r'\[\d+점\]'))));
    expect(docXml, contains('<w:cols w:num="2"'));
    expect(docXml, contains('<w:cols w:num="1"/>'));
    expect(docXml, contains('w:val="nextPage"'));
    expect(docXml, contains('<w:cantSplit/>'));
    final header = _partXml(file, 'word/header1.xml');
    expect(header, contains('모페스쿨 영어 실전 문제지'));
    expect(header, contains('영어 영역'));
    final footer = _partXml(file, 'word/footer1.xml');
    expect(footer, contains('PAGE'));
    expect(footer, contains(MorpheClosingNotice.shortFooter));
  });

  test('single-column export still uses practice layout and notice', () async {
    final file = await EnglishProblemSetExporter.exportSelected(
      passage: _samplePassage(),
      selectedKeys: const ['title_ko'],
      banks: _sampleBanks(),
      includeAnswers: true,
      layout: LayoutMode.singleColumn,
      directory: tmp,
      fileName: 'practice_layout_check.docx',
    );
    final docXml = _docXml(file);
    expect(docXml, contains('영어 문제지'));
    expect(docXml, isNot(contains('실전 모의평가')));
    expect(docXml, contains(MorpheClosingNotice.brandLine));
    expect(docXml, contains('정답'));
  });

  test('exportMulti exam sheet writes to a given directory', () async {
    final file = await EnglishProblemSetExporter.exportMulti(
      configs: [
        PassageTestConfig(
          passage: _samplePassage(),
          problemSets: {
            'grammar': [
              {
                'question': 'Find the error',
                'options': ['is', 'are', 'was', 'be', 'been'],
                'correctIndex': 1,
                'explanation': '복수 주어',
              },
            ],
          },
        ),
      ],
      layout: LayoutMode.twoColumnExam,
      directory: tmp,
      fileName: 'multi_exam_check.docx',
    );
    final docXml = _docXml(file);
    expect(docXml, contains('실전 모의평가'));
    expect(docXml, contains('①'));
    expect(docXml, contains('정답 및 해설'));
    expect(docXml, contains('Word 시험지 생성'));
  });

  test('analysis export ends with concept-path notice', () async {
    final file = await EnglishAnalysisDocxExporter.export(
      passage: _samplePassage(),
      directory: tmp,
      fileName: 'concept_notice_check.docx',
    );
    final docXml = _docXml(file);
    expect(docXml, contains('Word 개념정리'));
    expect(docXml, contains(MorpheClosingNotice.brandLine));
  });

  test('marker-only options are detected and written on one line', () async {
    expect(EnglishDocxBuilder.isMarkerOnlyOption('①'), isTrue);
    expect(EnglishDocxBuilder.isMarkerOnlyOption('A.'), isTrue);
    expect(EnglishDocxBuilder.isMarkerOnlyOption('C)'), isTrue);
    expect(EnglishDocxBuilder.isMarkerOnlyOption('3.'), isTrue);
    expect(EnglishDocxBuilder.isMarkerOnlyOption('①  parks'), isFalse);
    expect(EnglishDocxBuilder.isMarkerOnlyOption('B. are'), isFalse);
    expect(
      EnglishDocxBuilder.areMarkerOnlyOptions(const ['①', '②', '③', '④', '⑤']),
      isTrue,
    );
    expect(
      EnglishDocxBuilder.areMarkerOnlyOptions(const ['A.', 'B.', 'C.', 'D.', 'E.']),
      isTrue,
    );
    expect(
      EnglishDocxBuilder.areMarkerOnlyOptions(const ['is', 'are', 'was', 'be', 'been']),
      isFalse,
    );

    final doc = EnglishDocxBuilder(title: 'choices');
    doc.writeChoices(const ['①', '②', '③', '④', '⑤']);
    doc.writeChoices(const ['A. is', 'B. are', 'C. was', 'D. be', 'E. been']);
    doc.writeChoices(const ['1.', '2. extra']);
    final file = await doc.save(fileName: 'choice_markers.docx', directory: tmp);
    final xml = _docXml(file);
    expect(xml, contains('①  ②  ③  ④  ⑤'));
    expect(xml, contains('①  is'));
    expect(xml, contains('②  are'));
    expect(xml, contains('①'));
    expect(xml, contains('②  extra'));
    // 번호만 있는 목록을 빈 본문 줄로 반복하지 않는다.
    expect('①  </w:t>'.allMatches(xml).length, 0);
    expect('②  </w:t>'.allMatches(xml).length, 0);
  });

  test('exam grammar item keeps marker choices on one line', () async {
    final file = await EnglishProblemSetExporter.exportSelected(
      passage: _samplePassage(),
      selectedKeys: const ['grammar'],
      banks: _sampleBanks(),
      includeAnswers: true,
      layout: LayoutMode.twoColumnExam,
      directory: tmp,
      fileName: 'exam_marker_choices_check.docx',
    );
    final xml = _docXml(file);
    expect(xml, contains('①  ②  ③  ④  ⑤'));
    expect('①  </w:t>'.allMatches(xml).length, 0);
  });

  test('writes render samples under m3tmp', () async {
    final dir = Directory('C:\\Users\\janghwi\\m3tmp\\word_exam_samples');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    await EnglishProblemSetExporter.exportSelected(
      passage: _samplePassage(),
      selectedKeys: const ['title_ko', 'grammar'],
      banks: _sampleBanks(),
      includeAnswers: true,
      layout: LayoutMode.twoColumnExam,
      directory: dir,
      fileName: 'english_exam_two_column.docx',
    );
    await EnglishProblemSetExporter.exportSelected(
      passage: _samplePassage(),
      selectedKeys: const ['title_ko', 'grammar'],
      banks: _sampleBanks(),
      includeAnswers: true,
      layout: LayoutMode.singleColumn,
      directory: dir,
      fileName: 'english_practice_one_column.docx',
    );
    await EnglishProblemSetExporter.exportMulti(
      configs: [
        PassageTestConfig(
          passage: _samplePassage(),
          problemSets: {
            'grammar': [
              {
                'question': 'Find the error',
                'displayPassage': 'Cats sleeps often at night.',
                'options': ['is', 'are', 'was', 'be', 'been'],
                'correctIndex': 1,
                'explanation': '복수 주어',
              },
            ],
          },
        ),
      ],
      layout: LayoutMode.twoColumnExam,
      directory: dir,
      fileName: 'english_exam_multi.docx',
    );
    await EnglishAnalysisDocxExporter.export(
      passage: _samplePassage(),
      directory: dir,
      fileName: 'english_concept.docx',
    );
    await EnglishProblemSetExporter.exportSelected(
      passage: _samplePassage(),
      selectedKeys: const ['grammar'],
      banks: _sampleBanks(),
      includeAnswers: true,
      layout: LayoutMode.twoColumnExam,
      directory: dir,
      fileName: 'english_exam_marker_choices.docx',
    );
    for (final name in [
      'english_exam_two_column.docx',
      'english_practice_one_column.docx',
      'english_exam_multi.docx',
      'english_concept.docx',
      'english_exam_marker_choices.docx',
    ]) {
      expect(File('${dir.path}${Platform.pathSeparator}$name').existsSync(), isTrue);
    }
  });
}
