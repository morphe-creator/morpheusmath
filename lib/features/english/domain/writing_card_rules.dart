import 'package:morpheusmath/features/english/domain/sentence_db.dart';

/// 작문 카드 규칙 (낱말 카드).
///
/// 빈칸 범위는 자연스러운 절·구이고, 카드는 관사까지 포함해 「낱말 하나씩」, 정답 카드는 6~15개다.
/// 함정 카드도 낱말 하나이며, 그 낱말로 바꾼 문장이 분명히 틀린 경우에만 받는다.
///
/// 카드 세는 기준(앱이 지킨다):
/// - 공백으로 나눈 한 덩어리 = 카드 1개. 바깥 구두점(, . ; : ! ? 괄호 따옴표)은 카드에서 떼어 문장 쪽에 남긴다.
/// - 낱말 안의 아포스트로피·하이픈·슬래시는 그대로 한 카드: don't, neighbourhood's, low-income, and/or.
/// - 숫자도 한 카드. 대소문자는 원문 그대로(문장 첫 낱말의 대문자도 그대로).
/// - 구두점이 사이에 끼는 구간(쉼표 등)은 빈칸 범위로 쓰지 않는다 → 범위는 구두점 사이의 절·구 하나.
///
/// AI가 준 것을 앱이 검증한다. 검증은 보수적이다 — 증명할 수 없는 함정은 버리고,
/// 정답 순서가 여러 개일 수 있는 구간은 쓰지 않는다.
class WritingCardRules {
  WritingCardRules._();

  static const minWords = 6;
  static const maxWords = 15;

  /// 한 문항에 함정은 1~3개. 문법 함정이 2개 이상인 항목을 우선한다.
  static const minTraps = 1;
  static const maxTraps = 3;
  static const preferGrammarTraps = 2;

  /// 의미(다른 뜻) 함정은 문항당 1개까지, 유의어는 쓰지 않는다 (AI에게 금지시키고 앱은 같은 어근만 거른다).
  static const maxMisuseTraps = 1;

  /// 함정 종류. 시제·접속사·품사 같은 애매한 종류는 받지 않는다.
  static const trapTypes = <String>{'수일치', '동사형태', '전치사', '관계사', '관사', '단어오용'};

  // ───────────────────────── 낱말 도구 ─────────────────────────

  /// 낱말 앞뒤 구두점을 떼고 소문자로. (가운데 -, /, ' 는 유지)
  static String core(String w) => w
      .toLowerCase()
      .replaceAll('\u2019', "'")
      .replaceAll(RegExp(r'^[^a-z0-9]+|[^a-z0-9]+$'), '');

  static List<String> words(String s) =>
      s.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  static List<String> cores(String s) =>
      [for (final w in words(s)) if (core(w).isNotEmpty) core(w)];

  /// 카드 글자: 앞뒤 구두점만 뗀다.
  static String edge(String s) =>
      s.trim().replaceAll(RegExp(r'^[^\w]+|[^\w]+$'), '').trim();

  static String norm(String s) => cores(s).join(' ');

  // ───────────────────────── 낱말 집합 ─────────────────────────

  static const _articlesDets = {
    'a', 'an', 'the', 'this', 'that', 'these', 'those', 'some', 'any', 'each', 'every',
    'its', 'their', 'his', 'her', 'my', 'your', 'our', 'another', 'no',
  };
  static const _preps = {
    'in', 'on', 'at', 'of', 'for', 'with', 'from', 'to', 'by', 'about', 'among', 'between',
    'during', 'across', 'into', 'onto', 'over', 'under', 'through', 'after', 'before',
    'within', 'upon', 'toward', 'towards', 'throughout', 'against', 'without', 'as', 'than',
    'like', 'per', 'via', 'amid', 'inside', 'outside', 'beyond', 'despite', 'near',
  };
  static const _conj = {
    'and', 'or', 'but', 'nor', 'so', 'yet', 'if', 'because', 'since', 'although', 'though',
    'while', 'whereas', 'unless', 'whether', 'that', 'which', 'who', 'whom', 'whose', 'when',
    'where', 'until',
  };
  static const _beForms = {'am', 'is', 'are', 'was', 'were', 'be', 'been', 'being'};
  static const _haveForms = {'have', 'has', 'had', 'having'};
  static const _doForms = {'do', 'does', 'did'};
  static const _modals = {
    'can', 'could', 'may', 'might', 'will', 'would', 'shall', 'should', 'must',
  };
  static const _pronouns = {
    'i', 'you', 'he', 'she', 'it', 'we', 'they', 'me', 'him', 'us', 'them',
  };

  /// 카드 끝에 오면 어구가 덜 끝난 것으로 보는 낱말 (관사·전치사·접속사·조동사 등).
  static final _dangling = <String>{
    ..._articlesDets,
    ..._preps,
    ..._conj,
    ..._beForms,
    ..._haveForms,
    ..._doForms,
    ..._modals,
    'not', 'to',
  };

