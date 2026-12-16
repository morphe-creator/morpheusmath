import 'dart:io';

import 'dart:math';

import 'package:morpheusmath/features/english/domain/ai_bank_question_resolver.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/insertion_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/reorder_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/vocab_transform_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/word_arrangement_quiz_utils.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/english/services/english_docx_builder.dart';

/// Simple config for one passage in a multi-passage test paper export.
/// problemSets: same shape as before (e.g. {'title': [q1, q2, ...], 'grammar': ...}).
/// isAuxiliary: true for "부가 지문" (supplementary texts) — they get special labeling/styling in output.
class PassageTestConfig {
  final EnglishPassage passage;
  final Map<String, List<Map<String, dynamic>>> problemSets;
  final bool isAuxiliary;

  PassageTestConfig({
    required this.passage,
    required this.problemSets,
    this.isAuxiliary = false,
  });
}

/// Layout options for the generated exam paper.
/// twoColumnExam: attempts real "시험지처럼 한 페이지 좌우 2단" using OOXML sectPr + cols (plus hybrid table support possible in future).
enum LayoutMode { singleColumn, twoColumnExam }

/// 시험지 연속 번호와 정답 표 행.
class _ExamSink {
  _ExamSink(this.doc);

  final EnglishDocxBuilder doc;
  int _next = EnglishProblemSetExporter.firstExamItemNumber;
  final List<({int no, String answer, String explain})> answers = [];

  int takeNo() => _next++;

  void add(int no, String answer, String explain) {
    answers.add((no: no, answer: answer, explain: explain));
  }
}

/// Exports configured English problem set(s) as .docx for transmission or printing.
///
/// Ultimate goal support (multi-passage + exam-style layout):
/// - Accepts single passage (backward compat) or list of passages with per-passage problem sets + "부가 지문" flag.
/// - LayoutMode: singleColumn (연습지) or twoColumnExam (시험지처럼 한 페이지 좌우 2단).
/// - Header customization (학교명, 과목, 날짜, 총점, 시간) + student/teacher version toggles.
/// - Special handling for auxiliary/supplementary passages (labeled "부가 지문" section with distinct styling).
/// - Uses manual OOXML (archive + document.xml). 2단 via <w:sectPr><w:cols w:num="2" .../> + hybrid tables for control.
/// - Feasibility: Yes — current minimal OOXML already handles Korean + mixed content reliably. Columns via sectPr is standard and effective for flow; tables give "시험지" precision. Presets + clean helpers keep it maintainable. Full header/footer parts can be added for production headers/footers/page nums.
///
/// Usage examples:
/// // Single (existing quick path from production screen)
/// final file = await EnglishProblemSetExporter.export(passage: p, problemSets: {...});
///
/// // Multi (from list screen "시험지 제작")
/// final file = await EnglishProblemSetExporter.exportMulti(
///   configs: [
///     PassageTestConfig(passage: mainPassage, problemSets: {...}, isAuxiliary: false),
///     PassageTestConfig(passage: auxPassage, problemSets: {...}, isAuxiliary: true),
///   ],
///   layout: LayoutMode.twoColumnExam,
///   headerInfo: {'school': 'XX고', 'subject': '영어', 'date': '2026.06', 'total': '50', 'time': '60'},
/// );
/// share_plus...
class EnglishProblemSetExporter {
  /// 시험지 문항 번호의 시작값. (수능 문항처럼 18부터 세지 않는다.)
  static const firstExamItemNumber = 1;

  /// 예전 3줄 저작권 문구. 새 문서는 [MorpheClosingNotice]를 쓴다.
  static const copyrightBlockText =
      '이 자료는 모페스쿨에서 만든 학습 자료입니다.\n'
      '© 2026 모페스쿨 (MorpheusMath). 무단 복제·배포를 금지합니다.';

  /// AI 뱅크 유형
  static const exportableAiTypeKeys = <String>[
    'title',
    'title_ko',
    'title_en',
    'grammar',
    'content_ko',
    'content_en',
    'vocab_transform',
    'writing_card',
  ];

  /// 지문만으로 생성 가능한 로컬 유형 (추천 형식)
  static const exportableLocalTypeKeys = <String>[
    'reorder',
    'insertion',
    'word_arrangement',
    'irrelevant_sentence',
  ];

  static const exportableTypeKeys = <String>[
    ...exportableAiTypeKeys,
    ...exportableLocalTypeKeys,
  ];

  static String typeLabel(String key) => _typeLabel(key);

  static String formatHint(String key) => switch (key) {
        'title' || 'title_ko' || 'title_en' => '지문+O/X',
        'content_ko' || 'content_en' => '지문+O/X',
        'grammar' => 'Set·줄단위·①~⑤',
        'vocab_transform' => '밑줄 선택',
        'writing_card' => '카드 작문',
        'reorder' => '①~④ 순서 5지',
        'insertion' => '삽입 위치 (1)~(5)',
        'word_arrangement' => '단어 배열 5지',
        'irrelevant_sentence' => '무관 문장 ①~⑤',
        _ => '객관식',
      };

  /// 내보낼 수 있는 유형 목록 (AI 뱅크 + 지문 기반 로컬 생성).
  static Map<String, List<Map<String, dynamic>>> availableProblemSets(
    Map<String, dynamic>? banks, {
    List<String>? sentences,
  }) {
    final out = <String, List<Map<String, dynamic>>>{};
    final sents = sentences ?? const <String>[];
    final bankMap = banks ?? const <String, dynamic>{};

    for (final key in exportableAiTypeKeys) {
      if (!bankMap.containsKey(key)) continue;
      // 예전 단어 단위 작문 카드 뱅크는 내보내지 않는다 (다시 만들면 어구 단위로 나온다).
      if (SentenceDb.isStaleCardBank(bankMap[key])) continue;
      // 신버전 뱅크인데 지문이 바뀌어 낡았으면 내보내지 않는다 (구버전 뱅크는 예전 방식대로 읽는다).
      if (sents.isNotEmpty &&
          SentenceDb.isVersioned(bankMap[key]) &&
          !SentenceDb.isCurrent(bankMap[key], sents)) {
        continue;
      }
      if (key == 'grammar') {
        if (GrammarQuizUtils.hasBankData(bankMap[key], sents) ||
            AiProblemBankUtils.hasBankData(key, bankMap[key])) {
          final qs = GrammarQuizUtils.questionsFromBank(bankMap[key]);
          out[key] = qs.isNotEmpty
              ? qs
              : [
                  {'question': GrammarQuizUtils.defaultQuestion},
                ];
        }
        continue;
      }
      if (AiProblemBankUtils.isTitleBankKey(key) ||
          key == 'content_ko' ||
          key == 'content_en') {
        if (AiProblemBankUtils.hasBankData(key, bankMap[key])) {
          final n = _tfItemCount(key, bankMap[key]);
          out[key] = [
            for (var i = 0; i < (n == 0 ? 1 : n); i++)
              {'question': 'TF', 'index': i},
          ];
        }
        continue;
      }
      if (!AiProblemBankUtils.hasBankData(key, bankMap[key])) continue;
      final qs = _questionsForExport(key, bankMap[key]);
      if (qs.isNotEmpty) {
        out[key] = qs;
      } else if (key == 'vocab_transform') {
        out[key] = [
          {'question': VocabTransformQuizUtils.defaultQuestion},
        ];
      }
    }

    // 로컬 생성 유형 (지문 길이 조건)
    if (sents.length >= ReorderQuizUtils.blockSize) {
      final n = min(3, max(1, sents.length - ReorderQuizUtils.blockSize + 1));
      out['reorder'] = [
        for (var i = 0; i < n; i++) {'question': 'reorder', 'index': i},
      ];
    }
    if (sents.length >= 5) {
      final n = min(3, max(1, (sents.length - 4) ~/ 2 + 1));
      out['insertion'] = [
        for (var i = 0; i < n; i++) {'question': 'insertion', 'index': i},
      ];
      out['irrelevant_sentence'] = [
        for (var i = 0; i < min(3, sents.length - 4); i++)
          {'question': 'irrelevant', 'index': i},
      ];
    }
    // 문장 DB로 만든 무관한 문장 문항이 있으면(3문장 이상 짧은 지문 포함) 그것을 쓴다.
    final irrBank = bankMap['irrelevant_sentence'];
    if (sents.length >= 3 &&
        SentenceDb.isCurrent(irrBank, sents) &&
        AiProblemBankUtils.questionsFromBank(irrBank).isNotEmpty) {
      out['irrelevant_sentence'] =
          AiProblemBankUtils.questionsFromBank(irrBank);
    }
    final arrangementEligible = sents
        .where(WordArrangementQuizUtils.isEligibleSentence)
        .length;
    if (arrangementEligible > 0) {
      out['word_arrangement'] = [
        for (var i = 0; i < min(4, arrangementEligible); i++)
          {'question': 'word_arrangement', 'index': i},
      ];
    }

    bankMap.forEach((k, v) {
      if (k == 'analysis' ||
          k == SentenceDb.bankKey ||
          k == SentenceDb.typoFixesKey ||
          out.containsKey(k)) {
        return;
      }
      // 낡은 신버전 뱅크는 여기서도 제외.
      if (sents.isNotEmpty &&
          SentenceDb.isVersioned(v) &&
          !SentenceDb.isCurrent(v, sents)) {
        return;
      }
      if (!AiProblemBankUtils.hasBankData(k, v)) return;
      final qs = _questionsForExport(k, v);
      if (qs.isNotEmpty) out[k] = qs;
    });
    return out;
  }

