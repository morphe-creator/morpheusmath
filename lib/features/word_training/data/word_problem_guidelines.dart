/// 단어 훈련소 — 문제·데이터 작성 가이드라인
///
/// 새 JSON 단어장·퀴즈 유형 추가 시 이 원칙을 따릅니다.
library;

/// ## 1. JSON 구조 (rich 그룹 — 감정동사 등)
/// - `assets/words/*.json` — `themes[]` 래퍼
/// - `quiz_type: "cloze_handwriting"` — 예문 빈칸 + 필기 입력 테마
/// - `groups[]`: essential, synonyms, antonyms, mainExample, example_ko, cloze
/// - `morpheme` (선택): structure_ko, parts[] — 학습 시 뜻 맞추기 단계에 표시
///
/// ## 2. cloze 블록 (시제·수 일치)
/// ```json
/// "cloze": {
///   "sentence": "Space travel _____ many students.",
///   "blank_form": "interests",
///   "example_ko": "…",
///   "agreement": { "tense": "present", "person": "third", "number": "singular" },
///   "verb_forms": { "base": "interest", "third_singular": "interests", "past": "interested" }
/// }
/// ```
/// - `blank_form`은 문장 속 정답 표면형과 일치해야 함
/// - 불규칙 변화는 `verb_forms`에 명시 (생성기가 추정만으로 처리하지 않도록)
///
/// ### 2-1. 조동사·to·did 뒤에는 원형 (3인칭 -s 금지)
/// | 문장 패턴 | blank_form | agreement.usage / tense |
/// |-----------|------------|-------------------------|
/// | He will _____ home. | return | bare_infinitive / future |
/// | decided to _____ the bridge | rebuild | infinitive / present |
/// | How did she _____? | react | bare_infinitive / present |
/// | Space travel _____ many. | interests | finite / present + third + singular |
///
/// 런타임([ClozeSurfaceForm.surfaceForTarget])은 문장 문맥을 우선해
/// will/can/did/to 뒤에서는 agreement가 3sg여도 **원형**을 정답으로 둔다.
/// 그래도 JSON agreement는 문장과 맞게 작성할 것 (힌트·감사 도구용).
///
/// 감사: `dart run tool/audit_cloze_surface_mismatch.dart`
///
/// ## 3. 암기 범위 모드 (WordVocabMode)
/// - `basic` — essential만
/// - `synonym` — essential + synonyms
/// - `antonym` — essential + antonyms
/// - `all` — 전부
///
/// ## 4. 문제 유형
/// - 예문(빈칸) + 해석 제시 → 필기로 영어 단어 입력 (수학 연산과 동일 HandwritingAnswerSurface)
/// - 시제/수 오류 시 [EmotionVerbConjugation.agreementHint]로 힌트 (정답 처리 전)
///
/// ## 5. 초등 단어장 (주제형 + 품사별 flat)
/// - `assets/words/elementary_words.json` 단일 파일
/// - 주제형 `elementary_topic_*` (숫자와 시간·가족·대명사·일상명사) — Hub 상단 우선
/// - 품사별 `elementary_noun_*` 등 — 테마당 ≤20단어
/// - `pos` 7종 (noun·verb·adjective·adverb·pronoun·preposition·conjunction)
/// - Hub: `name_ko` (예: 명사 1) · Launch: `subtitle_ko` 병기 (예: 사람·가족)
/// - 테마 간 `en` 중복 허용 · `groups`/유의어·반의어 없음
/// - `quiz_type` 없음 → meaningChoice (MC 4지선다)
/// - 재생성: `dart run tool/generate_elementary_pos_json.dart`
/// - 검증: `dart run tool/audit_elementary_content.dart`
/// - 검토: `dart run tool/audit_elementary_review.dart`
/// - 예문: `tool/elementary_example_builder.dart` (생성기에서 자동 주입)
/// - ABR 800(`tool/data/abr_raw.txt`)는 참고용만 — 자동 import 없음
///
/// ## 6. 중등 단어장 정책
/// - 토픽형 flat 목록(`middle_people_emotions` 등)은 제거
/// - 명사 종류: `middle_noun_types.json`
///   (보통 / 추상 / 물질 / 복합 / 집합 / 고유, 테마당 24단어)
/// - 중등은 `middle_emotion_verbs`(감정동사) rich JSON으로 운영
/// - 접속사·접속부사: `middle_conjunctions.json`
///   (등위 / 시간·조건 / 이유·양보 / 접속부사)
/// - 접속사 예문의 구어 표현은 그룹 `colloquial_ko`에 적는다.
///   퀴즈·학습에서 답을 낸 뒤 해석과 함께 보인다.
///   잘 쓰지 않는 비유는 예문(`words`·`mainExample`·`cloze`)을 더 분명한 문장으로 바꾼다.
/// - 전치사: `middle_prepositions.json` (위치 / 이동·방향 / 시간·관계)
/// - 수동태 숙어: `middle_passive_idioms.json`
///   (be + 과거분사 + with / in·for·at / of·to·on·as, 테마당 ≥15)
/// - `agreement.word_class`: `verb` | `adjective` | `conjunction` | `preposition` | `adverb`
/// - 형용사: `usage` = predicative | participle | attributive
/// - 접속사: `usage` = coordinating | subordinating | correlative
/// - 접속부사: `usage` = conjunctive
/// - 전치사: `usage` = place | movement | time | relation
/// - 수동 숙어: `usage` = participle (과거분사 형용사 구)
/// - 재생성: `dart run tool/generate_emotion_verbs_json.dart` (동사+형용사)
/// - 재생성: `dart run tool/generate_middle_passive_idioms_json.dart`
class WordProblemGuidelines {
  WordProblemGuidelines._();

