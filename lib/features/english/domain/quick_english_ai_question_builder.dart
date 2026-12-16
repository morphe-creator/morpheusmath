/// 빠른 AI 분석소(영어) 객관식을 원문으로 다시 짓고, 내보내기 전에 검사한다.
///
/// AI 는 「무엇을 바꿀지」(밑줄 대상 · 빈칸 구절 · 삽입 문장 번호 · 근거 문장 번호)만 주고,
/// 밑줄 ①~⑤ · 빈칸 · ( ① )~( ⑤ ) · (A)(B)(C) 표지는 앱이 깨끗한 원문 사본에 코드로 넣는다.
/// 그래서 한 문항의 변형(어법 오류 등)이 다른 문항 지문으로 새지 않는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';

/// 검사에서 나온 문제 하나. [hard] 면 그 문항을 그대로 내보낼 수 없다.
class QaIssue {
  const QaIssue(this.label, this.message, {this.hard = true});

  final String label;
  final String message;
  final bool hard;

  @override
  String toString() => '$label: $message';
}

abstract final class QuickAiQuestionBuilder {
  static const markers = QaQuestion.markers;

  /// 빈칸 줄.
  static const blank = '__________';

  /// 문장 삽입 위치 표지 ( ① ). 줄이 바뀌어도 괄호와 번호가 떨어지지 않게 띄움은 줄바꿈 없는 빈칸.
  static String insertMark(int i) => '(\u00A0${markers[i]}\u00A0)';

  /// 순서 배열 보기(모의고사 고정 순서). (A)-(B)-(C) 는 정답이 될 수 없어 뺀다.
  static const orderOptions = ['(A)-(C)-(B)', '(B)-(A)-(C)', '(B)-(C)-(A)', '(C)-(A)-(B)', '(C)-(B)-(A)'];

  static const types = {
    'title', 'gist', 'match', 'mismatch', 'grammar', 'vocab', 'blank', 'insert', 'order', 'summary', 'other',
  };

  static String _s(dynamic v) => v == null ? '' : v.toString().trim();

  /// 발문으로 유형을 짐작한다(AI 가 type 을 안 줬을 때).
  static String inferType(String stem) {
    final s = stem.replaceAll(' ', '');
    if (s.contains('어법')) return 'grammar';
    if (s.contains('주어진문장') && (s.contains('위치') || s.contains('곳'))) return 'insert';
    if (s.contains('순서')) return 'order';
    if (s.contains('요약')) return 'summary';
    if (s.contains('빈칸')) return 'blank';
    if (s.contains('낱말') || (s.contains('어휘') && s.contains('밑줄'))) return 'vocab';
    if (s.contains('일치하지않') || s.contains('일치하지않은')) return 'mismatch';
    if (s.contains('일치')) return 'match';
    if (s.contains('제목') || s.contains('주제') || s.contains('요지') || s.contains('주장')) return 'gist';
    return 'other';
  }

  /// AI 가 준 type(알맞은 값이면) 또는 발문으로 짐작한 유형.
  static String typeOf(Map<String, dynamic> m, String stem) {
    final t = _s(m['type']).toLowerCase();
    return types.contains(t) ? t : inferType(stem);
  }

