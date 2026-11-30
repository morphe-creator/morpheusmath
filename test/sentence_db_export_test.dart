import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_materializer.dart';
import 'package:morpheusmath/features/english/services/english_problem_set_exporter.dart';

import 'fixtures/sentence_db_fake_ai.dart';

Map<String, dynamic> _banks({List<String>? sentences}) {
  final s = sentences ?? fixtureSentences;
  var db = <String, dynamic>{};
  final raws = {
    SentenceDb.secContent: fakeContentJson,
    SentenceDb.secTitles: fakeTitlesJson,
    SentenceDb.secGrammar: fakeGrammarJson,
    SentenceDb.secVocab: fakeVocabJson,
    SentenceDb.secUnrelated: fakeUnrelatedJson,
    SentenceDb.secChunks: fakeChunksJson,
  };
  for (final e in raws.entries) {
    final p = SentenceDbFetch.parse(e.key, e.value, fixtureSentences, db: db);
    db = SentenceDb.withSection(db, fixtureSentences, e.key, p!);
  }
  return {
    SentenceDb.bankKey: db,
    SentenceDb.typoFixesKey: [
      {'original': 'these neighbourhood', 'fixed': 'these neighbourhoods', 'reason': '복수형'},
    ],
    for (final k in ['title_ko', 'content_en', 'grammar', 'vocab_transform', 'writing_card', 'irrelevant_sentence'])
      k: SentenceDbMaterializer.bank(k, db, s, seed: 3),
  };
}

