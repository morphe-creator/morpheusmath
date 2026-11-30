import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/writing_card_rules.dart';

/// 문장 DB(2단계): AI는 문장 단위 데이터만 주고, 앱이 검증한 뒤 문항을 조립한다.
///
/// 모든 AI 응답은 문장 번호(1부터)와 원문 부분문자열로 참조한다.
/// 번호가 범위를 벗어나거나, 부분문자열이 원문에 없거나, 정답/오답 규칙을 어기는 항목은 버린다.
class SentenceDb {
  SentenceDb._();

  /// 저장 형식 버전. 2 미만(또는 없음) = 구버전 → 필요할 때 다시 생성한다.
  static const bankVersion = 2;

  /// 작문 카드(청크 섹션) 전용 버전. 4 = 낱말 카드(6~15개) + 낱말 함정(문법 포인트 기록).
  /// 이 값보다 낮은(또는 없는) 청크 섹션·작문 카드 뱅크만 낡은 것으로 보고, 다른 유형·별·진도는 건드리지 않는다.
  static const chunksVersion = 4;

  /// 섹션별 최소 버전 (여기 없는 섹션은 제한 없음).
  static const sectionMinVersion = <String, int>{'chunks': chunksVersion};
  /// `aiProblemBanks` 안의 문장 DB 키.
  static const bankKey = 'sentence_db';

  /// 지문 추출 때 자동 교정한 오타 기록 키.
  static const typoFixesKey = 'typo_fixes';

  /// 문장 DB 섹션 이름.
  static const secContent = 'content';
  static const secTitles = 'titles';
  static const secGrammar = 'grammar';
  static const secVocab = 'vocab';
  static const secUnrelated = 'unrelated';
  static const secChunks = 'chunks';

  /// 유형 키 → 필요한 DB 섹션.
  static const sectionsForType = <String, List<String>>{
    'title': [secTitles],
    'title_ko': [secTitles],
    'title_en': [secTitles],
    'content_ko': [secContent],
    'content_en': [secContent],
    'grammar': [secGrammar],
    'vocab_transform': [secVocab],
    'writing_card': [secChunks],
    'irrelevant_sentence': [secUnrelated],
  };

  /// 문법 허용 목록(영어_AI지문_문법허용목록) 중 쓰는 ID. S05는 기본 꺼짐.
  static const grammarIds = <String>{
    'G01', 'G02', 'G03', 'G04', 'G05', 'G06', 'G07', 'G08', 'G09', 'G10',
    'G11', 'G12', 'G13', 'G14', 'G15', 'S01', 'S03', 'S04',
  };

  static const titleRoles = <String>{
    'main', 'too_narrow', 'too_broad', 'detail_as_main', 'opposite', 'off_topic',
  };

  static const differentKinds = <String>{'opposite', 'unsupported', 'off_topic'};

  /// 문장당 어휘 슬롯 최대 수 (반의어로 바꿀 수 있는 단어를 2~3개 요청).
  static const maxVocabSlotsPerSentence = 3;

  /// 같은 문장 집합인지 확인하는 지문 해시.
  static String hashOf(List<String> sentences) {
    final joined = sentences.map(normText).join('\u0001');
    return AnswerBalancer.stableSeed(joined).toRadixString(36);
  }

  // ───────────────────────── 버전·최신 여부 ─────────────────────────

  /// 이 뱅크(Map 또는 List)가 신버전(2 이상)으로 만들어졌는가.
  static bool isVersioned(dynamic bank) {
    if (bank is Map) return ((bank['bankVersion'] as num?)?.toInt() ?? 0) >= bankVersion;
    if (bank is List && bank.isNotEmpty && bank.first is Map) {
      final first = bank.first as Map;
      if (((first['bankVersion'] as num?)?.toInt() ?? 0) < bankVersion) return false;
      // 작문 카드 뱅크는 어구 단위(cardVersion 3) 이상만 신버전.
      if (first.containsKey('correct_cards')) return _cardVersionOf(first) >= chunksVersion;
      return true;
    }
    return false;
  }

  static int _cardVersionOf(Map m) => (m['cardVersion'] as num?)?.toInt() ?? 0;

  /// 예전(단어 단위) 방식으로 만들어 저장된 작문 카드 뱅크인가. (문장 DB 뱅크이지만 cardVersion 이 낮음)
  static bool isStaleCardBank(dynamic bank) {
    if (bank is! List || bank.isEmpty || bank.first is! Map) return false;
    final first = bank.first as Map;
    if (!first.containsKey('correct_cards')) return false;
    if (((first['bankVersion'] as num?)?.toInt() ?? 0) < bankVersion) return false;
    return _cardVersionOf(first) < chunksVersion;
  }

  /// 신버전이고, 저장 당시 문장들이 지금 지문 앞부분과 같은가. 구버전/불일치는 false (= 나중에 다시 생성).
  static bool isCurrent(dynamic bank, List<String> sentences) {
    if (!isVersioned(bank)) return false;
    Map? m;
    if (bank is Map) {
      m = bank;
    } else if (bank is List && bank.isNotEmpty && bank.first is Map) {
      m = bank.first as Map;
    }
    if (m == null) return false;
    final hash = (m['sentenceHash'] ?? '').toString();
    final count = (m['sentenceCount'] as num?)?.toInt() ?? 0;
    if (hash.isEmpty || count <= 0 || count > sentences.length) return false;
    return hashOf(sentences.take(count).toList()) == hash;
  }