  /// 특정 낱말 뒤에서 전치사가 정해져 있는 짝 (기본형 → 허용되는 전치사들).
  static const _governed = <String, Set<String>>{
    'depend': {'on', 'upon'}, 'rely': {'on', 'upon'}, 'focus': {'on', 'upon'},
    'insist': {'on', 'upon'}, 'concentrate': {'on', 'upon'}, 'participate': {'in'},
    'specialize': {'in'}, 'succeed': {'in'}, 'believe': {'in'}, 'interested': {'in'},
    'involved': {'in', 'with'}, 'engaged': {'in', 'with'}, 'contribute': {'to'},
    'belong': {'to'}, 'lead': {'to'}, 'refer': {'to'}, 'respond': {'to'}, 'react': {'to'},
    'adapt': {'to'}, 'adjust': {'to'}, 'object': {'to'}, 'devote': {'to'}, 'commit': {'to'},
    'committed': {'to'}, 'accustomed': {'to'}, 'consist': {'of'}, 'approve': {'of'},
    'aware': {'of'}, 'capable': {'of'}, 'afraid': {'of'}, 'proud': {'of'}, 'fond': {'of'},
    'tired': {'of'}, 'worry': {'about', 'over'}, 'worried': {'about'},
    'concerned': {'about', 'with'}, 'benefit': {'from'}, 'suffer': {'from'},
    'differ': {'from'}, 'protect': {'from'}, 'prevent': {'from'}, 'recover': {'from'},
    'graduate': {'from'}, 'responsible': {'for'}, 'apologize': {'for'}, 'famous': {'for'},
    'known': {'for', 'as'}, 'wait': {'for'}, 'search': {'for'}, 'pay': {'for'},
    'account': {'for'}, 'compare': {'with', 'to'}, 'cope': {'with'}, 'deal': {'with'},
    'interfere': {'with'}, 'comply': {'with'}, 'similar': {'to'}, 'due': {'to'},
    'according': {'to'}, 'thanks': {'to'}, 'owing': {'to'}, 'exposed': {'to'},
    'opposed': {'to'}, 'equivalent': {'to'}, 'superior': {'to'}, 'inferior': {'to'},
    'prior': {'to'}, 'subject': {'to'}, 'distinguish': {'from', 'between'},
    'result': {'in', 'from'}, 'arise': {'from'}, 'stem': {'from'}, 'derive': {'from'},
    'listen': {'to'}, 'access': {'to'}, 'reliance': {'on'}, 'dependence': {'on'}, 'solution': {'to'}, 'contribution': {'to'}, 'attention': {'to'}, 'agree': {'with', 'on', 'to', 'about'}, 'apply': {'to', 'for'},
  };

  /// 낱말 → 전치사가 정해진 짝 허용 집합. (활용형 포함, 없으면 null)
  static Set<String>? governedPreps(String w) {
    final x = core(w);
    if (x.isEmpty) return null;
    final direct = _governed[x];
    if (direct != null) return direct;
    for (final e in _governed.entries) {
      if (_verbForms(e.key).contains(x)) return e.value;
    }
    return null;
  }

  /// 기본형 → 흔한 활용형들 (-s -es -ed -d -ing, y→ies/ied, e 탈락 -ing, 몇몇 불규칙).
  static Set<String> _verbForms(String b) {
    final stemY = b.endsWith('y') ? b.substring(0, b.length - 1) : null;
    final stemE = b.endsWith('e') ? b.substring(0, b.length - 1) : null;
    return <String>{
      b, '${b}s', '${b}es', '${b}ed', '${b}d', '${b}ing',
      if (stemY != null) ...{'${stemY}ies', '${stemY}ied'},
      if (stemE != null) '${stemE}ing',
      if (b == 'lead') ...{'led', 'leads'},
    };
  }

  static Set<String> _formsOf(Iterable<String> bases) => {for (final b in bases) ..._verbForms(b)};

  /// 뒤에 「to + 동사원형」이 오는 낱말 (afford to live, intended to benefit, able to …).
  static final _toInfForms = _formsOf(const [
    'afford', 'decide', 'want', 'hope', 'plan', 'refuse', 'manage', 'fail', 'tend', 'expect',
    'promise', 'learn', 'seem', 'appear', 'agree', 'offer', 'intend', 'wish', 'pretend',
    'deserve', 'need', 'able', 'unable', 'likely', 'ready', 'willing', 'supposed', 'required',
    'allow', 'force', 'design', 'determine', 'eager', 'going', 'attempt', 'struggle', 'strive',
  ]);

  /// 뒤에 동명사(-ing)가 오는 낱말 (to 부정사가 올 수 없음).
  static final _gerundForms = _formsOf(const [
    'enjoy', 'avoid', 'finish', 'mind', 'consider', 'suggest', 'keep', 'admit', 'deny', 'risk',
    'practice', 'quit', 'postpone', 'delay', 'recommend', 'imagine', 'involve',
  ]);

  // ───────────────────────── 문장 낱말(토큰) ─────────────────────────

