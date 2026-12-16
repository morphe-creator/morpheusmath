// 빠른 AI 분석소 — 문제세트를 모의고사형으로 짓는지(밑줄 ①~⑤ · 빈칸 · 주어진 문장 상자 · 정답 노출 없음).
// 고정 지문: 사용자 PDF(잠수·수압, 난이도 중). 네트워크 없이 가짜 AI 응답으로 만든다.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_postprocess.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_question_builder.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_docx_builder.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_generator.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_pdf_builder.dart';

const _s = <String>[
  'When submerged underwater, to avoid feeling the pressure of the surrounding environment, it is necessary to maintain the condition of equal external and internal pressure.',
  "The human body on the Earth's surface experiences constant air pressure equal to 16-18 tons per square meter of its body surface.",
  'However, this pressure is not felt because external pressure is balanced by internal pressure in the lungs and air cavities of the body.',
  'During dives, in addition to atmospheric pressure, the pressure of the water also acts on the human body.',
  'To achieve this, air or a breathing mixture is supplied to the diver under pressure equal to the pressure applied by the surrounding water.',
  'Water pressure increases proportionally with depth.',
  'It increases by 1 bar for every 10 meters.',
  'It follows that a diver at a depth of 10 meters experiences a pressure of 2 bar, and to stabilize pressure, the supply of a breathing mixture under a pressure of 2 atmospheres is required.',
];

String get _full => _s.join(' ');
String get _dirty => _full.replaceFirst("on the Earth's", "in the Earth's");

/// 사용자 PDF 그대로의 잘못된 응답(구조 필드 없음 · 표지 없음 · 정답 노출 · 오염된 지문).
List<Map<String, dynamic>> _legacy() => [
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'stem': '다음 글의 제목으로 가장 적절한 것은?', 'passage': _dirty,
        'options': ['The Dangers of Water Pressure for Divers', 'The Effects of Atmospheric Pressure on the Human Body', 'Why Deep Sea Diving Is Dangerous', 'How Divers Maintain Equal Pressure Underwater', 'The Importance of Air Cavities in Breathing'],
        'answer': '4', 'explanation': '압력 균형이 주제.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'stem': '다음 글의 내용과 일치하지 않는 것은?', 'passage': _dirty,
        'options': ['지구 표면의 인간 몸은 매 평방미터당 16-18톤의 공기압을 받는다.', '수심 10미터에서 수압은 1 bar 증가한다.', '수중에서 외부 압력과 내부 압력이 같아야 압력을 느끼지 않는다.', '잠수부는 주변 물의 압력과 같은 압력으로 호흡 혼합물을 공급받는다.', '폐와 체내 공기 공간의 내부 압력이 외부 압력과 균형을 이루기 때문에 육상에서는 압력을 느끼지 못한다.'],
        'answer': '2', 'explanation': '지문 7.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'stem': '다음 글의 밑줄 친 부분 중 어법상 틀린 것은?', 'passage': _dirty,
        'options': ['①', '②', '③', '④', '⑤'], 'answer': '1', 'explanation': "'in'은 틀림.",
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'stem': '다음 글의 문맥상 빈칸에 들어갈 말로 가장 적절한 것은?', 'passage': _s.sublist(5).join(' '),
        'options': ['inversely', 'erratically', 'proportionally', 'intermittently', 'exponentially'], 'answer': '3', 'explanation': '비례.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'stem': '다음 글에서 빈칸에 들어갈 말로 가장 적절한 것은?', 'passage': _s.sublist(3, 5).join(' '),
        'options': ['oxygen deficiency', 'pressure balance', 'body temperature', 'air humidity', 'vision clarity'], 'answer': '2', 'explanation': '균형.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'stem': '다음 글의 주어진 문장이 들어갈 위치로 가장 적절한 곳은?',
        'passage': '${_s[0]} ① ${_s[1]} ② ${_s[2]} ③ ${_s[3]} ④ ${_s[4]} ⑤ ${_s[5]}',
        'options': ['①', '②', '③', '④', '⑤'], 'answer': '5', 'explanation': '⑤ 위치.',
      },
      {'section': '기본 서술형', 'kind': 'writing', 'stem': '다음 문장을 조건에 따라 영작하시오.', 'passage': '', 'options': <String>[], 'answer': 'A diver must ...', 'explanation': ''},
      {'section': '기본 서술형', 'kind': 'writing', 'stem': '요약문 빈칸을 채우시오.', 'passage': '', 'options': <String>[], 'answer': 'depth / equal', 'explanation': ''},
    ];