  /// 뱅크 Map에 버전·해시를 찍는다.
  static Map<String, dynamic> stampMap(
    Map<String, dynamic> bank,
    List<String> sentences,
  ) {
    return {
      ...bank,
      'bankVersion': bankVersion,
      'sentenceHash': hashOf(sentences),
      'sentenceCount': sentences.length,
    };
  }

  /// List 뱅크(작문 카드)의 각 항목에 버전·해시를 찍는다.
  static List<Map<String, dynamic>> stampList(
    List<Map<String, dynamic>> items,
    List<String> sentences, {
    Map<String, dynamic> extra = const {},
  }) {
    return [
      for (final it in items)
        {
          ...it,
          ...extra,
          'bankVersion': bankVersion,
          'sentenceHash': hashOf(sentences),
          'sentenceCount': sentences.length,
        },
    ];
  }

  /// `aiProblemBanks`에서 현재 지문에 맞는 문장 DB(없거나 낡았으면 null).
  static Map<String, dynamic>? currentDb(
    Map<String, dynamic>? banks,
    List<String> sentences,
  ) {
    final raw = banks?[bankKey];
    if (raw is! Map) return null;
    final db = Map<String, dynamic>.from(raw);
    return isCurrent(db, sentences) ? db : null;
  }

  /// 이전에 신버전 스탬프가 있던 유형 뱅크가 스탬프 없이 다시 저장되면(편집 화면 등) 이전 스탬프를 복사한다.
  /// 바뀐 게 없으면 [next]를 그대로 돌려준다 (identical).
  static Map<String, dynamic>? keepStamps(
    Map<String, dynamic>? old,
    Map<String, dynamic>? next,
  ) {
    if (old == null || next == null) return next;
    Map<String, dynamic>? out;
    Map<String, dynamic>? stampOf(dynamic bank) {
      Map? m;
      if (bank is Map) {
        m = bank;
      } else if (bank is List && bank.isNotEmpty && bank.first is Map) {
        m = bank.first as Map;
      }
      if (m == null) return null;
      return {
        'bankVersion': m['bankVersion'],
        'sentenceHash': m['sentenceHash'],
        'sentenceCount': m['sentenceCount'],
        if (m.containsKey('cardVersion')) 'cardVersion': m['cardVersion'],
      };
    }

    for (final key in sectionsForType.keys) {
      if (!next.containsKey(key) || isVersioned(next[key])) continue;
      if (!isVersioned(old[key])) continue;
      final stamp = stampOf(old[key]);
      if (stamp == null) continue;
      out ??= Map<String, dynamic>.from(next);
      final v = next[key];
      if (v is Map) {
        out[key] = {...Map<String, dynamic>.from(v), ...stamp};
      } else if (v is List) {
        out[key] = [
          for (final e in v)
            e is Map ? {...Map<String, dynamic>.from(e), ...stamp} : e,
        ];
      }
    }
    return out ?? next;
  }
  static Map<String, dynamic>? section(Map<String, dynamic>? db, String name) {
    final sections = db?['sections'];
    if (sections is! Map) return null;
    final s = sections[name];
    return s is Map ? Map<String, dynamic>.from(s) : null;
  }

  static bool hasSection(Map<String, dynamic>? db, String name) {
    final s = section(db, name);
    if (s == null) return false;
    // 섹션별 최소 버전 미만(예: 단어 단위로 받은 예전 작문 청크)은 없는 것으로 본다.
    final minV = sectionMinVersion[name];
    if (minV != null && ((s['v'] as num?)?.toInt() ?? 0) < minV) return false;
    for (final v in s.values) {
      if (v is List && v.isNotEmpty) return true;
    }
    return false;
  }

  /// DB에 섹션을 합쳐 넣는다 (기존 섹션은 보존). 문장이 달라졌으면 새 DB로 시작.
  static Map<String, dynamic> withSection(
    Map<String, dynamic>? existing,
    List<String> sentences,
    String name,
    Map<String, dynamic> data,
  ) {
    final keep = (existing != null && isCurrent(existing, sentences))
        ? Map<String, dynamic>.from(existing)
        : <String, dynamic>{};
    final sections = keep['sections'] is Map
        ? Map<String, dynamic>.from(keep['sections'] as Map)
        : <String, dynamic>{};
    sections[name] = data;
    return {
      'bankVersion': bankVersion,
      'sentenceHash': hashOf(sentences),
      'sentenceCount': sentences.length,
      'sections': sections,
    };
  }

  // ───────────────────────── 텍스트 도구 ─────────────────────────