  /// 문장의 낱말 하나 (공백으로 나눈 덩어리).
  /// [cs]~[ce]는 바깥 구두점을 뗀 카드 글자의 문장 안 위치.
  static List<SentTok> sentenceTokens(String s) {
    final out = <SentTok>[];
    var pendingBreak = false;
    for (final m in RegExp(r'\S+').allMatches(s)) {
      final raw = m.group(0)!;
      final c = core(raw);
      if (c.isEmpty) {
        if (out.isNotEmpty) out.last.breakAfter = true;
        pendingBreak = true;
        continue;
      }
      final lead = RegExp(r'^[("“‘\[—–]+').firstMatch(raw)?.group(0)?.length ?? 0;
      final trail = RegExp(r'[,;:.!?)\]”"…—–]+$').firstMatch(raw)?.group(0)?.length ?? 0;
      final card = raw.substring(lead, raw.length - trail);
      final inner = RegExp(r'[()\[\]"“”—–]').hasMatch(card);
      final t = SentTok(
        core: c,
        card: card,
        cs: m.start + lead,
        ce: m.end - trail,
        breakBefore: pendingBreak || lead > 0,
        breakAfter: trail > 0,
        barrier: inner || card.isEmpty,
      );
      pendingBreak = false;
      out.add(t);
    }
    return out;
  }

