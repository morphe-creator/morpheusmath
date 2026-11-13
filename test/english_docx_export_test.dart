import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/services/english_analysis_docx_exporter.dart';
import 'package:morpheusmath/features/english/services/english_docx_builder.dart';
import 'package:morpheusmath/features/english/services/english_problem_set_exporter.dart';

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
}
