// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// re- 접두어 단어장 — words[], cloze, 형태소 메타 보강 후 JSON 재생성
void main() {
  final raw = File('assets/words/middle_re_prefix.json').readAsStringSync();
  final root = jsonDecode(raw) as Map<String, dynamic>;
  final themes = (root['themes'] as List).cast<Map<String, dynamic>>();
  final theme = themes.first;

  final groups =
      (theme['groups'] as List).cast<Map<String, dynamic>>().map((g) {
    final ess = (g['essential'] as Map).cast<String, dynamic>();
    final en = ess['en'] as String;
    final ex = g['mainExample'] as String;
    final clozeCfg = _clozeFor[en];
    if (clozeCfg == null) {
      throw StateError('Missing cloze config for $en');
    }
    final blank = clozeCfg.blank;
    final sentence = ex.replaceAll(RegExp('\\b$blank\\b'), '_____');
    return {
      ...g,
      'cloze': {
        'sentence':
            sentence.contains('_____') ? sentence : '$sentence _____',
        'blank_form': blank,
        'example_ko': g['example_ko'],
        'agreement': clozeCfg.agreement,
        'verb_forms': {
          'base': en,
          ...clozeCfg.extraForms,
        },
      },
    };
  }).toList();

  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': _posFor(ess['en'] as String),
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final out = {
    'description': root['description'],
    'prefix_intro': root['prefix_intro'],
    'themes': [
      {
        ...theme,
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  File('assets/words/middle_re_prefix.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(out),
  );
  print('Wrote ${groups.length} re- prefix groups with cloze to middle_re_prefix.json');
}

String _posFor(String en) {
  const adjectives = {'remarkable', 'related'};
  if (adjectives.contains(en)) return 'adjective';
  return 'verb';
}

class _ClozeCfg {
  const _ClozeCfg({
    required this.blank,
    required this.agreement,
    this.extraForms = const {},
  });

  final String blank;
  final Map<String, dynamic> agreement;
  final Map<String, String> extraForms;
}

final _clozeFor = <String, _ClozeCfg>{
  'remarkable': _ClozeCfg(
    blank: 'remarkable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'remarkable'},
  ),
  'return': _ClozeCfg(
    blank: 'return',
    // He will return … — 조동사 뒤 원형 (3인칭 단수 returns 아님)
    agreement: {
      'word_class': 'verb',
      'usage': 'bare_infinitive',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'returns', 'past': 'returned'},
  ),
  'rebuild': _ClozeCfg(
    blank: 'rebuild',
    // decided to rebuild — to부정사 원형
    agreement: {
      'word_class': 'verb',
      'usage': 'infinitive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'rebuilds', 'past': 'rebuilt'},
  ),
  'review': _ClozeCfg(
    blank: 'review',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'reviews', 'past': 'reviewed'},
  ),
  'rewrite': _ClozeCfg(
    blank: 'rewrite',
    // asked me to rewrite — to부정사 원형
    agreement: {
      'word_class': 'verb',
      'usage': 'infinitive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'rewrites', 'past': 'rewrote'},
  ),
  'replace': _ClozeCfg(
    blank: 'replaced',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'replaces', 'past': 'replaced'},
  ),
  'remove': _ClozeCfg(
    blank: 'remove',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'removes', 'past': 'removed'},
  ),
  'recover': _ClozeCfg(
    blank: 'recover',
    // took … to recover — to부정사 원형
    agreement: {
      'word_class': 'verb',
      'usage': 'infinitive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'recovers', 'past': 'recovered'},
  ),
  'react': _ClozeCfg(
    blank: 'react',
    // How did she react — did + 원형 (과거 reacted 아님)
    agreement: {
      'word_class': 'verb',
      'usage': 'bare_infinitive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'reacts', 'past': 'reacted'},
  ),
  'respond': _ClozeCfg(
    blank: 'respond',
    // did not respond — did + 원형
    agreement: {
      'word_class': 'verb',
      'usage': 'bare_infinitive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'responds', 'past': 'responded'},
  ),
  'respect': _ClozeCfg(
    blank: 'respect',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'respects', 'past': 'respected'},
  ),
  'remember': _ClozeCfg(
    blank: 'remember',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'remembers', 'past': 'remembered'},
  ),
  'remind': _ClozeCfg(
    blank: 'reminds',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'reminds', 'past': 'reminded'},
  ),
  'reuse': _ClozeCfg(
    blank: 'reuse',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'reuses', 'past': 'reused'},
  ),
  'recycle': _ClozeCfg(
    blank: 'recycle',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'recycles', 'past': 'recycled'},
  ),
  'renew': _ClozeCfg(
    blank: 'renew',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'renews', 'past': 'renewed'},
  ),
  'relate': _ClozeCfg(
    blank: 'relates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'relates', 'past': 'related'},
  ),
  'related': _ClozeCfg(
    blank: 'related',
    agreement: {
      'word_class': 'adjective',
      'usage': 'participle',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'related'},
  ),
};