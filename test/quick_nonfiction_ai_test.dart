import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart' show ByteData;
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_docx_builder.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_pdf_builder.dart';
import 'package:morpheusmath/features/korean/domain/quick_nonfiction_ai_postprocess.dart';
import 'package:morpheusmath/features/korean/domain/quick_nonfiction_ai_prompts.dart';
import 'package:morpheusmath/features/korean/services/quick_nonfiction_ai_generator.dart';
import 'package:morpheusmath/features/worksheet_export/src/pdf/pdf_text.dart';
import 'package:pdf/pdf.dart';

const _passage = '''빛은 파동의 성질과 입자의 성질을 함께 가진다. 이를 빛의 이중성이라고 한다.
19세기에는 간섭과 회절 실험이 빛을 파동으로 설명했다. 그러나 광전 효과는 파동 이론으로 설명되지 않았다.
아인슈타인은 빛이 에너지 덩어리, 곧 광자로 이루어져 있다고 보았다. 이로써 입자 이론이 힘을 얻었다.
결국 빛은 상황에 따라 다른 모습을 드러내는 존재로 받아들여진다.''';

String _mc(String section, int answer) => jsonEncode({
      'section': section,
      'kind': 'mc',
      'stem': '윗글의 내용과 일치하는 것은?',
      'passage': '',
      'options': ['보기 A', '보기 B', '보기 C', '보기 D', '보기 E'],
      'answer': '$answer',
      'explanation': '2문단에 근거가 있다.',
    });

String _other(String section, String kind, String answer) => jsonEncode({
      'section': section,
      'kind': kind,
      'stem': '$section 문항',
      'passage': '',
      'options': <String>[],
      'answer': answer,
      'explanation': '설명',
    });

