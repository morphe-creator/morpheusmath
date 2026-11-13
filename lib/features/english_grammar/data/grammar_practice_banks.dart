import 'package:morpheusmath/features/english_grammar/data/grammar_practice_apply_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_article_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_article_zero_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_noun_kinds_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_five_patterns_intro_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_prep_phrase_intro_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_qty_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_agreement_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_early_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_gerund_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_participle_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_tense_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_phrasal_verb_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_modal1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_modal2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive4_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive5_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive6_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_capstone_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_infinitive_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_causative_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_perception_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_eval_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_eval2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_coord_conj_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_coord_conj2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_coord_conj3_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_coord_conj4_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_adv_clause2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_noun_clause1_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_noun_clause2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_noun_clause3_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_conj_summary_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_relative1_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_relative2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_relative3_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_relative4_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_relative5_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_rel_adv1_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_rel_adv2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_rel_summary_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_participle_clause1_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_participle_clause2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_participle_clause3_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_participle_summary_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_comparison1_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_comparison2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_comparison3_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_comparison_summary_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_conditional1_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_conditional2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_conditional3_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_conditional_summary_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_inversion1_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_inversion2_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_emphasis_neg_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_inv_emph_neg_summary_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_perf_prog_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_reported_speech_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_that_roles_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_that_what_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_to_v_gerund_bank.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_verb_vs_verbal_bank.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

List<GrammarPracticeItem> practiceBankFor(String levelId) {
  return balanceGrammarPracticeItemsForDisplay(_rawPracticeBankFor(levelId));
}