  static const emotionVerbsThemeId = 'middle_emotion_verbs';
  static const emotionAdjectivesThemeId = 'middle_emotion_adjectives';
  static const conjunctionCoordinatingThemeId =
      'middle_conjunction_coordinating';
  static const conjunctionTimeConditionThemeId =
      'middle_conjunction_time_condition';
  static const conjunctionReasonConcessionThemeId =
      'middle_conjunction_reason_concession';
  static const conjunctiveAdverbThemeId = 'middle_conjunctive_adverb';
  static const prepositionPlaceThemeId = 'middle_preposition_place';
  static const prepositionMovementThemeId = 'middle_preposition_movement';
  static const prepositionTimeRelationThemeId =
      'middle_preposition_time_relation';
  static const passiveWithThemeId = 'middle_passive_with';
  static const passiveInForAtThemeId = 'middle_passive_in_for_at';
  static const passiveOfToOnThemeId = 'middle_passive_of_to_on';
  static const rePrefixThemeId = 'middle_prefix_re';
  static const unPrefixThemeId = 'middle_prefix_un';
  static const disPrefixThemeId = 'middle_prefix_dis';
  static const prePrefixThemeId = 'middle_prefix_pre';
  static const misPrefixThemeId = 'middle_prefix_mis';
  static const overPrefixThemeId = 'middle_prefix_over';
  static const underPrefixThemeId = 'middle_prefix_under';
  static const subPrefixThemeId = 'middle_prefix_sub';
  static const superPrefixThemeId = 'middle_prefix_super';
  static const interPrefixThemeId = 'middle_prefix_inter';
  static const transPrefixThemeId = 'middle_prefix_trans';
  static const exPrefixThemeId = 'middle_prefix_ex';
  static const dePrefixThemeId = 'middle_prefix_de';
  static const comPrefixThemeId = 'middle_prefix_com';
  static const conPrefixThemeId = 'middle_prefix_con';
  static const antiPrefixThemeId = 'middle_prefix_anti';
  static const autoPrefixThemeId = 'middle_prefix_auto';
  static const biPrefixThemeId = 'middle_prefix_bi';
  static const nonPrefixThemeId = 'middle_prefix_non';
  static const semiPrefixThemeId = 'middle_prefix_semi';
  static const forePrefixThemeId = 'middle_prefix_fore';
  static const postPrefixThemeId = 'middle_prefix_post';
  static const proPrefixThemeId = 'middle_prefix_pro';
  static const inPrefixThemeId = 'middle_prefix_in';
  static const microPrefixThemeId = 'middle_prefix_micro';
  static const multiPrefixThemeId = 'middle_prefix_multi';
  static const telePrefixThemeId = 'middle_prefix_tele';
  static const extraPrefixThemeId = 'middle_prefix_extra';
  static const enPrefixThemeId = 'middle_prefix_en';
  static const coPrefixThemeId = 'middle_prefix_co';
  static const symPrefixThemeId = 'middle_prefix_sym';
  static const macroPrefixThemeId = 'middle_prefix_macro';
  static const hyperPrefixThemeId = 'middle_prefix_hyper';
  static const hypoPrefixThemeId = 'middle_prefix_hypo';
  static const monoPrefixThemeId = 'middle_prefix_mono';
  static const polyPrefixThemeId = 'middle_prefix_poly';
  static const metaPrefixThemeId = 'middle_prefix_meta';
  static const counterPrefixThemeId = 'middle_prefix_counter';
  static const circumPrefixThemeId = 'middle_prefix_circum';
  static const erSuffixThemeId = 'middle_suffix_er';
  static const eeSuffixThemeId = 'middle_suffix_ee';
  static const tionSuffixThemeId = 'middle_suffix_tion';
  static const nessSuffixThemeId = 'middle_suffix_ness';
  static const mentSuffixThemeId = 'middle_suffix_ment';
  static const ableSuffixThemeId = 'middle_suffix_able';
  static const fulSuffixThemeId = 'middle_suffix_ful';
  static const lessSuffixThemeId = 'middle_suffix_less';
  static const lySuffixThemeId = 'middle_suffix_ly';
  static const istSuffixThemeId = 'middle_suffix_ist';
  static const itySuffixThemeId = 'middle_suffix_ity';
  static const iveSuffixThemeId = 'middle_suffix_ive';
  static const ousSuffixThemeId = 'middle_suffix_ous';
  static const alSuffixThemeId = 'middle_suffix_al';
  static const anceSuffixThemeId = 'middle_suffix_ance';
  static const izeSuffixThemeId = 'middle_suffix_ize';
  static const enSuffixThemeId = 'middle_suffix_en';
  static const shipSuffixThemeId = 'middle_suffix_ship';
  static const hoodSuffixThemeId = 'middle_suffix_hood';
  static const ianSuffixThemeId = 'middle_suffix_ian';
  static const icSuffixThemeId = 'middle_suffix_ic';
  static const arySuffixThemeId = 'middle_suffix_ary';
  static const ateSuffixThemeId = 'middle_suffix_ate';
  static const ismSuffixThemeId = 'middle_suffix_ism';
  static const wardSuffixThemeId = 'middle_suffix_ward';
  static const domSuffixThemeId = 'middle_suffix_dom';
  static const ageSuffixThemeId = 'middle_suffix_age';
  static const ureSuffixThemeId = 'middle_suffix_ure';