/// 새 구조 필드로 쓴 올바른 응답.
List<Map<String, dynamic>> _structured() => [
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'type': 'title', 'stem': '다음 글의 제목으로 가장 적절한 것은?', 'passage': '',
        'options': ['The Dangers of Water Pressure for Divers', 'The Effects of Atmospheric Pressure on the Human Body', 'Why Deep Sea Diving Is Dangerous', 'How Divers Maintain Equal Pressure Underwater', 'The Importance of Air Cavities in Breathing'],
        'answer': '4', 'explanation': '1·5번 문장: 압력 균형.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'type': 'mismatch', 'stem': '다음 글의 내용과 일치하지 않는 것은?', 'passage': '',
        'options': ['지상에서 인체는 1제곱미터당 16~18톤의 대기압을 받는다.', '수압은 10미터마다 2 bar씩 증가한다.', '외부와 내부 압력이 같으면 압력을 느끼지 않는다.', '잠수부에게는 주변 수압과 같은 압력으로 공기를 공급한다.', '잠수 중에는 대기압 외에 수압도 몸에 작용한다.'],
        'evidence': [2, 7, 3, 5, 4], 'contradiction': 'by 1 bar for every 10 meters',
        'answer': '2', 'explanation': '7번 문장은 10미터마다 1 bar.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'type': 'grammar', 'stem': '다음 글의 밑줄 친 부분 중 어법상 틀린 것은?', 'passage': '',
        'options': ['①', '②', '③', '④', '⑤'],
        'targets': [
          {'sentence': 5, 'text': 'is supplied', 'shown': 'is supplied'},
          {'sentence': 2, 'text': 'on', 'shown': 'in'},
          {'sentence': 1, 'text': 'to avoid', 'shown': 'to avoid'},
          {'sentence': 3, 'text': 'is balanced', 'shown': 'is balanced'},
          {'sentence': 8, 'text': 'is required', 'shown': 'is required'},
        ],
        'answer': '2', 'explanation': '②는 on 이어야 한다. ①은 수동태로 맞다.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'type': 'blank', 'stem': '다음 빈칸에 들어갈 말로 가장 적절한 것은?', 'passage': '',
        'blank': {'sentence': 6, 'text': 'proportionally'},
        'options': ['inversely', 'erratically', 'proportionally', 'intermittently', 'exponentially'], 'answer': '3', 'explanation': '7번 문장: 10미터마다 1 bar.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'type': 'insert', 'stem': '글의 흐름으로 보아, 주어진 문장이 들어가기에 가장 적절한 곳은?', 'passage': '',
        'options': <String>[], 'answer': '', 'insert': {'sentence': 3}, 'why': 'However 와 this pressure 가 2번 문장의 대기압을 받는다.',
      },
      {
        'section': '실전 변형 객관식', 'kind': 'mc', 'type': 'summary', 'stem': '다음 글의 내용을 한 문장으로 요약할 때 (A), (B)에 들어갈 말로 가장 적절한 것은?', 'passage': '',
        'summary': 'Divers must breathe air whose pressure (A) the water pressure, which rises (B) with depth.',
        'options': ['matches — proportionally', 'exceeds — slowly', 'matches — irregularly', 'ignores — proportionally', 'reduces — rapidly'], 'answer': '1', 'explanation': '5·6번 문장.',
      },
      {'section': '기본 서술형', 'kind': 'writing', 'stem': '조건 영작', 'passage': '', 'options': <String>[], 'answer': 'A diver ...', 'explanation': ''},
      {'section': '기본 서술형', 'kind': 'writing', 'stem': '요약문 완성', 'passage': '', 'options': <String>[], 'answer': 'depth / equal', 'explanation': ''},
    ];