  static String normText(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[\u2018\u2019]'), "'")
      .replaceAll(RegExp(r'[\u201C\u201D]'), '"')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static final _wordChar = RegExp(r"[A-Za-z0-9'\u2019]");

  /// [span]이 [sentence] 안에서 단어 경계로 나타나는 첫 위치(대소문자 구분 후 무시 순). 없으면 -1.
  static int indexOfSpan(String sentence, String span) {
    final t = span.trim();
    if (t.isEmpty) return -1;
    for (final ci in [false, true]) {
      final hay = ci ? sentence.toLowerCase() : sentence;
      final needle = ci ? t.toLowerCase() : t;
      var from = 0;
      while (true) {
        final i = hay.indexOf(needle, from);
        if (i < 0) break;
        final before = i == 0 ? '' : sentence[i - 1];
        final end = i + needle.length;
        final after = end >= sentence.length ? '' : sentence[end];
        final okBefore = before.isEmpty || !_wordChar.hasMatch(before) || !_wordChar.hasMatch(needle[0]);
        final okAfter = after.isEmpty || !_wordChar.hasMatch(after) || !_wordChar.hasMatch(needle[needle.length - 1]);
        if (okBefore && okAfter) return i;
        from = i + 1;
      }
    }
    return -1;
  }

  static bool containsSpan(String sentence, String span) =>
      indexOfSpan(sentence, span) >= 0;

  /// 원문 문장의 [span] 첫 출현을 [replacement]로 바꾼다. 없으면 null.
  static String? replaceSpan(String sentence, String span, String replacement) {
    final i = indexOfSpan(sentence, span);
    if (i < 0) return null;
    return sentence.substring(0, i) + replacement + sentence.substring(i + span.trim().length);
  }

  static int wordCount(String s) =>
      s.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).length;

  static const _stop = <String>{
    'that', 'this', 'with', 'from', 'have', 'been', 'were', 'they', 'their',
    'there', 'which', 'would', 'could', 'should', 'about', 'into', 'than',
    'then', 'when', 'what', 'will', 'also', 'such', 'more', 'most', 'some',
    'only', 'other', 'these', 'those', 'being', 'does', 'each', 'while',
  };

  /// 4글자 이상 내용어 집합 (겹침 점검용).
  static Set<String> contentWords(String s) => {
        for (final m in RegExp(r"[A-Za-z]{4,}").allMatches(s.toLowerCase()))
          if (!_stop.contains(m.group(0)!)) _stem(m.group(0)!),
      };

  static String _stem(String w) {
    var x = w;
    for (final suf in ['ing', 'ed', 'es', 's']) {
      if (x.length > suf.length + 3 && x.endsWith(suf)) {
        x = x.substring(0, x.length - suf.length);
        break;
      }
    }
    return x;
  }

  /// [a]의 내용어 중 [b]에도 있는 비율.
  static double overlapRatio(String a, String b) {
    final aw = contentWords(a);
    if (aw.isEmpty) return 0;
    final bw = contentWords(b);
    return aw.where(bw.contains).length / aw.length;
  }

  // ───────────────────────── 파서 공통 ─────────────────────────

  static String _s(dynamic v) => (v ?? '').toString().trim();

  static int? _n(dynamic v, int count) {
    final n = (v is num) ? v.toInt() : int.tryParse(_s(v));
    if (n == null || n < 1 || n > count) return null;
    return n;
  }

  static List<Map<String, dynamic>> _maps(dynamic v) => (v is List)
      ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : const [];

  /// 검증 통계를 함께 돌려주기 위한 결과.
  static Map<String, dynamic> _result(Map<String, dynamic> data, int kept, int rejected) =>
      {...data, 'kept': kept, 'rejected': rejected};

  // ───────────────────────── 1) 내용 일치 문장 DB ─────────────────────────

  /// 문장별 4단계: paraphrase(같은 뜻) / lexswap(어휘만 바꿔 뜻이 달라짐) /
  /// different(완전히 다른 뜻) / ontopic(주제는 유지, 내용은 적당히 변형 — 고난도).
  static Map<String, dynamic> parseContent(
    Map<String, dynamic>? raw,
    List<String> sentences,
  ) {
    final entries = <int, Map<String, dynamic>>{};
    var rejected = 0;

    List<Map<String, dynamic>> variants(
      List<Map<String, dynamic>> src,
      String original, {
      required bool needSwap,
      bool needKind = false,
    }) {
      final out = <Map<String, dynamic>>[];
      final seen = <String>{normText(original)};
      for (final v in src) {
        final en = _s(v['en'] ?? v['text']);
        final ko = _s(v['ko']);
        if (en.isEmpty) {
          rejected++;
          continue;
        }
        final key = normText(en);
        if (seen.contains(key)) {
          rejected++;
          continue;
        }
        final ow = wordCount(original);
        final nw = wordCount(en);
        if (nw < 3 || nw > ow * 2.2 + 4 || nw < ow * 0.4) {
          rejected++;
          continue;
        }
        final m = <String, dynamic>{'en': en, 'ko': ko};
        if (needSwap) {
          final from = _s(v['from']);
          final to = _s(v['to']);
          if (from.isEmpty || to.isEmpty || !containsSpan(original, from) || !containsSpan(en, to)) {
            rejected++;
            continue;
          }
          m['from'] = from;
          m['to'] = to;
        }
        if (needKind) {
          final k = _s(v['kind']).toLowerCase();
          m['kind'] = differentKinds.contains(k) ? k : 'opposite';
        }
        seen.add(key);
        out.add(m);
      }
      return out;
    }

    for (final e in _maps(raw?['entries'])) {
      final n = _n(e['n'], sentences.length);
      if (n == null) {
        rejected++;
        continue;
      }
      final original = sentences[n - 1];
      final para = variants(_maps(e['paraphrase']), original, needSwap: false);
      final swap = variants(_maps(e['lexswap']), original, needSwap: true);
      final diff = variants(_maps(e['different']), original, needSwap: false, needKind: true);
      final onTopic = variants(_maps(e['ontopic']), original, needSwap: true);
      if (para.isEmpty && swap.isEmpty && diff.isEmpty && onTopic.isEmpty) {
        rejected++;
        continue;
      }
      final prev = entries[n];
      entries[n] = {
        'n': n,
        'original_ko': _s(e['original_ko']).isNotEmpty ? _s(e['original_ko']) : _s(prev?['original_ko']),
        'paraphrase': [...(prev?['paraphrase'] as List? ?? const []), ...para],
        'lexswap': [...(prev?['lexswap'] as List? ?? const []), ...swap],
        'different': [...(prev?['different'] as List? ?? const []), ...diff],
        'ontopic': [...(prev?['ontopic'] as List? ?? const []), ...onTopic],
      };
    }
    final list = entries.values.toList()..sort((a, b) => (a['n'] as int).compareTo(b['n'] as int));
    return _result({'entries': list}, list.length, rejected);
  }

