import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';

/// 예문 빈칸 정답 표면형 — 동사(시제·수·조동사/to) / 형용사(기본형·분사)
///
/// ## 우선순위 (주관식 정답)
/// 1. essential lemma → JSON `blank_form` (문장과 일치하는 권위 값)
/// 2. 문장 문맥(will/can/to/did …)이 원형·분사 등을 강제하면 그에 맞춤
/// 3. `agreement` + `verb_forms`로 활용
///
/// 유의·반의어는 essential의 blank_form이 어떤 형태(slot)인지 보고 같은 slot을 적용.
class ClozeSurfaceForm {
  const ClozeSurfaceForm._();

  /// 퀴즈·채점용 정답 표면형 (lemma별).
  ///
  /// 우선순위:
  /// 1. 문장 문맥이 원형/분사 등을 **강제** (will/can/did/to/is … + 빈칸)
  /// 2. essential + `blank_form` (문장에 쓰인 표면형)
  /// 3. blank_form의 morph slot을 lemma에 적용 / agreement
  static String surfaceForTarget({
    required String lemma,
    required String essentialLemma,
    required WordClozeData cloze,
  }) {
    final forms = formsForLemma(
      lemma: lemma,
      essentialLemma: essentialLemma,
      template: cloze.verbForms,
    );
    final isEssential = _norm(lemma) == _norm(essentialLemma);
    final blank = cloze.blankForm.trim();
    final agreement = resolveAgreement(cloze);

    // 1) 동사 + 조동사/to 문맥만 형태 강제
    //    (will _____ rain 의 부사 probably 등은 제외)
    if (_isVerbWordClass(cloze.agreement.wordClass) &&
        _sentenceForcesMorphSlot(cloze.sentence)) {
      final forced = inferMorphSlot(
        blankForm: null,
        template: cloze.verbForms,
        agreement: agreement,
      );
      return applyMorphSlot(
        forms: forms,
        slot: forced,
        agreement: agreement,
      );
    }

    // 2) essential: blank_form이 문장 정답
    if (isEssential && blank.isNotEmpty) {
      return blank;
    }

    // 3) 유의·반의어: essential blank의 slot을 따르거나 agreement
    final slot = inferMorphSlot(
      blankForm: blank.isNotEmpty ? blank : null,
      template: cloze.verbForms,
      agreement: agreement,
    );
    return applyMorphSlot(forms: forms, slot: slot, agreement: agreement);
  }

  static bool _sentenceForcesMorphSlot(String sentence) {
    return _hasBareInfinitiveContext(sentence) ||
        _hasToInfinitiveContext(sentence);
  }

  /// 하위 호환: agreement만으로 표면형 (blank/문장 미반영).
  static String surface({
    required String lemma,
    required VerbForms forms,
    required VerbAgreement agreement,
  }) {
    return applyMorphSlot(
      forms: forms,
      slot: slotFromAgreement(agreement),
      agreement: agreement,
    );
  }

  /// synonym/antonym용 VerbForms.
  static VerbForms formsForLemma({
    required String lemma,
    required String essentialLemma,
    required VerbForms template,
  }) {
    if (_norm(lemma) == _norm(essentialLemma)) return template;
    return VerbForms(base: lemma);
  }

  /// 문장 앞 문맥으로 usage/tense 보정.
  /// will/can/did/to … + 빈칸 → 원형(bare/to infinitive).
  /// 부사·명사·형용사 빈칸에는 적용하지 않음.
  static VerbAgreement resolveAgreement(WordClozeData cloze) {
    final base = cloze.agreement;
    if (!_isVerbWordClass(base.wordClass)) return base;

    final sentence = cloze.sentence;
    if (_hasBareInfinitiveContext(sentence)) {
      return VerbAgreement(
        tense: 'present',
        person: base.person,
        number: base.number,
        wordClass: 'verb',
        usage: 'bare_infinitive',
      );
    }
    if (_hasToInfinitiveContext(sentence)) {
      return VerbAgreement(
        tense: 'present',
        person: base.person,
        number: base.number,
        wordClass: 'verb',
        usage: 'infinitive',
      );
    }
    // 진행/완료(is ___ing, have ___ed) 자동 감지는
    // "was _____ sad" 같은 명사·형용사 빈칸과 충돌하므로 쓰지 않는다.
    // 해당 형태는 blank_form / agreement.usage로 명시한다.
    return base;
  }

  static bool _isVerbWordClass(String wordClass) {
    final w = wordClass.toLowerCase();
    return w == 'verb' || w.isEmpty;
  }

  static String? agreementHint({
    required String typed,
    required String correct,
    required VerbForms forms,
    required VerbAgreement agreement,
    String? sentence,
  }) {
    final agr = sentence != null && sentence.contains('_____')
        ? resolveAgreement(
            WordClozeData(
              sentence: sentence,
              blankForm: correct,
              exampleKo: '',
              agreement: agreement,
              verbForms: forms,
            ),
          )
        : agreement;

    if (agr.wordClass == 'adjective') {
      return _adjectiveHint(typed, correct, forms, agr);
    }
    return _verbHint(typed, correct, forms, agr);
  }