String _fake(QuickAiPartSpec spec, {required bool legacyQuestions}) {
  if (spec.isReading) {
    return jsonEncode({
      'sentences': [
        for (var i = spec.sentenceStart; i < spec.sentenceEnd; i++)
          {'no': i + 1, 'chunked': _s[i], 'direct': '직독 ${i + 1}', 'ko': '해석 ${i + 1}', 'tip': ''},
      ],
    });
  }
  if (spec.key == 'vocab') {
    return jsonEncode({
      'topic': '잠수와 수압', 'gist': '압력 균형', 'title': 'Pressure Balance',
      'flow': [{'stage': '도입', 'content': '1'}],
      'vocab': [{'word': 'submerge', 'pos': 'v', 'meaning': '잠기다', 'synonyms': '', 'antonyms': ''}],
      'grammarPoints': ['1번 to부정사'],
    });
  }
  return jsonEncode({'questions': legacyQuestions ? _legacy() : _structured()});
}

ByteData _font(String name) =>
    ByteData.sublistView(Uint8List.fromList(File('assets/fonts/worksheet/$name').readAsBytesSync()));

String _norm(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

void _expectAllClean(QuickAiResult r) {
  for (final q in r.questions.where((q) => q.isMc)) {
    expect(QuickAiQuestionBuilder.check(q, sentences: _s), isEmpty, reason: '${q.number}. ${q.stem}');
    expect(q.options.length, 5);
    expect(q.answerIndex, inInclusiveRange(0, 4));
    if (q.type != 'grammar') {
      expect(q.passage.contains("in the Earth's"), isFalse, reason: '다른 문항의 어법 오류가 ${q.type} 지문에 섞임');
    }
  }
}

Future<QuickAiResult> _assemble(List<Map<String, dynamic>> questions, {int seed = 3}) async {
  return QuickEnglishAiPostProcessor.assemble(
    type: QuickAiOutputType.problemSet,
    level: QuickAiLevel.mid,
    title: 'Diving',
    sentences: _s,
    parts: {
      'questions': {'questions': questions},
    },
    random: Random(seed),
  );
}

void main() {
  test('구조 필드 응답 → 모의고사형 6문항(밑줄 · 빈칸 · 주어진 문장 · 요약문)', () async {
    final r = await _assemble(_structured());
    final mcs = r.questions.where((q) => q.isMc).toList();
    expect(mcs.map((q) => q.type), ['title', 'mismatch', 'grammar', 'blank', 'insert', 'summary']);
    _expectAllClean(r);

    final title = mcs[0];
    expect(title.passage, _full, reason: '원문 전체 사본');

    final grammar = mcs[2];
    expect(grammar.passage, contains('①[to avoid]'));
    expect(grammar.passage, contains("②[in] the Earth's"));
    expect(grammar.passage, contains('④[is supplied]'));
    expect(grammar.answerIndex, 1, reason: 'AI 순서(②)가 지문 순서로 바뀌어도 바뀐 밑줄을 가리킨다');
    expect(grammar.explanation, contains('②는 on'));

    final blank = mcs[3];
    expect(blank.passage, contains(QuickAiQuestionBuilder.blank));
    expect(blank.passage.toLowerCase(), isNot(contains('proportionally')));
    expect(blank.options[blank.answerIndex], 'proportionally');

    final insert = mcs[4];
    expect(insert.given, _s[2]);
    expect(insert.passage, isNot(contains('However, this pressure')));
    for (final m in QaQuestion.markers) {
      expect(QuickAiQuestionBuilder.insertMark(QaQuestion.markers.indexOf(m)).allMatches(insert.passage).length, 1);
    }
    // 정답 자리에 주어진 문장을 넣고 다른 표지를 지우면 원문이 된다.
    var rebuilt = insert.passage.replaceFirst(QuickAiQuestionBuilder.insertMark(insert.answerIndex), insert.given);
    rebuilt = rebuilt.replaceAll(RegExp(r'\(\s[①②③④⑤]\s\)'), '');
    expect(_norm(rebuilt), _norm(_full));

    final summary = mcs[5];
    expect(summary.after, allOf(contains('(A)'), contains('(B)')));
    expect(summary.passage, _full);
  });

  test('사용자 PDF 같은 잘못된 응답 → 고치거나 앱이 만든 문항으로 바꾸고, 표지 없는 문항은 남기지 않는다', () async {
    final r = await _assemble(_legacy());
    _expectAllClean(r);
    final mcs = r.questions.where((q) => q.isMc).toList();
    // ② 일치하지 않는 것: 정답 보기가 7번 문장 숫자를 그대로 옮겨 실제로는 일치 → 버리고 순서 배열로 대체
    expect(mcs.any((q) => q.stem.contains('일치하지 않는')), isFalse);
    expect(mcs.where((q) => q.type == 'order'), hasLength(1));
    final order = mcs.firstWhere((q) => q.type == 'order');
    expect(order.given, isNotEmpty);
    expect(order.options, QuickAiQuestionBuilder.orderOptions);
    // ③ 어법: 밑줄 대상이 없어 내보내지 않음
    expect(mcs.any((q) => q.stem.contains('어법')), isFalse);
    // ④ 빈칸: 정답 보기 자리를 빈칸으로 고침
    final blank = mcs.firstWhere((q) => q.type == 'blank');
    expect(blank.passage, contains(QuickAiQuestionBuilder.blank));
    expect(blank.passage.toLowerCase(), isNot(contains('proportionally')));
    // ⑤ 빈칸(지문에 없는 구절)은 내보내지 않음
    expect(mcs.any((q) => q.options.contains('pressure balance')), isFalse);
    // ⑥ 삽입: 주어진 문장 상자 + 지문에서 뺌
    final insert = mcs.firstWhere((q) => q.type == 'insert');
    expect(insert.given, isNotEmpty);
    expect(_norm(insert.passage).contains(_norm(insert.given)), isFalse);
    // 제목 문항 지문은 깨끗한 원문
    expect(mcs.first.passage, _full);
    expect(r.notes.any((n) => n.contains('문항 검사')), isTrue);
  });

  test('검사 실패는 같은 파트를 한 번 다시 요청하고, 다시 받은 구조 응답을 쓴다', () async {
    final calls = <String, int>{};
    final prompts = <String>[];
    final gen = QuickEnglishAiGenerator(
      random: Random(5),
      complete: (spec, prompt) async {
        calls[spec.key] = (calls[spec.key] ?? 0) + 1;
        if (spec.key == 'questions') prompts.add(prompt);
        return _fake(spec, legacyQuestions: spec.key == 'questions' && calls[spec.key] == 1);
      },
    );
    final r = await gen.generate(type: QuickAiOutputType.problemSet, level: QuickAiLevel.mid, title: 'Diving', sentences: _s);
    expect(calls['questions'], 2);
    expect(prompts.first, contains('[객관식 구조 필드'));
    expect(prompts.last, allOf(contains('[재요청]'), contains('문항 검사 실패')));
    expect(r.questions.where((q) => q.isMc), hasLength(6));
    _expectAllClean(r);
  });

  test('파싱 단계 검사: 잘못된 응답은 hard 문제를 돌려준다', () {
    final problems = QuickEnglishAiPostProcessor.questionProblems(_legacy(), _s);
    expect(problems.join('\n'), allOf(contains('실제로는 일치할 수 있음'), contains('밑줄 대상'), contains('원문에 없음')));
    expect(QuickEnglishAiPostProcessor.questionProblems(_structured(), _s), isEmpty);
  });

  test('Word · PDF: 밑줄 · 상자 · 위치 표지가 들어간다 (+ 샘플 PDF)', () async {
    final r = await _assemble(_structured());
    final docx = QuickEnglishAiDocxBuilder.build(r);
    final doc = utf8.decode(ZipDecoder().decodeBytes(docx).files.firstWhere((f) => f.name == 'word/document.xml').content as List<int>);
    final plain = doc.replaceAll(RegExp(r'<[^>]+>'), '');
    expect(doc, contains('<w:u w:val="single"/>'));
    expect(plain, contains(QuickAiQuestionBuilder.insertMark(0)));
    expect(plain, contains(QuickAiQuestionBuilder.blank));
    expect(plain, contains('However, this pressure is not felt'));
    expect(plain, contains('(A)'));
    final pdf = await QuickAiPdfBuilder.build(r, regularFont: _font('GothicA1-Regular.ttf'), boldFont: _font('GothicA1-Bold.ttf'));
    expect(pdf.length, greaterThan(10000));
    final out = Platform.environment['QUICK_AI_PDF_OUT'];
    if (out != null && out.isNotEmpty) {
      File('$out${Platform.pathSeparator}빠른AI_모의고사형_샘플_잠수수압.pdf').writeAsBytesSync(pdf);
      File('$out${Platform.pathSeparator}빠른AI_모의고사형_샘플_잠수수압.docx').writeAsBytesSync(docx);
    }
  });
}
