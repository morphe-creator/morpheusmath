import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';

/// 동사 3단변화 주관식 채점과 문항 유형(하나만 / 순차 세 칸).
class VerbConjugationScoring {
  VerbConjugationScoring._();

  /// 영국·미국 철자 등, 같은 의미로 허용할 복수 정답.
  /// 과거분사 전용 형태는 [VerbFormSlot.pastParticiple]에서만 연다.
  static const Map<String, List<String>> _spellingPairs = {
    'learned': ['learnt'],
    'learnt': ['learned'],
    'dreamed': ['dreamt'],
    'dreamt': ['dreamed'],
    'burned': ['burnt'],
    'burnt': ['burned'],
    'spelled': ['spelt'],
    'spelt': ['spelled'],
    'smelled': ['smelt'],
    'smelt': ['smelled'],
    'spilled': ['spilt'],
    'spilt': ['spilled'],
    'spoiled': ['spoilt'],
    'spoilt': ['spoiled'],
    'leaped': ['leapt'],
    'leapt': ['leaped'],
    'kneeled': ['knelt'],
    'knelt': ['kneeled'],
    'dwelled': ['dwelt'],
    'dwelt': ['dwelled'],
    'lighted': ['lit'],
    'lit': ['lighted'],
  };

  /// 과거분사에서만 서로 허용 (과거형 자리에는 열지 않음).
  static const Map<String, List<String>> _ppOnlyPairs = {
    'got': ['gotten'],
    'gotten': ['got'],
    'showed': ['shown'],
    'shown': ['showed'],
    'proved': ['proven'],
    'proven': ['proved'],
  };

  /// 과거·과거분사에서만 허용. 원형 자리의 fit 에 fitted 를 주지 않는다.
  static const Map<String, List<String>> _pastOrPpPairs = {
    'fit': ['fitted'],
    'fitted': ['fit'],
    'quit': ['quitted'],
    'quitted': ['quit'],
    'wed': ['wedded'],
    'wedded': ['wed'],
  };

  static final RegExp _formSplit = RegExp(r'[/|,;·]| 또는 ');
  static final RegExp _nonAlnum = RegExp(r'[^a-z0-9]');

  static const List<Set<String>> _confusable = [
    {'i', 'l', '1'},
    {'o', '0'},
    {'s', '5'},
  ];

  /// 대소문자·양끝 공백·구두점을 무시하고 소문자 알파벳·숫자만 남긴다.
  static String normalize(String raw) {
    var t = raw.trim().toLowerCase();
    if (t.startsWith('to ') && t.length > 3) {
      t = t.substring(3).trim();
    }
    t = t.replaceAll(_nonAlnum, '');
    return t;
  }

  /// 정답 칸에 허용되는 철자 집합 (슬래시 표기 + 복수 정답).
  static Set<String> acceptedForms(
    String canonical, {
    VerbFormSlot? slot,
  }) {
    final out = <String>{};
    for (final part in canonical.split(_formSplit)) {
      final n = normalize(part);
      if (n.isNotEmpty) out.add(n);
    }
    final extras = <String>{};
    for (final form in out) {
      extras.addAll(_alternatesOf(form, slot));
    }
    out.addAll(extras);
    return out;
  }

  static Iterable<String> _alternatesOf(String form, VerbFormSlot? slot) {
    final out = <String>[];
    out.addAll(_spellingPairs[form] ?? const []);
    if (slot == null ||
        slot == VerbFormSlot.past ||
        slot == VerbFormSlot.pastParticiple) {
      out.addAll(_pastOrPpPairs[form] ?? const []);
    }
    if (slot == null || slot == VerbFormSlot.pastParticiple) {
      out.addAll(_ppOnlyPairs[form] ?? const []);
    }
    return out.map(normalize).where((s) => s.isNotEmpty);
  }

  /// 인식 후보 중 하나라도 정답이면 true.
  static bool matchesAny(
    Iterable<String> candidates,
    String canonical, {
    VerbFormSlot? slot,
  }) {
    final accepted = acceptedForms(canonical, slot: slot);
    if (accepted.isEmpty) return false;
    for (final raw in candidates) {
      final n = normalize(raw);
      if (n.isEmpty) continue;
      for (final a in accepted) {
        if (n == a || confusableEquals(n, a)) return true;
      }
    }
    return false;
  }

  static bool matches(String typed, String canonical, {VerbFormSlot? slot}) =>
      matchesAny([typed], canonical, slot: slot);