  static int _tfItemCount(String key, dynamic bank) {
    if (bank is! Map) return 0;
    if (AiProblemBankUtils.isTitleBankKey(key)) {
      final g = (bank['good'] as List? ?? const []).length;
      final b = (bank['bad'] as List? ?? const []).length;
      return g + b;
    }
    final c =
        (bank['correct'] as List? ?? bank['good'] as List? ?? const []).length;
    final ic =
        (bank['incorrect'] as List? ?? bank['bad'] as List? ?? const []).length;
    return c + ic;
  }

  static List<Map<String, dynamic>> _questionsForExport(String key, dynamic bank) {
    final fromBank = AiProblemBankUtils.questionsFromBank(bank);
    if (fromBank.isNotEmpty) return fromBank;

    // Title / content banks sometimes only have good/bad pools
    if (bank is Map) {
      if (AiProblemBankUtils.isTitleBankKey(key)) {
        final good = (bank['good'] as List? ?? const [])
            .map((e) => e.toString())
            .where((s) => s.trim().isNotEmpty)
            .toList();
        final bad = (bank['bad'] as List? ?? const [])
            .map((e) => e.toString())
            .where((s) => s.trim().isNotEmpty)
            .toList();
        if (good.isEmpty) return const [];
        final options = [...good.take(1), ...bad.take(3)];
        while (options.length < 4 && good.length > 1) {
          options.add(good[options.length % good.length]);
        }
        return [
          {
            'question': key.contains('ko') || key == 'title_ko'
                ? '다음 글의 주제로 가장 적절한 것은?'
                : 'Which is the best title for the passage?',
            'options': options,
            'correctIndex': 0,
            'explanation': '핵심 주제를 가장 잘 드러내는 제목을 고릅니다.',
          },
        ];
      }
      if (key == 'content_ko' || key == 'content_en') {
        final correct = (bank['correct'] as List? ?? bank['good'] as List? ?? const [])
            .map((e) => e.toString())
            .where((s) => s.trim().isNotEmpty)
            .toList();
        final incorrect =
            (bank['incorrect'] as List? ?? bank['bad'] as List? ?? const [])
                .map((e) => e.toString())
                .where((s) => s.trim().isNotEmpty)
                .toList();
        if (correct.isEmpty) return const [];
        final options = [...correct.take(1), ...incorrect.take(3)];
        return [
          {
            'question': key == 'content_ko'
                ? '다음 글의 내용과 일치하는 것은?'
                : 'Which is consistent with the passage?',
            'options': options,
            'correctIndex': 0,
          },
        ];
      }
    }
    return const [];
  }