  // ───────────────────────── 2) 제목 후보 ─────────────────────────

  /// role: main / too_narrow / too_broad / detail_as_main / opposite / off_topic. 근거 문장 번호 필수(off_topic 제외).
  static Map<String, dynamic> parseTitles(
    Map<String, dynamic>? raw,
    List<String> sentences,
  ) {
    final out = <Map<String, dynamic>>[];
    final seen = <String>{};
    var rejected = 0;
    for (final t in _maps(raw?['titles'])) {
      final en = _s(t['en']);
      final ko = _s(t['ko']);
      final role = _s(t['role']).toLowerCase();
      if (en.isEmpty || ko.isEmpty || !titleRoles.contains(role)) {
        rejected++;
        continue;
      }
      final ev = <int>[];
      if (t['evidence'] is List) {
        for (final e in t['evidence'] as List) {
          final n = _n(e, sentences.length);
          if (n != null && !ev.contains(n)) ev.add(n);
        }
      }
      if (ev.isEmpty && role != 'off_topic') {
        rejected++;
        continue;
      }
      final key = normText(en);
      if (seen.contains(key)) {
        rejected++;
        continue;
      }
      seen.add(key);
      out.add({
        'en': en,
        'ko': ko,
        'role': role,
        'evidence': ev,
        'reason': _s(t['reason']),
      });
    }
    return _result({'titles': out}, out.length, rejected);
  }

  // ───────────────────────── 3) 문법 슬롯 ─────────────────────────

  /// 「둘 다 맞는」 대표 동치쌍(소문자). wrong이 correct와 이 쌍이면 오답으로 쓰지 않는다.
  static const eqPairs = <List<String>>[
    ['that', 'which'],
    ['that', 'who'],
    ['who', 'whom'],
    ['that', 'whom'],
    ['whose', 'of which'],
    ['to', 'in order to'],
    ['begin to', 'begin'],
    ['start to', 'start'],
    ['whenever', 'every time'],
    ['although', 'though'],
    ['among', 'amongst'],
    ['toward', 'towards'],
    ['learned', 'learnt'],
    ['an', 'a'], // 발음 의존 — 단독 관사 오류는 건너뜀
  ];

  static bool isEquivalentForm(String a, String b) {
    final x = normText(a), y = normText(b);
    if (x == y) return true;
    for (final p in eqPairs) {
      if ((x == p[0] && y == p[1]) || (x == p[1] && y == p[0])) return true;
    }
    return false;
  }

  /// 문법 슬롯: n·gid·span(원문 그대로)·correct(=span)·wrong[{text,type}]·allowed[]·note.
  /// 의심 문장(suspicious: 오타·원문 오류 의심)은 슬롯을 버리고 기록한다.
  static Map<String, dynamic> parseGrammar(
    Map<String, dynamic>? raw,
    List<String> sentences,
  ) {
    final suspicious = <int>{};
    for (final s in (raw?['suspicious'] as List? ?? const [])) {
      final n = s is Map ? _n(s['n'], sentences.length) : _n(s, sentences.length);
      if (n != null) suspicious.add(n);
    }
    final slots = <Map<String, dynamic>>[];
    var rejected = 0;
    final perSentence = <int, int>{};
    for (final s0 in _maps(raw?['slots'])) {
      final s = _prepGrammarSlot(s0, sentences);
      final n = _n(s['n'], sentences.length);
      final gid = _s(s['gid']).toUpperCase();
      final span = _s(s['span']);
      if (n == null || !grammarIds.contains(gid) || span.isEmpty || suspicious.contains(n)) {
        rejected++;
        continue;
      }
      final sentence = sentences[n - 1];
      final sw = wordCount(span);
      if (sw < 1 || sw > 6 || !containsSpan(sentence, span)) {
        rejected++;
        continue;
      }
      final correct = _s(s['correct']).isEmpty ? span : _s(s['correct']);
      if (normText(correct) != normText(span)) {
        rejected++;
        continue;
      }
      final allowed = <String>[
        for (final a in (s['allowed'] as List? ?? const []))
          if (_s(a).isNotEmpty) _s(a),
      ];
      final wrong = <Map<String, dynamic>>[];
      final seenWrong = <String>{};
      for (final w in (s['wrong'] as List? ?? const [])) {
        final text = w is Map ? _s(w['text']) : _s(w);
        final type = w is Map ? _s(w['type']) : '';
        if (text.isEmpty) continue;
        final key = normText(text);
        if (_isDubiousWrong(span, text, sentence)) {
          rejected++;
          continue;
        }
        if (key == normText(span) ||
            isEquivalentForm(text, span) ||
            allowed.any((a) => normText(a) == key) ||
            seenWrong.contains(key) ||
            (wordCount(text) - sw).abs() > 2) {
          rejected++;
          continue;
        }
        seenWrong.add(key);
        wrong.add({'text': text, 'type': type.isEmpty ? gid : type});
      }
      if (wrong.isEmpty) {
        rejected++;
        continue;
      }
      if ((perSentence[n] ?? 0) >= 2) {
        rejected++;
        continue;
      }
      perSentence[n] = (perSentence[n] ?? 0) + 1;
      slots.add({
        'n': n,
        'gid': gid,
        'span': span,
        'correct': span,
        'wrong': wrong.take(2).toList(),
        'allowed': allowed,
        'note': _s(s['note']),
      });
    }
    final sus = suspicious.toList()..sort();
    return _result({'slots': slots, 'suspicious': sus}, slots.length, rejected);
  }