  /// 세 칸(원형·과거·과거분사)을 칸마다 채점한다.
  static List<bool> scoreTriple(
    List<Iterable<String>> candidatesBySlot,
    List<String> answers,
  ) {
    final slots = VerbFormSlot.values;
    final n = answers.length < 3 ? answers.length : 3;
    return List<bool>.generate(n, (i) {
      final cands = i < candidatesBySlot.length
          ? candidatesBySlot[i]
          : const <String>[];
      return matchesAny(
        cands,
        answers[i],
        slot: i < slots.length ? slots[i] : null,
      );
    });
  }

  static bool matchesTriple(
    List<Iterable<String>> candidatesBySlot,
    List<String> answers,
  ) {
    if (answers.length < 3 || candidatesBySlot.length < 3) return false;
    return scoreTriple(candidatesBySlot, answers).every((ok) => ok);
  }

  /// 후보 중 정답에 해당하는 첫 항. 없으면 첫 비어 있지 않은 후보.
  static String? bestDisplay(
    Iterable<String> candidates,
    String canonical, {
    VerbFormSlot? slot,
  }) {
    final accepted = acceptedForms(canonical, slot: slot);
    String? first;
    for (final raw in candidates) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      first ??= trimmed;
      final n = normalize(trimmed);
      for (final a in accepted) {
        if (n == a || confusableEquals(n, a)) return trimmed;
      }
    }
    return first;
  }

  /// 길이가 같을 때만, l/I·0/o·5/s 혼동을 허용한다.
  static bool confusableEquals(String a, String b) {
    if (a == b) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final ca = a[i];
      final cb = b[i];
      if (ca == cb) continue;
      if (!_isConfusable(ca, cb)) return false;
    }
    return true;
  }

  static bool _isConfusable(String a, String b) {
    for (final group in _confusable) {
      if (group.contains(a) && group.contains(b)) return true;
    }
    return false;
  }
}

/// 원형·과거·과거분사 중 한 칸만 묻고, 나머지는 보여 주는 문항.
class VerbSingleFormPrompt {
  const VerbSingleFormPrompt({
    required this.entry,
    required this.askedSlot,
    required this.sentence,
    required this.exampleKo,
    required this.answer,
    required this.revealed,
  });

  final VerbConjugationEntry entry;
  final VerbFormSlot askedSlot;
  final String sentence;
  final String exampleKo;
  final String answer;

  /// 묻지 않는 칸에 보여줄 형태.
  final Map<VerbFormSlot, String> revealed;

  Set<String> get accepted =>
      VerbConjugationScoring.acceptedForms(answer, slot: askedSlot);

  static VerbSingleFormPrompt fromEntry(
    VerbConjugationEntry entry,
    VerbFormSlot slot,
  ) {
    final answer = entry.formOf(slot);
    final full = entry.exampleEnOf(slot);
    final re = RegExp(RegExp.escape(answer), caseSensitive: false);
    final sentence = full.contains(re)
        ? full.replaceFirst(re, '_____')
        : '_____ ${full.split(' ').skip(1).join(' ')}';
    final revealed = <VerbFormSlot, String>{
      for (final s in VerbFormSlot.values)
        if (s != slot) s: entry.formOf(s),
    };
    return VerbSingleFormPrompt(
      entry: entry,
      askedSlot: slot,
      sentence: sentence,
      exampleKo: entry.exampleKoOf(slot),
      answer: answer,
      revealed: revealed,
    );
  }
}

/// 원형 → 과거 → 과거분사를 칸마다 순서대로 입력하는 문항.
class VerbSequentialTriplePrompt {
  const VerbSequentialTriplePrompt({
    required this.entry,
    required this.promptKo,
    required this.answers,
  });

  final VerbConjugationEntry entry;
  final String promptKo;
  final List<String> answers;

  List<String> get labels => const ['원형', '과거', '과거분사'];

  VerbFormSlot slotAt(int index) => VerbFormSlot.values[index];

  Set<String> acceptedAt(int index) => VerbConjugationScoring.acceptedForms(
        answers[index],
        slot: slotAt(index),
      );

  static VerbSequentialTriplePrompt fromEntry(VerbConjugationEntry entry) {
    return VerbSequentialTriplePrompt(
      entry: entry,
      promptKo: '${entry.baseKo} / ${entry.pastKo} / ${entry.ppKo}',
      answers: [entry.base, entry.past, entry.pastParticiple],
    );
  }

  List<bool> score(List<Iterable<String>> candidatesBySlot) =>
      VerbConjugationScoring.scoreTriple(candidatesBySlot, answers);

  bool matchesAll(List<Iterable<String>> candidatesBySlot) =>
      VerbConjugationScoring.matchesTriple(candidatesBySlot, answers);
}
