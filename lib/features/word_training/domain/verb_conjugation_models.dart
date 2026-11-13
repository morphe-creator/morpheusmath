/// 동사 3단변화 (원형–과거–과거분사) 학습 모델.
///
/// AAA: 원형=과거=과거분사 (cut–cut–cut)
/// ABB: 과거=과거분사 (buy–bought–bought)
/// ABC: 세 형태가 다름 (go–went–gone)
/// ABA: 원형=과거분사 (come–came–come)
/// AAC: 원형=과거, 분사만 다름 (beat–beat–beaten)

enum VerbConjugationPattern {
  aaa,
  abb,
  abc,
  aba,
  aac;

  String get id => name;

  String get labelKo => switch (this) {
        VerbConjugationPattern.aaa => 'AAA 구조',
        VerbConjugationPattern.abb => 'ABB 구조',
        VerbConjugationPattern.abc => 'ABC 구조',
        VerbConjugationPattern.aba => 'ABA 구조',
        VerbConjugationPattern.aac => 'AAC 구조',
      };

  String get labelEn => switch (this) {
        VerbConjugationPattern.aaa => 'AAA (all same)',
        VerbConjugationPattern.abb => 'ABB (past = pp)',
        VerbConjugationPattern.abc => 'ABC (all different)',
        VerbConjugationPattern.aba => 'ABA (base = pp)',
        VerbConjugationPattern.aac => 'AAC (base = past)',
      };

  String get subtitleKo => switch (this) {
        VerbConjugationPattern.aaa => '원형·과거·분사가 같음',
        VerbConjugationPattern.abb => '과거와 과거분사가 같음',
        VerbConjugationPattern.abc => '원형·과거·분사가 모두 다름',
        VerbConjugationPattern.aba => '원형과 과거분사가 같음',
        VerbConjugationPattern.aac => '원형과 과거가 같고 분사만 다름',
      };

  static VerbConjugationPattern? tryParse(String? raw) {
    if (raw == null) return null;
    final t = raw.trim().toLowerCase();
    for (final p in values) {
      if (p.name == t) return p;
    }
    return null;
  }
}

enum VerbFormSlot {
  base,
  past,
  pastParticiple;

  String get labelKo => switch (this) {
        VerbFormSlot.base => '원형',
        VerbFormSlot.past => '과거형',
        VerbFormSlot.pastParticiple => '과거분사',
      };
}

class VerbConjugationEntry {
  const VerbConjugationEntry({
    required this.base,
    required this.past,
    required this.pastParticiple,
    required this.presentParticiple,
    required this.baseKo,
    required this.pastKo,
    required this.ppKo,
    required this.ingKo,
    required this.baseExampleEn,
    required this.baseExampleKo,
    required this.pastExampleEn,
    required this.pastExampleKo,
    required this.ppExampleEn,
    required this.ppExampleKo,
    this.priority = 3,
  });

  final String base;
  final String past;
  final String pastParticiple;
  final String presentParticiple;
  final String baseKo;
  final String pastKo;
  final String ppKo;
  final String ingKo;
  final String baseExampleEn;
  final String baseExampleKo;
  final String pastExampleEn;
  final String pastExampleKo;
  final String ppExampleEn;
  final String ppExampleKo;
  final int priority;

  String formOf(VerbFormSlot slot) => switch (slot) {
        VerbFormSlot.base => base,
        VerbFormSlot.past => past,
        VerbFormSlot.pastParticiple => pastParticiple,
      };

  String meaningOf(VerbFormSlot slot) => switch (slot) {
        VerbFormSlot.base => baseKo,
        VerbFormSlot.past => pastKo,
        VerbFormSlot.pastParticiple => ppKo,
      };

  String exampleEnOf(VerbFormSlot slot) => switch (slot) {
        VerbFormSlot.base => baseExampleEn,
        VerbFormSlot.past => pastExampleEn,
        VerbFormSlot.pastParticiple => ppExampleEn,
      };

  String exampleKoOf(VerbFormSlot slot) => switch (slot) {
        VerbFormSlot.base => baseExampleKo,
        VerbFormSlot.past => pastExampleKo,
        VerbFormSlot.pastParticiple => ppExampleKo,
      };

  /// 오답노트 키·표시용
  String get tripleEn => '$base · $past · $pastParticiple';
  String get tripleKo => '$baseKo · $pastKo · $ppKo';

  factory VerbConjugationEntry.fromJson(Map<String, dynamic> json) {
    final base = (json['base'] as String? ?? '').trim();
    final past = (json['past'] as String? ?? base).trim();
    final pp = (json['past_participle'] as String? ?? past).trim();
    final ing = (json['present_participle'] as String? ?? '${base}ing').trim();
    return VerbConjugationEntry(
      base: base,
      past: past,
      pastParticiple: pp,
      presentParticiple: ing,
      baseKo: (json['base_ko'] as String? ?? '').trim(),
      pastKo: (json['past_ko'] as String? ?? '').trim(),
      ppKo: (json['pp_ko'] as String? ?? '').trim(),
      ingKo: (json['ing_ko'] as String? ?? '').trim(),
      baseExampleEn: (json['base_example_en'] as String? ?? '').trim(),
      baseExampleKo: (json['base_example_ko'] as String? ?? '').trim(),
      pastExampleEn: (json['past_example_en'] as String? ?? '').trim(),
      pastExampleKo: (json['past_example_ko'] as String? ?? '').trim(),
      ppExampleEn: (json['pp_example_en'] as String? ?? '').trim(),
      ppExampleKo: (json['pp_example_ko'] as String? ?? '').trim(),
      priority: (json['priority'] as num?)?.toInt() ?? 3,
    );
  }
}

class VerbConjugationTheme {
  const VerbConjugationTheme({
    required this.id,
    required this.pattern,
    required this.nameKo,
    required this.nameEn,
    required this.subtitleKo,
    required this.entries,
  });

  final String id;
  final VerbConjugationPattern pattern;
  final String nameKo;
  final String nameEn;
  final String subtitleKo;
  final List<VerbConjugationEntry> entries;

  int get count => entries.length;

  factory VerbConjugationTheme.fromJson(Map<String, dynamic> json) {
    final pattern = VerbConjugationPattern.tryParse(json['pattern'] as String?) ??
        VerbConjugationPattern.abc;
    final list = (json['verbs'] as List? ?? [])
        .map((e) => VerbConjugationEntry.fromJson(
              (e as Map).cast<String, dynamic>(),
            ))
        .where((e) => e.base.isNotEmpty)
        .toList();
    return VerbConjugationTheme(
      id: (json['id'] as String? ?? '').trim(),
      pattern: pattern,
      nameKo: (json['name_ko'] as String? ?? pattern.labelKo).trim(),
      nameEn: (json['name_en'] as String? ?? pattern.labelEn).trim(),
      subtitleKo:
          (json['subtitle_ko'] as String? ?? pattern.subtitleKo).trim(),
      entries: list,
    );
  }
}