  /// 주관식 채점: 대소문자·공백·구두점 무시.
  /// 인식 흔들림(I/l, 0/o 등)과 선행 to 를 완화한다.
  static bool matchesAnswer(String typed, String correct) {
    final a = _normLoose(typed);
    final b = _normLoose(correct);
    if (a.isEmpty || b.isEmpty) return false;
    if (a == b) return true;
    // ink OCR: 흔한 1글자 혼동 보정 후 재비교
    if (_normLooseOcr(a) == _normLooseOcr(b)) return true;
    return false;
  }

  static String _normLoose(String s) {
    var t = s.trim().toLowerCase();
    // 동사 부정사 표기 "to run" → run
    if (t.startsWith('to ') && t.length > 3) {
      t = t.substring(3).trim();
    }
    return t.replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  static String _normLooseOcr(String s) => s
      .replaceAll('0', 'o')
      .replaceAll('1', 'l')
      .replaceAll('5', 's')
      .replaceAll('|', 'l');

  // ---------------------------------------------------------------------------
  // Morph slots
  // ---------------------------------------------------------------------------

  static MorphSlot inferMorphSlot({
    String? blankForm,
    required VerbForms template,
    required VerbAgreement agreement,
  }) {
    // 문맥이 원형·분사를 강제하면 slot 고정
    if (_isBaseUsage(agreement)) return MorphSlot.base;
    if (agreement.usage == 'present_participle') {
      return MorphSlot.presentParticiple;
    }
    if (agreement.usage == 'past_participle') {
      return MorphSlot.pastParticiple;
    }

    if (blankForm != null && blankForm.trim().isNotEmpty) {
      final fromBlank = slotMatchingForm(blankForm, template);
      if (fromBlank != null) return fromBlank;
    }
    return slotFromAgreement(agreement);
  }

  static MorphSlot slotFromAgreement(VerbAgreement agreement) {
    if (agreement.wordClass == 'adjective') {
      if (agreement.usage == 'participle') return MorphSlot.past;
      return MorphSlot.base;
    }
    if (_isBaseUsage(agreement)) return MorphSlot.base;
    if (agreement.usage == 'present_participle') {
      return MorphSlot.presentParticiple;
    }
    if (agreement.usage == 'past_participle') {
      return MorphSlot.pastParticiple;
    }
    if (agreement.tense == 'past') return MorphSlot.past;
    if (agreement.tense == 'present' &&
        agreement.person == 'third' &&
        agreement.number == 'singular') {
      return MorphSlot.thirdSingular;
    }
    return MorphSlot.base;
  }

  static MorphSlot? slotMatchingForm(String form, VerbForms template) {
    final n = _norm(form);
    if (n.isEmpty) return null;
    if (n == _norm(template.base)) return MorphSlot.base;
    final third =
        template.thirdSingular ?? _regularThirdSingular(template.base);
    if (n == _norm(third)) return MorphSlot.thirdSingular;
    final past = template.past ?? _regularPast(template.base);
    if (n == _norm(past)) return MorphSlot.past;
    final ing =
        template.presentParticiple ?? _regularPresentParticiple(template.base);
    if (n == _norm(ing)) return MorphSlot.presentParticiple;
    final pp = template.pastParticiple ?? past;
    if (n == _norm(pp)) return MorphSlot.pastParticiple;
    return null;
  }

  static String applyMorphSlot({
    required VerbForms forms,
    required MorphSlot slot,
    required VerbAgreement agreement,
  }) {
    if (agreement.wordClass == 'adjective') {
      if (agreement.usage == 'participle' && forms.past != null) {
        return forms.past!;
      }
      // lemma가 past 형태면 past, 아니면 base
      return forms.base;
    }

    switch (slot) {
      case MorphSlot.base:
        return forms.base;
      case MorphSlot.thirdSingular:
        return forms.thirdSingular ?? _regularThirdSingular(forms.base);
      case MorphSlot.past:
        return forms.past ?? _regularPast(forms.base);
      case MorphSlot.presentParticiple:
        return forms.presentParticiple ??
            _regularPresentParticiple(forms.base);
      case MorphSlot.pastParticiple:
        return forms.pastParticiple ??
            forms.past ??
            _regularPast(forms.base);
    }
  }

  static bool _isBaseUsage(VerbAgreement a) {
    final u = a.usage;
    return u == 'bare_infinitive' ||
        u == 'infinitive' ||
        u == 'base' ||
        a.tense == 'future' ||
        a.tense == 'modal';
  }

  // ---------------------------------------------------------------------------
  // Sentence context (_____ 앞 토큰)
  // ---------------------------------------------------------------------------

  /// will/can/should/did (not) /please … + 빈칸 → 동사 원형
  /// `did not _____`, `doesn't _____` 포함.
  static final _bareInfinitiveRe = RegExp(
    r"\b("
    r"will|would|can|could|shall|should|may|might|must|"
    r"do|does|did|"
    r"don't|doesn't|didn't|"
    r"please|let's|lets"
    r")(?:\s+not)?\s+_____",
    caseSensitive: false,
  );

  static final _toInfinitiveRe = RegExp(
    r'\bto\s+_____',
    caseSensitive: false,
  );

  static bool _hasBareInfinitiveContext(String sentence) =>
      _bareInfinitiveRe.hasMatch(sentence);

  static bool _hasToInfinitiveContext(String sentence) =>
      _toInfinitiveRe.hasMatch(sentence);

  // ---------------------------------------------------------------------------
  // Hints
  // ---------------------------------------------------------------------------

  static String? _verbHint(
    String typed,
    String correct,
    VerbForms forms,
    VerbAgreement agreement,
  ) {
    final norm = _norm(typed);
    if (norm == _norm(correct)) return null;

    final base = _norm(forms.base);
    final third = _norm(
      forms.thirdSingular ?? _regularThirdSingular(forms.base),
    );
    final past = _norm(forms.past ?? _regularPast(forms.base));
    final correctN = _norm(correct);

    final isKnownForm =
        norm == base || norm == third || norm == past || norm == correctN;
    if (!isKnownForm) return null;

    if (_isBaseUsage(agreement)) {
      if (norm == third || norm == past) {
        final why = agreement.usage == 'infinitive'
            ? 'to부정사'
            : (agreement.tense == 'future' || agreement.usage == 'bare_infinitive'
                ? '조동사·do/does/did 뒤'
                : '이 문맥');
        return '$why에는 동사 원형 "${forms.base}"가 필요합니다. (입력: $typed)';
      }
    }

    if (agreement.tense == 'present' &&
        agreement.person == 'third' &&
        agreement.number == 'singular' &&
        !_isBaseUsage(agreement) &&
        norm == base) {
      return '3인칭 단수 주어이므로 "$third" 형태가 필요합니다.';
    }
    if (agreement.tense == 'present' &&
        agreement.number == 'plural' &&
        norm == third) {
      return '복수 주어이므로 동사 원형 "$base"가 필요합니다.';
    }
    if (agreement.tense == 'past' &&
        agreement.usage != 'past_participle' &&
        !_isBaseUsage(agreement) &&
        norm == base) {
      return '과거 시제이므로 "$past" 형태가 필요합니다.';
    }
    if (agreement.tense == 'present' &&
        !_isBaseUsage(agreement) &&
        norm == past) {
      return '현재 시제 문장이므로 "$correct" 형태가 필요합니다.';
    }
    if (norm != correctN && isKnownForm) {
      return '이 빈칸에는 "$correct" 형태가 맞습니다.';
    }
    return null;
  }

  static String? _adjectiveHint(
    String typed,
    String correct,
    VerbForms forms,
    VerbAgreement agreement,
  ) {
    final norm = _norm(typed);
    if (norm == _norm(correct)) return null;

    if (agreement.usage == 'participle' && forms.past != null) {
      final past = _norm(forms.past!);
      final base = _norm(forms.base);
      if (norm == base) {
        return '이 문맥에서는 과거분사 형용사 "$past"가 필요합니다.';
      }
      if (norm == _norm(_regularPresentParticiple(forms.base))) {
        return '사람의 감정은 "-ed" 형태("$past")로 씁니다. (-ing는 사물·상황을 꾸밀 때)';
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Morphology helpers
  // ---------------------------------------------------------------------------

  static String _norm(String s) =>
      s.trim().toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');

  static String _regularThirdSingular(String base) {
    final b = base.toLowerCase();
    if (b.endsWith('y') && b.length > 1 && !_isVowel(b[b.length - 2])) {
      return '${b.substring(0, b.length - 1)}ies';
    }
    if (b.endsWith('s') ||
        b.endsWith('sh') ||
        b.endsWith('ch') ||
        b.endsWith('x') ||
        b.endsWith('z') ||
        b.endsWith('o')) {
      return '${b}es';
    }
    return '${b}s';
  }

  static String _regularPast(String base) {
    final b = base.toLowerCase();
    if (b.endsWith('e')) return '${b}d';
    if (b.endsWith('y') && b.length > 1 && !_isVowel(b[b.length - 2])) {
      return '${b.substring(0, b.length - 1)}ied';
    }
    return '${b}ed';
  }

  static String _regularPresentParticiple(String base) {
    final b = base.toLowerCase();
    if (b.endsWith('e') && !b.endsWith('ee')) {
      return '${b.substring(0, b.length - 1)}ing';
    }
    return '${b}ing';
  }

  static bool _isVowel(String c) => 'aeiou'.contains(c);
}

/// 동사 형태 slot (blank_form / agreement 해석 결과)
enum MorphSlot {
  base,
  thirdSingular,
  past,
  presentParticiple,
  pastParticiple,
}