  /// 유형별 권장 레이아웃으로 문제지를 구성한다.
  ///
  /// - 제목찾기·내용일치: 지문 1회 + O/X(TF) 진술 목록
  /// - 문법: Set1, Set2… 각각 줄 단위 지문 + ①~⑤ 오류 선택
  /// - 그 외: 유형별 권장 형식(어휘변형=밑줄 선택, 작문=카드 조립 등)
  ///
  /// [problemSets]는 레거시 호환용. [selectedKeys]+[banks]가 있으면 뱅크에서 재조립.
  static Future<File> exportSelected({
    required EnglishPassage passage,
    Map<String, List<Map<String, dynamic>>> problemSets = const {},
    List<String>? selectedKeys,
    Map<String, dynamic>? banks,
    bool includeAnswers = true,
    bool includePassage = true,
    LayoutMode layout = LayoutMode.singleColumn,
    String? fileName,
    Directory? directory,
  }) async {
    final title = passage.title.trim().isEmpty ? '영어 문제' : passage.title.trim();
    final exam = layout == LayoutMode.twoColumnExam;
    final doc = EnglishDocxBuilder(
      title: title,
      header: exam ? '모페스쿨 영어 실전 문제지' : '',
      headerRight: exam ? '영어 영역' : '',
      examPageFooter: exam,
      omitBodyFooterCredit: true,
    );
    final keys = selectedKeys ?? problemSets.keys.toList();
    final bankMap = banks ?? const <String, dynamic>{};
    final sentences = passage.sentences;
    final answerLines = <String>[];
    final explanationLines = <String>[];
    var setNo = 0;
    final sink = exam ? _ExamSink(doc) : null;

    if (exam) {
      doc.writeExamCover();
      doc.beginTwoColumnBody();
    } else {
      doc.heading1('영어 문제지');
      doc.paragraph(title, bold: true, size: 24);
      doc.blank();
    }

    // Shared sentence base: grammar-trap text when grammar selected, else clean original.
    final titleKeys = keys
        .where((k) => AiProblemBankUtils.isTitleBankKey(k))
        .toList();
    final contentKeys =
        keys.where((k) => k == 'content_ko' || k == 'content_en').toList();

    var grammarQs = <Map<String, dynamic>>[];
    if (keys.contains('grammar')) {
      grammarQs = _grammarQuestions(passage, bankMap['grammar']);
      if (grammarQs.isEmpty && (problemSets['grammar']?.isNotEmpty ?? false)) {
        grammarQs = List<Map<String, dynamic>>.from(problemSets['grammar']!);
      }
    }
    final hasGrammar = grammarQs.isNotEmpty;
    // 문법 세트는 문항마다 자체 지문(displayPassage)을 쓴다. 나머지 세트(제목·어휘·순서·삽입·
    // 무관 문장 등)는 항상 원본 지문을 쓴다. (오류 변형문이 다른 세트 지문에 섞이던 문제 방지)
    final sharedSentences = List<String>.from(sentences);

    // ── SET: 문법 FIRST (문항마다 Set, displayPassage/passageSpans, ①~⑤ OK) ──
    // Do not print pristine original shared passage before grammar (would spoil answers).
    if (hasGrammar) {
      for (final q in grammarQs) {
        setNo++;
        _writeGrammarSet(doc, setNo, q, answerLines, explanationLines, sink: sink);
      }
      doc.divider();
    }

    // ── SET: 제목 + 내용 (지문 공유, O/X) ──
    if (titleKeys.isNotEmpty || contentKeys.isNotEmpty) {
      setNo++;
      if (sink != null) {
        doc.paragraph('※ 지문을 읽고, 각 항목이 적절/일치하면 O, 아니면 X를 쓰세요.');
        if (includePassage) {
          doc.beginPassageBox();
          _writeContinuousPassage(
            doc,
            sharedSentences,
            fallbackDisplayText: passage.displayText,
          );
          doc.endPassageBox();
        }
        void writeTf(String stemPrefix, List<(String, bool, String)> tf) {
          for (final item in tf) {
            final ox = item.$2 ? 'O' : 'X';
            _writeExamMcq(
              sink,
              stem: '$stemPrefix ${item.$1}     (   )',
              answer: ox,
              explain: item.$3,
            );
          }
        }
        for (final k in titleKeys) {
          final tf = _titleTfItems(
            bankMap[k] ?? problemSets[k],
            seed: _stableSeed('$title|$k'),
          );
          if (tf.isEmpty) continue;
          writeTf('제목이 지문에 적절한가? (O/X)', tf);
        }
        for (final k in contentKeys) {
          final tf = _contentTfItems(
            bankMap[k] ?? problemSets[k],
            seed: _stableSeed('$title|$k'),
          );
          if (tf.isEmpty) continue;
          final label = k == 'content_ko' ? '내용 일치 (한글)' : '내용 일치 (영어)';
          writeTf('$label — 지문과 일치하는가? (O/X)', tf);
        }
      } else {
      doc.heading2('SET $setNo  제목·내용 판단 (O/X)');
      doc.paragraph(
        '※ 지문을 읽고, 각 항목이 적절/일치하면 O, 아니면 X를 쓰세요.',
      );
      doc.blank();
      _writePassageBlock(
        doc,
        passage,
        includePassage: includePassage,
        sentencesOverride: sharedSentences,
      );
      doc.blank();

      for (final k in titleKeys) {
        final tf = _titleTfItems(
          bankMap[k] ?? problemSets[k],
          seed: _stableSeed('$title|$k'),
        );
        if (tf.isEmpty) continue;
        doc.heading3('A. ${_typeLabel(k)} — 제목이 지문에 적절한가? (O/X)');
        final ans = <String>[];
        for (var i = 0; i < tf.length; i++) {
          doc.paragraph('${i + 1}. ${tf[i].$1}     (   )');
          ans.add('${i + 1}-${tf[i].$2 ? 'O' : 'X'}');
          final why = tf[i].$3;
          if (why.isNotEmpty) {
            explanationLines.add(
              'SET $setNo ${_typeLabel(k)} ${i + 1}: '
              '${tf[i].$2 ? 'O' : 'X'} — $why',
            );
          }
        }
        doc.blank();
        answerLines.add('SET $setNo ${_typeLabel(k)}: ${ans.join('  ')}');
      }

      for (final k in contentKeys) {
        final tf = _contentTfItems(
          bankMap[k] ?? problemSets[k],
          seed: _stableSeed('$title|$k'),
        );
        if (tf.isEmpty) continue;
        final label = k == 'content_ko' ? '내용 일치 (한글)' : '내용 일치 (영어)';
        doc.heading3('B. $label — 지문과 일치하는가? (O/X)');
        final ans = <String>[];
        for (var i = 0; i < tf.length; i++) {
          doc.paragraph('${i + 1}. ${tf[i].$1}     (   )');
          ans.add('${i + 1}-${tf[i].$2 ? 'O' : 'X'}');
          final why = tf[i].$3;
          if (why.isNotEmpty) {
            explanationLines.add(
              'SET $setNo $label ${i + 1}: '
              '${tf[i].$2 ? 'O' : 'X'} — $why',
            );
          }
        }
        doc.blank();
        answerLines.add('SET $setNo $label: ${ans.join('  ')}');
      }
      doc.divider();
      }
    }

    // ── SET: 어휘 변형 (밑줄 선택) ──
    if (keys.contains('vocab_transform')) {
      final vqs = VocabTransformQuizUtils.buildQuestions(
        sharedSentences,
        bankMap['vocab_transform'],
        maxCount: VocabTransformQuizUtils.quizCountForPassage(sharedSentences),
      );
      final list = vqs.isNotEmpty
          ? vqs
          : (problemSets['vocab_transform'] ?? const <Map<String, dynamic>>[]);
      if (list.isNotEmpty) {
        setNo++;
        if (sink == null) {
          doc.heading2('SET $setNo  어휘 변형 (문맥상 부적절 낱말)');
        }
        doc.paragraph(
          '※ 밑줄 친 부분 중 문맥상 쓰임이 적절하지 않은 것을 고르세요.',
        );
        doc.blank();
        final ans = <String>[];
        for (var i = 0; i < list.length; i++) {
          final q = list[i];
          if (sink != null) {
            final opts = _optionsOf(q);
            final ci = _correctIndex(q, opts.isEmpty ? 5 : opts.length);
            final mark = VocabTransformQuizUtils.markers[ci.clamp(0, 4)];
            _writeExamMcq(
              sink,
              stem: VocabTransformQuizUtils.defaultQuestion,
              answer: mark,
              explain: _explainOf(q),
              score: _scoreOf(q),
              writePassage: (d) {
                if (_writeSpannedPassage(d, q)) return;
                final passageText = (q['displayPassage'] ?? q['question'] ?? '')
                    .toString()
                    .trim();
                if (passageText.isNotEmpty &&
                    passageText != VocabTransformQuizUtils.defaultQuestion) {
                  for (final line in passageText.split('\n')) {
                    if (line.trim().isNotEmpty) d.paragraph(line.trim());
                  }
                } else {
                  _writeContinuousPassage(
                    d,
                    sharedSentences,
                    fallbackDisplayText: passage.displayText,
                  );
                }
              },
              options: opts.isEmpty
                  ? VocabTransformQuizUtils.markers
                  : opts,
            );
            continue;
          }
          doc.heading3('문제 ${i + 1}');
          if (!_writeSpannedPassage(doc, q)) {
            final passageText = (q['displayPassage'] ?? q['question'] ?? '')
                .toString()
                .trim();
            if (passageText.isNotEmpty &&
                passageText != VocabTransformQuizUtils.defaultQuestion) {
              for (final line in passageText.split('\n')) {
                if (line.trim().isNotEmpty) doc.paragraph(line.trim());
              }
            } else {
              _writePassageBlock(
                doc,
                passage,
                includePassage: true,
                sentencesOverride: sharedSentences,
              );
            }
          }
          doc.paragraph(VocabTransformQuizUtils.defaultQuestion);
          final opts = _optionsOf(q);
          if (opts.isEmpty) {
            for (final m in VocabTransformQuizUtils.markers) {
              doc.paragraph('   $m');
            }
          } else {
            for (var j = 0; j < opts.length; j++) {
              doc.paragraph(
                '   ${VocabTransformQuizUtils.markers[j.clamp(0, 4)]} ${opts[j]}',
              );
            }
          }
          doc.blank();
          final ci = _correctIndex(q, opts.isEmpty ? 5 : opts.length);
          final mark = VocabTransformQuizUtils.markers[ci.clamp(0, 4)];
          ans.add('${i + 1}-$mark');
          _appendExplanation(
            explanationLines,
            'SET $setNo 어휘 변형 ${i + 1} ($mark)',
            q,
          );
        }
        answerLines.add('SET $setNo 어휘 변형: ${ans.join('  ')}');
        doc.divider();
      }
    }

    // ── SET: 작문 카드 ──
    if (keys.contains('writing_card')) {
      setNo = _writeWritingCardSet(
        doc,
        setNo,
        answerLines,
        explanationLines,
        problemSets['writing_card'] ??
            AiProblemBankUtils.questionsFromBank(bankMap['writing_card']),
        passage: passage,
        sink: sink,
      );
    }

    // ── SET: 문장 순서 (①~④ 배열 5지) ──
    if (keys.contains('reorder') && sharedSentences.length >= ReorderQuizUtils.blockSize) {
      final maps = ReorderQuizUtils.generateCompositeMaps(
        sharedSentences,
        maxCount: 3,
      );
      if (maps.isNotEmpty) {
        setNo++;
        if (sink == null) {
          doc.heading2('SET $setNo  문장 순서');
        }
        doc.paragraph('※ ①~④ 문장의 올바른 순서를 고르세요. (앞·뒤 문장은 맥락)');
        doc.blank();
        final ans = <String>[];
        for (var i = 0; i < maps.length; i++) {
          final q = maps[i];
          final opts = _optionsOf(q);
          if (sink != null) {
            final ci = _correctIndex(q, opts.length);
            final mark = EnglishDocxBuilder.choiceMarker(ci.clamp(0, 4));
            _writeExamMcq(
              sink,
              stem: (q['question'] ?? '①~④ 문장의 올바른 순서는?').toString(),
              answer: mark,
              explain: _explainOf(q),
              score: _scoreOf(q),
              writePassage: (d) {
                if (_writeSpannedPassage(d, q)) return;
                final display = (q['displayPassage'] ?? '').toString();
                for (final line in display.split('\n')) {
                  if (line.trim().isNotEmpty) d.paragraph(line.trim());
                }
              },
              options: opts,
            );
            continue;
          }
          doc.heading3('문제 ${i + 1}');
          if (!_writeSpannedPassage(doc, q)) {
            final display = (q['displayPassage'] ?? '').toString();
            for (final line in display.split('\n')) {
              if (line.trim().isNotEmpty) doc.paragraph(line.trim());
            }
          }
          doc.paragraph((q['question'] ?? '①~④ 문장의 올바른 순서는?').toString());
          for (var j = 0; j < opts.length; j++) {
            doc.paragraph('   ${EnglishDocxBuilder.choiceMarker(j)} ${opts[j]}');
          }
          doc.blank();
          final ci = _correctIndex(q, opts.length);
          final letter = String.fromCharCode(65 + ci.clamp(0, 25));
          ans.add('${i + 1}-$letter');
          _appendExplanation(
            explanationLines,
            'SET $setNo 문장 순서 ${i + 1} ($letter)',
            q,
          );
        }
        answerLines.add('SET $setNo 문장 순서: ${ans.join('  ')}');
        doc.divider();
      }
    }

    // ── SET: 문장 삽입 (위치 (1)~(5)) ──
    if (keys.contains('insertion') && sharedSentences.length >= 5) {
      final maps = InsertionQuizUtils.generateCompositeMaps(
        sharedSentences,
        maxCount: 3,
      );
      if (maps.isNotEmpty) {
        setNo++;
        if (sink == null) {
          doc.heading2('SET $setNo  문장 삽입');
        }
        doc.paragraph(InsertionQuizUtils.defaultQuestion);
        doc.blank();
        final ans = <String>[];
        for (var i = 0; i < maps.length; i++) {
          final q = maps[i];
          if (sink != null) {
            final insert = (q['insertSentence'] ?? '').toString().trim();
            final opts = _optionsOf(q);
            final ci = _correctIndex(q, 5);
            final mark = InsertionQuizUtils.positionLabels[ci.clamp(0, 4)];
            _writeExamMcq(
              sink,
              stem: InsertionQuizUtils.defaultQuestion,
              answer: mark,
              explain: _explainOf(q),
              score: _scoreOf(q),
              writePassage: (d) {
                if (insert.isNotEmpty) {
                  d.paragraph('주어진 문장: $insert', bold: true);
                }
                if (_writeSpannedPassage(d, q)) return;
                final display = (q['displayPassage'] ?? '').toString();
                for (final line in display.split('\n')) {
                  if (line.trim().isNotEmpty) d.paragraph(line.trim());
                }
              },
              options: opts.isEmpty ? InsertionQuizUtils.positionLabels : opts,
            );
            continue;
          }
          doc.heading3('문제 ${i + 1}');
          final insert = (q['insertSentence'] ?? '').toString().trim();
          if (insert.isNotEmpty) {
            doc.paragraph('주어진 문장: $insert', bold: true);
          }
          doc.blank();
          doc.paragraph('【지문】', bold: true);
          if (!_writeSpannedPassage(doc, q)) {
            final display = (q['displayPassage'] ?? '').toString();
            for (final line in display.split('\n')) {
              if (line.trim().isNotEmpty) doc.paragraph(line.trim());
            }
          }
          doc.blank();
          final opts = _optionsOf(q);
          if (opts.isEmpty) {
            for (final p in InsertionQuizUtils.positionLabels) {
              doc.paragraph('   $p');
            }
          } else {
            for (var j = 0; j < opts.length; j++) {
              doc.paragraph('   ${opts[j]}');
            }
          }
          doc.blank();
          final ci = _correctIndex(q, 5);
          final mark = InsertionQuizUtils.positionLabels[ci.clamp(0, 4)];
          ans.add('${i + 1}-$mark');
          _appendExplanation(
            explanationLines,
            'SET $setNo 문장 삽입 ${i + 1} ($mark)',
            q,
          );
        }
        answerLines.add('SET $setNo 문장 삽입: ${ans.join('  ')}');
        doc.divider();
      }
    }

    // ── SET: 작문 배열 — 학생지 = 한국어 해석만; 영어 정답은 정답란 ──
    if (keys.contains('word_arrangement')) {
      final maps = _buildWordArrangementQuestions(sharedSentences, maxCount: 4);
      if (maps.isNotEmpty) {
        setNo++;
        if (sink == null) {
          doc.heading2('SET $setNo  작문 배열');
        }
        doc.paragraph('※ 아래 한국어 해석에 맞는 영어 문장을 쓰세요. (영어 보기·원문은 정답란에만)');
        doc.blank();
        final ans = <String>[];
        for (var i = 0; i < maps.length; i++) {
          final q = maps[i];
          final idx = (q['sentenceIndex'] as num?)?.toInt();
          final ko = _koreanMeaningFor(passage, q, sentenceIndex: idx);
          if (sink != null) {
            final no = sink.takeNo();
            final meaning = ko.isNotEmpty ? ko : '(한국어 해석을 보고 영어 문장을 쓰세요)';
            doc.beginKeepBlock();
            doc.writeItemStem(no, '아래 해석에 맞는 영어 문장을 쓰세요.', score: _scoreOf(q));
            doc.paragraph('해석: $meaning');
            doc.paragraph('답: ______________________________');
            doc.endKeepBlock();
            final opts = _optionsOf(q);
            final ci = _correctIndex(q, opts.isEmpty ? 1 : opts.length);
            final english = opts.isNotEmpty
                ? opts[ci.clamp(0, opts.length - 1)]
                : (idx != null && idx >= 0 && idx < sharedSentences.length
                    ? sharedSentences[idx]
                    : '');
            sink.add(no, english, _explainOf(q));
            continue;
          }
          doc.heading3('문제 ${i + 1}');
          if (ko.isNotEmpty) {
            doc.paragraph('해석: $ko');
          } else {
            doc.paragraph('해석: (한국어 해석을 보고 영어 문장을 쓰세요)');
          }
          doc.paragraph('답: ______________________________');
          doc.blank();
          final opts = _optionsOf(q);
          final ci = _correctIndex(q, opts.isEmpty ? 1 : opts.length);
          final english = opts.isNotEmpty
              ? opts[ci.clamp(0, opts.length - 1)]
              : (idx != null && idx >= 0 && idx < sharedSentences.length
                  ? sharedSentences[idx]
                  : '');
          if (english.isNotEmpty) {
            ans.add('${i + 1}-$english');
          }
          _appendExplanation(
            explanationLines,
            'SET $setNo 작문 배열 ${i + 1}',
            q,
          );
        }
        if (ans.isNotEmpty) {
          answerLines.add('SET $setNo 작문 배열: ${ans.join('  ')}');
        }
        doc.divider();
      }
    }

    // ── SET: 무관한 문장 (①~⑤) ──
    if (keys.contains('irrelevant_sentence') && sharedSentences.length >= 3) {
      // 문장 DB 문항이 최신이면 그것을, 아니면(구버전·DB 없음) 예전 로컬 방식(5문장 이상)을 쓴다.
      final irrBank = bankMap['irrelevant_sentence'];
      final dbMaps = SentenceDb.isCurrent(irrBank, sharedSentences)
          ? AiProblemBankUtils.questionsFromBank(irrBank)
          : const <Map<String, dynamic>>[];
      final maps = dbMaps.isNotEmpty
          ? dbMaps
          : (sharedSentences.length >= 5
                ? _buildIrrelevantSentenceQuestions(sharedSentences, maxCount: 3)
                : <Map<String, dynamic>>[]);
      if (maps.isNotEmpty) {
        setNo++;
        if (sink == null) {
          doc.heading2('SET $setNo  무관한 문장');
        }
        doc.paragraph('※ 글의 흐름과 관계 없는 문장을 고르세요.');
        doc.blank();
        final ans = <String>[];
        for (var i = 0; i < maps.length; i++) {
          final q = maps[i];
          if (sink != null) {
            final optCount = _optionsOf(q).length.clamp(2, 5);
            final ci = _correctIndex(q, optCount);
            final mark = GrammarQuizUtils.markers[ci.clamp(0, optCount - 1)];
            _writeExamMcq(
              sink,
              stem: '글의 흐름과 관계 없는 문장을 고르세요.',
              answer: mark,
              explain: _explainOf(q),
              score: _scoreOf(q),
              writePassage: (d) {
                if (_writeSpannedPassage(d, q)) return;
                final display = (q['displayPassage'] ?? '').toString();
                for (final line in display.split('\n')) {
                  if (line.trim().isNotEmpty) d.paragraph(line.trim());
                }
              },
              options: GrammarQuizUtils.markers.take(optCount).toList(),
            );
            continue;
          }
          doc.heading3('문제 ${i + 1}');
          doc.paragraph('【지문】', bold: true);
          if (!_writeSpannedPassage(doc, q)) {
            final display = (q['displayPassage'] ?? '').toString();
            for (final line in display.split('\n')) {
              if (line.trim().isNotEmpty) doc.paragraph(line.trim());
            }
          }
          doc.blank();
          doc.paragraph('【문제: 글의 흐름과 관계 없는 문장을 고르세요.】', bold: true);
          final optCount = _optionsOf(q).length.clamp(2, 5);
          doc.paragraph('【번호】 ${GrammarQuizUtils.markers.take(optCount).join('  ')}');
          doc.blank();
          final ci = _correctIndex(q, optCount);
          final mark = GrammarQuizUtils.markers[ci.clamp(0, optCount - 1)];
          ans.add('${i + 1}-$mark');
          _appendExplanation(
            explanationLines,
            'SET $setNo 무관 문장 ${i + 1} ($mark)',
            q,
          );
        }
        answerLines.add('SET $setNo 무관 문장: ${ans.join('  ')}');
        doc.divider();
      }
    }

    // ── 기타 AI 유형 (남은 키) ──
    final handled = {
      ...titleKeys,
      ...contentKeys,
      'grammar',
      'vocab_transform',
      'writing_card',
      'reorder',
      'insertion',
      'word_arrangement',
      'irrelevant_sentence',
    };
    for (final k in keys) {
      if (handled.contains(k)) continue;
      var qs = problemSets[k];
      if (qs == null || qs.isEmpty) {
        qs = AiBankQuestionResolver.resolvedQuestions(
          k,
          bankMap[k],
          maxCount: 8,
        );
      }
      if (qs.isEmpty) continue;

      setNo++;
      if (sink == null) {
        doc.heading2('SET $setNo  ${_typeLabel(k)}');
      }
      if (includePassage && sink == null) {
        _writePassageBlock(
                doc,
                passage,
                includePassage: true,
                sentencesOverride: sharedSentences,
              );
        doc.blank();
      }
      final ans = <String>[];
      for (var i = 0; i < qs.length; i++) {
        final q = qs[i];
        if (sink != null) {
          final opts = _optionsOf(q);
          final answer = opts.isEmpty
              ? ''
              : EnglishDocxBuilder.choiceMarker(_correctIndex(q, opts.length).clamp(0, 4));
          _writeExamMcq(
            sink,
            stem: _questionText(q),
            answer: answer,
            explain: _explainOf(q),
            score: _scoreOf(q),
            writePassage: (d) {
              if (_writeSpannedPassage(d, q)) return;
              final display = (q['displayPassage'] ?? '').toString().trim();
              if (display.isNotEmpty && display != _questionText(q)) {
                for (final line in display.split('\n')) {
                  if (line.trim().isNotEmpty) d.paragraph(line.trim());
                }
              }
            },
            options: opts,
          );
          if (opts.isEmpty) {
            // fill-in already handled if we add trailing; write a blank after
          }
          continue;
        }
        doc.paragraph('${i + 1}. ${_questionText(q)}', bold: true);
        if (!_writeSpannedPassage(doc, q)) {
          final display = (q['displayPassage'] ?? '').toString().trim();
          if (display.isNotEmpty && display != _questionText(q)) {
            for (final line in display.split('\n')) {
              if (line.trim().isNotEmpty) doc.paragraph(line.trim());
            }
          }
        }
        final opts = _optionsOf(q);
        for (var j = 0; j < opts.length; j++) {
          doc.paragraph('   ${String.fromCharCode(65 + j)}. ${opts[j]}');
        }
        if (opts.isEmpty) {
          doc.paragraph('   답: ________________________');
        }
        doc.blank();
        if (opts.isNotEmpty) {
          final ci = _correctIndex(q, opts.length);
          final letter = String.fromCharCode(65 + ci.clamp(0, 25));
          ans.add('${i + 1}-$letter');
          _appendExplanation(
            explanationLines,
            'SET $setNo ${_typeLabel(k)} ${i + 1} ($letter)',
            q,
          );
        } else {
          _appendExplanation(
            explanationLines,
            'SET $setNo ${_typeLabel(k)} ${i + 1}',
            q,
          );
        }
      }
      if (ans.isNotEmpty) {
        answerLines.add('SET $setNo ${_typeLabel(k)}: ${ans.join('  ')}');
      }
      doc.divider();
    }

    if (includeAnswers && sink != null && sink.answers.isNotEmpty) {
      _writeExamAnswerSection(doc, sink);
    } else if (includeAnswers && answerLines.isNotEmpty) {
      doc.heading2('정답');
      for (final line in answerLines) {
        doc.paragraph(line);
      }
      if (explanationLines.isNotEmpty) {
        doc.blank();
        doc.heading2('해설');
        for (final line in explanationLines) {
          doc.paragraph(line);
          doc.blank();
        }
      }
    }

    doc.writeClosingNotice(
      MorpheClosingNotice.englishProblem(unitTitle: title),
    );

    final safe =
        fileName ?? '${title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}_문제지.docx';
    return doc.save(fileName: safe, directory: directory);
  }