  static const _modals = {'can', 'could', 'may', 'might', 'will', 'would', 'shall', 'should', 'must'};
  static const _preps = {
    'in', 'of', 'on', 'for', 'with', 'from', 'to', 'at', 'by', 'about', 'among', 'between', 'during', 'across',
  };

  /// 「틀린 형태」가 사실은 문법적으로 가능해서 정답이 둘이 될 수 있는 경우를 기계적으로 걸러낸다.
  ///  · 조동사끼리 바꾼 것 (may → might)
  ///  · 명사 단/복수만 바꿨는데 바로 뒤가 전치사라 동사 수일치로 틀림이 드러나지 않는 것 (improvements in … can create)
  static bool isDubiousWrong(String span, String wrong, String sentence) =>
      _isDubiousWrong(span, wrong, sentence);

  static bool _isDubiousWrong(String span, String wrong, String sentence) {
    final a = span.trim().split(RegExp(r'\s+'));
    final b = wrong.trim().split(RegExp(r'\s+'));
    var p = 0;
    while (p < a.length && p < b.length && a[p] == b[p]) {
      p++;
    }
    var s = 0;
    while (s < a.length - p && s < b.length - p && a[a.length - 1 - s] == b[b.length - 1 - s]) {
      s++;
    }
    final coreA = a.sublist(p, a.length - s);
    final coreB = b.sublist(p, b.length - s);
    if (coreA.length != 1 || coreB.length != 1) return false;
    String clean(String w) => w.toLowerCase().replaceAll(RegExp(r"[^a-z']"), '');
    final x = clean(coreA.first);
    final y = clean(coreB.first);
    if (_modals.contains(x) && _modals.contains(y)) return true;
    final sOnly = y == '${x}s' || y == '${x}es' || x == '${y}s' || x == '${y}es';
    if (sOnly) {
      String? next;
      if (s > 0) {
        next = a[a.length - s];
      } else {
        final i = sentence.indexOf(span);
        if (i >= 0) {
          final rest = sentence.substring(i + span.length).trimLeft();
          if (rest.isNotEmpty) next = rest.split(RegExp(r'\s+')).first;
        }
      }
      // 바뀐 낱말 바로 앞이 형용사/한정사면 명사로 본다 (동사의 -s 형태와 구별).
      String? prev;
      if (p > 0) {
        prev = a[p - 1];
      } else {
        final i = sentence.indexOf(span);
        if (i > 0) {
          final before = sentence.substring(0, i).trimRight();
          if (before.isNotEmpty) prev = before.split(RegExp(r'\s+')).last;
        }
      }
      final pv = prev == null ? '' : clean(prev);
      final nounish = pv.isNotEmpty &&
          !pv.endsWith('ly') &&
          (const {'the', 'a', 'an', 'these', 'those', 'this', 'that', 'such', 'many', 'some', 'new', 'other', 'several', 'its', 'their', 'our', 'his', 'her', 'my', 'your'}
                  .contains(pv) ||
              RegExp(r'(al|ive|ous|ic|ful|ible|able|ary|ish|ed)$').hasMatch(pv));
      if (nounish && next != null && _preps.contains(clean(next))) return true;
    }
    return false;
  }
  // ───────────── AI 응답 보정: 문장 번호 / 긴 span ─────────────

  /// AI가 문장 번호 n을 틀리게 붙였을 때: span이 n번 문장에 없고 정확히 한 문장에만 있으면 그 번호로 바로잡는다.
  static int? _relocate(int? n, String span, List<String> sentences) {
    if (span.isEmpty) return n;
    if (n != null && containsSpan(sentences[n - 1], span)) return n;
    final hits = <int>[
      for (var i = 0; i < sentences.length; i++)
        if (containsSpan(sentences[i], span)) i + 1,
    ];
    return hits.length == 1 ? hits.first : n;
  }

