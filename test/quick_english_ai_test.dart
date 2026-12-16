import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_postprocess.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_docx_builder.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_generator.dart';

const _sentences = <String>[
  'Festivals bring people together in many countries.',
  'In Spain, people throw tomatoes at each other during La Tomatina.',
  'The Holi festival in India is famous for its bright colors.',
  'People celebrate the coming of spring by throwing colored powder.',
  'In Brazil, the Rio Carnival has amazing parades and samba music.',
  'Dancers wear colorful costumes that they have prepared for months.',
  'The Snow Festival in Japan shows huge sculptures made of snow and ice.',
  'Visitors can enjoy these festivals and learn about different cultures.',
  'What makes festivals special is the joy that people share.',
  'Many travelers plan their trips around these events every year.',
  'Festivals also help local businesses grow.',
  'They remind us that cultures are worth protecting.',
];

String _mc(String section, int answer, {bool markers = false, String explain = ''}) => jsonEncode({
      'section': section,
      'kind': 'mc',
      'stem': '다음 글의 내용과 일치하는 것은? [3점]',
      'passage': markers ? 'People ①[celebrate] the ②[coming] of spring ③[by] ④[throw] ⑤[colored] powder.' : '',
      'options': markers
          ? ['①', '②', '③', '④', '⑤']
          : ['① 보기 A', '② 보기 B', '③ 보기 C', '④ 보기 D', '⑤ 보기 E'],
      'answer': '$answer',
      'explanation': explain.isEmpty ? '정답은 ①번, ②는 틀림' : explain,
    });

String _q(String section, String kind, {String answer = 'answer'}) => jsonEncode({
      'section': section,
      'kind': kind,
      'stem': '$section 문항',
      'passage': kind == 'order' ? 'people / celebrate / spring' : '',
      'options': <String>[],
      'answer': answer,
      'explanation': '설명',
    });