  /// 재생성: `dart run tool/generate_re_prefix_json.dart`
  /// 재생성: `dart run tool/generate_un_prefix_json.dart`
  /// 재생성: `dart run tool/generate_dis_prefix_json.dart`
  /// 재생성: `dart run tool/generate_pre_prefix_json.dart`
  /// 재생성: `dart run tool/generate_mis_prefix_json.dart`
  /// 재생성: `dart run tool/generate_over_prefix_json.dart`
  /// 재생성: `dart run tool/generate_under_prefix_json.dart`
  /// 재생성: `dart run tool/generate_sub_prefix_json.dart`
  /// 재생성: `dart run tool/generate_super_prefix_json.dart`
  /// 재생성: `dart run tool/generate_inter_prefix_json.dart`
  /// 재생성: `dart run tool/generate_trans_prefix_json.dart`
  /// 재생성: `dart run tool/generate_ex_prefix_json.dart`
  /// 재생성: `dart run tool/generate_de_prefix_json.dart`
  /// 재생성: `dart run tool/generate_com_prefix_json.dart`
  /// 재생성: `dart run tool/generate_con_prefix_json.dart`
  /// 재생성: `dart run tool/generate_anti_prefix_json.dart`
  /// 재생성: `dart run tool/generate_auto_prefix_json.dart`
  /// 재생성: `dart run tool/generate_bi_prefix_json.dart`
  /// 재생성: `dart run tool/generate_non_prefix_json.dart`
  /// 재생성: `dart run tool/generate_semi_prefix_json.dart`
  /// 재생성: `dart run tool/generate_fore_prefix_json.dart`
  /// 재생성: `dart run tool/generate_post_prefix_json.dart`
  /// 재생성: `dart run tool/generate_pro_prefix_json.dart`
  /// 재생성: `dart run tool/generate_in_prefix_json.dart`
  /// 재생성: `dart run tool/generate_micro_prefix_json.dart`
  /// 재생성: `dart run tool/generate_multi_prefix_json.dart`
  /// 재생성: `dart run tool/generate_tele_prefix_json.dart`
  /// 재생성: `dart run tool/generate_extra_prefix_json.dart`
  /// 재생성: `dart run tool/generate_en_prefix_json.dart`
  /// 재생성: `dart run tool/generate_co_prefix_json.dart`
  /// 재생성: `dart run tool/generate_sym_prefix_json.dart`
  /// 재생성: `dart run tool/generate_macro_prefix_json.dart`
  /// 재생성: `dart run tool/generate_hyper_prefix_json.dart`
  /// 재생성: `dart run tool/generate_hypo_prefix_json.dart`
  /// 재생성: `dart run tool/generate_mono_prefix_json.dart`
  /// 재생성: `dart run tool/generate_poly_prefix_json.dart`
  /// 재생성: `dart run tool/generate_meta_prefix_json.dart`
  /// 재생성: `dart run tool/generate_counter_prefix_json.dart`
  /// 재생성: `dart run tool/generate_circum_prefix_json.dart`
  /// 재생성: `dart run tool/generate_er_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ee_suffix_json.dart`
  /// 재생성: `dart run tool/generate_tion_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ness_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ment_suffix_json.dart`
  /// 재생성: `dart run tool/generate_able_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ful_suffix_json.dart`
  /// 재생성: `dart run tool/generate_less_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ly_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ist_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ity_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ive_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ous_suffix_json.dart`
  /// 재생성: `dart run tool/generate_al_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ance_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ize_suffix_json.dart`
  /// 재생성: `dart run tool/generate_en_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ship_suffix_json.dart`
  /// 재생성: `dart run tool/generate_hood_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ian_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ic_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ary_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ate_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ism_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ward_suffix_json.dart`
  /// 재생성: `dart run tool/generate_dom_suffix_json.dart`
  /// 재생성: `dart run tool/generate_age_suffix_json.dart`
  /// 재생성: `dart run tool/generate_ure_suffix_json.dart`
  /// 우선순위 주입: `dart run tool/assign_word_priorities.dart`
  /// (데이터: tool/prefix_priority_data.dart, tool/suffix_priority_data.dart)
}