  /// span 과 틀린 형태([other])가 바뀌는 부분만 남기고 앞뒤로 [ctx]단어씩 붙여 줄인 쌍. 줄일 수 없으면 null.
  static (String, String)? _trimPair(String span, String other, {int ctx = 1}) {
    final a = span.trim().split(RegExp(r'\s+'));
    final b = other.trim().split(RegExp(r'\s+'));
    var p = 0;
    while (p < a.length && p < b.length && a[p] == b[p]) {
      p++;
    }
    var s = 0;
    while (s < a.length - p && s < b.length - p && a[a.length - 1 - s] == b[b.length - 1 - s]) {
      s++;
    }
    if (p + s >= a.length && p + s >= b.length) return null; // 같은 문자열
    final start = p - ctx < 0 ? 0 : p - ctx;
    final tail = s < ctx ? s : ctx;
    final endA = a.length - s + tail;
    final endB = b.length - s + tail;
    if (endA <= start || endB <= start) return null;
    return (a.sublist(start, endA).join(' '), b.sublist(start, endB).join(' '));
  }

  /// 문법 슬롯 보정: 문장 번호 바로잡기 + 6단어를 넘는 span 을 바뀌는 부분 중심으로 줄이기.
  static Map<String, dynamic> _prepGrammarSlot(Map<String, dynamic> s, List<String> sentences) {
    final out = Map<String, dynamic>.from(s);
    final span = _s(s['span']);
    final n = _relocate(_n(s['n'], sentences.length), span, sentences);
    if (n != null) out['n'] = n;
    if (span.isEmpty || wordCount(span) <= 6) return out;
    String? tSpan;
    final tw = <dynamic>[];
    for (final w in (s['wrong'] as List? ?? const [])) {
      final text = w is Map ? _s(w['text']) : _s(w);
      final t = _trimPair(span, text);
      if (t == null || wordCount(t.$1) > 6) continue;
      tSpan ??= t.$1;
      if (t.$1 != tSpan) continue;
      tw.add(w is Map ? {...Map<String, dynamic>.from(w), 'text': t.$2} : t.$2);
    }
    if (tSpan == null || tw.isEmpty) return out;
    out['span'] = tSpan;
    out['correct'] = tSpan;
    out['wrong'] = tw;
    out['allowed'] = [
      for (final a in (s['allowed'] as List? ?? const []))
        if (_trimPair(span, _s(a)) case final t? when t.$1 == tSpan) t.$2 else a,
    ];
    return out;
  }
  // ───────────────────────── 4) 어휘 슬롯 ─────────────────────────

  /// 어휘 슬롯: n·span(원문 단어/구)·pos·synonyms[{text,ko}]·antonym{text,ko}·lookalike{text,ko}.
  static Map<String, dynamic> parseVocab(
    Map<String, dynamic>? raw,
    List<String> sentences, {
    Set<int> skip = const {},
  }) {
    final slots = <Map<String, dynamic>>[];
    var rejected = 0;
    final perSentence = <int, int>{};
    for (final s in _maps(raw?['slots'])) {
      final span = _s(s['span']);
      final n = _relocate(_n(s['n'], sentences.length), span, sentences);
      if (n == null || span.isEmpty || skip.contains(n)) {
        rejected++;
        continue;
      }
      final sentence = sentences[n - 1];
      if (wordCount(span) > 3 || !containsSpan(sentence, span)) {
        rejected++;
        continue;
      }
      final syn = <Map<String, dynamic>>[];
      final seen = <String>{normText(span)};
      for (final y in (s['synonyms'] as List? ?? const [])) {
        final text = y is Map ? _s(y['text']) : _s(y);
        final ko = y is Map ? _s(y['ko']) : '';
        final key = normText(text);
        if (text.isEmpty || seen.contains(key) || wordCount(text) > 3) continue;
        seen.add(key);
        syn.add({'text': text, 'ko': ko});
      }
      final a = s['antonym'];
      final aText = a is Map ? _s(a['text']) : _s(a);
      final aKo = a is Map ? _s(a['ko']) : '';
      if (syn.isEmpty ||
          aText.isEmpty ||
          normText(aText) == normText(span) ||
          syn.any((e) => normText(e['text'] as String) == normText(aText)) ||
          wordCount(aText) > 3) {
        rejected++;
        continue;
      }
      if ((perSentence[n] ?? 0) >= maxVocabSlotsPerSentence) {
        rejected++;
        continue;
      }
      // 같은 문장 안에서 span이 겹치면 건너뛴다(밑줄이 겹치지 않게).
      if (slots.any((e) => e['n'] == n && (containsSpan(e['span'] as String, span) || containsSpan(span, e['span'] as String)))) {
        rejected++;
        continue;
      }
      perSentence[n] = (perSentence[n] ?? 0) + 1;
      final l = s['lookalike'];
      final lText = l is Map ? _s(l['text']) : _s(l);
      final lKo = l is Map ? _s(l['ko']) : '';
      final lookOk = lText.isNotEmpty &&
          normText(lText) != normText(span) &&
          normText(lText) != normText(aText) &&
          wordCount(lText) <= 3;
      slots.add({
        'n': n,
        'span': span,
        'pos': _s(s['pos']),
        'synonyms': syn.take(2).toList(),
        'antonym': {'text': aText, 'ko': aKo},
        if (lookOk) 'lookalike': {'text': lText, 'ko': lKo},
      });
    }
    return _result({'slots': slots}, slots.length, rejected);
  }