String _fakeResponse(QuickAiPartSpec spec) {
  if (spec.isReading) {
    return '```json\n${jsonEncode({
      'sentences': [
        for (var i = spec.sentenceStart; i < spec.sentenceEnd; i++)
          {
            'no': i + 1,
            'chunked': _sentences[i].split(' ').join(' / '),
            'direct': '직독 ${i + 1} / 덩어리',
            'ko': '해석 ${i + 1}',
            'tip': '팁 ${i + 1}',
          },
      ],
    })}\n```';
  }
  switch (spec.key) {
    case 'vocab':
      return '설명입니다. ${jsonEncode({
        'topic': '세계의 축제',
        'gist': '축제는 사람들을 하나로 만든다.',
        'title': 'Festivals Around the World',
        'flow': [
          {'stage': '도입', 'content': '1번 문장'},
          {'stage': '전개', 'content': '2~8번'},
          {'stage': '결론', 'content': '9~12번'},
        ],
        'vocab': [
          for (var i = 0; i < 14; i++)
            {
              'word': 'word$i',
              'pron': '워드$i',
              'pos': '명사',
              'meaning': '뜻$i',
              'tip': '팁',
              'example': 'ex',
              'synonyms': 'syn$i',
              'antonyms': '',
            },
        ],
        'grammarPoints': ['9번 What 명사절', '6번 관계대명사 that'],
      })}';
    case 'questions':
      final low = spec.label.contains('4단계');
      final items = low
          ? [
              for (var i = 0; i < 7; i++) _q('Step 1 단어·숙어', 'short'),
              for (var i = 0; i < 3; i++) _q('Step 2 O/X·첫 글자 빈칸', 'ox', answer: 'x'),
              for (var i = 0; i < 3; i++) _q('Step 2 O/X·첫 글자 빈칸', 'short'),
              for (var i = 0; i < 3; i++) _q('Step 3 어순 배열', 'order'),
              for (var i = 0; i < 5; i++) _mc('Step 4 기본 객관식', 1),
            ]
          : [
              for (var i = 0; i < 5; i++) _mc('실전 변형 객관식', 1),
              _mc('실전 변형 객관식', 4, markers: true),
              _q('기본 서술형', 'writing'),
              _q('기본 서술형', 'writing'),
            ];
      return '{"questions":[${items.join(',')}]}';
    case 'advanced':
      return jsonEncode({
        'lexicon': [
          {'word': 'celebrate', 'synonyms': 'commemorate', 'antonyms': 'ignore', 'paraphrase': 'celebrate → mark'},
        ],
        'traps': [
          {'point': '9번 What 명사절', 'trap': 'that과 혼동', 'tip': '뒤 불완전'},
        ],
        'questions': [
          for (var i = 0; i < 6; i++) jsonDecode(_mc(i < 3 ? '패러프레이징 변형 지문' : '킬러 어법·어휘', 2)),
          jsonDecode(_q('고난도 서술형', 'writing')),
          jsonDecode(_q('고난도 서술형', 'writing')),
        ],
      });
    case 'wb_vocab':
      return jsonEncode({
        'vocab': [
          for (var i = 0; i < 12; i++) {'word': 'w$i', 'meaning': '뜻$i', 'synonyms': ''},
        ],
      });
    case 'wb_drill':
      return jsonEncode({
        'step3': [
          for (var i = 0; i < 6; i++) {'text': 'Festivals ________ people together. (${i + 1})', 'answer': 'bring'},
        ],
        'step4': [
          for (var i = 0; i < 6; i++) {'text': 'Festivals [bring / brings] people.', 'answer': 'bring', 'explanation': '복수'},
        ],
        'step5': [
          for (var i = 0; i < 6; i++) {'text': 'Festivals brings people.', 'answer': 'brings → bring', 'explanation': '수 일치'},
        ],
      });
    case 'wb_build':
      return jsonEncode({
        'step6': [
          for (var i = 0; i < 4; i++)
            {
              'ko': '축제는 사람들을 모은다.',
              'chunks': ['Festivals', 'bring people', 'together'],
              'answer': 'Festivals bring people together.',
              'condition': '',
            },
        ],
        'step7': [
          for (var i = 0; i < 3; i++) {'ko': '축제는 특별하다.', 'hint': 'special', 'answer': 'Festivals are special.'},
        ],
      });
  }
  return '{}';
}

/// 아주 작은 XML 잘 짜임 검사(태그 짝·엔티티).
void _expectWellFormed(String xml, String name) {
  final body = xml.replaceFirst(RegExp(r'^<\?xml[^?]*\?>'), '');
  final tag = RegExp(r'<(/?)([A-Za-z_][\w:.\-]*)((?:\s+[\w:.\-]+="[^"]*")*)\s*(/?)>');
  final stack = <String>[];
  var pos = 0;
  for (final m in tag.allMatches(body)) {
    final between = body.substring(pos, m.start);
    expect(between.contains('<'), isFalse, reason: '$name: 깨진 태그 근처 "$between"');
    expect(RegExp(r'&(?!amp;|lt;|gt;|quot;|apos;)').hasMatch(between), isFalse,
        reason: '$name: 이스케이프 안 된 &');
    pos = m.end;
    final closing = m.group(1) == '/';
    final selfClosing = m.group(4) == '/';
    final n = m.group(2)!;
    if (selfClosing) continue;
    if (closing) {
      expect(stack.isNotEmpty && stack.last == n, isTrue,
          reason: '$name: </$n> 짝 불일치 (열린 태그 ${stack.isEmpty ? '-' : stack.last})');
      stack.removeLast();
    } else {
      stack.add(n);
    }
  }
  expect(stack, isEmpty, reason: '$name: 닫히지 않은 태그 $stack');
}

Map<String, String> _unzip(List<int> bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);
  return {
    for (final f in archive.files)
      if (f.isFile) f.name: utf8.decode(f.content as List<int>),
  };
}

Future<QuickAiResult> _generate(QuickAiOutputType type, QuickAiLevel level) {
  final gen = QuickEnglishAiGenerator(
    complete: (spec, prompt) async => _fakeResponse(spec),
    random: Random(7),
  );
  return gen.generate(type: type, level: level, title: 'Festivals', sentences: _sentences);
}

void main() {
  group('프롬프트 분기 (유형 2 × 난이도 3)', () {
    List<QuickAiPartSpec> parts(QuickAiOutputType t, QuickAiLevel l) => QuickEnglishAiPrompts.parts(
          type: t,
          level: l,
          title: 'Festivals',
          sentences: _sentences,
        );

    test('문제세트 파트 구성: 상만 심화 파트가 있다', () {
      for (final l in QuickAiLevel.values) {
        final keys = parts(QuickAiOutputType.problemSet, l).map((p) => p.key).toList();
        expect(keys, containsAll(['reading_1', 'reading_2', 'vocab', 'questions']));
        expect(keys.contains('advanced'), l == QuickAiLevel.high);
      }
    });

    test('워크북 파트 구성: STEP 2 / 3~5 / 6~7', () {
      for (final l in QuickAiLevel.values) {
        final keys = parts(QuickAiOutputType.workbook, l).map((p) => p.key).toList();
        expect(keys, containsAll(['wb_vocab', 'wb_drill', 'wb_build']));
        expect(keys.contains('questions'), isFalse);
      }
    });

    test('12문장 지문은 구문 분석을 10문장 단위로 나눠 병렬 요청한다', () {
      final reading = parts(QuickAiOutputType.problemSet, QuickAiLevel.mid).where((p) => p.isReading).toList();
      expect(reading.map((p) => (p.sentenceStart, p.sentenceEnd)), [(0, 10), (10, 12)]);
      expect(reading.first.prompt, contains('1~10번 문장'));
      expect(reading.last.prompt, contains('11~12번 문장'));
    });

    test('문제세트 난이도별 프롬프트가 구체적으로 다르다', () {
      String q(QuickAiLevel l) =>
          parts(QuickAiOutputType.problemSet, l).firstWhere((p) => p.key == 'questions').prompt;
      String v(QuickAiLevel l) =>
          parts(QuickAiOutputType.problemSet, l).firstWhere((p) => p.key == 'vocab').prompt;
      expect(q(QuickAiLevel.low), allOf(contains('Step 1 단어·숙어'), contains('Step 4 기본 객관식'), contains('어순 배열')));
      expect(v(QuickAiLevel.low), allOf(contains('한글 발음'), contains('연상 팁')));
      expect(q(QuickAiLevel.mid), allOf(contains('실전 변형 객관식'), contains('기본 서술형'), contains('문장 삽입')));
      expect(v(QuickAiLevel.mid), allOf(contains('요지'), contains('흐름'), contains('유의어')));
      expect(q(QuickAiLevel.high), contains('매력적 오답'));
      final adv = parts(QuickAiOutputType.problemSet, QuickAiLevel.high).firstWhere((p) => p.key == 'advanced').prompt;
      expect(adv, allOf(contains('패러프레이징 변형 지문'), contains('킬러 어법·어휘'), contains('조건부 영작'), contains('문법 함정')));
      expect(q(QuickAiLevel.low), isNot(contains('매력적 오답')));
      for (final l in QuickAiLevel.values) {
        expect(q(l), contains('배점'));
        expect(q(l), contains('난이도: ${l.labelKo}'));
      }
    });

    test('워크북 난이도별 STEP 3·5·6 규칙이 다르다', () {
      String d(QuickAiLevel l) =>
          parts(QuickAiOutputType.workbook, l).firstWhere((p) => p.key == 'wb_drill').prompt;
      String b(QuickAiLevel l) =>
          parts(QuickAiOutputType.workbook, l).firstWhere((p) => p.key == 'wb_build').prompt;
      expect(d(QuickAiLevel.low), allOf(contains('첫 글자 힌트'), contains('O/X')));
      expect(d(QuickAiLevel.mid), allOf(contains('핵심 어휘·문법'), contains('오류를 정확히 1개')));
      expect(d(QuickAiLevel.high), allOf(contains('구문·절 단위'), contains('깊은 함정')));
      expect(b(QuickAiLevel.low), contains('3~4덩어리'));
      expect(b(QuickAiLevel.mid), contains('5~7덩어리'));
      expect(b(QuickAiLevel.high), allOf(contains('단어 단위'), contains('기본형')));
    });
  });

  group('JSON 파싱 · 자동 검수', () {
    const spec = QuickAiPartSpec(
      key: 'questions',
      label: 'q',
      group: QuickAiPartGroup.problems,
      prompt: 'p',
      requiredKeys: ['questions'],
    );

    test('코드블록·앞뒤 설명이 있어도 JSON을 회수한다', () {
      final parsed = QuickEnglishAiPostProcessor.parsePart(
        '네, 만들었습니다!\n```json\n{"questions":[{"stem":"a"}]}\n```\n끝',
        spec,
      );
      expect(parsed.ok, isTrue);
    });

    test('필수 키 누락 · 깨진 JSON · 감싸기', () {
      expect(QuickEnglishAiPostProcessor.parsePart('{"items":[]}', spec).problem, contains('questions'));
      expect(QuickEnglishAiPostProcessor.parsePart('{"questions": [', spec).ok, isFalse);
      expect(QuickEnglishAiPostProcessor.parsePart('{"data":{"questions":[{"stem":"a"}]}}', spec).ok, isTrue);
      expect(QuickEnglishAiPostProcessor.parsePart('[{"stem":"a"}]', spec).ok, isTrue);
    });

    test('정답 번호 해석과 배점 제거', () {
      final opts = ['a', 'b', 'c', 'd', 'e'];
      expect(QuickEnglishAiPostProcessor.parseAnswerIndex('③', opts), 2);
      expect(QuickEnglishAiPostProcessor.parseAnswerIndex(5, opts), 4);
      expect(QuickEnglishAiPostProcessor.parseAnswerIndex('(2)', opts), 1);
      expect(QuickEnglishAiPostProcessor.parseAnswerIndex('d', opts), 3);
      expect(QuickEnglishAiPostProcessor.stripScore('다음 중 옳은 것은? [3점]'), '다음 중 옳은 것은?');
      expect(QuickEnglishAiPostProcessor.stripScore('빈칸 (2점)'), '빈칸');
      expect(QuickEnglishAiPostProcessor.stripChoicePrefix('③ 보기'), '보기');
      expect(QuickEnglishAiPostProcessor.stripChoicePrefix('B. 보기'), '보기');
      expect(QuickEnglishAiPostProcessor.stripChoicePrefix('①'), '①');
    });

    test('정답이 모두 ①이어도 ①~⑤ 균등 배치 + 해설 번호 동기화', () {
      final qs = [
        for (var i = 0; i < 10; i++)
          QaQuestion(
            section: 's',
            kind: 'mc',
            stem: 'q$i',
            options: ['정답$i', 'b', 'c', 'd', 'e'],
            answerIndex: 0,
            answer: '①',
            explanation: '①이 정답이고 ②는 오답',
          ),
      ];
      QuickEnglishAiPostProcessor.balanceAnswers(qs, Random(3));
      final counts = List<int>.filled(5, 0);
      for (var i = 0; i < qs.length; i++) {
        final q = qs[i];
        counts[q.answerIndex]++;
        expect(q.options[q.answerIndex], '정답$i');
        expect(q.answerLabel, QaQuestion.markers[q.answerIndex]);
        expect(q.explanation, startsWith('${QaQuestion.markers[q.answerIndex]}이 정답'));
        expect(q.options.toSet().length, 5);
      }
      expect(counts, everyElement(2));
      for (var i = 2; i < qs.length; i++) {
        final same = qs[i].answerIndex == qs[i - 1].answerIndex && qs[i - 1].answerIndex == qs[i - 2].answerIndex;
        expect(same, isFalse, reason: '같은 번호 3연속 금지');
      }
    });

    test('번호만 있는 보기(밑줄 문항)는 옮기지 않는다', () {
      final fixed = QaQuestion(
        section: 's',
        kind: 'mc',
        stem: '어법',
        options: QaQuestion.markers.toList(),
        answerIndex: 3,
        answer: '④',
      );
      QuickEnglishAiPostProcessor.balanceAnswers([fixed], Random(1));
      expect(fixed.answerIndex, 3);
      expect(fixed.options, QaQuestion.markers);
    });

    test('어순 배열 덩어리는 원래 순서와 달라진다', () {
      final chunks = ['A', 'B', 'C'];
      for (var seed = 0; seed < 20; seed++) {
        final s = QuickEnglishAiPostProcessor.shuffleChunks(chunks, Random(seed));
        expect(s, isNot(equals(chunks)));
        expect(s.toSet(), chunks.toSet());
      }
    });
  });

  group('생성기 (병렬 호출 · 1회 재시도)', () {
    test('모든 파트를 동시에 보내고 실패 파트만 1번 다시 요청한다', () async {
      final calls = <String, int>{};
      var inFlight = 0;
      var maxInFlight = 0;
      final gen = QuickEnglishAiGenerator(
        random: Random(1),
        complete: (spec, prompt) async {
          calls[spec.key] = (calls[spec.key] ?? 0) + 1;
          inFlight++;
          maxInFlight = max(maxInFlight, inFlight);
          await Future<void>.delayed(const Duration(milliseconds: 20));
          inFlight--;
          if (spec.key == 'questions' && calls[spec.key] == 1) return '죄송합니다. JSON이 아닙니다.';
          if (spec.key == 'questions') expect(prompt, contains('[재요청]'));
          return _fakeResponse(spec);
        },
      );
      final statuses = <String>[];
      final r = await gen.generate(
        type: QuickAiOutputType.problemSet,
        level: QuickAiLevel.high,
        title: 'Festivals',
        sentences: _sentences,
        onPart: (s, st) => statuses.add('${s.key}:${st.name}'),
      );
      expect(maxInFlight, 5, reason: 'reading 2 + vocab + questions + advanced 동시');
      expect(calls['questions'], 2);
      expect(calls['vocab'], 1);
      expect(statuses, contains('questions:done'));
      expect(r.questions.length, 8);
      expect(r.advancedQuestions.length, 8);
      expect([for (final q in r.allQuestions) q.number], List.generate(16, (i) => i + 1));
      for (final q in r.allQuestions) {
        expect(q.stem.contains('점]'), isFalse);
      }
      expect(r.sentences.every((s) => s.direct.isNotEmpty), isTrue);
    });

    test('두 번 모두 실패하면 파트 이름을 담아 오류를 낸다', () async {
      final gen = QuickEnglishAiGenerator(
        complete: (spec, prompt) async {
          if (spec.key == 'wb_build') throw StateError('서버 AI 요청이 너무 많습니다.');
          return _fakeResponse(spec);
        },
      );
      await expectLater(
        gen.generate(
          type: QuickAiOutputType.workbook,
          level: QuickAiLevel.low,
          title: 't',
          sentences: _sentences,
        ),
        throwsA(isA<QuickAiGenerationException>()
            .having((e) => e.failedParts, 'failedParts', ['STEP 6~7 배열·통영작'])
            .having((e) => e.toString(), 'msg', contains('너무 많습니다'))),
      );
    });

    test('기본 객관식 정답이 한쪽으로 몰리지 않는다', () async {
      final r = await _generate(QuickAiOutputType.problemSet, QuickAiLevel.low);
      final mcs = r.questions.where((q) => q.isMc).toList();
      expect(mcs.length, 5);
      expect(mcs.map((q) => q.answerIndex).toSet().length, 5);
      expect(r.questions.where((q) => q.kind == 'ox').every((q) => q.answer == 'X'), isTrue);
    });
  });

  group('프리미엄 Word(.docx)', () {
    for (final type in QuickAiOutputType.values) {
      for (final level in QuickAiLevel.values) {
        test('${type.labelKo} · ${level.labelKo}: ZIP·XML 유효 + 필수 요소', () async {
          final r = await _generate(type, level);
          final bytes = QuickEnglishAiDocxBuilder.build(r);
          // 눈으로 확인할 때만: QUICK_AI_DOCX_OUT=폴더 를 주면 샘플 .docx를 남긴다.
          final out = Platform.environment['QUICK_AI_DOCX_OUT'];
          if (out != null && out.isNotEmpty) {
            File('$out${Platform.pathSeparator}${QuickEnglishAiDocxBuilder.fileNameFor(r)}')
                .writeAsBytesSync(bytes);
          }
          final files = _unzip(bytes);
          expect(
            files.keys,
            containsAll([
              '[Content_Types].xml',
              '_rels/.rels',
              'word/document.xml',
              'word/_rels/document.xml.rels',
              'word/styles.xml',
              'word/header1.xml',
              'word/footer1.xml',
            ]),
          );
          files.forEach(_expectWellFormed);
          final doc = files['word/document.xml']!;
          final plain = doc.replaceAll(RegExp(r'<[^>]+>'), '');
          expect(plain, allOf(contains('반'), contains('번호'), contains('이름')));
          expect(doc, contains('Malgun Gothic'));
          expect(doc, contains('<w:cantSplit/>'));
          expect(doc, contains('<w:keepNext/>'));
          expect(plain, contains('모페스쿨 앱에서 만든 학습지예요'));
          expect(plain, contains(QuickEnglishAiConfig.appPath));
          expect(plain.lastIndexOf('모페스쿨 앱에서 만든 학습지예요'), greaterThan(plain.length - 400),
              reason: '모페스쿨 안내는 문서 맨 끝');
          expect(plain, isNot(contains('점]')));
          expect(files['word/footer1.xml'], contains('PAGE'));
          if (type == QuickAiOutputType.problemSet) {
            expect(doc, contains('w:num="2"'));
            for (final m in QaQuestion.markers) {
              expect(plain, contains(m));
            }
            expect(plain, contains('빠른 정답표'));
            expect(plain, contains('끊어 읽기'));
            expect(plain.contains('심화 변형 문제지'), level == QuickAiLevel.high);
            if (level == QuickAiLevel.high) expect(doc, contains(QuickEnglishAiDocxBuilder.purple));
          } else {
            for (var s = 1; s <= 7; s++) {
              expect(plain, contains('STEP $s'));
            }
            expect(plain, allOf(contains('날짜'), contains('워크북 빠른 정답지')));
            expect(plain.contains('내용 일치 O/X'), level == QuickAiLevel.low);
            expect(plain.contains('오류 찾아 고치기'), level != QuickAiLevel.low);
          }
        });
      }
    }

    test('파일 이름에 유형·난이도가 들어가고 금지 문자가 없다', () async {
      final r = await _generate(QuickAiOutputType.workbook, QuickAiLevel.high);
      final name = QuickEnglishAiDocxBuilder.fileNameFor(r);
      expect(name, endsWith('_빠른AI_워크북_상.docx'));
      expect(name.contains(RegExp(r'[\\/:*?"<>|]')), isFalse);
    });
  });
}
