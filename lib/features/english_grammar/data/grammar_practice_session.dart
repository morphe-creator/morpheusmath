import 'dart:math';

import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_early_bank.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

const grammarPracticePerType = 5;

/// 작문만.
const grammarComposeOnlyIds = {
  'E-GR-B-00-P',
  'E-GR-B-01-P',
  'E-GR-B-02-P',
  'E-GR-B-01B-P',
  'E-GR-B-03-P',
  'E-GR-B-04-P',
  'E-GR-B-05-P',
  'E-GR-B-06-P',
  'E-GR-B-07-P',
  'E-GR-B-08-P',
  'E-GR-B-08B-P',
  'E-GR-B-09-P',
  'E-GR-B-10-P',
  'E-GR-B-10B-P',
  'E-GR-B-11-P',
  'E-GR-B-11B-P',
  'E-GR-B-11C-P',
  'E-GR-B-11D-P',
  'E-GR-B-11E-P',
  'E-GR-B-13-P',
  'E-GR-B-14-P',
  'E-GR-B-14B-P',
  'E-GR-B-14C-P',
  'E-GR-B-14D-P',
  'E-GR-B-14E-P',
  'E-GR-B-15-P',
  'E-GR-B-15B-P',
  'E-GR-B-17-P',
  'E-GR-B-18-P',
  'E-GR-B-19-P',
  'E-GR-B-20-P',
  'E-GR-B-20B-P',
  'E-GR-B-20C-P',
  'E-GR-B-21-P',
  'E-GR-B-21B-P',
  'E-GR-B-21C-P',
  'E-GR-B-21D-P',
  'E-GR-B-21E-P',
  'E-GR-B-W',
  'E-GR-D-46-P',
  'E-GR-D-47-P',
  'E-GR-D-48-P',
  'E-GR-D-48B-P',
  'E-GR-D-49-P',
  'E-GR-D-49B-P',
  'E-GR-D-49C-P',
  'E-GR-D-50-P',
  'E-GR-D-51-P',
  'E-GR-D-52-P',
  'E-GR-D-52B-P',
  'E-GR-D-52C-P',
  'E-GR-D-52D-P',
  'E-GR-D-52E-P',
  'E-GR-D-52F-P',
  'E-GR-D-52G-P',
  'E-GR-D-52H-P',
  'E-GR-D-52I-P',
  'E-GR-D-52J-P',
  'E-GR-D-52K-P',
  'E-GR-D-52L-P',
  'E-GR-D-52M-P',
  'E-GR-D-52N-P',
  'E-GR-D-52O-P',
  'E-GR-D-52P-P',
  'E-GR-D-52Q-P',
  'E-GR-D-52R-P',
  'E-GR-D-52S-P',
  'E-GR-D-52T-P',
  'E-GR-D-52U-P',
  'E-GR-D-52V-P',
  'E-GR-D-52W-P',
  'E-GR-D-52X-P',
  'E-GR-D-52Y-P',
  'E-GR-D-52Z-P',
  'E-GR-D-53-P',
  'E-GR-D-53B-P',
  'E-GR-D-53C-P',
  'E-GR-D-54-P',
  'E-GR-D-54B-P',
  'E-GR-D-55-P',
  'E-GR-D-56-P',
  'E-GR-D-57-P',
  'E-GR-D-57B-P',
  'E-GR-D-58-P',
  'E-GR-D-58B-P',
  'E-GR-D-59-P',
  'E-GR-D-59B-P',
};

/// 개념이해 캡스톤만 객관식 유지.
const grammarInterpretOnlyIds = {
  'E-GR-B-Q',
  'E-GR-B-ARTB-P',
  'E-GR-B-NOUN-P',
  'E-GR-B-FIVE-P',
  'E-GR-B-PREP-P',
  'E-GR-B-QTY-P',
};

bool grammarPracticeIsComposeOnly(String levelId) =>
    grammarComposeOnlyIds.contains(levelId);

List<GrammarPracticeItem> samplePracticeFor(String levelId, {Random? random}) {
  final rng = random ?? Random();
  final bank = practiceBankFor(levelId);

  List<GrammarPracticeItem> take(GrammarPracticeKind kind, int n) {
    final pool = bank.where((item) => item.kind == kind).toList()..shuffle(rng);
    return balanceGrammarPracticeItemsForDisplay(pool.take(n));
  }

  /// 작문이 모자라면 문장완성 → 해석 순으로 채운다.
  List<GrammarPracticeItem> writingFirst({int writing = 8, int interpret = 2}) {
    final out = <GrammarPracticeItem>[
      ...take(GrammarPracticeKind.compose, writing),
    ];
    if (out.length < writing) {
      out.addAll(take(GrammarPracticeKind.complete, writing - out.length));
    }
    if (interpret > 0) {
      out.addAll(take(GrammarPracticeKind.interpret, interpret));
    }
    if (out.isEmpty) {
      out.addAll(take(GrammarPracticeKind.interpret, grammarPracticePerType));
    }
    return List<GrammarPracticeItem>.unmodifiable(out);
  }

  // B-06: 초반 5 = 전치사구 없는 쪽 임의 / 후반 5 = 전치사구 있는 쪽 임의
  final eval = grammarEvalSpecFor(levelId);
  if (eval != null) {
    return sampleEvalPractice(
      bank: bank,
      areas: eval.areas,
      n: eval.sessionCount,
      rng: rng,
    );
  }
  if (levelId == 'E-GR-B-06-P') {
    List<GrammarPracticeItem> takeFrom(List<GrammarPracticeItem> pool, int n) {
      final shuffled = List<GrammarPracticeItem>.from(pool)..shuffle(rng);
      return balanceGrammarPracticeItemsForDisplay(shuffled.take(n));
    }

    final bare = takeFrom(b06PracticeBankBare, 5);
    final withPrep = takeFrom(b06PracticeBankWithPrep, 5);
    return List<GrammarPracticeItem>.unmodifiable([...bare, ...withPrep]);
  }
  if (grammarPracticeIsComposeOnly(levelId)) {
    final composed = take(GrammarPracticeKind.compose, 10);
    if (composed.isNotEmpty) return composed;
    final completed = take(GrammarPracticeKind.complete, 10);
    if (completed.isNotEmpty) return completed;
    return take(GrammarPracticeKind.interpret, grammarPracticePerType);
  }
  if (grammarInterpretOnlyIds.contains(levelId)) {
    return take(GrammarPracticeKind.interpret, 10);
  }
  return writingFirst();
}