void main() {
  final passage = EnglishPassage(id: 'p', title: 'Urban Gardens', text: fixtureSentences.join(' '));

  test('보기 정규화(McQuestionUtils)가 새 문항의 정답 위치/보기를 깨지 않는다', () {
    final banks = _banks();
    for (final k in ['title_ko', 'content_en', 'irrelevant_sentence']) {
      final qs = (banks[k] as Map)['questions'] as List;
      final raw = [for (final q in qs) Map<String, dynamic>.from(q as Map)];
      final norm = McQuestionUtils.normalizeQuestions(raw);
      expect(norm.length, raw.length, reason: k);
      for (var i = 0; i < raw.length; i++) {
        final before = (raw[i]['options'] as List)[raw[i]['correctIndex'] as int].toString();
        final after = (norm[i]['options'] as List)[norm[i]['correctIndex'] as int].toString();
        expect(after, before, reason: '$k #$i correct option text must survive normalization');
      }
    }
  });

  test('내보내기 목록: 내부 키(sentence_db, typo_fixes)는 문제 유형으로 나오지 않는다', () {
    final sets = EnglishProblemSetExporter.availableProblemSets(_banks(), sentences: fixtureSentences);
    expect(sets.containsKey(SentenceDb.bankKey), isFalse);
    expect(sets.containsKey(SentenceDb.typoFixesKey), isFalse);
    for (final k in ['title_ko', 'content_en', 'grammar', 'vocab_transform', 'writing_card', 'irrelevant_sentence']) {
      expect(sets.containsKey(k), isTrue, reason: k);
    }
  });

  test('지문이 바뀌어 낡은 신버전 뱅크는 내보내기 목록에서 빠지고, 구버전 뱅크는 계속 나온다', () {
    final banks = _banks();
    final changed = [...fixtureSentences]..[0] = 'A totally new first sentence arrived today.';
    final sets = EnglishProblemSetExporter.availableProblemSets(banks, sentences: changed);
    expect(sets.containsKey('content_en'), isFalse);
    expect(sets.containsKey('title_ko'), isFalse);
    final legacy = EnglishProblemSetExporter.availableProblemSets({
      'title_ko': {
        'good': [{'title': 'Good'}],
        'bad': [{'title': 'a'}, {'title': 'b'}, {'title': 'c'}],
      },
    }, sentences: fixtureSentences);
    expect(legacy.containsKey('title_ko'), isTrue);
  });

  test('Word 내보내기: 새 뱅크 O/X + 무관한 문장(DB) 세트, 3문장 짧은 지문도 동작', () async {
    final banks = _banks();
    final dir = await Directory.systemTemp.createTemp('en_db_export_');
    try {
      final file = await EnglishProblemSetExporter.exportSelected(
        passage: passage,
        selectedKeys: const ['title_ko', 'content_en', 'irrelevant_sentence', 'grammar', 'vocab_transform', 'writing_card'],
        banks: banks,
        directory: dir,
        fileName: 'db_export_test',
      );
      expect(await file.exists(), isTrue);
      final xml = utf8.decode(ZipDecoder().decodeBytes(await file.readAsBytes()).findFile('word/document.xml')!.content as List<int>);
      expect(xml, contains('무관한 문장'));
      expect(xml, isNot(contains('these neighbourhoods')), reason: 'typo record is metadata, not a problem set');
      expect(xml, contains('smartphone'), reason: 'inserted unrelated sentence from DB');

      final short = EnglishPassage(id: 's', title: 'Short', text: fixtureSentences.take(3).join(' '));
      final shortSentences = fixtureSentences.take(3).toList();
      final u = SentenceDb.parseUnrelated({
        'keys': [
          {
            'n': 2,
            'similar': ['Fresh vegetables from the gardens are shared among the families nearby.', 'Residents pick tomatoes and beans from the community plots every week.'],
            'unrelated': ['The new smartphone has a longer battery life than the old model.'],
          },
        ],
      }, shortSentences);
      final db = SentenceDb.withSection(null, shortSentences, SentenceDb.secUnrelated, u);
      final shortBanks = {
        SentenceDb.bankKey: db,
        'irrelevant_sentence': SentenceDbMaterializer.bank('irrelevant_sentence', db, shortSentences, seed: 2),
      };
      final avail = EnglishProblemSetExporter.availableProblemSets(shortBanks, sentences: shortSentences);
      expect(avail.containsKey('irrelevant_sentence'), isTrue);
      final f2 = await EnglishProblemSetExporter.exportSelected(
        passage: short,
        selectedKeys: const ['irrelevant_sentence'],
        banks: shortBanks,
        directory: dir,
        fileName: 'db_export_short',
      );
      expect(await f2.exists(), isTrue);
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('내보내기 O/X: 신버전 뱅크 비율 40~60%, 규칙 패턴 없음 (목록 길이만큼 TF 항목)', () {
    final banks = _banks();
    final tf = AnswerBalancer.mixTf<int>(
      List<int>.generate((banks['title_ko'] as Map)['good'].length as int, (i) => i),
      List<int>.generate((banks['title_ko'] as Map)['bad'].length as int, (i) => 100 + i),
      seed: 1,
    );
    final seq = [for (final x in tf) x.$2];
    expect(AnswerBalancer.trueRatio(seq), inInclusiveRange(0.4, 0.6));
  });

  test('편집 화면이 스탬프 없이 다시 저장해도 신버전 표시를 유지한다 (keepStamps)', () {
    final old = _banks();
    expect(SentenceDb.isCurrent(old['vocab_transform'], fixtureSentences), isTrue);
    expect(SentenceDb.isCurrent(old['writing_card'], fixtureSentences), isTrue);

    // 편집 화면이 vocab_transform 뱅크(Map)와 writing_card 뱅크(List)를 스탬프 없이 교체한 상황.
    Map<String, dynamic> strip(Map m) => {
          for (final e in m.entries)
            if (!const ['bankVersion', 'sentenceHash', 'sentenceCount'].contains(e.key)) e.key.toString(): e.value,
        };
    final edited = Map<String, dynamic>.from(old);
    edited['vocab_transform'] = strip(old['vocab_transform'] as Map);
    final wc = old['writing_card'];
    edited['writing_card'] = wc is List
        ? [for (final e in wc) e is Map ? strip(e) : e]
        : strip(wc as Map);
    expect(SentenceDb.isCurrent(edited['vocab_transform'], fixtureSentences), isFalse);

    final merged = SentenceDb.keepStamps(old, edited)!;
    expect(SentenceDb.isCurrent(merged['vocab_transform'], fixtureSentences), isTrue);
    expect(SentenceDb.isCurrent(merged['writing_card'], fixtureSentences), isTrue);

    // 변화가 없으면 그대로 돌려준다.
    expect(identical(SentenceDb.keepStamps(old, old), old), isTrue);
    // 예전(구버전) 뱅크였다면 새로 스탬프를 만들어 주지 않는다.
    final legacyOld = {'vocab_transform': strip(old['vocab_transform'] as Map)};
    expect(identical(SentenceDb.keepStamps(legacyOld, edited), edited), isTrue);
  });
}