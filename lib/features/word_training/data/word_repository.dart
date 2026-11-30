import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/emotion_verb_quiz_builder.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_distractor_generator.dart';
import 'package:morpheusmath/features/word_training/domain/word_mc_distractor_filter.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_priority.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WordRepository {
  WordRepository({Random? random}) : _random = random ?? Random();

  final Random _random;
  List<WordTheme>? _cache;
  // 고등 어휘는 원문 뜻을 보존하면서 검수된 항목만 별도 메타데이터로 보완한다.
  // 미검수 항목을 형태만 보고 자동 추정하지 않기 위해 의도적으로 부분 적용한다.
  Map<String, Map<String, String>> _highWordMetadata = {};
  // Global index for fast group lookup by any surface word (essential/syn/ant)
  final Map<String, WordGroup> _wordToGroup = {};
  /// 객관식: 유의어·동의 영어 보기 제외
  final WordMcDistractorFilter _mcFilter = WordMcDistractorFilter();

  void clearCache() {
    _cache = null;
    _wordToGroup.clear();
    _mcFilter.clear();
  }

  GradeBand _parseGrade(String? raw) {
    for (final g in GradeBand.values) {
      if (g.name == raw) return g;
    }
    return GradeBand.elementary;
  }

  Future<List<WordTheme>> loadThemes() async {
    if (_cache != null) return _cache!;
    final themes = <WordTheme>[];

    try {
      final rawMetadata = await rootBundle
          .loadString('assets/words/high_vocabulary_metadata.json');
      final metadataJson = jsonDecode(rawMetadata) as Map<String, dynamic>;
      final rawWords = metadataJson['words'];
      if (rawWords is Map) {
        final parsedMetadata = <String, Map<String, String>>{};
        for (final entry in rawWords.entries) {
          final fields = <String, String>{};
          if (entry.value is Map) {
            for (final field in (entry.value as Map).entries) {
              fields[field.key.toString()] = field.value.toString();
            }
          }
          parsedMetadata[entry.key.toString().trim().toLowerCase()] = fields;
        }
        _highWordMetadata = parsedMetadata;
      }
    } catch (_) {
      _highWordMetadata = {};
    }

    // Load elementary
    try {
      final raw =
          await rootBundle.loadString('assets/words/elementary_words.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(json));
    } catch (_) {}

    // Load middle school words (based on 영단어장_1800.pdf)
    try {
      final rawMiddle =
          await rootBundle.loadString('assets/words/middle_words.json');
      final jsonMiddle = jsonDecode(rawMiddle) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMiddle));
    } catch (_) {}

    // Load middle-school core topic vocabulary separately from affix wordbooks.
    try {
      final rawCore = await rootBundle
          .loadString('assets/words/middle_core_topics.json');
      final jsonCore = jsonDecode(rawCore) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonCore));
    } catch (_) {}

    try {
      final rawNouns =
          await rootBundle.loadString('assets/words/middle_noun_types.json');
      final jsonNouns = jsonDecode(rawNouns) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonNouns));
    } catch (_) {}

    // Load middle conjunctions (등위 → 시간·조건 → 이유·양보)
    try {
      final rawConj =
          await rootBundle.loadString('assets/words/middle_conjunctions.json');
      final jsonConj = jsonDecode(rawConj) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonConj));
    } catch (_) {}

    // Load middle prepositions (위치 → 이동·방향 → 시간·관계)
    try {
      final rawPrep =
          await rootBundle.loadString('assets/words/middle_prepositions.json');
      final jsonPrep = jsonDecode(rawPrep) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonPrep));
    } catch (_) {}

    // Load middle passive idioms (be + p.p. + prep · 전치사 다음)
    try {
      final rawPassive = await rootBundle
          .loadString('assets/words/middle_passive_idioms.json');
      final jsonPassive = jsonDecode(rawPassive) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonPassive));
    } catch (_) {}

    // Load middle re- prefix morpheme wordbook
    try {
      final rawRe =
          await rootBundle.loadString('assets/words/middle_re_prefix.json');
      final jsonRe = jsonDecode(rawRe) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonRe));
    } catch (_) {}

    // Load middle un- prefix morpheme wordbook
    try {
      final rawUn =
          await rootBundle.loadString('assets/words/middle_un_prefix.json');
      final jsonUn = jsonDecode(rawUn) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonUn));
    } catch (_) {}

    // Load middle dis- prefix morpheme wordbook
    try {
      final rawDis =
          await rootBundle.loadString('assets/words/middle_dis_prefix.json');
      final jsonDis = jsonDecode(rawDis) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonDis));
    } catch (_) {}

    // Load middle pre- prefix morpheme wordbook
    try {
      final rawPre =
          await rootBundle.loadString('assets/words/middle_pre_prefix.json');
      final jsonPre = jsonDecode(rawPre) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonPre));
    } catch (_) {}

    // Load middle mis- prefix morpheme wordbook
    try {
      final rawMis =
          await rootBundle.loadString('assets/words/middle_mis_prefix.json');
      final jsonMis = jsonDecode(rawMis) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMis));
    } catch (_) {}

    // Load middle over- prefix morpheme wordbook
    try {
      final rawOver =
          await rootBundle.loadString('assets/words/middle_over_prefix.json');
      final jsonOver = jsonDecode(rawOver) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonOver));
    } catch (_) {}

    // Load middle under- prefix morpheme wordbook
    try {
      final rawUnder =
          await rootBundle.loadString('assets/words/middle_under_prefix.json');
      final jsonUnder = jsonDecode(rawUnder) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonUnder));
    } catch (_) {}

    // Load middle sub- prefix morpheme wordbook
    try {
      final rawSub =
          await rootBundle.loadString('assets/words/middle_sub_prefix.json');
      final jsonSub = jsonDecode(rawSub) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonSub));
    } catch (_) {}

    // Load middle super- prefix morpheme wordbook
    try {
      final rawSuper =
          await rootBundle.loadString('assets/words/middle_super_prefix.json');
      final jsonSuper = jsonDecode(rawSuper) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonSuper));
    } catch (_) {}

    // Load middle inter- prefix morpheme wordbook
    try {
      final rawInter =
          await rootBundle.loadString('assets/words/middle_inter_prefix.json');
      final jsonInter = jsonDecode(rawInter) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonInter));
    } catch (_) {}

    // Load middle trans- prefix morpheme wordbook
    try {
      final rawTrans =
          await rootBundle.loadString('assets/words/middle_trans_prefix.json');
      final jsonTrans = jsonDecode(rawTrans) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonTrans));
    } catch (_) {}

    // Load middle ex- prefix morpheme wordbook
    try {
      final rawEx =
          await rootBundle.loadString('assets/words/middle_ex_prefix.json');
      final jsonEx = jsonDecode(rawEx) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonEx));
    } catch (_) {}

    // Load middle de- prefix morpheme wordbook
    try {
      final rawDe =
          await rootBundle.loadString('assets/words/middle_de_prefix.json');
      final jsonDe = jsonDecode(rawDe) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonDe));
    } catch (_) {}

    // Load middle com- prefix morpheme wordbook
    try {
      final rawCom =
          await rootBundle.loadString('assets/words/middle_com_prefix.json');
      final jsonCom = jsonDecode(rawCom) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonCom));
    } catch (_) {}

    // Load middle con- prefix morpheme wordbook
    try {
      final rawCon =
          await rootBundle.loadString('assets/words/middle_con_prefix.json');
      final jsonCon = jsonDecode(rawCon) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonCon));
    } catch (_) {}

    // Load middle anti- prefix morpheme wordbook
    try {
      final rawAnti =
          await rootBundle.loadString('assets/words/middle_anti_prefix.json');
      final jsonAnti = jsonDecode(rawAnti) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonAnti));
    } catch (_) {}

    // Load middle auto- prefix morpheme wordbook
    try {
      final rawAuto =
          await rootBundle.loadString('assets/words/middle_auto_prefix.json');
      final jsonAuto = jsonDecode(rawAuto) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonAuto));
    } catch (_) {}

    // Load middle bi- prefix morpheme wordbook
    try {
      final rawBi =
          await rootBundle.loadString('assets/words/middle_bi_prefix.json');
      final jsonBi = jsonDecode(rawBi) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonBi));
    } catch (_) {}

    // Load middle non- prefix morpheme wordbook
    try {
      final rawNon =
          await rootBundle.loadString('assets/words/middle_non_prefix.json');
      final jsonNon = jsonDecode(rawNon) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonNon));
    } catch (_) {}

    // Load middle semi- prefix morpheme wordbook
    try {
      final rawSemi =
          await rootBundle.loadString('assets/words/middle_semi_prefix.json');
      final jsonSemi = jsonDecode(rawSemi) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonSemi));
    } catch (_) {}

    // Load middle fore- prefix morpheme wordbook
    try {
      final rawFore =
          await rootBundle.loadString('assets/words/middle_fore_prefix.json');
      final jsonFore = jsonDecode(rawFore) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonFore));
    } catch (_) {}

    // Load middle post- prefix morpheme wordbook
    try {
      final rawPost =
          await rootBundle.loadString('assets/words/middle_post_prefix.json');
      final jsonPost = jsonDecode(rawPost) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonPost));
    } catch (_) {}

    // Load middle pro- prefix morpheme wordbook
    try {
      final rawPro =
          await rootBundle.loadString('assets/words/middle_pro_prefix.json');
      final jsonPro = jsonDecode(rawPro) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonPro));
    } catch (_) {}

    // Load middle in- prefix (negative) morpheme wordbook
    try {
      final rawIn =
          await rootBundle.loadString('assets/words/middle_in_prefix.json');
      final jsonIn = jsonDecode(rawIn) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonIn));
    } catch (_) {}

    // Load middle micro- prefix morpheme wordbook
    try {
      final rawMicro =
          await rootBundle.loadString('assets/words/middle_micro_prefix.json');
      final jsonMicro = jsonDecode(rawMicro) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMicro));
    } catch (_) {}

    // Load middle multi- prefix morpheme wordbook
    try {
      final rawMulti =
          await rootBundle.loadString('assets/words/middle_multi_prefix.json');
      final jsonMulti = jsonDecode(rawMulti) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMulti));
    } catch (_) {}

    // Load middle tele- prefix morpheme wordbook
    try {
      final rawTele =
          await rootBundle.loadString('assets/words/middle_tele_prefix.json');
      final jsonTele = jsonDecode(rawTele) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonTele));
    } catch (_) {}

    // Load middle extra- prefix morpheme wordbook
    try {
      final rawExtra =
          await rootBundle.loadString('assets/words/middle_extra_prefix.json');
      final jsonExtra = jsonDecode(rawExtra) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonExtra));
    } catch (_) {}

    // Load middle en-/em- prefix morpheme wordbook
    try {
      final rawEn =
          await rootBundle.loadString('assets/words/middle_en_prefix.json');
      final jsonEn = jsonDecode(rawEn) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonEn));
    } catch (_) {}

    // Load middle co- prefix morpheme wordbook
    try {
      final rawCo =
          await rootBundle.loadString('assets/words/middle_co_prefix.json');
      final jsonCo = jsonDecode(rawCo) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonCo));
    } catch (_) {}

    // Load middle sym-/syn- prefix morpheme wordbook
    try {
      final rawSym =
          await rootBundle.loadString('assets/words/middle_sym_prefix.json');
      final jsonSym = jsonDecode(rawSym) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonSym));
    } catch (_) {}

    // Load middle macro- prefix morpheme wordbook
    try {
      final rawMacro =
          await rootBundle.loadString('assets/words/middle_macro_prefix.json');
      final jsonMacro = jsonDecode(rawMacro) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMacro));
    } catch (_) {}

    // Load middle hyper- prefix morpheme wordbook
    try {
      final rawHyper =
          await rootBundle.loadString('assets/words/middle_hyper_prefix.json');
      final jsonHyper = jsonDecode(rawHyper) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonHyper));
    } catch (_) {}

    // Load middle hypo- prefix morpheme wordbook
    try {
      final rawHypo =
          await rootBundle.loadString('assets/words/middle_hypo_prefix.json');
      final jsonHypo = jsonDecode(rawHypo) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonHypo));
    } catch (_) {}

    // Load middle mono- prefix morpheme wordbook
    try {
      final rawMono =
          await rootBundle.loadString('assets/words/middle_mono_prefix.json');
      final jsonMono = jsonDecode(rawMono) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMono));
    } catch (_) {}

    // Load middle poly- prefix morpheme wordbook
    try {
      final rawPoly =
          await rootBundle.loadString('assets/words/middle_poly_prefix.json');
      final jsonPoly = jsonDecode(rawPoly) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonPoly));
    } catch (_) {}

    // Load middle meta- prefix morpheme wordbook
    try {
      final rawMeta =
          await rootBundle.loadString('assets/words/middle_meta_prefix.json');
      final jsonMeta = jsonDecode(rawMeta) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMeta));
    } catch (_) {}

    // Load middle counter- prefix morpheme wordbook
    try {
      final rawCounter =
          await rootBundle.loadString('assets/words/middle_counter_prefix.json');
      final jsonCounter = jsonDecode(rawCounter) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonCounter));
    } catch (_) {}

    // Load middle circum- prefix morpheme wordbook
    try {
      final rawCircum =
          await rootBundle.loadString('assets/words/middle_circum_prefix.json');
      final jsonCircum = jsonDecode(rawCircum) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonCircum));
    } catch (_) {}

    // Load middle suffix morpheme wordbooks (1차 10 + 2차 10 + 3차 8테마)
    const suffixAssets = [
      'middle_er_suffix.json',
      'middle_ee_suffix.json',
      'middle_tion_suffix.json',
      'middle_ness_suffix.json',
      'middle_ment_suffix.json',
      'middle_able_suffix.json',
      'middle_ful_suffix.json',
      'middle_less_suffix.json',
      'middle_ly_suffix.json',
      'middle_ist_suffix.json',
      'middle_ity_suffix.json',
      'middle_ive_suffix.json',
      'middle_ous_suffix.json',
      'middle_al_suffix.json',
      'middle_ance_suffix.json',
      'middle_ize_suffix.json',
      'middle_en_suffix.json',
      'middle_ship_suffix.json',
      'middle_hood_suffix.json',
      'middle_ian_suffix.json',
      'middle_ic_suffix.json',
      'middle_ary_suffix.json',
      'middle_ate_suffix.json',
      'middle_ism_suffix.json',
      'middle_ward_suffix.json',
      'middle_dom_suffix.json',
      'middle_age_suffix.json',
      'middle_ure_suffix.json',
    ];
    for (final asset in suffixAssets) {
      try {
        final raw =
            await rootBundle.loadString('assets/words/$asset');
        final json = jsonDecode(raw) as Map<String, dynamic>;
        themes.addAll(_parseThemesFromJson(json));
      } catch (_) {}
    }

    // Load high school rich wordbook (Day structure with groups)
    try {
      final rawHigh =
          await rootBundle.loadString('assets/words/high_words.json');
      final jsonHigh = jsonDecode(rawHigh) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonHigh, isHigh: true));
    } catch (_) {}

    // 고등 모의고사 어휘는 회차별 파일을 독립적으로 관리한다.
    // 새 회차는 이 목록에 파일명만 추가하면 고1·고2·고3 탭에 자동 연결된다.
    // 원문 지문은 저장하지 않고, 학습에 필요한 어휘·뜻·유의어만 정리한다.
    const highMockExamAssets = <String>[
      // 2026년 6월 전국연합학력평가
      'high1_2026_6.json',
      'high2_2026_6.json',
      'high3_2026_6.json',
      // 2025~2026년 공개 모의고사 회차별 최근 기출어휘
      'high_recent_mock_2025_2026.json',
    ];
    for (final asset in highMockExamAssets) {
      try {
        final rawMock = await rootBundle.loadString('assets/words/$asset');
        final jsonMock = jsonDecode(rawMock) as Map<String, dynamic>;
      themes.addAll(_parseThemesFromJson(jsonMock, isHigh: true));
      } catch (_) {}
    }

    // Load user-created wordbooks (나의 단어장 from 어휘력 강화)
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawUser = prefs.getString(StorageKeys.userWordThemes);
      if (rawUser != null && rawUser.isNotEmpty) {
        final userList = (jsonDecode(rawUser) as List).cast<Map<String, dynamic>>();
        final wrapped = {'themes': userList};
        themes.addAll(_parseThemesFromJson(wrapped));
      }
    } catch (_) {}

    _cache = themes;

    // Build global index — essential 항목이 syn/ant보다 우선, 중복 essential은 풍부한 그룹 우선
    _wordToGroup.clear();
    final essentialCandidates = <String, List<WordGroup>>{};
    for (final t in themes) {
      for (final g in t.groups) {
        final key = g.essentialEn.toLowerCase();
        (essentialCandidates[key] ??= []).add(g);
      }
    }
    for (final entry in essentialCandidates.entries) {
      _wordToGroup[entry.key] = _pickPreferredEssentialGroup(entry.value);
    }
    for (final t in themes) {
      for (final g in t.groups) {
        for (final s in g.synonyms) {
          final sk = s.en.toLowerCase();
          _wordToGroup.putIfAbsent(sk, () => g);
        }
        for (final a in g.antonyms) {
          final ak = a.en.toLowerCase();
          _wordToGroup.putIfAbsent(ak, () => g);
        }
      }
    }

    // 객관식 유의어 클러스터 (though↔although 등)
    _mcFilter.rebuildFromGroups(
      themes.expand((t) => t.groups).map(
            (g) => (
              essentialEn: g.essentialEn,
              synonymEns: g.synonyms.map((s) => s.en),
            ),
          ),
    );

    return themes;
  }

  List<WordEntry> _wordsFromGroups(List<WordGroup> groups, {String? pos}) {
    return groups
        .map(
          (g) => WordEntry(
            en: g.essentialEn,
            ko: g.essentialKo,
            pos: pos,
            exampleEn: g.mainExample.isNotEmpty ? g.mainExample : null,
            exampleKo: g.exampleKo,
            priority: g.essentialPriority,
          ),
        )
        .toList();
  }

  /// 고등 어휘 JSON은 단어 목록과 유의어·반의어 그룹이 함께 들어온다.
  /// 단어 목록을 우선 보존하되, 그룹에 이미 등록된 대표 예문을 같은 단어에
  /// 연결해 카드 화면에서도 예문이 빠지지 않게 한다.
  List<WordEntry> _enrichWordsWithGroups(
    List<WordEntry> words,
    List<WordGroup> groups,
  ) {
    final examples = <String, ({String? en, String? ko})>{};

    void add(String word, String? exampleEn, String? exampleKo) {
      final key = word.trim().toLowerCase();
      if (key.isEmpty) return;
      final current = examples[key];
      if (current == null ||
          ((current.en == null || current.en!.trim().isEmpty) &&
              exampleEn != null &&
              exampleEn.trim().isNotEmpty)) {
        examples[key] = (en: exampleEn, ko: exampleKo);
      }
    }

    for (final group in groups) {
      add(
        group.essentialEn,
        group.mainExample.isEmpty ? null : group.mainExample,
        group.exampleKo,
      );
      for (final synonym in group.synonyms) {
        add(synonym.en, synonym.example, null);
      }
      for (final antonym in group.antonyms) {
        add(antonym.en, antonym.example, null);
      }
    }

    return [
      for (final word in words)
        (() {
          final match = examples[word.en.trim().toLowerCase()];
          if (match == null) return word;
          return WordEntry(
            en: word.en,
            ko: word.ko,
            pos: word.pos,
            exampleEn: word.exampleEn ?? match.en,
            exampleKo: word.exampleKo ?? match.ko,
            priority: word.priority,
          );
        })(),
    ];
  }

  List<WordEntry> _applyHighWordMetadata(List<WordEntry> words) {
    if (_highWordMetadata.isEmpty) return words;

    return [
      for (final word in words)
        (() {
          final metadata = _highWordMetadata[word.en.trim().toLowerCase()];
          if (metadata == null) return word;
          String? filled(String? current, String key) {
            if (current != null && current.trim().isNotEmpty) return current;
            final value = metadata[key]?.trim();
            return value == null || value.isEmpty ? null : value;
          }

          return WordEntry(
            en: word.en,
            // 원문에 있는 대표 뜻을 우선하고, 비어 있을 때만 메타데이터를 사용한다.
            ko: filled(word.ko, 'representative_ko') ?? word.ko,
            pos: filled(word.pos, 'pos'),
            exampleEn: filled(word.exampleEn, 'example_en'),
            exampleKo: filled(word.exampleKo, 'example_ko'),
            priority: word.priority,
          );
        })(),
    ];
  }

  List<WordTheme> _parseThemesFromJson(Map<String, dynamic> json, {bool isHigh = false}) {
    // 파일 루트의 prefix_intro / suffix_intro → 각 테마에 공통 적용
    WordAffixIntro? fileIntro;
    final introRaw = json['prefix_intro'] ?? json['suffix_intro'];
    if (introRaw is Map) {
      fileIntro = WordAffixIntro.fromJson(introRaw.cast<String, dynamic>());
      if (fileIntro.isEmpty) fileIntro = null;
    }
    WordAffixIntro? fileConcept;
    final conceptRaw = json['concept_intro'];
    if (conceptRaw is Map) {
      fileConcept = WordAffixIntro.fromJson(
        conceptRaw.cast<String, dynamic>(),
      );
      if (fileConcept.isEmpty) fileConcept = null;
    }

    return (json['themes'] as List? ?? [])
        .map((t) {
          final m = t as Map<String, dynamic>;
          final words = (m['words'] as List? ?? [])
              .map(
                (w) => WordEntry(
                  en: (w as Map)['en'] as String,
                  ko: w['ko'] as String,
                  pos: w['pos'] as String?,
                  exampleEn: w['example_en'] as String?,
                  exampleKo: w['example_ko'] as String?,
                  priority: parseWordPriority(w['priority']),
                ),
              )
              .toList();

          List<WordGroup> groups = [];
          if (m['groups'] != null) {
            groups = (m['groups'] as List)
                .map((gg) {
                  final g = gg as Map<String, dynamic>;
                  final ess = g['essential'] as Map<String, dynamic>;
                  final syns = (g['synonyms'] as List? ?? [])
                      .map((s) => SynAntEntry(
                            en: (s as Map)['en'] as String,
                            ko: s['ko'] as String,
                            example: s['example'] as String? ?? '',
                          ))
                      .toList();
                  final ants = (g['antonyms'] as List? ?? [])
                      .map((a) => SynAntEntry(
                            en: (a as Map)['en'] as String,
                            ko: a['ko'] as String,
                            example: a['example'] as String? ?? '',
                          ))
                      .toList();
                  WordClozeData? cloze;
                  if (g['cloze'] != null) {
                    cloze = WordClozeData.fromJson(
                      (g['cloze'] as Map).cast<String, dynamic>(),
                    );
                  }
                  WordMorpheme? morpheme;
                  if (g['morpheme'] != null) {
                    morpheme = WordMorpheme.fromJson(
                      (g['morpheme'] as Map).cast<String, dynamic>(),
                    );
                  }
                  return WordGroup(
                    essentialEn: ess['en'] as String,
                    essentialKo: ess['ko'] as String,
                    essentialPriority: parseWordPriority(ess['priority']),
                    synonyms: syns,
                    antonyms: ants,
                    mainExample: g['mainExample'] as String? ?? '',
                    difference: g['difference'] as String? ?? '',
                    exampleKo: g['example_ko'] as String?,
                    colloquialKo: g['colloquial_ko'] as String?,
                    cloze: cloze,
                    morpheme: morpheme,
                  );
                })
                .toList();
          }

          final quizTypeRaw = m['quiz_type'] as String?;
          final quizType = quizTypeRaw == 'cloze_handwriting'
              ? WordQuizType.clozeHandwriting
              : WordQuizType.meaningChoice;

          final resolvedWords = words.isNotEmpty
              ? _enrichWordsWithGroups(words, groups)
              : _wordsFromGroups(groups, pos: m['default_pos'] as String?);
          final finalizedWords = isHigh
              ? _applyHighWordMetadata(resolvedWords)
              : resolvedWords;

          WordAffixIntro? themeIntro = fileIntro;
          final themeIntroRaw = m['prefix_intro'] ?? m['suffix_intro'];
          if (themeIntroRaw is Map) {
            final ti = WordAffixIntro.fromJson(
              themeIntroRaw.cast<String, dynamic>(),
            );
            if (!ti.isEmpty) themeIntro = ti;
          }
          WordAffixIntro? themeConcept = fileConcept;
          final themeConceptRaw = m['concept_intro'];
          if (themeConceptRaw is Map) {
            final ci = WordAffixIntro.fromJson(
              themeConceptRaw.cast<String, dynamic>(),
            );
            if (!ci.isEmpty) themeConcept = ci;
          }

          return WordTheme(
            id: m['id'] as String,
            gradeBand: _parseGrade(m['grade'] as String?),
            nameKo: m['name_ko'] as String,
            nameEn: m['name_en'] as String,
            words: finalizedWords,
            groups: groups,
            quizType: quizType,
            subtitleKo: m['subtitle_ko'] as String? ??
                (themeIntro != null && themeIntro.form.isNotEmpty
                    ? themeIntro.form
                    : null),
            subtitleEn: m['subtitle_en'] as String?,
            themePos: m['pos'] as String?,
            affixIntro: themeIntro,
            conceptIntro: themeConcept,
          );
        })
        .toList();
  }

  Future<List<WordTheme>> themesForGrade(GradeBand grade) async {
    final themes = await loadThemes();
    return themes.where((t) => t.gradeBand == grade).toList();
  }

  Future<WordTheme?> themeById(String id) async {
    final themes = await loadThemes();
    for (final t in themes) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<List<String>> allEnglishChoices() async {
    final themes = await loadThemes();
    return themes.expand((t) => t.words.map((w) => w.en)).toSet().toList();
  }

  List<WordQuizQuestion> buildQuiz(
    WordTheme theme,
    int count, {
    WordVocabMode vocabMode = WordVocabMode.basic,
    WordTestFormat testFormat = WordTestFormat.subjective,
  }) {
    if (theme.isClozeHandwriting && theme.groups.isNotEmpty) {
      if (testFormat == WordTestFormat.multipleChoice) {
        return _buildClozeMultipleChoice(theme, count, vocabMode);
      }
      return EmotionVerbQuizBuilder(random: _random).build(
        theme: theme,
        count: count,
        vocabMode: vocabMode,
      );
    }

    if (theme.words.isEmpty) return [];

    final pool = List<WordEntry>.from(theme.words)..shuffle(_random);
    final selected = pool.take(count.clamp(1, pool.length)).toList();
    final uniqueEn = theme.words.map((w) => w.en).toSet().toList();

    return selected
        .map(
          (word) => _questionForWord(
            themeId: theme.id,
            word: word,
            distractorPool: uniqueEn,
            allThemeWords: theme.words,
          ),
        )
        .toList();
  }

  /// 여러 단어장을 합쳐 종합테스트용 의미 퀴즈 생성 (객관식·주관식 공통 문항).
  /// cloze 테마는 words 목록만 사용(뜻↔영어 의미 테스트).
  List<WordQuizQuestion> buildPracticeTestQuiz(
    List<WordTheme> themes,
    int count,
  ) {
    if (themes.isEmpty) return [];
    final byEn = <String, WordEntry>{};
    for (final t in themes) {
      for (final w in t.words) {
        final lemma = w.en.toLowerCase().trim();
        if (lemma.isEmpty) continue;
        // 같은 철자라도 품사가 다르면 구분 (toward 전치사/부사 등)
        final key = '$lemma|${(w.pos ?? '').toLowerCase()}';
        byEn.putIfAbsent(key, () => w);
      }
    }
    final pool = byEn.values.toList()..shuffle(_random);
    if (pool.isEmpty) return [];
    final selected = pool.take(count.clamp(1, pool.length)).toList();
    final uniqueEn = pool.map((w) => w.en).toSet().toList();
    return selected
        .map(
          (word) => _questionForWord(
            themeId: 'practice_test',
            word: word,
            distractorPool: uniqueEn,
            allThemeWords: pool,
          ),
        )
        .toList();
  }

  /// 종합테스트용 가상 테마 (점수·표시용)
  WordTheme practiceTestTheme(List<WordTheme> sources) {
    final words = <WordEntry>[];
    final seen = <String>{};
    for (final t in sources) {
      for (final w in t.words) {
        final k = '${w.en.toLowerCase()}|${(w.pos ?? '').toLowerCase()}';
        if (seen.add(k)) words.add(w);
      }
    }
    final names = sources.map((t) => t.nameKo).take(3).join(', ');
    final more = sources.length > 3 ? ' 외 ${sources.length - 3}' : '';
    return WordTheme(
      id: 'practice_test',
      gradeBand: sources.isNotEmpty ? sources.first.gradeBand : GradeBand.middle,
      nameKo: '종합테스트',
      nameEn: 'Comprehensive test',
      subtitleKo: '$names$more',
      words: words,
      quizType: WordQuizType.meaningChoice,
    );
  }

  /// Convert a WordTheme to a storable map (for user wordbooks)
  /// Now properly serializes groups when present (separate method to carry syn/ant from
  /// asset rich data into user "나의 단어장" created via 어휘력 강화).
  Map<String, dynamic> _wordThemeToStorageMap(WordTheme t) {
    final groupsJson = t.groups.map((g) => {
      'essential': {'en': g.essentialEn, 'ko': g.essentialKo},
      'synonyms': g.synonyms.map((s) => {
        'en': s.en, 'ko': s.ko, 'example': s.example,
      }).toList(),
      'antonyms': g.antonyms.map((a) => {
        'en': a.en, 'ko': a.ko, 'example': a.example,
      }).toList(),
      'mainExample': g.mainExample,
      'difference': g.difference,
      if ((g.exampleKo ?? '').trim().isNotEmpty) 'example_ko': g.exampleKo,
      if ((g.colloquialKo ?? '').trim().isNotEmpty)
        'colloquial_ko': g.colloquialKo,
    }).toList();

    return {
      'id': t.id,
      'grade': t.gradeBand.name,
      'name_ko': t.nameKo,
      'name_en': t.nameEn,
      if (t.subtitleKo != null) 'subtitle_ko': t.subtitleKo,
      if (t.subtitleEn != null) 'subtitle_en': t.subtitleEn,
      if (t.themePos != null) 'pos': t.themePos,
      'words': t.words.map((w) => {
        'en': w.en,
        'ko': w.ko,
        'priority': w.priority,
        if (w.pos != null) 'pos': w.pos,
        if (w.exampleEn != null) 'example_en': w.exampleEn,
        if (w.exampleKo != null) 'example_ko': w.exampleKo,
      }).toList(),
      'groups': groupsJson,
    };
  }

  /// Save a user-created word theme (나의 단어장). Clears cache so it appears immediately.
  Future<void> saveUserWordTheme(WordTheme theme) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.userWordThemes) ?? '[]';
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();

    final map = _wordThemeToStorageMap(theme);
    // replace if same id
    list.removeWhere((m) => m['id'] == theme.id);
    list.add(map);

    await prefs.setString(StorageKeys.userWordThemes, jsonEncode(list));
    clearCache();
  }

  /// (Optional) Delete a user word theme by id
  Future<void> deleteUserWordTheme(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.userWordThemes) ?? '[]';
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    list.removeWhere((m) => m['id'] == id);
    await prefs.setString(StorageKeys.userWordThemes, jsonEncode(list));
    clearCache();
  }

  List<WordQuizQuestion> buildWrongPoolQuiz(
    List<WordWrongRecord> records,
    List<String> globalDistractorPool,
  ) {
    if (records.isEmpty) return [];

    final shuffled = List<WordWrongRecord>.from(records)..shuffle(_random);
    return shuffled
        .map(
          (r) => _questionForWord(
            themeId: r.themeId,
            word: WordEntry(en: r.en, ko: r.ko),
            distractorPool: globalDistractorPool,
          ),
        )
        .toList();
  }

  WordQuizQuestion _questionForWord({
    required String themeId,
    required WordEntry word,
    required List<String> distractorPool,
    List<WordEntry>? allThemeWords,
  }) {
    final correctKey = word.en.toLowerCase().trim();

    // 유의어·동의 뜻·구 확장은 오답 보기에서 제외
    final group = groupForWord(word.en, themeId: themeId);
    final extraSyns = <String>[
      if (group != null) ...[
        group.essentialEn,
        ...group.synonyms.map((s) => s.en),
      ],
    ];
    final banned = _mcFilter.bannedEnglish(
      correctEn: word.en,
      correctKo: word.ko,
      themeWords: (allThemeWords ?? const <WordEntry>[])
          .map((w) => (en: w.en, ko: w.ko)),
      extraSynonyms: extraSyns,
    );

    // en → ko (뜻 비교용, 풀·테마·전역)
    final koByEn = <String, String>{
      correctKey: word.ko,
      for (final w in allThemeWords ?? const <WordEntry>[])
        w.en.toLowerCase().trim(): w.ko,
    };

    bool isAllowedCandidate(String en) {
      final k = en.toLowerCase().trim();
      if (k.isEmpty || k == correctKey) return false;
      if (banned.contains(k)) return false;
      final candKo = koByEn[k];
      return _mcFilter.isAllowedDistractor(
        correctEn: word.en,
        candidateEn: en,
        correctKo: word.ko,
        candidateKo: candKo,
        extraSynonyms: extraSyns,
      );
    }

    // 1차: 같은 품사 오답 후보
    var others = <String>[];
    if (word.pos != null && allThemeWords != null && allThemeWords.isNotEmpty) {
      others = allThemeWords
          .where((w) => w.pos == word.pos && isAllowedCandidate(w.en))
          .map((w) => w.en)
          .toList();
    }
    // 2차: 테마/풀 전체
    if (others.length < 3) {
      final fallback = distractorPool.where(isAllowedCandidate).toList();
      final seen = others.map((e) => e.toLowerCase()).toSet();
      for (final e in fallback) {
        final k = e.toLowerCase();
        if (seen.add(k)) others.add(e);
        if (others.length >= 12) break;
      }
    }
    // 3차: 전역 캐시 단어
    if (others.length < 3) {
      final globalThemes = _cache ?? const <WordTheme>[];
      for (final t in globalThemes) {
        for (final w in t.words) {
          koByEn.putIfAbsent(w.en.toLowerCase().trim(), () => w.ko);
        }
      }
      final global = globalThemes
          .expand((t) => t.words.map((w) => w.en))
          .where(isAllowedCandidate);
      final seen = others.map((e) => e.toLowerCase()).toSet();
      for (final e in global) {
        final k = e.toLowerCase();
        if (seen.add(k)) others.add(e);
        if (others.length >= 12) break;
      }
    }

    others.shuffle(_random);
    // 대소문자만 다른 중복 제거 후 최대 3개
    final distractors = <String>[];
    final seenKeys = <String>{correctKey};
    for (final e in others) {
      final k = e.toLowerCase().trim();
      if (k.isEmpty || !seenKeys.add(k)) continue;
      distractors.add(e);
      if (distractors.length == 3) break;
    }

    // 4차: 풀이 부족하면 유사 철자 오답으로 4지선다 채움 (실재 유의어 아님)
    if (distractors.length < 3) {
      final synthetic = WordDistractorGenerator(random: _random)
          .englishChoices(word.en);
      for (final e in synthetic) {
        final k = e.toLowerCase().trim();
        if (k.isEmpty || !seenKeys.add(k)) continue;
        if (banned.contains(k)) continue;
        distractors.add(e);
        if (distractors.length == 3) break;
      }
    }

    final promptKo = word.ko.trim().isEmpty ? word.en : word.ko.trim();
    final choices = [word.en, ...distractors]..shuffle(_random);
    return WordQuizQuestion(
      themeId: themeId,
      promptKo: promptKo,
      correctEn: word.en,
      choices: choices,
      exampleKo: word.exampleKo,
      exampleEn: word.exampleEn,
      pos: word.pos,
    );
  }

  List<WordQuizQuestion> _buildClozeMultipleChoice(
    WordTheme theme,
    int count,
    WordVocabMode vocabMode,
  ) {
    final pool = studyPoolFor(theme, vocabMode);
    if (pool.isEmpty) return [];

    final shuffled = List<WordEntry>.from(pool)..shuffle(_random);
    final selected = shuffled.take(count.clamp(1, shuffled.length));
    // 테마 풀이 작을 때 전역 단어로 보기 보충 (비동기 없이 캐시 테마 사용)
    final enPool = <String>{
      ...pool.map((w) => w.en),
      ...theme.words.map((w) => w.en),
      ...(_cache ?? const <WordTheme>[])
          .expand((t) => t.words.map((w) => w.en)),
    }.toList();

    return selected
        .map((word) {
          final base = _questionForWord(
            themeId: theme.id,
            word: word,
            distractorPool: enPool,
            allThemeWords: pool,
          );
          return WordQuizQuestion(
            themeId: base.themeId,
            promptKo: base.promptKo,
            correctEn: base.correctEn,
            choices: base.choices,
            // 객관식은 의미 4지선다 (필기 cloze 아님)
            quizType: WordQuizType.meaningChoice,
            exampleKo: word.exampleKo,
            exampleEn: word.exampleEn,
            pos: word.pos ?? base.pos,
          );
        })
        .toList();
  }

  /// 감정동사 등 cloze 테마 — 모드별 학습·퀴즈 풀
  List<WordEntry> studyPoolFor(WordTheme theme, WordVocabMode mode) {
    if (!theme.isClozeHandwriting || theme.groups.isEmpty) {
      return List<WordEntry>.from(theme.words);
    }
    final defaultPos = theme.words.isNotEmpty ? theme.words.first.pos : null;
    final out = <WordEntry>[];
    for (final g in theme.groups) {
      out.add(
        WordEntry(
          en: g.essentialEn,
          ko: g.essentialKo,
          pos: defaultPos,
          exampleEn: g.mainExample.isNotEmpty ? g.mainExample : null,
          exampleKo: g.exampleKo ?? g.cloze?.exampleKo,
          priority: g.essentialPriority,
        ),
      );
      if (mode == WordVocabMode.synonym || mode == WordVocabMode.all) {
        for (final s in g.synonyms) {
          out.add(
            WordEntry(
              en: s.en,
              ko: s.ko,
              pos: defaultPos,
              // 유의어 전용 예문이 있으면 사용, 없으면 essential 예문에 치환
              exampleEn: s.example.trim().isNotEmpty
                  ? s.example
                  : _exampleWithLemma(
                      g.mainExample,
                      g.essentialEn,
                      s.en,
                    ),
              exampleKo: g.exampleKo ?? g.cloze?.exampleKo,
            ),
          );
        }
      }
      if (mode == WordVocabMode.antonym || mode == WordVocabMode.all) {
        for (final a in g.antonyms) {
          out.add(
            WordEntry(
              en: a.en,
              ko: a.ko,
              pos: defaultPos,
              exampleEn: a.example.trim().isNotEmpty
                  ? a.example
                  : _exampleWithLemma(
                      g.mainExample,
                      g.essentialEn,
                      a.en,
                    ),
              exampleKo: g.exampleKo ?? g.cloze?.exampleKo,
            ),
          );
        }
      }
    }
    return out;
  }

  /// essential 예문에서 표제어를 유의·반의어 lemma로 치환 (형태가 같거나 blank 원형일 때).
  static String? _exampleWithLemma(
    String mainExample,
    String essentialEn,
    String lemma,
  ) {
    final ex = mainExample.trim();
    if (ex.isEmpty) return null;
    final re = RegExp('\\b${RegExp.escape(essentialEn)}\\b', caseSensitive: false);
    if (!re.hasMatch(ex)) return ex;
    return ex.replaceFirstMapped(re, (m) {
      final matched = m[0]!;
      if (matched == matched.toUpperCase() && matched.length > 1) {
        return lemma.toUpperCase();
      }
      if (matched[0] == matched[0].toUpperCase()) {
        if (lemma.isEmpty) return lemma;
        return '${lemma[0].toUpperCase()}${lemma.substring(1)}';
      }
      return lemma.toLowerCase();
    });
  }

  int get totalWordCount =>
      _cache?.fold(0, (s, t) => s! + t.words.length) ?? 0;

  /// 동일 essential이 여러 테마에 있을 때 cloze·syn/ant가 풍부한 그룹 선택
  static WordGroup _pickPreferredEssentialGroup(List<WordGroup> groups) {
    return groups.reduce(
      (best, next) =>
          _groupLookupScore(next) > _groupLookupScore(best) ? next : best,
    );
  }

  static int _groupLookupScore(WordGroup g) {
    var score = g.synonyms.length + g.antonyms.length;
    if (g.cloze != null) score += 10;
    if (g.morpheme != null) score += 3;
    if (g.mainExample.trim().isNotEmpty) score += 1;
    return score;
  }

  /// Fast lookup using the built index (separate robust method for syn/ant coverage)
  /// [themeId]가 있으면 해당 테마의 essential 우선 [WordTheme.groupFor] 사용
  WordGroup? groupForWord(String en, {String? themeId}) {
    final low = en.toLowerCase();
    if (themeId != null && _cache != null) {
      for (final t in _cache!) {
        if (t.id == themeId) return t.groupFor(en);
      }
    }
    return _wordToGroup[low];
  }

  /// Separate method for "contextual related" (same theme/passage peers) as fallback
  /// when no rich curated group is available. Helps reflect more words in vocab reinforcement.
  Future<List<String>> getContextualRelated(String en, {int max = 3}) async {
    final themes = await loadThemes();
    final low = en.toLowerCase();
    for (final t in themes) {
      final has = t.words.any((w) => w.en.toLowerCase() == low);
      if (has) {
        final others = t.words
            .where((w) => w.en.toLowerCase() != low)
            .take(max)
            .map((w) => '${w.en} (${w.ko})')
            .toList();
        if (others.isNotEmpty) return others;
      }
    }
    return [];
  }

  /// Collect relevant groups for a list of words (used when saving user themes from reinforcement
  /// so that "나의 단어장" carries syn/ant data instead of always empty groups).
  List<WordGroup> collectGroupsForWords(List<String> words) {
    final seen = <String>{};
    final res = <WordGroup>[];
    for (final w in words) {
      final g = groupForWord(w);
      if (g != null) {
        final key = g.essentialEn.toLowerCase();
        if (!seen.contains(key)) {
          seen.add(key);
          res.add(g);
        }
      }
    }
    return res;
  }

  /// 사용자가 등록한 단어(나의 단어장, id 'my_' 시작)를 우선으로 의미(ko)를 찾음.
  /// 사용자가 직접 저장한 의미가 있으면 그걸 반환 (일관된 개인 단어장 의미 사용).
  /// 없으면 자산 DB에서 수집하여 ' / ' 로 연결.
  /// 없으면 null (그때 ML Kit fallback).
  Future<String?> getPrioritizedMeaning(String en) async {
    final themes = await loadThemes();

    final userThemes = themes.where((t) => t.id.startsWith('my_')).toList();
    final assetThemes = themes.where((t) => !t.id.startsWith('my_')).toList();

    final meanings = <String>[];

    // 1. 사용자가 등록한 테마 우선
    for (final t in userThemes) {
      for (final entry in t.words) {
        if (entry.en.toLowerCase() == en.toLowerCase() &&
            entry.ko.isNotEmpty &&
            !meanings.contains(entry.ko)) {
          meanings.add(entry.ko);
        }
      }
    }

    // 2. 없으면 자산 DB
    if (meanings.isEmpty) {
      for (final t in assetThemes) {
        for (final entry in t.words) {
          if (entry.en.toLowerCase() == en.toLowerCase() &&
              entry.ko.isNotEmpty &&
              !meanings.contains(entry.ko)) {
            meanings.add(entry.ko);
          }
        }
      }
    }

    return meanings.isNotEmpty ? meanings.join(' / ') : null;
  }
}

final wordRepository = WordRepository();