String _fake(QuickAiPartSpec spec) {
  if (spec.isReading) {
    return '```json\n${jsonEncode({
      'paragraphs': [
        for (var i = spec.sentenceStart; i < spec.sentenceEnd; i++)
          {
            'no': i + 1,
            'role': '개념 정의',
            'keySentence': '핵심 문장 ${i + 1}',
            'keywords': '빛, 파동',
            'summary': '요약 ${i + 1}',
            'tip': '팁 ${i + 1}',
          },
      ],
    })}\n```';
  }
  switch (spec.key) {
    case 'vocab':
      return jsonEncode({
        'topic': '빛의 이중성',
        'gist': '빛은 파동이면서 입자이다.',
        'title': '빛의 두 얼굴',
        'flow': [
          {'stage': '처음', 'content': '1문단 화제'},
          {'stage': '중간', 'content': '2~3문단'},
          {'stage': '끝', 'content': '4문단'},
        ],
        'vocab': [
          for (var i = 0; i < 12; i++)
            {
              'word': '어휘$i',
              'pron': '한자$i',
              'pos': '명사',
              'meaning': '뜻$i',
              'tip': '팁',
              'example': '예문',
              'synonyms': '유의$i',
              'antonyms': '',
            },
        ],
        'readingPoints': ['2문단 그러나 뒤가 핵심', '3문단 광자의 의미'],
      });
    case 'questions':
      if (spec.label.contains('기초')) {
        return jsonEncode({
          'questions': [
            for (var i = 0; i < 3; i++) jsonDecode(_other('Step 1 어휘 확인', 'short', '답')),
            for (var i = 0; i < 3; i++) jsonDecode(_other('Step 2 O/X 내용 확인', 'ox', 'x')),
            for (var i = 0; i < 5; i++) jsonDecode(_mc('Step 4 기본 객관식', 1)),
          ],
        });
      }
      return jsonEncode({
        'questions': [
          for (var i = 0; i < 6; i++) jsonDecode(_mc('실전 변형 객관식', 1)),
          jsonDecode(_other('기본 서술형', 'writing', '모범 답')),
          jsonDecode(_other('기본 서술형', 'writing', '모범 답')),
        ],
      });
    default:
      return jsonEncode({
        'lexicon': [
          {'word': '이중성', 'synonyms': '양면성', 'antonyms': '단일성', 'paraphrase': '이중성 → 두 얼굴'},
        ],
        'traps': [
          {'point': '2문단 그러나', 'trap': '앞 내용을 뒤집는다고 착각', 'tip': '접속어 앞뒤 비교'},
        ],
        'questions': [
          for (var i = 0; i < 6; i++) jsonDecode(_mc('킬러 독해', 1)),
          jsonDecode(_other('고난도 서술형', 'writing', '답')),
        ],
      });
  }
}

ByteData _font(String name) {
  final bytes = File('assets/fonts/worksheet/$name').readAsBytesSync();
  return ByteData.sublistView(Uint8List.fromList(bytes));
}

Future<QuickAiResult> _make(QuickAiLevel level) async {
  final gen = QuickNonfictionAiGenerator(
    complete: (spec, prompt) async => _fake(spec),
    random: Random(7),
  );
  return gen.generate(
    level: level,
    title: '빛의 이중성',
    paragraphs: QuickNonfictionPassage.paragraphs(_passage),
  );
}

QuickAiResult _english(QuickAiLevel level, QuickAiOutputType type) {
  final r = QuickAiResult(
    type: type,
    level: level,
    title: 'Festivals',
    sentences: [
      for (var i = 1; i <= 6; i++) QaSentence(no: i, en: 'Sentence $i.', chunked: 'Sentence / $i.', direct: '문장 / $i', ko: '문장 $i', tip: '팁'),
    ],
  )
    ..topic = '축제'
    ..gist = '축제는 사람들을 모은다.'
    ..suggestedTitle = 'Festivals'
    ..grammarPoints.add('3번 관계대명사');
  r.flow.add(const MapEntry('도입', '1번'));
  r.vocab.addAll([
    for (var i = 0; i < 12; i++) QaVocab(word: 'word$i', pron: '워드', pos: '명사', meaning: '뜻$i', tip: '팁', example: 'ex', synonyms: 'syn'),
  ]);
  if (type == QuickAiOutputType.problemSet) {
    r.questions.addAll([
      for (var i = 0; i < 9; i++)
        QaQuestion(
          section: '실전 변형 객관식',
          kind: 'mc',
          stem: '다음 글의 내용과 일치하는 것은?',
          passage: i == 2 ? 'People ①[celebrate] the <u>spring</u>. [A / B]' : '',
          options: ['보기 A', '보기 B', '보기 C', '보기 D', '보기 E'],
          answerIndex: i % 5,
          explanation: '근거',
        )..number = i + 1,
      QaQuestion(section: '기본 서술형', kind: 'writing', stem: '조건 영작', answer: 'ans', explanation: '해설')..number = 10,
    ]);
    if (level == QuickAiLevel.high) {
      r.lexicon.add(QaLexicon(word: 'w', synonyms: 's', antonyms: 'a', paraphrase: 'p'));
      r.traps.add(QaTrap(point: 'p', trap: 't', tip: 'tip'));
      r.advancedQuestions.add(
        QaQuestion(section: '킬러', kind: 'mc', stem: '심화', options: ['a', 'b', 'c', 'd', 'e'], answerIndex: 2, explanation: '해설', advanced: true)..number = 11,
      );
    }
  } else {
    for (var s = 1; s <= 7; s++) {
      r.workbookSteps.add(QaWorkbookStep(
        step: s,
        title: 'STEP $s',
        instruction: '안내 $s',
        items: s == 1
            ? []
            : [
                for (var i = 1; i <= 3; i++)
                  QaWorkbookItem(prompt: 'item $s-$i', sub: '힌트', chunks: s == 6 ? ['a', 'b', 'c'] : [], answer: '답', explanation: '해설')..number = i,
              ],
      ));
    }
  }
  return r;
}

void main() {
  group('비문학 지문 나누기', () {
    test('줄바꿈이 있으면 문단으로, 없으면 문장 3개씩 묶는다', () {
      expect(QuickNonfictionPassage.paragraphs(_passage), hasLength(4));
      final one = QuickNonfictionPassage.paragraphs(_passage.replaceAll('\n', ' '));
      expect(one.length, greaterThanOrEqualTo(2));
      expect(QuickNonfictionPassage.sentences(_passage), hasLength(7));
    });
  });

  group('빠른 비문학 분석 파이프라인(영어와 같은 코드 재사용)', () {
    test('파트 구성: 문단 분석 + 어휘 + 문제, 상만 심화', () {
      final paras = QuickNonfictionPassage.paragraphs(_passage);
      for (final l in QuickAiLevel.values) {
        final keys = QuickNonfictionAiPrompts.parts(level: l, title: 't', paragraphs: paras).map((s) => s.key).toList();
        expect(keys, containsAll(['reading', 'vocab', 'questions']));
        expect(keys.contains('advanced'), l == QuickAiLevel.high);
      }
    });

    test('7문단 이상이면 문단 분석을 6문단씩 나눠 병렬 요청한다', () {
      final paras = [for (var i = 1; i <= 8; i++) '문단 $i 내용이다.'];
      final specs = QuickNonfictionAiPrompts.parts(level: QuickAiLevel.mid, title: 't', paragraphs: paras);
      expect(specs.where((s) => s.isReading), hasLength(2));
    });

    for (final level in QuickAiLevel.values) {
      test('${level.labelKo}: 조립 결과가 비문학 문구·번호·정답 분포를 갖는다', () async {
        final r = await _make(level);
        expect(r.subject, QuickAiSubject.nonfiction);
        expect(r.sentences, hasLength(4));
        expect(r.sentences.first.chunked, startsWith('[개념 정의]'));
        expect(r.sentences.first.ko, '요약 1');
        expect(r.topic, '빛의 이중성');
        expect(r.grammarPoints, hasLength(2));
        expect(r.allQuestions.map((q) => q.number), [for (var i = 1; i <= r.allQuestions.length; i++) i]);
        expect(r.hasAdvanced, level == QuickAiLevel.high);
        // 정답 번호가 ① 하나로 몰리지 않는다.
        final mc = r.allQuestions.where((q) => q.isMc).map((q) => q.answerIndex).toSet();
        expect(mc.length, greaterThan(1));
      });
    }

    test('Word: 같은 구성 + 비문학 안내 경로 + 비문학 머리글', () async {
      final r = await _make(QuickAiLevel.mid);
      final bytes = QuickEnglishAiDocxBuilder.build(r);
      final xml = utf8.decode(ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content as List<int>);
      expect(xml, contains('Part 1. 핵심 정리 &amp; 어휘'));
      expect(xml, contains('문단별 핵심 문장'));
      expect(xml, contains(MorpheClosingNotice.brandLine));
      expect(xml, contains('모페스쿨 앱에서 만든 학습지예요'));
      expect(xml, contains('이 자료 다시 보기: 1층 로비 → 국어학습실 → 비문학 분석실 → 빠른 비문학 분석'));
      expect(QuickEnglishAiDocxBuilder.fileNameFor(r), contains('빠른비문학'));
      expect(QuickAiPdfBuilder.fileNameFor(r), endsWith('.pdf'));
    });

    test('영어 Word 문구는 그대로(영어 안내 경로)', () {
      final r = _english(QuickAiLevel.mid, QuickAiOutputType.problemSet);
      final xml = utf8.decode(ZipDecoder().decodeBytes(QuickEnglishAiDocxBuilder.build(r)).findFile('word/document.xml')!.content as List<int>);
      expect(xml, contains('Part 1. 핵심 정리 &amp; 단어장'));
      expect(xml, contains('영어문제 제작소 → 빠른 AI 분석소'));
      expect(QuickEnglishAiDocxBuilder.fileNameFor(r), contains('빠른AI'));
    });
  });

  group('PDF (한글 글꼴 포함)', () {
    final regular = _font('GothicA1-Regular.ttf');
    final bold = _font('GothicA1-Bold.ttf');

    test('글꼴에 ①~⑤ · ■ · ▶ 가 있어 네모로 깨지지 않는다', () {
      final doc = PdfDocument();
      final fonts = PdfFontPair(PdfTtfFont(doc, regular), PdfTtfFont(doc, bold));
      const s = '■ ▶ ①②③④⑤ 문단 요약';
      expect(fonts.safe(s), s);
    });

    void expectPdf(Uint8List b) {
      expect(String.fromCharCodes(b.take(5)), '%PDF-');
      expect(b.length, greaterThan(20000)); // 글꼴이 파일 안에 들어 있다
      expect(String.fromCharCodes(b.skip(b.length - 8)), contains('%%EOF'));
    }

    for (final level in QuickAiLevel.values) {
      test('비문학 ${level.labelKo} PDF가 만들어진다', () async {
        final r = await _make(level);
        expectPdf(await QuickAiPdfBuilder.build(r, regularFont: regular, boldFont: bold));
      });
      test('영어 문제세트 ${level.labelKo} PDF가 만들어진다', () async {
        final r = _english(level, QuickAiOutputType.problemSet);
        expectPdf(await QuickAiPdfBuilder.build(r, regularFont: regular, boldFont: bold));
      });
    }

    test('영어 워크북 PDF가 만들어진다', () async {
      final r = _english(QuickAiLevel.mid, QuickAiOutputType.workbook);
      expectPdf(await QuickAiPdfBuilder.build(r, regularFont: regular, boldFont: bold));
    });

    test('문항이 많아도 쪽이 넘어가며 만들어진다', () async {
      final r = _english(QuickAiLevel.high, QuickAiOutputType.problemSet);
      for (var i = 0; i < 40; i++) {
        r.questions.add(QaQuestion(section: '실전 변형 객관식', kind: 'mc', stem: '긴 발문 ' * 12, options: ['보기 ' * 8, 'b', 'c', 'd', 'e'], answerIndex: 1, explanation: '해설 ' * 30)..number = 20 + i);
      }
      expectPdf(await QuickAiPdfBuilder.build(r, regularFont: regular, boldFont: bold));
    });
  });
}