/// 원문 문제은행은 보존하고, 앱·워크시트·대결이 함께 사용하는 공개
/// 경계에서 객관식 정답 위치를 단원 순번 기준으로 확정한다.
List<GrammarPracticeItem> _rawPracticeBankFor(String levelId) {
  return switch (levelId) {
    'E-GR-B-00-P' => b00PracticeBank,
    'E-GR-B-01-P' => b01PracticeBank,
    'E-GR-B-01B-P' => b01bPracticeBank,
    'E-GR-B-ART-P' => bartPracticeBank,
    'E-GR-B-ARTB-P' => bartbPracticeBank,
    'E-GR-B-NOUN-P' => bnounPracticeBank,
    'E-GR-B-FIVE-P' => bfivePracticeBank,
    'E-GR-B-PREP-P' => bprepPracticeBank,
    'E-GR-B-QTY-P' => bqtyPracticeBank,
    'E-GR-B-02-P' => b02PracticeBank,
    'E-GR-B-03-P' => b03PracticeBank,
    'E-GR-B-04-P' => b04PracticeBank,
    'E-GR-B-05-P' => b05PracticeBank,
    'E-GR-B-06-P' => b06PracticeBank,
    'E-GR-B-07-P' => b07PracticeBank,
    'E-GR-B-08-P' => b08PracticeBank,
    'E-GR-B-08B-P' => b08bPracticeBank,
    'E-GR-B-09-P' => b09PracticeBank,
    'E-GR-B-10-P' => b10PracticeBank,
    'E-GR-B-10B-P' => b10bPracticeBank,
    'E-GR-B-11-P' => b11PracticeBank,
    'E-GR-B-11B-P' => b11bPracticeBank,
    'E-GR-B-11C-P' => b11cPracticeBank,
    'E-GR-B-11D-P' => b11dPracticeBank,
    'E-GR-B-11E-P' => b11ePracticeBank,
    'E-GR-B-12-P' => b12PracticeBank,
    'E-GR-B-13-P' => b13PracticeBank,
    'E-GR-B-14-P' => b14PracticeBank,
    'E-GR-B-14B-P' => b14bPracticeBank,
    'E-GR-B-14C-P' => b14cPracticeBank,
    'E-GR-B-14D-P' => b14dPracticeBank,
    'E-GR-B-14E-P' => b14ePracticeBank,
    'E-GR-B-15-P' => b15PracticeBank,
    'E-GR-B-15B-P' => b15bPracticeBank,
    'E-GR-B-17-P' => b17PracticeBank,
    'E-GR-B-18-P' => b18PracticeBank,
    'E-GR-B-19-P' => b19PracticeBank,
    'E-GR-B-20-P' => b20PracticeBank,
    'E-GR-B-20B-P' => b20bPracticeBank,
    'E-GR-B-20C-P' => b20cPracticeBank,
    'E-GR-B-21-P' => b21PracticeBank,
    'E-GR-B-21B-P' => b21bPracticeBank,
    'E-GR-B-21C-P' => b21cPracticeBank,
    'E-GR-B-21D-P' => b21dPracticeBank,
    'E-GR-B-21E-P' => b21ePracticeBank,
    'E-GR-B-Q' => bqPracticeBank,
    'E-GR-B-W' => bwPracticeBank,
    'E-GR-D-46-P' => d46PracticeBank,
    'E-GR-D-47-P' => d47PracticeBank,
    'E-GR-D-48-P' => d48PracticeBank,
    'E-GR-D-48B-P' => d48bPracticeBank,
    'E-GR-D-49-P' => d49PracticeBank,
    'E-GR-D-49B-P' => d49bPracticeBank,
    'E-GR-D-49C-P' => d49cPracticeBank,
    'E-GR-D-50-P' => d50PracticeBank,
    'E-GR-D-51-P' => d51PracticeBank,
    'E-GR-D-52-P' => d52PracticeBank,
    'E-GR-D-52B-P' => d52bPracticeBank,
    'E-GR-D-52C-P' => d52cPracticeBank,
    'E-GR-D-52D-P' => d52dPracticeBank,
    'E-GR-D-52E-P' => d52ePracticeBank,
    'E-GR-D-52F-P' => d52fPracticeBank,
    'E-GR-D-52G-P' => d52gPracticeBank,
    'E-GR-D-52H-P' => d52hPracticeBank,
    'E-GR-D-52I-P' => d52iPracticeBank,
    'E-GR-D-52J-P' => d52jPracticeBank,
    'E-GR-D-52K-P' => d52kPracticeBank,
    'E-GR-D-52L-P' => d52lPracticeBank,
    'E-GR-D-52M-P' => d52mPracticeBank,
    'E-GR-D-52N-P' => d52nPracticeBank,
    'E-GR-D-52O-P' => d52oPracticeBank,
    'E-GR-D-52P-P' => d52pPracticeBank,
    'E-GR-D-52Q-P' => d52qPracticeBank,
    'E-GR-D-52R-P' => d52rPracticeBank,
    'E-GR-D-52S-P' => d52sPracticeBank,
    'E-GR-D-52T-P' => d52tPracticeBank,
    'E-GR-D-52U-P' => d52uPracticeBank,
    'E-GR-D-52V-P' => d52vPracticeBank,
    'E-GR-D-52W-P' => d52wPracticeBank,
    'E-GR-D-52X-P' => d52xPracticeBank,
    'E-GR-D-52Y-P' => d52yPracticeBank,
    'E-GR-D-52Z-P' => d52zPracticeBank,
    'E-GR-D-53-P' => d53PracticeBank,
    'E-GR-D-53B-P' => d53bPracticeBank,
    'E-GR-D-53C-P' => d53cPracticeBank,
    'E-GR-D-54-P' => d54PracticeBank,
    'E-GR-D-54B-P' => d54bPracticeBank,
    'E-GR-D-55-P' => d55PracticeBank,
    'E-GR-D-56-P' => d56PracticeBank,
    'E-GR-D-57-P' => d57PracticeBank,
    'E-GR-D-57B-P' => d57bPracticeBank,
    'E-GR-D-58-P' => d58PracticeBank,
    'E-GR-D-58B-P' => d58bPracticeBank,
    'E-GR-D-59-P' => d59PracticeBank,
    'E-GR-D-59B-P' => d59bPracticeBank,
    _ => const [],
  };
}

List<GrammarMcProblem> allInterpretMcProblems() {
  final out = <GrammarMcProblem>[];
  const ids = [
    'E-GR-B-00-P',
    'E-GR-B-01-P',
    'E-GR-B-ART-P',
    'E-GR-B-02-P',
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
    'E-GR-B-12-P',
    'E-GR-B-13-P',
    'E-GR-B-14-P',
    'E-GR-B-15-P',
    'E-GR-B-17-P',
    'E-GR-B-18-P',
    'E-GR-B-19-P',
    'E-GR-B-20-P',
    'E-GR-B-Q',
  ];
  for (final id in ids) {
    final levelItems = <GrammarPracticeItem>[];
    for (final item in practiceBankFor(id)) {
      if (item.kind == GrammarPracticeKind.interpret) {
        levelItems.add(item);
      }
    }
    out.addAll(
      balanceGrammarPracticeItemsForDisplay(
        levelItems,
      ).map((item) => item.asMcProblem()),
    );
  }
  return out;
}