  // ───────────────────────── 5) 무관한 문장 DB ─────────────────────────

  /// 핵심 문장 최대 10개: 문장별 similar(유사 내용 문장)·unrelated(무관한 문장).
  static Map<String, dynamic> parseUnrelated(
    Map<String, dynamic>? raw,
    List<String> sentences,
  ) {
    final keys = <Map<String, dynamic>>[];
    var rejected = 0;
    final passageAll = sentences.join(' ');
    final seenN = <int>{};
    for (final k in _maps(raw?['keys'])) {
      if (keys.length >= 10) break;
      final n = _n(k['n'], sentences.length);
      if (n == null || seenN.contains(n)) {
        rejected++;
        continue;
      }
      final original = sentences[n - 1];
      final similar = <String>[];
      for (final t in (k['similar'] as List? ?? const [])) {
        final text = t is Map ? _s(t['en'] ?? t['text']) : _s(t);
        final words = wordCount(text);
        if (text.isEmpty ||
            normText(text) == normText(original) ||
            words < 4 ||
            words > 45 ||
            overlapRatio(text, passageAll) < 0.12 ||
            similar.any((x) => normText(x) == normText(text))) {
          rejected++;
          continue;
        }
        similar.add(text);
      }
      final unrelated = <String>[];
      for (final t in (k['unrelated'] as List? ?? const [])) {
        final text = t is Map ? _s(t['en'] ?? t['text']) : _s(t);
        final words = wordCount(text);
        if (text.isEmpty ||
            words < 4 ||
            words > 45 ||
            sentences.any((x) => normText(x) == normText(text)) ||
            overlapRatio(text, passageAll) > 0.34 ||
            unrelated.any((x) => normText(x) == normText(text))) {
          rejected++;
          continue;
        }
        unrelated.add(text);
      }
      if (similar.isEmpty || unrelated.isEmpty) {
        rejected++;
        continue;
      }
      seenN.add(n);
      keys.add({'n': n, 'similar': similar.take(3).toList(), 'unrelated': unrelated.take(2).toList()});
    }
    keys.sort((a, b) => (a['n'] as int).compareTo(b['n'] as int));
    return _result({'keys': keys}, keys.length, rejected);
  }

  // ───────────────────────── 6) 작문 청크 ─────────────────────────

  /// 함정 첫 글자의 대소문자를 정답 카드에 맞춘다 (대소문자만으로 정답이 드러나지 않게).
  static String _matchCase(String base, String trap) {
    if (base.isEmpty || trap.isEmpty) return trap;
    final b = base[0];
    final t = trap[0];
    if (b == b.toUpperCase() && b != b.toLowerCase() && t == t.toLowerCase()) {
      return t.toUpperCase() + trap.substring(1);
    }
    if (b == b.toLowerCase() && t != t.toLowerCase() && t == t.toUpperCase() && trap != 'I') {
      return t.toLowerCase() + trap.substring(1);
    }
    return trap;
  }