  static bool explicitType(Map<String, dynamic> m) => types.contains(_s(m['type']).toLowerCase());

  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[’‘`]'), "'")
      .replaceAll(RegExp('[“”]'), '"')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static String fullPassage(List<String> sentences) => sentences.map((e) => e.trim()).join(' ');

  /// AI 지문이 원문을 (조금 고쳐) 그대로 옮긴 것인지. 그렇다면 깨끗한 원문으로 바꾼다.
  static bool isCopyOfPassage(String passage, List<String> sentences) {
    if (passage.trim().isEmpty) return false;
    final p = _norm(passage);
    var hit = 0;
    for (final s in sentences) {
      if (p.contains(_norm(s))) hit++;
    }
    return hit >= max(2, (sentences.length / 2).ceil());
  }

  static RegExp _word(String phrase) => RegExp(
        '(?<![A-Za-z])${RegExp.escape(phrase.trim())}(?![A-Za-z])',
        caseSensitive: false,
      );

  static bool _hasLatin(String s) => RegExp('[A-Za-z]').hasMatch(s);

  /// [text] 를 [sentence] 안에서 찾는다(대소문자 무시, [from] 이후, [taken] 과 겹치지 않게).
  static int _find(String sentence, String text, {List<(int, int)> taken = const []}) {
    if (text.isEmpty) return -1;
    bool free(int i) => !taken.any((r) => i < r.$2 && i + text.length > r.$1);
    // 낱말 경계에 맞는 자리를 먼저(예: "on" 이 constant 안에 걸리지 않게).
    for (final m in _word(text).allMatches(sentence)) {
      if (free(m.start)) return m.start;
    }
    final low = sentence.toLowerCase();
    final t = text.toLowerCase();
    var from = 0;
    while (true) {
      final i = low.indexOf(t, from);
      if (i < 0) return -1;
      final overlap = taken.any((r) => i < r.$2 && i + t.length > r.$1);
      if (!overlap) return i;
      from = i + 1;
    }
  }

  static String remap(String text, List<int> oldToNew) {
    if (text.isEmpty) return text;
    final b = StringBuffer();
    for (final r in text.runes) {
      final ch = String.fromCharCode(r);
      final i = markers.indexOf(ch);
      b.write(i >= 0 ? markers[oldToNew[i]] : ch);
    }
    return b.toString();
  }

  static String _stripPositions(String s) =>
      s.replaceAll(RegExp(r'\(\s*[①②③④⑤]\s*\)'), '').replaceAll(RegExp('[①②③④⑤]'), '').replaceAll(RegExp(r'\s{2,}'), ' ').trim();

  // ───────────── AI 값을 받아 짓기 ─────────────

  /// 보기 5개 · 정답이 이미 정해진 객관식을 유형별로 원문에서 다시 짓는다.
  /// 고칠 수 없으면 [issues] 에 hard 를 넣고 false.
  static bool rebuild(QaQuestion q, Map<String, dynamic> m, List<String> sentences, List<QaIssue> issues) {
    final label = q.stem.length > 18 ? '${q.stem.substring(0, 18)}…' : q.stem;
    final explicit = explicitType(m);
    void wholePassage() {
      if ((q.passage.trim().isEmpty && explicit) || isCopyOfPassage(q.passage, sentences)) {
        q.passage = fullPassage(sentences);
      }
    }

    switch (q.type) {
      case 'grammar' || 'vocab':
        return _targets(q, m, sentences, issues, label);
      case 'blank':
        return _blank(q, m, sentences, issues, label);
      case 'summary':
        final summary = _s(m['summary']);
        if (summary.isNotEmpty) q.after = summary;
        if (q.after.isEmpty && q.passage.contains('(A)') && q.passage.contains('(B)')) return true;
        if (!q.after.contains('(A)') || !q.after.contains('(B)')) {
          issues.add(QaIssue(label, '요약문(summary)에 (A)·(B) 빈칸이 없음'));
          return false;
        }
        wholePassage();
        return true;
      case 'match' || 'mismatch':
        wholePassage();
        return _evidence(q, m, sentences, issues, label);
      default:
        wholePassage();
        return true;
    }
  }

  static bool _targets(QaQuestion q, Map<String, dynamic> m, List<String> sentences, List<QaIssue> issues, String label) {
    final raw = m['targets'];
    if (raw is! List || raw.length != 5) {
      // 예전 형식: AI 가 지문에 ①[낱말]~⑤[낱말] 을 직접 넣은 경우는 표지만 확인한다.
      final legacy = markers.every((mk) => q.passage.contains('$mk[') && mk.allMatches(q.passage).length == 1);
      if (legacy) return true;
      issues.add(QaIssue(label, '밑줄 대상(targets) 5개가 없고 지문에 ①~⑤ 밑줄 표지도 없음'));
      return false;
    }
    final found = <(int, int, int, String, String, int)>[]; // (문장, 시작, 끝, 원래, 보일 글, AI 순서)
    final taken = <int, List<(int, int)>>{};
    for (var k = 0; k < 5; k++) {
      final t = raw[k];
      if (t is! Map) {
        issues.add(QaIssue(label, '${k + 1}번째 밑줄 대상 형식이 잘못됨'));
        return false;
      }
      final text = _s(t['text']);
      final shown = _s(t['shown']).isEmpty ? text : _s(t['shown']).replaceAll('[', '').replaceAll(']', '');
      var si = (int.tryParse(_s(t['sentence'])) ?? 0) - 1;
      var at = (si >= 0 && si < sentences.length) ? _find(sentences[si], text, taken: taken[si] ?? const []) : -1;
      if (at < 0) {
        for (var j = 0; j < sentences.length && at < 0; j++) {
          final i = _find(sentences[j], text, taken: taken[j] ?? const []);
          if (i >= 0) {
            si = j;
            at = i;
          }
        }
      }
      if (at < 0) {
        issues.add(QaIssue(label, '${k + 1}번째 밑줄 대상 "$text" 이(가) 원문에 없음'));
        return false;
      }
      taken.putIfAbsent(si, () => []).add((at, at + text.length));
      found.add((si, at, at + text.length, sentences[si].substring(at, at + text.length), shown, k));
    }
    found.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
    final oldToNew = List<int>.filled(5, 0);
    for (var n = 0; n < 5; n++) {
      oldToNew[found[n].$6] = n;
    }
    final out = [...sentences];
    for (var n = 4; n >= 0; n--) {
      final f = found[n];
      out[f.$1] = out[f.$1].replaceRange(f.$2, f.$3, '${markers[n]}[${f.$5}]');
    }
    q.passage = fullPassage(out);
    final changed = [for (var n = 0; n < 5; n++) if (found[n].$5 != found[n].$4) n];
    q.explanation = remap(q.explanation, oldToNew);
    final markerOnly = q.options.every((o) => markers.contains(o.trim()));
    if (!markerOnly) {
      // 개수 묻기 등: 보기는 그대로, 정답도 그대로.
      return true;
    }
    final ai = q.answerIndex >= 0 && q.answerIndex < 5 ? oldToNew[q.answerIndex] : -1;
    int want;
    if (changed.length == 1) {
      want = changed.first;
    } else if (changed.length == 4) {
      want = [for (var n = 0; n < 5; n++) if (!changed.contains(n)) n].first;
    } else if (changed.isEmpty) {
      issues.add(QaIssue(label, '틀린 밑줄이 없음(shown 이 모두 원문과 같음)'));
      return false;
    } else {
      issues.add(QaIssue(label, '바뀐 밑줄이 ${changed.length}개라 정답이 하나로 정해지지 않음'));
      return false;
    }
    if (ai != want) {
      issues.add(QaIssue(label, '정답 번호를 실제로 바뀐 밑줄 ${markers[want]} 로 고침', hard: false));
    }
    q.answerIndex = want;
    q.answer = markers[want];
    return true;
  }

  static bool _blank(QaQuestion q, Map<String, dynamic> m, List<String> sentences, List<QaIssue> issues, String label) {
    var span = '';
    var si = -1;
    final b = m['blank'];
    if (b is Map) {
      span = _s(b['text']);
      si = (int.tryParse(_s(b['sentence'])) ?? 0) - 1;
    }
    var at = (span.isNotEmpty && si >= 0 && si < sentences.length) ? _find(sentences[si], span) : -1;
    for (var j = 0; j < sentences.length && at < 0 && span.isNotEmpty; j++) {
      final i = _find(sentences[j], span);
      if (i >= 0) {
        si = j;
        at = i;
      }
    }
    if (at < 0 && q.answerIndex >= 0 && q.answerIndex < q.options.length) {
      // 고치기: 정답 보기가 원문에 그대로 있으면 그 자리를 빈칸으로.
      final correct = q.options[q.answerIndex];
      if (_hasLatin(correct)) {
        for (var j = 0; j < sentences.length && at < 0; j++) {
          final mm = _word(correct).firstMatch(sentences[j]);
          if (mm != null) {
            si = j;
            at = mm.start;
            span = sentences[j].substring(mm.start, mm.end);
            issues.add(QaIssue(label, '빈칸 구절이 없어 정답 보기 "$span" 자리를 빈칸으로 만듦', hard: false));
          }
        }
      }
    }
    if (at < 0) {
      if (q.passage.contains('_____') && !isCopyOfPassage(q.passage, sentences)) return true;
      issues.add(QaIssue(label, '빈칸으로 바꿀 구절(blank.text)이 원문에 없음'));
      return false;
    }
    final out = [...sentences];
    final len = span.length;
    out[si] = out[si].replaceRange(at, at + len, blank);
    q.passage = fullPassage(out);
    if (_word(sentences[si].substring(at, at + len)).hasMatch(q.passage)) {
      issues.add(QaIssue(label, '빈칸 구절 "$span" 이(가) 지문에 또 있어 정답이 드러남'));
      return false;
    }
    return true;
  }

  static bool _evidence(QaQuestion q, Map<String, dynamic> m, List<String> sentences, List<QaIssue> issues, String label) {
    final raw = m['evidence'];
    final ev = <int>[
      if (raw is List)
        for (final e in raw) int.tryParse(_s(e).replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
    ];
    final hasEvidence = ev.length == 5 && ev.every((n) => n >= 1 && n <= sentences.length);
    if (!hasEvidence) {
      issues.add(QaIssue(label, '보기별 근거 문장 번호(evidence) 5개가 없거나 범위를 벗어남', hard: false));
    }
    if (q.type != 'mismatch' || q.answerIndex < 0 || q.answerIndex > 4) return true;
    final numRe = RegExp(r'\d+(?:\.\d+)?');
    final nums = numRe.allMatches(q.options[q.answerIndex]).map((e) => e.group(0)!).toSet();
    // 근거 번호가 없으면 숫자가 모두 들어 있는 원문 문장을 근거로 본다.
    var evNo = hasEvidence ? ev[q.answerIndex] : 0;
    if (!hasEvidence && nums.isNotEmpty) {
      for (var i = 0; i < sentences.length; i++) {
        if (numRe.allMatches(sentences[i]).map((e) => e.group(0)!).toSet().containsAll(nums)) {
          evNo = i + 1;
          break;
        }
      }
    }
    if (evNo == 0) return true;
    final sentence = sentences[evNo - 1];
    final quote = _s(m['contradiction']);
    if (!hasEvidence) {
      // 근거 번호가 없으면 구절 검사는 건너뛴다(위에서 이미 알렸음).
    } else if (quote.isEmpty) {
      issues.add(QaIssue(label, '불일치 정답이 어긋나는 근거 구절(contradiction)이 없음', hard: false));
    } else if (!_norm(fullPassage(sentences)).contains(_norm(quote))) {
      issues.add(QaIssue(label, '근거 구절 "$quote" 이(가) 원문에 없음', hard: false));
    }
    // 숫자를 그대로 옮긴 「불일치」 정답은 실제로는 일치할 수 있다(예: 10미터마다 1 bar → 10미터에서 1 bar 증가).
    final inSentence = numRe.allMatches(sentence).map((e) => e.group(0)!).toSet();
    if (nums.isNotEmpty && inSentence.containsAll(nums)) {
      issues.add(QaIssue(label,
          '불일치 정답 보기의 숫자(${nums.join(', ')})가 근거 문장 $evNo번과 모두 같아 실제로는 일치할 수 있음 — 사실(숫자·방향·주체)을 분명히 뒤집을 것'));
      return false;
    }
    return true;
  }

  // ───────────── 코드가 전부 짓는 유형(삽입 · 순서) ─────────────

  static const _connectives = [
    'however', 'but', 'therefore', 'thus', 'so ', 'for example', 'for instance', 'in addition', 'also', 'this ', 'these ',
    'such', 'it follows', 'as a result', 'instead', 'in contrast', 'moreover', 'to achieve this', 'then', 'finally', 'that ',
  ];

  /// 삽입할 문장 고르기(AI 값이 없을 때): 연결어로 시작하는 문장 → 가운데 문장.
  static int pickInsertSentence(List<String> sentences) {
    for (var i = 1; i < sentences.length; i++) {
      final low = sentences[i].toLowerCase();
      if (_connectives.any(low.startsWith)) return i;
    }
    return sentences.length ~/ 2;
  }

  /// 문장 삽입. [given] 은 0부터 센 원문 문장 번호(1 이상).
  static bool buildInsert(QaQuestion q, List<String> sentences, int given, Random rnd, {String why = ''}) {
    if (sentences.length < 6 || given < 1 || given >= sentences.length) return false;
    final rest = [for (var i = 0; i < sentences.length; i++) if (i != given) sentences[i].trim()];
    final pStar = given; // rest[given] 앞(마지막이면 끝)
    final lo = max(1, pStar - 4);
    final hi = min(pStar, rest.length - 4);
    if (lo > hi) return false;
    final start = lo + rnd.nextInt(hi - lo + 1);
    final b = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      if (i >= start && i < start + 5) b.write('${insertMark(i - start)} ');
      b.write(rest[i]);
      if (i < rest.length - 1) b.write(' ');
    }
    if (rest.length >= start && rest.length < start + 5) b.write(' ${insertMark(rest.length - start)}');
    q
      ..type = 'insert'
      ..given = sentences[given].trim()
      ..passage = b.toString()
      ..options = markers.toList()
      ..answerIndex = pStar - start
      ..answer = markers[pStar - start];
    if (!q.stem.replaceAll(' ', '').contains('주어진문장')) {
      q.stem = '글의 흐름으로 보아, 주어진 문장이 들어가기에 가장 적절한 곳은?';
    }
    final reason = _stripPositions(why);
    q.explanation = '주어진 문장은 원문 ${given + 1}번 문장으로, $given번 문장 바로 다음에 와야 흐름이 이어진다.'
        '${reason.isEmpty ? '' : ' $reason'}';
    return true;
  }

  /// 글의 순서 (A)(B)(C). 원문을 [주어진 글 + 세 덩어리]로 나눠 코드가 짓는다.
  static bool buildOrder(QaQuestion q, List<String> sentences, Random rnd, {String why = ''}) {
    final n = sentences.length;
    if (n < 4) return false;
    final intro = n >= 8 ? 2 : 1;
    final m = n - intro;
    final sizes = [for (var i = 0; i < 3; i++) m ~/ 3 + (i < m % 3 ? 1 : 0)];
    final chunks = <String>[];
    var at = intro;
    for (final s in sizes) {
      chunks.add(sentences.sublist(at, at + s).map((e) => e.trim()).join(' '));
      at += s;
    }
    const perms = [
      [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0],
    ];
    final perm = perms[rnd.nextInt(perms.length)]; // 보이는 (A)(B)(C) 칸에 들어갈 덩어리
    const labels = ['A', 'B', 'C'];
    final correct = [for (var c = 0; c < 3; c++) '(${labels[perm.indexOf(c)]})'].join('-');
    q
      ..type = 'order'
      ..given = sentences.sublist(0, intro).map((e) => e.trim()).join(' ')
      ..passage = [for (var i = 0; i < 3; i++) '(${labels[i]}) ${chunks[perm[i]]}'].join('\n')
      ..options = orderOptions.toList()
      ..answerIndex = orderOptions.indexOf(correct)
      ..answer = markers[orderOptions.indexOf(correct)];
    if (!q.stem.contains('순서')) q.stem = '주어진 글 다음에 이어질 글의 순서로 가장 적절한 것은?';
    final reason = _stripPositions(why);
    q.explanation = '원문 흐름은 주어진 글 → ${correct.replaceAll('-', ' → ')} 이다.${reason.isEmpty ? '' : ' $reason'}';
    return true;
  }

  /// 실패한 문항 자리를 메울 코드 제작 문항(순서 → 삽입). 이미 있는 유형은 다시 만들지 않는다.
  static QaQuestion? fallback(String section, Set<String> used, List<String> sentences, Random rnd, {required bool advanced}) {
    final q = QaQuestion(section: section, kind: 'mc', stem: '', advanced: advanced);
    if (!used.contains('order') && buildOrder(q, sentences, rnd)) return q;
    if (!used.contains('insert') && buildInsert(q, sentences, pickInsertSentence(sentences), rnd)) return q;
    return null;
  }

  // ───────────── 내보내기 전 검사 ─────────────

  static int _count(String text, String pat) => pat.allMatches(text).length;

  /// 내보내기 전 마지막 검사. 빈 목록이면 통과.
  static List<String> check(QaQuestion q, {List<String> sentences = const []}) {
    final p = <String>[];
    if (!q.isMc) return p;
    if (q.options.length != 5) p.add('보기가 ${q.options.length}개');
    if (q.options.map((o) => o.trim().toLowerCase()).toSet().length != q.options.length) p.add('같은 보기가 있음');
    if (q.answerIndex < 0 || q.answerIndex >= q.options.length) p.add('정답 번호 ${q.answerIndex + 1} 이(가) 범위 밖');
    if (p.isNotEmpty) return p;
    final stem = q.stem.replaceAll(' ', '');
    switch (q.type) {
      case 'grammar' || 'vocab':
        for (final mk in markers) {
          if (_count(q.passage, '$mk[') != 1) p.add('지문에 밑줄 표지 $mk 가 ${_count(q.passage, '$mk[')}개');
        }
      case 'insert':
        if (q.given.trim().isEmpty) p.add('주어진 문장 상자가 비었음');
        for (final mk in markers) {
          final mark = insertMark(markers.indexOf(mk));
          if (_count(q.passage, mark) != 1) p.add('지문에 위치 표지 $mark 가 ${_count(q.passage, mark)}개');
        }
        if (q.given.isNotEmpty && _norm(q.passage).contains(_norm(q.given))) p.add('주어진 문장이 지문에 그대로 남아 정답이 드러남');
      case 'order':
        if (q.given.trim().isEmpty) p.add('주어진 글 상자가 비었음');
        for (final l in const ['(A) ', '(B) ', '(C) ']) {
          if (_count(q.passage, l) != 1) p.add('지문에 $l표지가 ${_count(q.passage, l)}개');
        }
      case 'summary':
        final box = q.after.isEmpty ? q.passage : q.after;
        if (!box.contains('(A)') || !box.contains('(B)')) p.add('요약문에 (A)·(B) 가 없음');
      case 'blank':
        if (!q.passage.contains('_____')) p.add('지문에 빈칸이 없음');
        final correct = q.options[q.answerIndex];
        if (_hasLatin(correct) && correct.trim().length >= 3 && _word(correct).hasMatch(q.passage)) {
          p.add('정답 "$correct" 이(가) 지문에 그대로 보임');
        }
      default:
        break;
    }
    if (q.type != 'summary' && q.type != 'blank' && stem.contains('빈칸') && q.passage.isNotEmpty && !q.passage.contains('_____')) {
      p.add('발문은 빈칸인데 지문에 빈칸이 없음');
    }
    if (stem.contains('밑줄') && q.passage.isNotEmpty && !RegExp(r'[①②③④⑤]\[|<u>').hasMatch(q.passage)) {
      p.add('발문은 밑줄인데 지문에 밑줄 표지가 없음');
    }
    if (stem.contains('주어진문장') && q.given.trim().isEmpty) p.add('주어진 문장 상자가 없음');
    if (sentences.isNotEmpty && q.type != 'grammar' && q.type != 'vocab' && q.passage.isNotEmpty) {
      // 다른 문항의 변형(어법 오류)이 섞인 원문 사본인지: 원문 사본인데 원문과 다르면 문제.
      if (isCopyOfPassage(q.passage, sentences) && q.type != 'blank' && q.type != 'insert' && q.type != 'order') {
        if (_norm(q.passage) != _norm(fullPassage(sentences))) p.add('원문과 다른 문장이 섞인 지문(다른 문항의 변형이 옮겨 옴)');
      }
    }
    return p;
  }
}
