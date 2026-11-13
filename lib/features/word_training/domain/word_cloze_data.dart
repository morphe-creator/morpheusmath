/// 예문 빈칸·시제/수 일치 메타데이터
class VerbAgreement {
  const VerbAgreement({
    required this.tense,
    required this.person,
    required this.number,
    this.wordClass = 'verb',
    this.usage = 'finite',
  });

  final String tense;
  final String person;
  final String number;

  /// `verb` | `adjective`
  final String wordClass;

  /// 동사: `finite` / 형용사: `predicative` | `participle` | `attributive`
  final String usage;

  factory VerbAgreement.fromJson(Map<String, dynamic> json) => VerbAgreement(
        tense: json['tense'] as String? ?? 'present',
        person: json['person'] as String? ?? 'third',
        number: json['number'] as String? ?? 'singular',
        wordClass: json['word_class'] as String? ?? 'verb',
        usage: json['usage'] as String? ?? 'finite',
      );
}

class VerbForms {
  const VerbForms({
    required this.base,
    this.thirdSingular,
    this.past,
    this.presentParticiple,
    this.pastParticiple,
  });

  final String base;
  final String? thirdSingular;
  final String? past;
  final String? presentParticiple;
  final String? pastParticiple;

  factory VerbForms.fromJson(Map<String, dynamic> json) => VerbForms(
        base: json['base'] as String,
        thirdSingular: json['third_singular'] as String?,
        past: json['past'] as String?,
        presentParticiple: json['present_participle'] as String?,
        pastParticiple: json['past_participle'] as String?,
      );
}

class WordClozeData {
  const WordClozeData({
    required this.sentence,
    required this.blankForm,
    required this.exampleKo,
    required this.agreement,
    required this.verbForms,
  });

  final String sentence;
  final String blankForm;
  final String exampleKo;
  final VerbAgreement agreement;
  final VerbForms verbForms;

  factory WordClozeData.fromJson(Map<String, dynamic> json) => WordClozeData(
        sentence: json['sentence'] as String,
        blankForm: json['blank_form'] as String,
        exampleKo: json['example_ko'] as String? ?? '',
        agreement: VerbAgreement.fromJson(
          (json['agreement'] as Map?)?.cast<String, dynamic>() ?? {},
        ),
        verbForms: VerbForms.fromJson(
          (json['verb_forms'] as Map).cast<String, dynamic>(),
        ),
      );
}