  /// [toks] 안에서 [words]의 낱말(구두점 무시)이 이어진 첫 위치. 없으면 -1.
  static int locateWords(List<SentTok> toks, List<String> words) {
    final need = [for (final w in words) core(w)];
    if (need.isEmpty || need.any((x) => x.isEmpty)) return -1;
    for (var i = 0; i + need.length <= toks.length; i++) {
      var ok = true;
      for (var j = 0; j < need.length; j++) {
        if (toks[i + j].core != need[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return i;
    }
    return -1;
  }

  /// 앞에서 끊어도 자연스러운 낱말 (전치사·접속사·관계사·to부정사).
  static const _splitBefore = {
    'in', 'on', 'at', 'for', 'with', 'from', 'to', 'by', 'about', 'among', 'between', 'during',
    'across', 'into', 'over', 'under', 'through', 'after', 'before', 'within', 'upon', 'against',
    'without', 'and', 'or', 'but', 'that', 'which', 'who', 'whom', 'whose', 'when', 'where',
    'while', 'because', 'although', 'though', 'if', 'unless', 'whether', 'than', 'as',
  };

  /// [a0]~[b0)(토큰 번호) 안에서 빈칸 범위가 될 수 있는 구간들: 구두점이 끼지 않고, 낱말 6~15개, 절·구 경계에서 시작/끝.
  /// 긴 순서로 돌려준다.
  static List<(int, int)> candidateRanges(List<SentTok> t, int a0, int b0) {
    final segs = <(int, int)>[];
    var s = a0;
    for (var j = a0; j < b0; j++) {
      if (t[j].barrier) {
        if (j > s) segs.add((s, j));
        s = j + 1;
        continue;
      }
      if (t[j].breakBefore && j > s) {
        segs.add((s, j));
        s = j;
      }
      if (t[j].breakAfter) {
        segs.add((s, j + 1));
        s = j + 1;
      }
    }
    if (s < b0) segs.add((s, b0));
    final seen = <(int, int)>{};
    final out = <(int, int)>[];
    for (final (s0, e0) in segs) {
      final starts = <int>[s0];
      final ends = <int>[e0];
      for (var j = s0 + 1; j < e0; j++) {
        if (_splitBefore.contains(t[j].core)) {
          starts.add(j);
          ends.add(j);
        }
      }
      for (final a in starts) {
        if (const {'and', 'or', 'but', 'nor'}.contains(t[a].core)) continue; // 접속사로 시작하는 구간은 쓰지 않는다
        for (final b in ends) {
          final len = b - a;
          if (len < minWords || len > maxWords) continue;
          if (seen.add((a, b))) out.add((a, b));
        }
      }
    }
    out.sort((x, y) => (y.$2 - y.$1).compareTo(x.$2 - x.$1));
    return out.take(80).toList();
  }

  // ───────────────────────── 낱말 카드 검증 ─────────────────────────

  static bool _endsOk(List<String> c) {
    if (c.isEmpty) return false;
    if (!_dangling.contains(c.last)) return true;
    if (c.length < 2) return false;
    final last = c.last;
    final prev = c[c.length - 2];
    // 짝으로 정해진 전치사로 끝나는 구(benefit from / access to / provided by)는 자연스러운 끝.
    if (governedPreps(prev)?.contains(last) ?? false) return true;
    return last == 'by' && (prev.endsWith('ed') || prev.endsWith('en'));
  }

  /// 정답 카드(낱말) 묶음이 규칙에 맞는가. 문제가 있으면 이유, 괜찮으면 null.
  static String? wordCardsProblem(List<String> cards) {
    if (cards.length < minWords || cards.length > maxWords) {
      return '낱말 카드 ${cards.length}개(허용 $minWords~$maxWords)';
    }
    final c = [for (final w in cards) core(w)];
    for (var i = 0; i < c.length; i++) {
      if (words(cards[i]).length > 1) return '카드 하나가 낱말 하나가 아님("${cards[i]}")';
      if (c[i].isEmpty || !RegExp(r"^[a-z0-9][a-z0-9'/-]*$").hasMatch(c[i])) return '낱말이 아닌 카드("${cards[i]}")';
    }
    if (!_endsOk(c)) return '구가 끝나지 않음(끝낱말 ${c.last})';
    if (c.every(_dangling.contains)) return '기능어만 있는 구간';
    return null;
  }

  /// 순서를 바꿔도 맞는 문장이 될 수 있는 구성이면 이유(→ 거절), 아니면 null.
  /// 검사하는 것: 옮겨 놓아도 되는 부사, 「A and B」 형태의 나열, 서로 이웃한 전치사구.
  /// (한 낱말씩 위치를 바꾸면 의미가 달라지는 정도의 변형은 한국어 힌트가 가르므로 다른 정답으로 치지 않는다.)
  static String? orderProblem(List<String> cards) {
    final c = [for (final w in cards) core(w)];
    for (final w in c) {
      if (_isMobileAdverb(w)) return '위치를 옮겨도 되는 부사($w)가 있어 순서가 여러 개가 될 수 있음';
    }
    for (var i = 1; i + 1 < c.length; i++) {
      if (_coord.contains(c[i]) && !_isFunctionWord(c[i - 1]) && !_isFunctionWord(c[i + 1])) {
        return '"${c[i - 1]} ${c[i]} ${c[i + 1]}"는 앞뒤를 바꿔도 되는 나열';
      }
    }
    final pp = <int>[
      for (var i = 0; i < c.length; i++)
        if (_preps.contains(c[i]) && !const {'of', 'to', 'as', 'than', 'like'}.contains(c[i])) i,
    ];
    for (var k = 0; k + 1 < pp.length; k++) {
      if (pp[k + 1] - pp[k] <= 4) return '이웃한 전치사구(${c[pp[k]]} …, ${c[pp[k + 1]]} …)는 자리를 바꿔도 성립할 수 있음';
    }
    return null;
  }

  static const _coord = {'and', 'or', 'but', 'nor'};
  static const _mobileAdverbs = {
    'often', 'also', 'just', 'even', 'still', 'already', 'always', 'usually', 'never', 'ever', 'only',
    'now', 'then', 'sometimes', 'rarely', 'seldom', 'frequently', 'generally', 'soon', 'again', 'too',
    'perhaps', 'maybe', 'however', 'therefore', 'instead', 'nowadays', 'together',
  };
  static const _degreeAdverbs = {
    'increasingly', 'extremely', 'highly', 'particularly', 'especially', 'relatively', 'fairly', 'really',
    'significantly', 'greatly', 'deeply', 'closely', 'widely',
  };
  static const _notAdverbLy = {
    'family', 'early', 'friendly', 'elderly', 'lonely', 'daily', 'likely', 'unlikely', 'costly', 'lovely',
    'lively', 'ugly', 'supply', 'apply', 'reply', 'assembly', 'italy', 'july', 'monopoly', 'anomaly',
    'weekly', 'monthly', 'yearly', 'quarterly', 'holy', 'jelly', 'belly', 'rally', 'bully', 'only',
  };

  static bool _isMobileAdverb(String w) {
    if (_mobileAdverbs.contains(w)) return true;
    if (w.length > 4 && w.endsWith('ly') && !_notAdverbLy.contains(w) && !_degreeAdverbs.contains(w)) return true;
    return false;
  }

  // ───────────────────────── 함정 낱말 뽑기 ─────────────────────────

  /// 두 문장 조각의 앞뒤 공통 낱말을 빼고 남는 바뀐 구간(각 1~2낱말). 아니면 null.
  static ({int p, List<String> wa, List<String> wb})? window(String base, String trap) {
    final a = cores(base);
    final b = cores(trap);
    var p = 0;
    while (p < a.length && p < b.length && a[p] == b[p]) {
      p++;
    }
    var s = 0;
    while (s < a.length - p && s < b.length - p && a[a.length - 1 - s] == b[b.length - 1 - s]) {
      s++;
    }
    final wa = a.sublist(p, a.length - s);
    final wb = b.sublist(p, b.length - s);
    if (wa.isEmpty || wb.isEmpty || wa.length > 2 || wb.length > 2) return null;
    return (p: p, wa: wa, wb: wb);
  }

  /// AI가 준 함정([text0], 낱말 하나 또는 구 단위)에서 「정답 카드 중 어느 낱말을 어떤 낱말로 바꾼 것인지」를 뽑는다.
  /// 구 단위 함정은 정답 구간과 비교해 바뀐 낱말 하나를 함정 낱말로 쓴다. 후보가 없으면 빈 목록.
  static List<({int idx, String word})> extractTrap(List<String> cards, String text0, String hint) {
    final tt = [for (final w in words(text0)) if (edge(w).isNotEmpty) edge(w)];
    if (tt.isEmpty) return const [];
    final cc = [for (final w in cards) core(w)];
    final hintCores = cores(hint);
    final out = <({int idx, String word})>[];
    final seen = <String>{};
    void add(int idx, String word) {
      if (seen.add('$idx:${core(word)}')) out.add((idx: idx, word: word));
    }

    if (tt.length == 1) {
      final x = tt[0];
      final cx = core(x);
      if (cx.isEmpty) return const [];
      final byHint = hintCores.length == 1 ? [for (var i = 0; i < cc.length; i++) if (cc[i] == hintCores.first) i] : <int>[];
      if (byHint.isNotEmpty) {
        for (final i in byHint) {
          add(i, x);
        }
        return out;
      }
      for (var i = 0; i < cc.length; i++) {
        final w = cc[i];
        if (w == cx) continue;
        final related = _sameStem(w, cx) ||
            (_preps.contains(w) && _preps.contains(cx)) ||
            (_beForms.contains(w) && _beForms.contains(cx)) ||
            (_haveForms.contains(w) && _haveForms.contains(cx)) ||
            (_doForms.contains(w) && _doForms.contains(cx)) ||
            (w == 'a' && cx == 'an') ||
            (w == 'an' && cx == 'a') ||
            _irregularPlural(w, cx);
        if (related) add(i, x);
      }
      return out;
    }
    // 구 단위: 같은 길이(±1)의 구간과 비교해 한 낱말만 다른 자리를 찾는다.
    for (var i = 0; i < cc.length; i++) {
      for (final la in {tt.length, tt.length + 1}) {
        if (i + la > cc.length) continue;
        final win = window(cc.sublist(i, i + la).join(' '), tt.join(' '));
        if (win == null) continue;
        if (win.wa.length == 1 && win.wb.length == 1) {
          add(i + win.p, tt[win.p]);
        } else if (win.wa.length == 2 && win.wb.length == 1 && win.wa[0] == 'to' && _sameStem(win.wa[1], win.wb[0])) {
          add(i + win.p + 1, tt[win.p]); // afford to live → afford living: 바뀐 낱말은 live → living
        }
      }
    }
    if (out.length > 1 && hintCores.isNotEmpty) {
      final narrowed = out.where((o) => hintCores.contains(cc[o.idx])).toList();
      if (narrowed.isNotEmpty) return narrowed;
    }
    return out;
  }

  static String? normalizeType(String raw) {
    final t = raw.trim();
    if (trapTypes.contains(t)) return t;
    if (t.contains('일치')) return '수일치';
    if (t.contains('전치')) return '전치사';
    if (t.contains('관계')) return '관계사';
    if (t.contains('관사')) return '관사';
    if (t.contains('형태') || t.contains('시제') || t.contains('동사') || t.contains('부정사') || t.contains('동명사')) return '동사형태';
    if (t.contains('오용') || t.contains('어휘') || t.contains('단어') || t.contains('의미')) return '단어오용';
    return null;
  }

  // ───────────────────────── 함정 검증 ─────────────────────────

  static const _numberPairs = [
    {'is', 'are'}, {'was', 'were'}, {'has', 'have'}, {'does', 'do'}, {"doesn't", "don't"}, {"isn't", "aren't"},
    {"wasn't", "weren't"}, {"hasn't", "haven't"},
  ];
  static const _singularDets = {'a', 'an', 'this', 'each', 'every', 'another'};
  static const _pluralDets = {
    'these', 'those', 'many', 'several', 'both', 'few', 'various', 'numerous', 'multiple',
    'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten',
  };
  static const _singularSubj = {'this', 'it', 'he', 'she'};
  static const _pluralSubj = {'they', 'we', 'you', 'i'};
  static const _irregularPairs = {
    'child': 'children', 'man': 'men', 'woman': 'women', 'person': 'people', 'foot': 'feet',
    'tooth': 'teeth', 'mouse': 'mice', 'leaf': 'leaves', 'life': 'lives', 'analysis': 'analyses',
    'criterion': 'criteria', 'phenomenon': 'phenomena', 'datum': 'data', 'city': 'cities',
  };

  /// (단수, 복수) 쌍인가: -s/-es, y→ies, 불규칙.
  static bool _irregularPlural(String a, String b) =>
      (_irregularPairs[a] == b) || (_irregularPairs[b] == a);

  static bool _isNumberPair(String w, String x) =>
      x == '${w}s' || x == '${w}es' || w == '${x}s' || w == '${x}es' ||
      (w.endsWith('y') && x == '${w.substring(0, w.length - 1)}ies') ||
      (x.endsWith('y') && w == '${x.substring(0, x.length - 1)}ies') ||
      _irregularPlural(w, x);

  static bool _isPluralOf(String w, String x) =>
      // w 가 x 의 복수형인가
      w == '${x}s' || w == '${x}es' ||
      (x.endsWith('y') && w == '${x.substring(0, x.length - 1)}ies') ||
      _irregularPairs[x] == w;

  static const _adverbSkip = {
    'even', 'also', 'just', 'already', 'still', 'often', 'not', 'never', 'ever', 'only', 'now', 'then',
    'always', 'usually', 'together', 'actually', 'really',
  };

  static bool _notAdverbSkip(String w) => !_adverbSkip.contains(w) && !w.endsWith('ly');

  static bool _isSuffixForm(String x) =>
      x.endsWith('s') || x.endsWith('es') || x.endsWith('ed') || x.endsWith('ing') || x.endsWith('en');

  static int _commonPrefix(String a, String b) {
    var i = 0;
    while (i < a.length && i < b.length && a[i] == b[i]) {
      i++;
    }
    return i;
  }

  /// 같은 어근의 활용형끼리인가 (create/creates/created, promote/promoted/promoting).
  static bool _sameStem(String a, String b) {
    final p = _commonPrefix(a, b);
    final shorter = a.length < b.length ? a.length : b.length;
    return p >= 3 && p >= shorter - 2;
  }

  /// [wordIdx] 위치 바로 앞의 낱말들 (앞 카드 → 문장 앞부분 순으로 최대 [n]개, 가까운 것부터).
  static List<String> _before(List<String> parts, int wordIdx, String prefix, int n) {
    final flat = <String>[
      ...cores(prefix),
      ...[for (final p in parts.take(wordIdx)) core(p)],
    ];
    return flat.reversed.take(n).toList();
  }

  static const _wordShape = r"^[a-z][a-z'/-]*$";

  static bool _isFunctionWord(String w) =>
      _preps.contains(w) || _articlesDets.contains(w) || _conj.contains(w) || _beForms.contains(w) ||
      _haveForms.contains(w) || _doForms.contains(w) || _modals.contains(w) || _pronouns.contains(w);

  static const _personNouns = {
    'people', 'person', 'residents', 'resident', 'neighbors', 'neighbours', 'students', 'student', 'children',
    'child', 'citizens', 'teachers', 'workers', 'men', 'women', 'man', 'woman', 'individuals', 'users',
    'volunteers', 'planners', 'families', 'farmers', 'customers', 'visitors', 'members', 'those',
  };
  static const _notPluralS = {
    'is', 'was', 'has', 'does', 'this', 'his', 'its', 'as', 'thus', 'always', 'perhaps', 'across', 'less',
    'plus', 'yes', 'news', 'series', 'us', 'process', 'access', 'business',
  };

  static const _numberAmbiguous = {
    'data', 'team', 'staff', 'family', 'government', 'committee', 'group', 'class', 'majority', 'number',
    'couple', 'series', 'media', 'none', 'either', 'neither', 'any', 'police', 'public', 'company', 'board',
  };
  static const _nounCapable = {
    'use', 'build', 'work', 'study', 'plan', 'change', 'help', 'increase', 'decrease', 'support', 'offer',
    'cost', 'rise', 'drive', 'play', 'walk', 'talk', 'call', 'move', 'need', 'hope', 'look', 'test', 'watch',
    'cause', 'result', 'show', 'form', 'end', 'start', 'return', 'visit', 'design', 'train', 'process',
    'control', 'record', 'report', 'share', 'save', 'cut', 'set', 'hit', 'run', 'stop', 'trade', 'trip', 'care',
    'face', 'fall', 'fix', 'guide', 'hold', 'plant', 'present', 'promise', 'reach', 'repair', 'rest', 'search',
    'sign', 'step', 'stay', 'turn', 'view', 'vote', 'waste', 'water', 'wish', 'access', 'aim', 'balance',
  };
  static bool _pluralLooking(String w) =>
      _personNouns.contains(w) && (w.endsWith('s') || w == 'people' || w == 'children' || w == 'men' || w == 'women') ||
      (w.length > 3 && w.endsWith('s') && !w.endsWith('ss') && !_notPluralS.contains(w)) ||
      const {'people', 'children', 'men', 'women', 'police'}.contains(w);

  /// 함정이 「분명히 틀린 것」인지 검사한다. [parts]는 정답 낱말 카드, [baseIdx]는 함정이 대신하는 카드 번호,
  /// [trap]은 함정 낱말 하나. 증명 규칙에 걸리면 종류(kind)·문법 포인트(point)와 함께 통과, 아니면 이유(problem).
  /// [aiType]이 단어오용일 때만 규칙으로 증명 못 하는 의미(다른 뜻) 함정을 엄격한 조건으로 받는다.
  static TrapVerdict trapCheck({
    required List<String> parts,
    required int baseIdx,
    required String trap,
    required String? aiType,
    required String sentence,
    required String prefix,
  }) {
    TrapVerdict bad(String m) => (problem: m, kind: null, point: null);
    TrapVerdict ok(String k, String pt) => (problem: null, kind: k, point: pt);
    if (baseIdx < 0 || baseIdx >= parts.length) return bad('대신할 카드를 못 찾음');
    final w = core(parts[baseIdx]);
    final x = core(trap);
    if (words(trap).length != 1) return bad('함정은 낱말 하나여야 함');
    if (w == x) return bad('정답 카드와 같음(바뀐 낱말 없음)');
    if (!RegExp(_wordShape).hasMatch(x)) return bad('함정 낱말이 영단어 모양이 아님');
    if (parts.any((p) => core(p) == x)) return bad('정답 카드에 이미 있는 낱말($x)');
    final prev = _before(parts, baseIdx, prefix, 6);
    final p1 = prev.isEmpty ? '' : prev.first;
    final p2 = prev.length > 1 ? prev[1] : '';
    final skipped = prev.where(_notAdverbSkip).toList();
    final pv = skipped.isEmpty ? '' : skipped.first;
    final pv2 = skipped.length > 1 ? skipped[1] : '';
    final next = baseIdx + 1 < parts.length ? core(parts[baseIdx + 1]) : '';
    final dubious = SentenceDb.isDubiousWrong(parts[baseIdx], trap, sentence);

    // ① 전치사 짝: 앞 낱말이 전치사를 정해 주고 원문이 그 짝, 함정은 짝이 아님.
    if (_preps.contains(w) && _preps.contains(x)) {
      final allowed = governedPreps(p1);
      if (allowed == null) return bad('앞 낱말이 전치사를 정해 주는 짝이 아님($p1)');
      if (!allowed.contains(w)) return bad('원문 전치사가 짝 목록에 없음');
      if (allowed.contains(x)) return bad('짝 목록에 있는 전치사라 맞을 수 있음');
      return ok('전치사', '전치사 짝($p1 $w)');
    }
    // ② a/an: 원문이 a 이면 뒤는 자음 소리, an 이면 모음 소리이므로 서로 바꾸면 항상 틀린다.
    if ((w == 'a' && x == 'an') || (w == 'an' && x == 'a')) {
      return ok('관사', '관사 a/an(뒤 낱말 "$next"의 첫소리)');
    }
    // 수가 모호한 주어(집합명사·data·neither …)나 가정법(if … were)이면 be/have/do 수일치는 증명하지 않는다.
    final numberAmbiguous = prev.take(4).any(_numberAmbiguous.contains) || (w == 'were' || x == 'were') && prev.any(const {'if', 'wish', 'though'}.contains);
    // ③ 단수/복수만 다른 be·have·do (주어는 그대로이므로 한쪽만 맞다).
    if (!numberAmbiguous && _numberPairs.any((s) => s.contains(w) && s.contains(x))) {
      if (pv == 'who' || pv == 'which') return ok('수일치', '관계절 동사의 수일치(선행사 $pv2)');
      return ok('수일치', '주어-동사 수일치($w→$x)');
    }
    // ③-2 주어 대명사와 be/have/do 가 어긋남: He are, They is …
    final fam = (_beForms.contains(w) && _beForms.contains(x)) ||
        (_haveForms.contains(w) && _haveForms.contains(x)) ||
        (_doForms.contains(w) && _doForms.contains(x));
    if (fam && !numberAmbiguous) {
      if (const {'he', 'she', 'it'}.contains(pv) && const {'are', 'were', 'have', 'do', 'am'}.contains(x)) {
        return ok('수일치', '주어-동사 수일치($pv $x)');
      }
      if (const {'they', 'we'}.contains(pv) && const {'is', 'was', 'has', 'does', 'am'}.contains(x)) {
        return ok('수일치', '주어-동사 수일치($pv $x)');
      }
    }
    // ④ 주어 바로 뒤 동사의 -s: This results → This result / They create → They creates.
    if (_singularSubj.contains(pv) && w.length > 3 && x.length >= 3 && w.endsWith('s') && !w.endsWith('ss') &&
        (x == w.substring(0, w.length - 1) || (w.endsWith('es') && x == w.substring(0, w.length - 2)))) {
      return ok('수일치', '주어-동사 수일치($pv $w)');
    }
    if (_pluralSubj.contains(pv) && w.length >= 3 && !w.endsWith('s') && (x == '${w}s' || x == '${w}es')) {
      return ok('수일치', '주어-동사 수일치($pv $w)');
    }
    // ④-2 관계절 동사의 수일치: 복수 선행사 + who/which + 동사원형 → -s 형은 틀림.
    if ((pv == 'who' || pv == 'which') && _pluralLooking(pv2) && w.length >= 3 && !w.endsWith('s') &&
        (x == '${w}s' || x == '${w}es')) {
      return ok('수일치', '관계절 동사의 수일치(선행사 $pv2는 복수)');
    }
    // ④-3 전치사 뒤는 동명사: as improving → as improve (명사로도 쓰이는 동사는 제외).
    if (const {'as', 'by', 'of', 'from', 'without', 'for', 'about', 'after', 'before'}.contains(pv) &&
        w.endsWith('ing') && w.length > 5 && x == w.substring(0, w.length - 3) && !_nounCapable.contains(x) ||
        (const {'as', 'by', 'of', 'from', 'without', 'for', 'about', 'after', 'before'}.contains(pv) &&
            w.endsWith('ing') && w.length > 5 && x == '${w.substring(0, w.length - 3)}e' && !_nounCapable.contains(x))) {
      return ok('동사형태', '전치사 뒤 동명사($pv $w)');
    }    // ⑤ 조동사 뒤에 활용형, 「…하려고 하다 + to」 뒤에 활용형: 동사원형이어야 한다.
    if (_sameStem(w, x) && !_isSuffixForm(w) && _isSuffixForm(x)) {
      if (_modals.contains(pv)) return ok('동사형태', '조동사 뒤 동사원형($pv $w)');
      if (p1 == 'to' && _toInfForms.contains(p2)) return ok('동사형태', 'to부정사($p2 to + 동사원형)');
    }
    // ⑤-2 to 부정사 자리의 동명사 / 동명사 자리의 to: afford to live → afford to living.
    if (p1 == 'to' && _toInfForms.contains(p2) && x.endsWith('ing') && _sameStem(w, x)) {
      return ok('동사형태', 'to부정사 vs 동명사($p2 to + 동사원형)');
    }
    if (_gerundForms.contains(p1) && w.endsWith('ing') && _sameStem(w, x) && !x.endsWith('ing')) {
      return ok('동사형태', '동명사 목적어($p1 + -ing)');
    }
    // ⑤-3 조동사 바로 뒤의 be/have 는 원형이어야 한다 (may be → may is).
    if (_modals.contains(pv) && (w == 'be' || w == 'have') && (_beForms.contains(x) || _haveForms.contains(x)) && x != w) {
      return ok('동사형태', '조동사 뒤 be/have 원형($pv $w)');
    }
    // ⑥ be/have 뒤에 과거분사 자리에 동사원형.
    if ((_beForms.contains(pv) || _haveForms.contains(pv)) &&
        (w.endsWith('ed') || w.endsWith('en')) &&
        !_isSuffixForm(x) &&
        (w.startsWith(x) || w == '${x}d' || w == '${x}ed')) {
      return ok('동사형태', '$pv + 과거분사($w)');
    }
    // ⑦ 관계사: 사람 선행사 + who → which/what.
    if (w == 'who' && (x == 'which' || x == 'what') && _personNouns.contains(p1)) {
      return ok('관계사', '관계대명사(사람 선행사 $p1 → who)');
    }
    // ⑧ 관사·수량어와 명사의 단/복수가 어긋남 (a solutions / these improvement / many child).
    if (!dubious && _isNumberPair(w, x)) {
      final scan = prev.takeWhile((p) => !_preps.contains(p)).toList();
      final wPlural = _isPluralOf(w, x) || (!_isPluralOf(x, w) && w.endsWith('s'));
      if (!wPlural && scan.any(_singularDets.contains)) return ok('수일치', '한정사-명사 수일치(${scan.firstWhere(_singularDets.contains)} + 단수)');
      if (wPlural && scan.any(_pluralDets.contains)) return ok('수일치', '한정사-명사 수일치(${scan.firstWhere(_pluralDets.contains)} + 복수)');
    }
    // ⑨ 의미(다른 뜻) 함정: AI가 의미 함정이라 한 것만, 엄격한 조건으로.
    if (aiType == '단어오용') {
      if (w.length < 3 || x.length < 3) return bad('너무 짧은 낱말');
      if (_isFunctionWord(w) || _isFunctionWord(x)) return bad('기능어는 의미 함정으로 쓰지 않음');
      if (_sameStem(w, x) || _isNumberPair(w, x)) return bad('같은 어근이면 형태 함정으로 써야 함');
      if (cores(sentence).contains(x)) return bad('함정 낱말이 원문에 이미 있음($x)');
      if (dubious) return bad('정답이 둘이 될 수 있는 교체');
      return ok('단어오용', '단어 의미(다른 뜻: $w→$x)');
    }
    return bad('분명히 틀렸다고 확인할 수 없는 교체($w→$x)');
  }

  /// [trapCheck] 의 문제만 돌려주는 얇은 껍데기. 문제가 있으면 이유, 통과하면 null.
  static String? trapProblem({
    required List<String> parts,
    required int baseIdx,
    required String trap,
    required String type,
    required String sentence,
    required String prefix,
  }) =>
      trapCheck(
        parts: parts,
        baseIdx: baseIdx,
        trap: trap,
        aiType: normalizeType(type),
        sentence: sentence,
        prefix: prefix,
      ).problem;
}

/// 함정 검사 결과: 문제가 없으면 problem=null 이고 kind(종류)·point(문법 포인트)가 채워진다.
typedef TrapVerdict = ({String? problem, String? kind, String? point});

/// 문장의 낱말 하나. [card]는 바깥 구두점을 뗀 카드 글자, [cs]~[ce]는 그 글자의 문장 안 위치.
class SentTok {
  SentTok({
    required this.core,
    required this.card,
    required this.cs,
    required this.ce,
    required this.breakBefore,
    required this.breakAfter,
    required this.barrier,
  });

  final String core;
  final String card;
  final int cs;
  final int ce;

  /// 이 낱말 앞/뒤에 구두점이 있어 구간을 이을 수 없다.
  bool breakBefore;
  bool breakAfter;

  /// 낱말 안에 괄호·따옴표·줄표가 끼어 카드로 쓰지 않는다.
  final bool barrier;
}