  static int? _scoreOf(Map<String, dynamic>? q) {
    if (q == null) return null;
    for (final key in ['score', 'points', '배점']) {
      final v = q[key];
      if (v is int && v > 0) return v;
      if (v is num && v.toDouble() > 0) return v.round();
      final parsed = int.tryParse('${v ?? ''}'.trim());
      if (parsed != null && parsed > 0) return parsed;
    }
    return null;
  }

  static String _explainOf(Map<String, dynamic> q, [String fallback = '']) {
    final expl = (q['explanation'] ?? q['reason'] ?? '').toString().trim();
    return expl.isEmpty ? fallback : expl;
  }

  static void _writeExamMcq(
    _ExamSink sink, {
    required String stem,
    required String answer,
    String explain = '',
    int? score,
    void Function(EnglishDocxBuilder doc)? writePassage,
    List<String> options = const [],
  }) {
    final no = sink.takeNo();
    final doc = sink.doc;
    doc.beginKeepBlock();
    doc.writeItemStem(no, stem, score: score);
    if (writePassage != null) {
      doc.beginPassageBox();
      writePassage(doc);
      doc.endPassageBox();
    }
    if (options.isNotEmpty) doc.writeChoices(options);
    doc.endKeepBlock();
    sink.add(no, answer, explain);
  }