  /// 청크(작문 카드): n·parts(낱말 카드, 원문 순서)·ko(힌트)·distractors[{text, base, type, grammar_point, why}].
  ///
  /// 카드는 관사까지 포함해 낱말 하나씩, 정답 카드는 6~15개다. AI가 구 단위로 준 parts 는 낱말로 쪼개고,
  /// 구 단위 함정은 정답 구간과 비교해 바뀐 낱말 하나를 뽑아 함정 낱말로 쓴다 (그래서 이전 응답도 살릴 수 있다).
  /// 함정은 그 낱말로 바꾼 문장이 분명히 틀린 것만 받고 ([WritingCardRules.trapCheck]),
  /// 순서를 바꿔도 맞는 문장이 되는 구간은 거절한다 ([WritingCardRules.orderProblem]).
  /// 저장된 결과를 다시 넣어도 같은 결과가 나온다.
  ///
  /// [log]를 주면 버려진 항목/함정의 이유를 한 줄씩 담는다 (개발자 진단용).
  static Map<String, dynamic> parseChunks(
    Map<String, dynamic>? raw,
    List<String> sentences, {
    List<String>? log,
  }) {
    final items = <Map<String, dynamic>>[];
    var rejected = 0;
    for (final c in _maps(raw?['chunks'])) {
      final aiWords = <String>[
        for (final p in (c['parts'] as List? ?? const []))
          for (final w in WritingCardRules.words(_s(p)))
            if (WritingCardRules.core(w).isNotEmpty) w,
      ];
      final ko = _s(c['ko']);
      if (aiWords.isEmpty || ko.isEmpty) {
        rejected++;
        log?.add('버림: parts/ko 없음 (옛 형식?)');
        continue;
      }
      final joined = aiWords.join(' ');
      final n = _relocate(_n(c['n'], sentences.length), joined, sentences) ?? _n(c['n'], sentences.length);
      if (n == null) {
        rejected++;
        log?.add('버림: 문장 번호 오류 [$joined]');
        continue;
      }
      final sentence = sentences[n - 1];
      final toks = WritingCardRules.sentenceTokens(sentence);
      final at = WritingCardRules.locateWords(toks, aiWords);
      if (at < 0) {
        rejected++;
        log?.add('버림: 카드를 원문에서 못 찾음 [$joined]');
        continue;
      }
      final end = at + aiWords.length;
      final label = '${aiWords.length}낱말 [${aiWords.join(' ')}]';
      if (c['order_fixed'] == false) {
        rejected++; // AI가 스스로 순서가 여러 가지 가능하다고 한 문항.
        log?.add('버림: order_fixed=false $label');
        continue;
      }
      final cards = [for (var i = at; i < end; i++) toks[i].card];
      final lenWhy = WritingCardRules.wordCardsProblem(cards);
      if (lenWhy != null) {
        rejected++;
        log?.add('버림: 카드 규칙 - $lenWhy $label');
        continue;
      }
      // 빈칸 범위 안에 구두점(쉼표 등)이 끼면 자연스러운 한 덩어리가 아니다.
      var brk = false;
      for (var i = at; i < end; i++) {
        if (toks[i].barrier || (i > at && toks[i].breakBefore) || (i < end - 1 && toks[i].breakAfter)) {
          brk = true;
          break;
        }
      }
      if (brk) {
        rejected++;
        log?.add('버림: 범위 안에 쉼표 등 구두점이 끼어 자연스러운 한 덩어리가 아님 $label');
        continue;
      }
      final ordWhy = WritingCardRules.orderProblem(cards);
      if (ordWhy != null) {
        rejected++;
        log?.add('버림: 순서가 하나로 정해지지 않음 - $ordWhy $label');
        continue;
      }
      final prefix = sentence.substring(0, toks[at].cs).trim();
      final dist = <Map<String, dynamic>>[];
      final seen = <String>{};
      final coreCards = [for (final w in cards) WritingCardRules.core(w)];
      var misuse = 0;
      for (final d in (c['distractors'] as List? ?? const [])) {
        final text0 = d is Map ? _s(d['text']) : _s(d);
        final aiType = d is Map
            ? (WritingCardRules.normalizeType(_s(d['type'])) ?? WritingCardRules.normalizeType(_s(d['grammar_point'])))
            : null;
        final why = d is Map ? _s(d['why']) : '';
        final hint = d is Map ? _s(d['base']) : '';
        final tag = '함정 "$text0"';
        if (WritingCardRules.edge(text0).isEmpty) {
          log?.add('함정 제외: 글자 없음');
          continue;
        }
        final cands = WritingCardRules.extractTrap(cards, text0, hint);
        if (cands.isEmpty) {
          log?.add('$tag 제외: 정답 카드 중 한 낱말만 바뀐 함정이 아님(대신할 낱말을 못 찾음)');
          continue;
        }
        if (aiType == '단어오용' && cands.length != 1) {
          log?.add('$tag 제외: 의미 함정인데 바뀐 낱말이 하나로 정해지지 않음');
          continue;
        }
        String? firstWhy;
        TrapVerdict? okV;
        var okIdx = -1;
        var okWord = '';
        for (final cand in cands) {
          final word = _matchCase(cards[cand.idx], cand.word);
          if (coreCards.contains(WritingCardRules.core(word))) {
            firstWhy ??= '정답 카드에 이미 있는 낱말(${cand.word})이라 순서로 구별할 수 없음';
            continue;
          }
          final v = WritingCardRules.trapCheck(
            parts: cards,
            baseIdx: cand.idx,
            trap: word,
            aiType: aiType,
            sentence: sentence,
            prefix: prefix,
          );
          if (v.problem == null) {
            okV = v;
            okIdx = cand.idx;
            okWord = word;
            break;
          }
          firstWhy ??= v.problem;
        }
        if (okV == null) {
          log?.add('$tag(${aiType ?? '종류없음'}) 제외: $firstWhy');
          continue;
        }
        final key = WritingCardRules.core(okWord);
        if (seen.contains(key)) {
          log?.add('$tag 제외: 중복');
          continue;
        }
        if (okV.kind == '단어오용') {
          if (misuse >= WritingCardRules.maxMisuseTraps) {
            log?.add('$tag 제외: 의미 함정은 문항당 1개');
            continue;
          }
          misuse++;
        }
        seen.add(key);
        dist.add({
          'text': okWord,
          'base': cards[okIdx],
          'type': okV.kind,
          'grammar_point': okV.point,
          'why': why,
        });
      }
      // 문법 함정을 앞에 두고, 적어도 하나는 있어야 한다 (의미 함정만으로는 쓰지 않는다).
      final grammar = dist.where((x) => x['type'] != '단어오용').toList();
      final meaning = dist.where((x) => x['type'] == '단어오용').toList();
      if (grammar.isEmpty) {
        rejected++;
        log?.add('버림: 증명된 문법 함정이 없음(의미 함정 ${meaning.length}개) $label');
        continue;
      }
      final ordered = [...grammar, ...meaning].take(WritingCardRules.maxTraps).toList();
      log?.add('통과: ${cards.join(' / ')} · 함정 ${ordered.map((x) => '${x['text']}(${x['grammar_point']})').join(', ')}'
          '${grammar.length >= WritingCardRules.preferGrammarTraps ? '' : ' · 문법 함정 1개뿐'}');
      items.add({
        'n': n,
        'en': sentence.substring(toks[at].cs, toks[end - 1].ce),
        'ko': ko,
        'parts': cards,
        'distractors': ordered,
      });
    }
    return _result({'chunks': items, 'v': chunksVersion}, items.length, rejected);
  }
}