  static void _writeExamAnswerSection(EnglishDocxBuilder doc, _ExamSink sink) {
    doc.endTwoColumnForSingleColumn();
    doc.heading2('정답 및 해설');
    doc.beginAnswerTable();
    for (var i = 0; i < sink.answers.length; i++) {
      final row = sink.answers[i];
      doc.answerTableRow(
        '${row.no}',
        row.answer,
        row.explain,
        alt: i.isOdd,
      );
    }
    doc.endAnswerTable();
  }

  /// Shared reading passage: continuous clean paragraph(s), never Arabic 1. 2. 3.
  static void _writePassageBlock(
    EnglishDocxBuilder doc,
    EnglishPassage passage, {
    required bool includePassage,
    List<String>? sentencesOverride,
  }) {
    if (!includePassage) return;
    _writeContinuousPassage(
      doc,
      sentencesOverride ?? passage.sentences,
      fallbackDisplayText: passage.displayText,
    );
  }

  /// Join sentences into continuous paragraph(s) under 【지문】 (no 1. 2. 3.).
  static void _writeContinuousPassage(
    EnglishDocxBuilder doc,
    List<String> sentences, {
    String? fallbackDisplayText,
  }) {
    doc.paragraph('【지문】', bold: true);
    final parts = sentences
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      final t = (fallbackDisplayText ?? '').trim().replaceAll('\n', ' ');
      if (t.isNotEmpty) doc.paragraph(t);
      return;
    }
    const chunk = 5;
    for (var i = 0; i < parts.length; i += chunk) {
      final end = (i + chunk < parts.length) ? i + chunk : parts.length;
      doc.paragraph(parts.sublist(i, end).join(' '));
    }
  }

  /// Apply grammar-trap wording onto original sentences (student-visible grammar base).
  // ignore: unused_element
  static List<String> _grammarBasedSentences(
    List<String> original,
    List<Map<String, dynamic>> grammarQs,
  ) {
    if (original.isEmpty || grammarQs.isEmpty) {
      return List<String>.from(original);
    }
    final out = List<String>.from(original);
    final markerStrip = RegExp(r'^[①②③④⑤]\s*');

    for (final q in grammarQs) {
      final indices = (q['orderedSentenceIndices'] as List?)
          ?.map((e) => (e as num).toInt())
          .toList();
      final trapPos = (q['correctIndex'] as num?)?.toInt() ?? 0;
      final wrong = (q['wrongSentence'] ?? '').toString().trim();

      if (indices != null &&
          indices.isNotEmpty &&
          wrong.isNotEmpty &&
          trapPos >= 0 &&
          trapPos < indices.length) {
        final si = indices[trapPos];
        if (si >= 0 && si < out.length) {
          out[si] = wrong;
        }
        continue;
      }

      final display = (q['displayPassage'] ?? '').toString();
      if (display.isEmpty) {
        final spans = q['passageSpans'];
        if (spans is List && spans.isNotEmpty && indices != null) {
          final buf = StringBuffer();
          final lines = <String>[];
          for (final raw in spans) {
            if (raw is! Map) continue;
            final t = (raw['t'] ?? '').toString();
            if (t == '\n') {
              final line = buf.toString().trim();
              if (line.isNotEmpty) lines.add(line);
              buf.clear();
              continue;
            }
            buf.write(t);
          }
          final last = buf.toString().trim();
          if (last.isNotEmpty) lines.add(last);
          for (var i = 0; i < lines.length && i < indices.length; i++) {
            final si = indices[i];
            if (si >= 0 && si < out.length && lines[i].isNotEmpty) {
              out[si] = lines[i];
            }
          }
        }
        continue;
      }

      final lines = display
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .map((l) => l.replaceFirst(markerStrip, ''))
          .toList();
      if (indices != null && indices.isNotEmpty) {
        for (var i = 0; i < lines.length && i < indices.length; i++) {
          final si = indices[i];
          if (si >= 0 && si < out.length && lines[i].isNotEmpty) {
            out[si] = lines[i];
          }
        }
      } else if (lines.length == out.length) {
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].isNotEmpty) out[i] = lines[i];
        }
      }
    }
    return out;
  }

  static String _koreanMeaningFor(
    EnglishPassage passage,
    Map<String, dynamic> q, {
    int? sentenceIndex,
  }) {
    for (final key in [
      'localized_hint',
      'korean',
      'translation',
      'meaning',
      'koreanTranslation',
      'hint_ko',
    ]) {
      final v = (q[key] ?? '').toString().trim();
      if (v.isNotEmpty) return v;
    }
    final kos = passage.koreanTranslations;
    final idx = sentenceIndex ?? (q['sentenceIndex'] as num?)?.toInt();
    if (kos != null && idx != null && idx >= 0 && idx < kos.length) {
      final k = kos[idx].trim();
      if (k.isNotEmpty) return k;
    }
    return '';
  }

  static bool _looksMostlyKorean(String text) {
    final t = text.trim();
    if (t.isEmpty) return false;
    var hangul = 0;
    var latin = 0;
    for (final r in t.runes) {
      if (r >= 0xAC00 && r <= 0xD7A3) {
        hangul++;
      } else if ((r >= 0x41 && r <= 0x5A) || (r >= 0x61 && r <= 0x7A)) {
        latin++;
      }
    }
    return hangul > 0 && hangul >= latin;
  }

  /// (text, isTrue, reason/explanation) for O/X
  static List<(String, bool, String)> _titleTfItems(dynamic bank, {int seed = 0}) {
    if (bank is Map && SentenceDb.isVersioned(bank)) {
      return SentenceDbBuilders.titleTf(Map<String, dynamic>.from(bank), seed: seed);
    }
    final out = <(String, bool, String)>[];
    if (bank is Map) {
      for (final e in (bank['good'] as List? ?? const [])) {
        if (e is Map) {
          final t = (e['title'] ?? e['text'] ?? '').toString().trim();
          final why =
              (e['reason'] ?? e['explanation'] ?? '').toString().trim();
          if (t.isNotEmpty) out.add((t, true, why));
        } else {
          final t = e.toString().trim();
          if (t.isNotEmpty) out.add((t, true, ''));
        }
      }
      for (final e in (bank['bad'] as List? ?? const [])) {
        if (e is Map) {
          final t = (e['title'] ?? e['text'] ?? '').toString().trim();
          final why =
              (e['reason'] ?? e['explanation'] ?? '').toString().trim();
          if (t.isNotEmpty) out.add((t, false, why));
        } else {
          final t = e.toString().trim();
          if (t.isNotEmpty) out.add((t, false, ''));
        }
      }
    }
    // 시드 셔플: O/X가 규칙적으로 교대하거나 한쪽이 몰리지 않게 섞는다.
    return _seededMixTf(out, seed);
  }

  /// 문자열에서 항상 같은 값이 나오는 시드(같은 지문을 다시 내보내도 문제·정답이 어긋나지 않게).
  static int _stableSeed(String s) {
    var h = 17;
    for (final u in s.codeUnits) {
      h = (h * 31 + u) & 0x7fffffff;
    }
    return h;
  }

  static int _maxRunTf(List<(String, bool, String)> items) {
    var best = 0, run = 0;
    bool? prev;
    for (final e in items) {
      run = (prev == e.$2) ? run + 1 : 1;
      prev = e.$2;
      if (run > best) best = run;
    }
    return best;
  }

  static bool _isAlternatingTf(List<(String, bool, String)> items) {
    if (items.length < 6) return false;
    for (var i = 1; i < items.length; i++) {
      if (items[i].$2 == items[i - 1].$2) return false;
    }
    return true;
  }

  /// O 비율 40~60%, 규칙 패턴(OXOX 등)·같은 답 연속을 피해 섞는다 (AnswerBalancer).
  static List<(String, bool, String)> _seededMixTf(
    List<(String, bool, String)> items,
    int seed,
  ) {
    if (items.length <= 2) return items;
    final goods = [for (final e in items) if (e.$2) e];
    final bads = [for (final e in items) if (!e.$2) e];
    if (goods.isEmpty || bads.isEmpty) return items;
    final mixed = AnswerBalancer.mixTf<(String, bool, String)>(
      goods,
      bads,
      seed: seed,
    );
    return [for (final m in mixed) (m.$1.$1, m.$2, m.$1.$3)];
  }
  static List<(String, bool, String)> _contentTfItems(dynamic bank, {int seed = 0}) {
    if (bank is Map && SentenceDb.isVersioned(bank)) {
      return SentenceDbBuilders.contentTf(Map<String, dynamic>.from(bank), seed: seed);
    }
    final out = <(String, bool, String)>[];
    if (bank is Map) {
      final correct =
          bank['correct'] as List? ?? bank['good'] as List? ?? const [];
      final incorrect =
          bank['incorrect'] as List? ?? bank['bad'] as List? ?? const [];
      for (final e in correct) {
        if (e is Map) {
          final t = (e['text'] ?? e['title'] ?? '').toString().trim();
          final why =
              (e['explanation'] ?? e['reason'] ?? '').toString().trim();
          if (t.isNotEmpty) out.add((t, true, why));
        } else {
          final t = e.toString().trim();
          if (t.isNotEmpty) out.add((t, true, ''));
        }
      }
      for (final e in incorrect) {
        if (e is Map) {
          final t = (e['text'] ?? e['title'] ?? '').toString().trim();
          final why =
              (e['explanation'] ?? e['reason'] ?? '').toString().trim();
          if (t.isNotEmpty) out.add((t, false, why));
        } else {
          final t = e.toString().trim();
          if (t.isNotEmpty) out.add((t, false, ''));
        }
      }
    }
    return _seededMixTf(out, seed);
  }

  static List<Map<String, dynamic>> _grammarQuestions(
    EnglishPassage passage,
    dynamic bank,
  ) {
    return GrammarQuizUtils.buildQuestions(
      passage.sentences,
      bank,
      maxCount: GrammarQuizUtils.quizCountForPassage(passage.sentences),
    );
  }

  /// [passageSpans]가 있으면 밑줄 포함 렌더. 성공 시 true.
  static bool _writeSpannedPassage(
    EnglishDocxBuilder doc,
    Map<String, dynamic> q,
  ) {
    final spans = q['passageSpans'];
    if (spans is! List || spans.isEmpty) return false;
    doc.writePassageSpans(spans);
    return true;
  }

  static void _appendExplanation(
    List<String> explanationLines,
    String prefix,
    Map<String, dynamic> q,
  ) {
    final expl = (q['explanation'] ?? q['reason'] ?? '').toString().trim();
    if (expl.isEmpty) return;
    explanationLines.add('$prefix: $expl');
  }

  static void _writeGrammarPassage(EnglishDocxBuilder doc, Map<String, dynamic> q) {
    if (_writeSpannedPassage(doc, q)) return;
    // passageSpans 없을 때: displayPassage + errorPhrase로 트랩 구 밑줄 폴백
    final display = (q['displayPassage'] ?? '').toString().trim();
    final errorPhrase = (q['errorPhrase'] ?? '').toString().trim();
    final trapPos = (q['correctIndex'] as num?)?.toInt() ?? 0;
    if (display.isNotEmpty) {
      final trapMarker = GrammarQuizUtils.markers[trapPos.clamp(0, 4)];
      for (final line in display.split('\n')) {
        final t = line.trim();
        if (t.isEmpty) continue;
        if (errorPhrase.isNotEmpty &&
            (t.startsWith(trapMarker) ||
                t.toLowerCase().contains(errorPhrase.toLowerCase()))) {
          _writeLineWithUnderline(doc, t, errorPhrase);
        } else {
          doc.paragraph(t);
        }
      }
    } else {
      final indices = (q['orderedSentenceIndices'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[];
      final wrong = (q['wrongSentence'] ?? '').toString();
      final original = (q['originalSentence'] ?? '').toString();
      if (indices.isNotEmpty) {
        for (var m = 0; m < indices.length; m++) {
          final marker = GrammarQuizUtils.markers[m.clamp(0, 4)];
          final line = (m == trapPos && wrong.isNotEmpty)
              ? wrong
              : (m == trapPos ? original : '');
          if (line.isNotEmpty) {
            if (m == trapPos &&
                errorPhrase.isNotEmpty &&
                line.toLowerCase().contains(errorPhrase.toLowerCase())) {
              _writeLineWithUnderline(doc, '$marker $line', errorPhrase);
            } else {
              doc.paragraph('$marker $line');
            }
          } else {
            doc.paragraph('$marker (문장 ${indices[m] + 1})');
          }
        }
      }
    }
  }

  static void _writeGrammarSet(
    EnglishDocxBuilder doc,
    int setNo,
    Map<String, dynamic> q,
    List<String> answerLines,
    List<String> explanationLines, {
    _ExamSink? sink,
  }) {
    final ci = (q['correctIndex'] as num?)?.toInt() ?? 0;
    final mark = GrammarQuizUtils.markers[ci.clamp(0, 4)];
    if (sink != null) {
      _writeExamMcq(
        sink,
        stem: GrammarQuizUtils.defaultQuestion,
        answer: mark,
        explain: _explainOf(q),
        score: _scoreOf(q),
        writePassage: (d) => _writeGrammarPassage(d, q),
        options: GrammarQuizUtils.markers,
      );
      return;
    }
    doc.heading2('SET $setNo  문법 오류');
    doc.blank();
    doc.paragraph('【지문】', bold: true);

    _writeGrammarPassage(doc, q);

    doc.blank();
    doc.paragraph('【문제: ${GrammarQuizUtils.defaultQuestion}】', bold: true);
    doc.paragraph('【번호】 ①  ②  ③  ④  ⑤');
    doc.blank();

    answerLines.add('SET $setNo 문법: $mark');
    _appendExplanation(explanationLines, 'SET $setNo 문법 ($mark)', q);
  }

  /// 한 줄에서 [phrase] 구간에만 밑줄을 넣어 쓴다.
  static void _writeLineWithUnderline(
    EnglishDocxBuilder doc,
    String line,
    String phrase,
  ) {
    final lower = line.toLowerCase();
    final target = phrase.toLowerCase();
    final idx = lower.indexOf(target);
    if (idx < 0) {
      doc.paragraph(line);
      return;
    }
    final runs = <DocxTextRun>[];
    if (idx > 0) runs.add(DocxTextRun(line.substring(0, idx)));
    runs.add(
      DocxTextRun(
        line.substring(idx, idx + phrase.length),
        underline: true,
        bold: true,
      ),
    );
    if (idx + phrase.length < line.length) {
      runs.add(DocxTextRun(line.substring(idx + phrase.length)));
    }
    doc.paragraphRuns(runs);
  }

  static int _writeWritingCardSet(
    EnglishDocxBuilder doc,
    int setNo,
    List<String> answerLines,
    List<String> explanationLines,
    List<Map<String, dynamic>> wqs, {
    EnglishPassage? passage,
    _ExamSink? sink,
  }) {
    if (wqs.isEmpty) return setNo;
    setNo++;
    if (sink == null) {
      doc.heading2('SET $setNo  작문 카드');
      doc.paragraph('※ 한국어 해석만 보고 영어 구/절을 쓰세요. (영어 정답·카드는 정답란)');
      doc.blank();
    }
    final ans = <String>[];
    for (var i = 0; i < wqs.length; i++) {
      final q = wqs[i];
      final target =
          (q['target'] ?? q['answer'] ?? q['correctAnswer'] ?? '')
              .toString()
              .trim();

      var meaning = '';
      if (passage != null) {
        meaning = _koreanMeaningFor(passage, q);
      }
      if (meaning.isEmpty) {
        for (final key in [
          'localized_hint',
          'korean',
          'translation',
          'meaning',
          'koreanTranslation',
          'hint_ko',
        ]) {
          final v = (q[key] ?? '').toString().trim();
          if (v.isNotEmpty) {
            meaning = v;
            break;
          }
        }
      }
      if (meaning.isEmpty) {
        final prompt = _questionText(q);
        if (_looksMostlyKorean(prompt)) meaning = prompt;
      }

      if (sink != null) {
        final no = sink.takeNo();
        doc.beginKeepBlock();
        doc.writeItemStem(no, '아래 해석에 맞는 영어 구/절을 쓰세요.', score: _scoreOf(q));
        doc.paragraph('해석: ${meaning.isNotEmpty ? meaning : '(한국어 해석을 보고 영어를 쓰세요)'}');
        doc.paragraph('답: ______________________________');
        doc.endKeepBlock();
        sink.add(no, target, _explainOf(q));
        continue;
      }
      doc.heading3('문제 ${i + 1}');
      if (meaning.isNotEmpty) {
        doc.paragraph('해석: $meaning');
      } else {
        doc.paragraph('해석: (한국어 해석을 보고 영어를 쓰세요)');
      }
      // Student sheet: Korean only — no English prompt / card pool.
      doc.paragraph('답: ______________________________');
      doc.blank();
      if (target.isNotEmpty) ans.add('${i + 1}-$target');
      _appendExplanation(explanationLines, 'SET $setNo 작문 ${i + 1}', q);
    }
    if (ans.isNotEmpty) {
      answerLines.add('SET $setNo 작문: ${ans.join('  ')}');
    }
    doc.divider();
    return setNo;
  }

  static List<Map<String, dynamic>> _buildWordArrangementQuestions(
    List<String> sentences, {
    int maxCount = 4,
  }) {
    final rnd = Random();
    final out = <Map<String, dynamic>>[];
    final used = <int>{};
    var guard = 0;
    while (out.length < maxCount && guard < 40) {
      guard++;
      final q = WordArrangementQuizUtils.pickForSentences(
        sentences,
        random: rnd,
        excludeIndices: used,
      );
      if (q == null) break;
      final idx = (q['sentenceIndex'] as num?)?.toInt();
      if (idx != null) used.add(idx);
      out.add(q);
    }
    return out;
  }

  /// [pool]의 값을 한 바퀴씩 섞어 번갈아 소진한다(정답 위치가 한쪽에 몰리지 않게).
  static List<int> _balancedPositions(int count, List<int> pool, Random rnd) {
    final out = <int>[];
    while (out.length < count) {
      out.addAll(List<int>.from(pool)..shuffle(rnd));
    }
    return out.take(count).toList();
  }

  /// 연속 5문장 중 1문을 창 밖 문장으로 바꿔 「무관한 문장」 ①~⑤ 출제.
  static List<Map<String, dynamic>> _buildIrrelevantSentenceQuestions(
    List<String> sentences, {
    int maxCount = 3,
  }) {
    if (sentences.length < 5) return [];
    final rnd = Random();
    final out = <Map<String, dynamic>>[];
    final maxStart = sentences.length - 5;
    // 정답 위치(②~⑤)를 한 바퀴씩 섞어 소진: 문항 수가 적어도 한쪽으로 몰리지 않게 한다.
    final trapOrder = _balancedPositions(maxCount, const [1, 2, 3, 4], rnd);

    for (var i = 0; i < maxCount && i <= maxStart; i++) {
      final start = (i * 2) % (maxStart + 1);
      final window = sentences.sublist(start, start + 5);
      final trapPos = trapOrder[i];
      // 창 밖 문장 후보
      final outside = <String>[
        for (var j = 0; j < sentences.length; j++)
          if (j < start || j >= start + 5) sentences[j],
      ];
      if (outside.isEmpty) continue;
      final trap = outside[rnd.nextInt(outside.length)];
      final lines = <String>[];
      for (var m = 0; m < 5; m++) {
        final text = m == trapPos ? trap : window[m];
        lines.add('${GrammarQuizUtils.markers[m]} $text');
      }
      out.add({
        'displayPassage': lines.join('\n'),
        'question': '글의 흐름과 관계 없는 문장은?',
        'options': List<String>.from(GrammarQuizUtils.markers),
        'correctIndex': trapPos,
        'explanation':
            '${GrammarQuizUtils.markers[trapPos]} 문장은 앞뒤 문맥의 흐름과 어긋납니다.',
      });
    }
    return out;
  }

  static String _questionText(Map<String, dynamic> q) {
    for (final key in ['question', 'prompt', 'prompt_display', 'stem', 'sentence']) {
      final v = (q[key] ?? '').toString().trim();
      if (v.isNotEmpty) return v;
    }
    return '(문제)';
  }

  static List<String> _optionsOf(Map<String, dynamic> q) {
    final raw = q['options'];
    if (raw is! List) return const [];
    return raw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
  }

  static int _correctIndex(Map<String, dynamic> q, int optionCount) {
    final idx = q['correctIndex'];
    if (idx is int) return idx;
    if (idx is num) return idx.toInt();
    final parsed = int.tryParse('${q['correctIndex'] ?? ''}');
    if (parsed != null) return parsed;
    // letter answer
    final letter = (q['answer'] ?? q['correct'] ?? '').toString().trim().toUpperCase();
    if (letter.length == 1 && letter.codeUnitAt(0) >= 65 && letter.codeUnitAt(0) <= 90) {
      return letter.codeUnitAt(0) - 65;
    }
    return 0;
  }

  /// Backward-compatible single-passage export (used by production screen button).
  static Future<File> export({
    required EnglishPassage passage,
    required Map<String, List<Map<String, dynamic>>> problemSets,
    String? fileName,
    LayoutMode layout = LayoutMode.singleColumn,
    Map<String, String>? headerInfo,
    bool studentVersion = true,
  }) async {
    // Prefer clean single-column builder for practice sheets
    if (layout == LayoutMode.singleColumn) {
      return exportSelected(
        passage: passage,
        problemSets: problemSets,
        includeAnswers: true,
        fileName: fileName,
      );
    }
    return exportMulti(
      configs: [PassageTestConfig(passage: passage, problemSets: problemSets, isAuxiliary: false)],
      layout: layout,
      headerInfo: headerInfo,
      studentVersion: studentVersion,
      fileName: fileName,
    );
  }

  /// 여러 지문을 한 시험지로 묶는다. [layout]이 2단이면 수능형 표지·양단·정답표를 쓴다.
  static Future<File> exportMulti({
    required List<PassageTestConfig> configs,
    LayoutMode layout = LayoutMode.twoColumnExam,
    Map<String, String>? headerInfo,
    bool studentVersion = true,
    String? fileName,
    Directory? directory,
  }) async {
    if (configs.isEmpty) {
      throw ArgumentError('At least one passage config is required');
    }

    final firstTitle = configs.first.passage.title;
    final exam = layout == LayoutMode.twoColumnExam;
    final unit = configs.length == 1 ? firstTitle.trim() : '';
    final school = (headerInfo ?? const {})['school']?.trim() ?? '';
    final doc = EnglishDocxBuilder(
      title: firstTitle.trim().isEmpty ? '영어 시험지' : firstTitle.trim(),
      header: exam
          ? '모페스쿨 영어 실전 문제지'
          : (school.isEmpty ? '모페스쿨 영어 시험지' : school),
      headerRight: exam ? '영어 영역' : '',
      examPageFooter: exam,
      omitBodyFooterCredit: true,
    );
    if (exam) {
      doc.writeExamCover();
      doc.beginTwoColumnBody();
    } else {
      doc.heading1('영어 시험지');
      doc.blank();
    }

    final sink = _ExamSink(doc);
    final hasAux = configs.any((c) => c.isAuxiliary);

    for (final cfg in configs) {
      final passage = cfg.passage;
      final sentences = passage.sentences;
      if (cfg.isAuxiliary) {
        doc.paragraph('【부가 지문】 ${passage.title}', bold: true);
        doc.paragraph('(보조 자료 — 문제에서 별도로 지칭됨)');
      } else if (hasAux) {
        doc.paragraph('【지문】 ${passage.title}', bold: true);
      } else if (!exam && passage.title.trim().isNotEmpty) {
        doc.heading2(passage.title);
      }

      var wroteSharedPassage = false;
      cfg.problemSets.forEach((type, questions) {
        for (final q in questions) {
          final opts = _optionsOf(q);
          final stemRaw = _questionText(q);
          final stem = stemRaw.isEmpty ? _typeLabel(type) : stemRaw;
          final hasOwnPassage = (q['passageSpans'] is List &&
                  (q['passageSpans'] as List).isNotEmpty) ||
              (q['displayPassage'] ?? '').toString().trim().isNotEmpty;
          if (!wroteSharedPassage && !hasOwnPassage && sentences.isNotEmpty) {
            doc.beginPassageBox();
            _writeContinuousPassage(
              doc,
              sentences,
              fallbackDisplayText: passage.displayText,
            );
            doc.endPassageBox();
            wroteSharedPassage = true;
          }
          final answer = opts.isEmpty
              ? ''
              : EnglishDocxBuilder.choiceMarker(
                  _correctIndex(q, opts.length).clamp(0, 4),
                );
          _writeExamMcq(
            sink,
            stem: stem,
            answer: answer,
            explain: _explainOf(q),
            score: _scoreOf(q),
            writePassage: hasOwnPassage
                ? (d) {
                    if (_writeSpannedPassage(d, q)) return;
                    final display =
                        (q['displayPassage'] ?? '').toString().trim();
                    if (display.isNotEmpty && display != stem) {
                      for (final line in display.split('\n')) {
                        if (line.trim().isNotEmpty) d.paragraph(line.trim());
                      }
                    }
                  }
                : null,
            options: opts,
          );
        }
      });
    }

    if (sink.answers.isNotEmpty) {
      if (exam) {
        _writeExamAnswerSection(doc, sink);
      } else {
        doc.pageBreak();
        doc.heading2('정답 및 해설');
        doc.beginAnswerTable();
        for (var i = 0; i < sink.answers.length; i++) {
          final row = sink.answers[i];
          doc.answerTableRow('${row.no}', row.answer, row.explain, alt: i.isOdd);
        }
        doc.endAnswerTable();
      }
    }

    doc.writeClosingNotice(
      MorpheClosingNotice.englishExamSheet(
        unitTitle: unit.isEmpty ? null : unit,
      ),
    );
    final safeFileName = fileName ??
        '${firstTitle.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')}_시험지.docx';
    return doc.save(fileName: safeFileName, directory: directory);
  }

  static String _typeLabel(String key) {
    switch (key) {
      case 'title':
        return '주제 찾기';
      case 'title_ko':
        return '주제 찾기 (한글)';
      case 'title_en':
        return '주제 찾기 (영어)';
      case 'grammar':
        return '문법 오류 찾기';
      case 'content_ko':
        return '내용 일치 (한글)';
      case 'content_en':
        return '내용 일치 (영어)';
      case 'vocab_transform':
        return '어휘 변형 찾기';
      case 'writing_card':
        return '작문 카드';
      case 'vocab':
        return '어휘력 강화';
      case 'reorder':
        return '문장 순서';
      case 'insertion':
        return '문장 삽입';
      case 'word_arrangement':
        return '작문 배열';
      case 'irrelevant_sentence':
        return '무관한 문장';
      default:
        return key;
    }
  }

}
