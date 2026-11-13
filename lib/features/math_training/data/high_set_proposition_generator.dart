import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 2022 공통수학2 — 집합(H-SET)·명제(H-PROP) 문제 생성기.
///
/// 각 레벨: 기본 유형 + **응용 유형**을 섞어 출제.
/// 해설은 단계·그림(문자 도형) 포함.
///
/// ## 집합 응용 맵
/// - 01: 집합 판별(특정되는가) · ∈/∉ 객관식
/// - 02: 나열↔조건 · {x+y | x∈A, y∈B} 원소 읽기
/// - 03: 포함 판별 · 진부분집합 개수 · 상등 · 부분집합 개수 2^n
/// - 04: 합개수 · 설문 · 나열 A∪B·A∩B · 원소 판정 · A ⊂ A∪B
/// - 05: 여개수 · 나열 A−B·B−A·Aᶜ · 원소 판정 · A−B ⊂ A
/// - 06: 드모르간 · (Aᶜ∪B)ᶜ=A−B · 벤 영역(그림) · 여개수
/// - 07: 개수 역산 · 세 칸 · 원소의 칸 · A∩B ⊂ A
/// - 08: 서로소(보기 섞임) · 종합 문장제 · 공식 선택
///
/// ## 명제 응용 맵
/// - 01: 명제/조건 판별 · 참거짓 · 실생활 문장
/// - 02: 진리집합 · 수직선 · 부등식 조건
/// - 03: 모든/어떤 참거짓 · 반례 찾기 · 예 찾기
/// - 04: 부정 고르기 · 모든/어떤 부정 · 이중부정
/// - 05: 역·이·대우 · 동치 판별 · 참거짓 비교
/// - 06: 충분/필요 판별 · 동치 · 화살표 읽기
/// - 07: 대우 증명 선택 · 귀류 순서 · 증명 전략
/// - 08: 절대부등식 고르기 · 수치 검산 · (a−b)² 전개 · 산술·기하평균 최솟값/등호 조건 · 코시-슈바르츠 최대·최소
class HighSetPropositionGenerator {
  HighSetPropositionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  Set<String>? _selectedTypeIds;

  List<MathProblem> generate(String levelId, int count, {String? typeId}) {
    _selectedTypeIds = _parseSelectedTypeIds(levelId, typeId);
    try {
      return _balanceAnswerSlots(_generateRaw(levelId, count));
    } finally {
      _selectedTypeIds = null;
    }
  }

  Set<String>? _parseSelectedTypeIds(String levelId, String? typeId) {
    if (typeId == null || typeId.trim().isEmpty) return null;
    final known = {
      for (final t in quadraticProblemTypesFor(levelId)) t.id,
    };
    if (known.isEmpty) return null;
    final out = <String>{};
    for (final part in typeId.split(',')) {
      final id = part.trim();
      if (known.contains(id)) out.add(id);
    }
    return out.isEmpty ? null : out;
  }

  MathProblem _withPracticeType(MathProblem p, String typeId) {
    if (p.practiceTypeId == typeId) return p;
    return MathProblem(
      question: p.question,
      answer: p.answer,
      explanation: p.explanation,
      hint: p.hint,
      intermediateSteps: p.intermediateSteps,
      symbols: p.symbols,
      horizontalLayout: p.horizontalLayout,
      answerPrefix: p.answerPrefix,
      functionExtras: p.functionExtras,
      geometryExtras: p.geometryExtras,
      animalCounter: p.animalCounter,
      fractionShading: p.fractionShading,
      isOxQuiz: p.isOxQuiz,
      blackboardPages: p.blackboardPages,
      multipleChoiceGridLayout: p.multipleChoiceGridLayout,
      practiceTypeId: typeId,
    );
  }

  MathProblem _pickTyped(List<(String, MathProblem Function())> makers) {
    final allowed = _selectedTypeIds;
    var list = makers;
    if (allowed != null && allowed.isNotEmpty) {
      final filtered = [
        for (final m in makers)
          if (allowed.contains(m.$1)) m,
      ];
      if (filtered.isNotEmpty) list = filtered;
    }
    final chosen = list[_random.nextInt(list.length)];
    return _withPracticeType(chosen.$2(), chosen.$1);
  }

  /// 객관식 정답 번호(1~4)를 고르게 맞춘다. 보기 둘의 자리만 바꾼다.
  List<MathProblem> _balanceAnswerSlots(List<MathProblem> pool) {
    final idx = <int>[];
    final parsed = <int, List<String>>{};
    for (var i = 0; i < pool.length; i++) {
      final p = pool[i];
      if (p.isOxQuiz) continue;
      final a = int.tryParse(p.answer);
      if (a == null || a < 1 || a > 4) continue;
      final cut = p.question.indexOf('\n1. ');
      if (cut < 0) continue;
      final lines = p.question.substring(cut + 1).split('\n');
      if (lines.length != 4) continue;
      var ok = true;
      for (var j = 0; j < 4; j++) {
        if (!lines[j].startsWith('${j + 1}. ')) ok = false;
      }
      if (!ok) continue;
      idx.add(i);
      parsed[i] = [for (final l in lines) l.substring(3)];
    }
    if (idx.length < 4) return pool;
    final slots = [for (var i = 0; i < idx.length; i++) i % 4]..shuffle(_random);
    final out = [...pool];
    for (var n = 0; n < idx.length; n++) {
      final i = idx[n];
      final p = pool[i];
      final cur = int.parse(p.answer) - 1;
      final target = slots[n];
      if (cur == target) continue;
      final opts = [...parsed[i]!];
      final t = opts[cur];
      opts[cur] = opts[target];
      opts[target] = t;
      final cut = p.question.indexOf('\n1. ');
      final q = StringBuffer(p.question.substring(0, cut));
      for (var j = 0; j < 4; j++) {
        q.write('\n${j + 1}. ${opts[j]}');
      }
      out[i] = MathProblem(
        question: q.toString(),
        answer: '${target + 1}',
        explanation: p.explanation,
        hint: p.hint,
        intermediateSteps: p.intermediateSteps,
        symbols: p.symbols,
        horizontalLayout: p.horizontalLayout,
        answerPrefix: p.answerPrefix,
        functionExtras: p.functionExtras,
        geometryExtras: p.geometryExtras,
        animalCounter: p.animalCounter,
        fractionShading: p.fractionShading,
        isOxQuiz: p.isOxQuiz,
        blackboardPages: p.blackboardPages,
        multipleChoiceGridLayout: p.multipleChoiceGridLayout,
        practiceTypeId: p.practiceTypeId,
      );
    }
    return out;
  }

  List<MathProblem> _generateRaw(String levelId, int count) {
    final pool = <MathProblem>[];
    final seen = <String>{};
    var oxO = 0;
    var oxX = 0;
    bool oxOk(MathProblem p) {
      if (!p.isOxQuiz) return true;
      return p.answer == 'O' ? oxO <= oxX : oxX <= oxO;
    }
    void oxCount(MathProblem p) {
      if (!p.isOxQuiz) return;
      if (p.answer == 'O') {
        oxO++;
      } else {
        oxX++;
      }
    }
    for (var i = 0; i < count * 80 && pool.length < max(48, count); i++) {
      final p = _one(levelId);
      if (p == null) continue;
      if (!oxOk(p)) continue;
      if (seen.add(_stemOf(p.question))) {
        pool.add(p);
        oxCount(p);
      }
    }
    var extra = 0;
    while (pool.length < count && extra < count * 120) {
      extra++;
      final p = _one(levelId);
      if (p == null) continue;
      if (!oxOk(p)) continue;
      if (seen.add(_stemOf(p.question))) {
        pool.add(p);
        oxCount(p);
      }
    }
    if (pool.isEmpty) {
      final p = _one(levelId);
      if (p != null) pool.add(p);
    }
    if (pool.isEmpty) return [];
    if (pool.length >= count) return pool.sublist(0, count);
    return pool;
  }

  MathProblem? _one(String levelId) {
    final p = _oneRaw(levelId);
    return p == null ? null : _polish(p);
  }

  MathProblem? _oneRaw(String levelId) {
    if (levelId.startsWith('H-SET-')) {
      final n = int.tryParse(levelId.substring(6)) ?? 1;
      return switch (n) {
        1 => _pick([
          _set01WhichIsSet,
          _set01WhichIsNotSet,
          _set01WellDefinedOx,
          _set01MembershipMc,
          _set01MembershipWrongSymbol,
          _set01MembershipRealLife,
        ]),
        2 => _pick([
          _set02RosterToCond,
          _set02CondToRoster,
          _set02WrongForm,
          _set02BuiltSum,
          _set02BuiltMap,
          _set02OddsRoster,
          _set02CondMultiple,
          _set02Interval,
          _set02Quadratic,
          _set02Divisors,
        ]),
        3 => _pick([
          _set03SubsetMc,
          _set03ProperCount,
          _set03Equal,
          _set03SubsetCount,
          _set03EmptySubset,
          _set03SelfSubset,
          _set03ElementVsSubset,
          _set03WhichIsSubset,
          _set03CountContaining,
          _set03ListAll,
          _set03ProperOrNot,
          _set03Between,
          _set03UnknownA,
          _set03EmptyVsSet,
        ]),
        4 => _pick([
          _set04UnionCount,
          _set04OnlyA,
          _set04Survey,
          _set04RosterUnion,
          _set04RosterInter,
          _set04Member,
          _set04Law,
        ]),
        5 => _pick([
          _set05Complement,
          _set05Difference,
          _set05AtLeast,
          _set05RosterComp,
          _set05Member,
          _set05Law,
        ]),
        6 => _pick([
          _set06DeMorgan,
          _set06Simplify,
          _set06VennRead,
          _set06ComplementCount,
          _set06Distrib,
          _set06Distrib,
        ]),
        7 => _pick([
          _set07DiffCount,
          _set07FindInter,
          _set07ThreeRegions,
          _set07Region,
          _set07Law,
          _set07MaxMin,
          _set07MaxMin,
        ]),
        8 => _pick([
          _set08DisjointName,
          _set08DisjointName,
          _set08Law,
          _set08Law,
          _set08DisjointCount,
          _set08Roster,
          _set08Roster,
          _set08TwoMultiples,
          _set08TwoMultiples,
          _set08Survey,
          _set08Chain,
          _set08Chain,
          _set03Between,
          _set07MaxMin,
          _set08Equiv,
          _set08Equiv,
        ]),
        _ => null,
      };
    }
    if (levelId.startsWith('H-PROP-')) {
      final n = int.tryParse(levelId.substring(7)) ?? 1;
      return switch (n) {
        1 => _pickTyped([
          ('classify', _prop01Classify),
          ('true_false', _prop01TrueFalse),
          ('real_life', _prop01RealLife),
          ('count_prop', _prop01CountProp),
          ('count_prop', _prop01CountProp),
          ('count_true', _prop01CountTrue),
          ('count_true', _prop01CountTrue),
        ]),
        2 => _pickTyped([
          ('line', _prop02Line),
          ('set_expr', _prop02SetExpr),
          ('solve_truth', _prop02SolveTruth),
          ('truth_roster', _prop02TruthRoster),
          ('truth_roster', _prop02TruthRoster),
          ('combine', _prop02Combine),
          ('combine', _prop02Combine),
        ]),
        3 => _pickTyped([
          ('all_some', _prop03AllSome),
          ('counterex', _prop03Counterex),
          ('example', _prop03Example),
          ('bound_k', _prop03BoundK),
          ('bound_k', _prop03BoundK),
          ('counterex_count', _prop03CounterexCount),
        ]),
        4 => _pickTyped([
          ('negate', _prop04Negate),
          ('all_some_neg', _prop04AllSomeNeg),
          ('double_neg', _prop04DoubleNeg),
          ('neg_compound', _prop04NegCompound),
          ('neg_compound', _prop04NegCompound),
          ('neg_bound', _prop04NegBound),
        ]),
        5 => _pickTyped([
          ('forms', _prop05Forms),
          ('equivalent', _prop05Equivalent),
          ('truth_link', _prop05TruthLink),
          ('num_forms', _prop05NumForms),
          ('implied', _prop05Implied),
          ('implied', _prop05RangeViaContra),
          ('implied', _prop05RangeViaContra),
          ('forms', _prop05ConverseAbsRange),
        ]),
        6 => _pickTyped([
          ('suff_nec', _prop06SuffNec),
          ('bicond', _prop06Bicond),
          ('arrow', _prop06Arrow),
          ('param', _prop06Param),
          ('param', _prop06Param),
          ('range', _prop06Range),
          ('range', _prop06Range),
          ('set_truth', _prop06SetTruth),
          ('chain_rel', _prop06ChainRel),
        ]),
        7 => _pickTyped([
          ('contrapose', _prop07Contrapose),
          ('contradiction', _prop07Contradiction),
          ('strategy', _prop07Strategy),
          ('blank_contra', _prop07BlankContra),
          ('blank_sum', _prop07BlankSum),
          ('blank_sum', _prop07BlankSum),
          ('blank_irr', _prop07BlankIrr),
        ]),
        8 => _pickTyped([
          ('abs_ineq', _prop08AbsIneq),
          ('numeric', _prop08Numeric),
          ('expand', _prop08Expand),
          ('pick', _prop08Pick),
          ('amgm_min', _prop08AmGmMin),
          ('amgm_min', _prop08AmGmMin),
          ('amgm_eq', _prop08AmGmEq),
          ('sum_prod', _prop08SumProd),
          ('cauchy_max', _prop08CauchyMax),
          ('cauchy_max', _prop08CauchyMax),
          ('cauchy_min', _prop08CauchyMin),
          ('prod_recip', _prop08ProdRecip),
          ('shifted', _prop08Shifted),
        ]),
        9 => _pickTyped([
          ('range_a', _prop05RangeViaContra),
          ('range_a', _prop05ConverseAbsRange),
          ('truth_suff', _prop06Range),
          ('truth_suff', _prop06SuffNec),
          ('proof_mix', _prop07Contrapose),
          ('abs_app', _prop08AmGmMin),
          ('all_param', _prop03Counterex),
          ('truth_suff', _prop02Combine),
        ]),
        // 통합 모의: 유형 선택 없이 전체만
        10 => _pick([
          _prop01Classify,
          _prop02Line,
          _prop03AllSome,
          _prop04Negate,
          _prop05Forms,
          _prop05RangeViaContra,
          _prop06SuffNec,
          _prop07Strategy,
          _prop08AbsIneq,
          _prop08AmGmMin,
        ]),
        _ => null,
      };
    }
    return null;
  }

  MathProblem _pick(List<MathProblem Function()> makers) =>
      makers[_random.nextInt(makers.length)]();

  String _sup(int n) {
    const d = '⁰¹²³⁴⁵⁶⁷⁸⁹';
    return [for (final c in '$n'.split('')) d[int.parse(c)]].join();
  }

  String _num(int v) => v < 0 ? '−${-v}' : '$v';

  /// 정답(맨 앞) + 오답 후보를 중복 없이 4개로 만든다.
  List<String> _intOptions(int correct, List<int> wrongs) {
    final out = <int>[correct];
    for (final w in wrongs) {
      if (!out.contains(w)) out.add(w);
      if (out.length == 4) break;
    }
    var pad = 1;
    while (out.length < 4) {
      final c = correct + pad;
      if (!out.contains(c)) out.add(c);
      pad = pad > 0 ? -pad : -pad + 1;
    }
    return [for (final v in out) _num(v)];
  }

  // ── 조사 자동 보정 ─────────────────────────────────────
  /// 마지막 글자의 받침: 0 없음, 1 있음, 2 ㄹ받침, -1 알 수 없음.
  static int _batchim(String s) {
    for (var i = s.length - 1; i >= 0; i--) {
      final ch = s[i];
      final u = ch.codeUnitAt(0);
      if (u >= 0xAC00 && u <= 0xD7A3) {
        final j = (u - 0xAC00) % 28;
        return j == 0 ? 0 : (j == 8 ? 2 : 1);
      }
      if (ch == 'ᶜ') return 0;
      if (ch == '²' || ch == '³') return 1;
      if (ch.compareTo('0') >= 0 && ch.compareTo('9') <= 0) {
        if ('178'.contains(ch)) return 2;
        return '03 6'.contains(ch) ? 1 : 0;
      }
      if ((ch.compareTo('a') >= 0 && ch.compareTo('z') <= 0) ||
          (ch.compareTo('A') >= 0 && ch.compareTo('Z') <= 0)) {
        if ('lLrR'.contains(ch)) return 2;
        return 'mMnN'.contains(ch) ? 1 : 0;
      }
      if (')}]”’"\'.,?!'.contains(ch)) continue;
      return -1;
    }
    return -1;
  }

  static final RegExp _josaPair = RegExp(
    r'([^\s])\s*(은\(는\)|는\(은\)|이\(가\)|가\(이\)|을\(를\)|를\(을\)|와\(과\)|과\(와\))',
  );
  static final RegExp _josaRe = RegExp(
    r'([0-9A-Za-z가-힣²³ᶜ\)\}\]”’"])( ?)(으로|로|이라서|라서|이야|야|는|은|를|을|와|과|가|이)(?![가-힣])',
  );

  static bool _isHangul(String c) {
    final u = c.codeUnitAt(0);
    return u >= 0xAC00 && u <= 0xD7A3;
  }

  /// 숫자·문자 뒤에 잘못 붙은 조사(10 가, 6 를, 36야, 회원 은(는) …)를 받침에 맞게 고친다.
  String _josa(String text) {
    var s = text.replaceAllMapped(_josaPair, (m) {
      final b = _batchim(text.substring(0, m.start + 1));
      final pair = m.group(2)!;
      if (b < 0) return m.group(0)!;
      final first = pair[0];
      final topic = '은는'.contains(first);
      final obj = '을를'.contains(first);
      final sub = '가이'.contains(first);
      final out = topic
          ? (b == 0 ? '는' : '은')
          : obj
          ? (b == 0 ? '를' : '을')
          : sub
          ? (b == 0 ? '가' : '이')
          : (b == 0 ? '와' : '과');
      return '${m.group(1)}$out';
    });
    s = s.replaceAllMapped(_josaRe, (m) {
      final prev = m.group(1)!;
      final sp = m.group(2)!;
      final p = m.group(3)!;
      final hangul = _isHangul(prev);
      if (hangul && sp.isEmpty) return m.group(0)!;
      if (hangul && !'는은를을와과'.contains(p)) return m.group(0)!;
      if (!hangul && sp.isNotEmpty && !'는은를을와과가'.contains(p)) {
        return m.group(0)!;
      }
      final b = _batchim(s.substring(0, m.start + 1));
      if (b < 0) return m.group(0)!;
      final String out;
      switch (p) {
        case '는':
        case '은':
          out = b == 0 ? '는' : '은';
        case '를':
        case '을':
          out = b == 0 ? '를' : '을';
        case '와':
        case '과':
          out = b == 0 ? '와' : '과';
        case '가':
        case '이':
          out = b == 0 ? '가' : '이';
        case '야':
        case '이야':
          out = b == 0 ? '야' : '이야';
        case '라서':
        case '이라서':
          out = b == 0 ? '라서' : '이라서';
        default:
          out = (b == 0 || b == 2) ? '로' : '으로';
      }
      return '$prev$out';
    });
    return s;
  }

  MathProblem _polish(MathProblem p) => MathProblem(
    question: _josa(p.question),
    answer: p.answer,
    explanation: _josa(p.explanation),
    hint: p.hint == null ? null : _josa(p.hint!),
    intermediateSteps: p.intermediateSteps,
    symbols: p.symbols,
    horizontalLayout: p.horizontalLayout,
    answerPrefix: p.answerPrefix,
    functionExtras: p.functionExtras,
    geometryExtras: p.geometryExtras,
    animalCounter: p.animalCounter,
    fractionShading: p.fractionShading,
    isOxQuiz: p.isOxQuiz,
    blackboardPages: p.blackboardPages,
    multipleChoiceGridLayout: p.multipleChoiceGridLayout,
    practiceTypeId: p.practiceTypeId,
  );

  /// 보기 번호 셔플은 같은 문항으로 본다 (랩 사이클 방지).
  String _stemOf(String question) {
    final i = question.indexOf('\n1.');
    if (i >= 0) return question.substring(0, i);
    final j = question.indexOf('\n(답:');
    if (j >= 0) return question.substring(0, j);
    return question;
  }

  String _dual(String left, String right) => DualPaneText.encode(left, right);

  /// 문제 해설을 말하듯이 둔다. 습니다체로 고치지 않는다.
  String _story(String left, String right) =>
      DualPaneText.encode(left, right, polish: false);

  MathProblem _mc({
    required String stem,
    required List<String> options,
    required int correctIndex,
    required String explanation,
    String? hint,
    GeometryDiagramExtras? geometryExtras,
    bool shuffleOptions = true,
  }) {
    assert(options.length == 4);
    final order = shuffleOptions ? ([0, 1, 2, 3]..shuffle(_random)) : [0, 1, 2, 3];
    final shuffled = [for (final i in order) options[i]];
    final newCorrect = order.indexOf(correctIndex);
    final buf = StringBuffer(stem.trimRight())..writeln();
    for (var i = 0; i < shuffled.length; i++) {
      buf.writeln('${i + 1}. ${shuffled[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '${newCorrect + 1}',
      explanation: explanation,
      hint: hint,
      horizontalLayout: true,
      geometryExtras: geometryExtras,
    );
  }

  String _setLit(Iterable<Object> els) =>
      '{${els.map((e) => e is int ? _num(e) : e).join(', ')}}';

  Set<String> _asSet(Iterable<Object> els) => els.map((e) => '$e').toSet();

  bool _isSubsetOf(Iterable<Object> a, Iterable<Object> b) =>
      _asSet(b).containsAll(_asSet(a));

  ({List<int> onlyA, List<int> both, List<int> onlyB, List<int> outside})
  _regions({bool withOutside = false}) {
    final onlyN = 1 + _random.nextInt(2);
    final bothN = 1 + _random.nextInt(2);
    final onlyBN = 1 + _random.nextInt(2);
    final outN = withOutside ? 1 + _random.nextInt(2) : 0;
    final pool = _distinctInts(onlyN + bothN + onlyBN + outN, lo: 1, hi: 14);
    var i = 0;
    List<int> take(int n) {
      final s = pool.sublist(i, i + n)..sort();
      i += n;
      return s;
    }

    return (
      onlyA: take(onlyN),
      both: take(bothN),
      onlyB: take(onlyBN),
      outside: take(outN),
    );
  }

  List<int> _unionOf(List<List<int>> parts) =>
      [for (final p in parts) ...p]..sort();

  List<int> _outsiders(Iterable<int> used, int count) {
    final ban = used.toSet();
    final out = <int>[];
    for (var n = 1; n <= 40 && out.length < count; n++) {
      if (!ban.contains(n)) out.add(n);
    }
    return out;
  }

  MathProblem _setChoice({
    required String stem,
    required List<int> correct,
    required List<List<int>> wrongs,
    required String explanation,
    String? hint,
  }) {
    final options = <String>[_setLit(correct)];
    final seen = <String>{options.first};
    for (final w in wrongs) {
      final lit = _setLit(w);
      if (seen.add(lit)) options.add(lit);
      if (options.length == 4) break;
    }
    var pad = 30;
    while (options.length < 4) {
      final lit = _setLit([pad]);
      pad++;
      if (seen.add(lit)) options.add(lit);
    }
    return _mc(
      stem: stem,
      options: options,
      correctIndex: 0,
      explanation: explanation,
      hint: hint,
    );
  }

  MathProblem _memberChoice({
    required String stem,
    required int yes,
    required List<int> noes,
    required String explanation,
    String? hint,
  }) {
    final options = <String>['$yes'];
    final seen = <int>{yes};
    for (final n in noes) {
      if (seen.add(n)) options.add('$n');
      if (options.length == 4) break;
    }
    var pad = 30;
    while (options.length < 4) {
      if (seen.add(pad)) options.add('$pad');
      pad++;
    }
    return _mc(
      stem: stem,
      options: options,
      correctIndex: 0,
      explanation: explanation,
      hint: hint,
    );
  }

  GeometryDiagramExtras _venn(
    String mode,
    String caption, {
    String left = 'A',
    String right = 'B',
  }) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.vennDiagram,
    labels: [mode, caption, left, right],
  );

  List<int> _distinctInts(int n, {int lo = 1, int hi = 12}) {
    final pool = [for (var i = lo; i <= hi; i++) i]..shuffle(_random);
    return pool.take(n).toList();
  }

  List<String> _distinctLetters(int n) {
    const letters = ['a', 'b', 'c', 'd', 'e', 'x', 'y', 'p', 'q'];
    final pool = [...letters]..shuffle(_random);
    return pool.take(n).toList();
  }

  _WellDefinedExample _pickYes() =>
      _wellDefinedYes[_random.nextInt(_wellDefinedYes.length)];

  _WellDefinedExample _pickNo() =>
      _wellDefinedNo[_random.nextInt(_wellDefinedNo.length)];

  // ══════════════════════════════════════════════════════════
  // 집합 01 · 집합이란? (특정 · 원소 기호)
  // ══════════════════════════════════════════════════════════

  MathProblem _set01WhichIsSet() {
    final yes = _pickYes();
    final nos = <_WellDefinedExample>[];
    while (nos.length < 3) {
      final n = _pickNo();
      if (nos.every((e) => e.text != n.text)) nos.add(n);
    }
    return _mc(
      stem: '다음 중 집합인 것은?',
      options: [yes.text, nos[0].text, nos[1].text, nos[2].text],
      correctIndex: 0,
      explanation:
          '해설: 집합이 되려면 대상이 구체적으로 특정되어야 해. '
          '${yes.why}\n'
          '해석: ${yes.text} 은(는) 집합이야.',
      hint: '사람마다 다르게 고르면 집합이 아니야.',
    );
  }

  MathProblem _set01WhichIsNotSet() {
    final no = _pickNo();
    final yeses = <_WellDefinedExample>[];
    while (yeses.length < 3) {
      final y = _pickYes();
      if (yeses.every((e) => e.text != y.text)) yeses.add(y);
    }
    return _mc(
      stem: '다음 중 집합이 아닌 것은?',
      options: [no.text, yeses[0].text, yeses[1].text, yeses[2].text],
      correctIndex: 0,
      explanation:
          '해설: ${no.why}\n'
          '해석: ${no.text} 은(는) 집합이 아니야.',
      hint: '기준이 애매한 말을 골라.',
    );
  }

  MathProblem _set01WellDefinedOx() {
    final item = _random.nextBool() ? _pickYes() : _pickNo();
    final isSet = item.isSet;
    return MathProblem(
      question: '다음은 집합이다. (O/X)\n${item.text}',
      answer: isSet ? 'O' : 'X',
      explanation:
          '해설: ${item.why}\n'
          '해석: ${item.text} 은(는) 집합${isSet ? '이야' : '이 아니야'}.',
      hint: '구체적으로 특정되는가?',
      isOxQuiz: true,
      horizontalLayout: true,
    );
  }

  MathProblem _set01MembershipMc() {
    final a = 1 + _random.nextInt(4);
    final b = a + 3 + _random.nextInt(3);
    final els = [for (var i = a; i <= b; i++) i];
    final inSet = _random.nextBool();
    final x = inSet
        ? els[_random.nextInt(els.length)]
        : b + 1 + _random.nextInt(3);
    final belongs = els.contains(x);
    return _mc(
      stem: 'A = ${_setLit(els)} 일 때 옳은 것은?',
      options: ['$x ∈ A', '$x ∉ A', 'A ∈ $x', '$x ⊂ A'],
      correctIndex: belongs ? 0 : 1,
      explanation:
          '해설: A = ${_setLit(els)}. '
          '$x 가 목록에 ${belongs ? '있으므로 $x ∈ A' : '없으므로 $x ∉ A'}. '
          '집합이 원소 안에 들어가는 기호(A ∈ $x)나 포함(⊂)과 섞지 않아.\n'
          '해석: $x 는 A의 원소${belongs ? '이야' : '가 아니야'}.',
    );
  }

  MathProblem _set01MembershipWrongSymbol() {
    final els = [2, 4, 6];
    return _mc(
      stem: 'A = ${_setLit(els)} 일 때 옳지 않은 것은?',
      options: ['2 ∈ A', '5 ∉ A', 'A ∈ 2', '4 ∈ A'],
      correctIndex: 2,
      explanation:
          '해설: 원소 ∈ 집합이야. A ∈ 2 는 집합이 2의 원소라는 뜻이라 틀려.\n'
          '해석: 2와 4는 A의 원소이고, 5는 원소가 아니야.',
    );
  }

  MathProblem _set01MembershipRealLife() {
    final names = ['민수', '지우', '서연', '하준', '예린', '도윤'];
    final n = 3 + _random.nextInt(3);
    final shuffled = [...names]..shuffle(_random);
    final pick = shuffled.take(n).toList();
    final askMember = _random.nextBool();
    final ask = askMember
        ? pick[_random.nextInt(pick.length)]
        : shuffled.firstWhere((name) => !pick.contains(name));
    final correct = askMember ? '$ask ∈ C' : '$ask ∉ C';
    return _mc(
      stem:
          '학급 동아리 집합 C = ${_setLit(pick)} 이다.\n'
          '“$ask 는 동아리 회원${askMember ? '이다' : '이 아니다'}”를 기호로 바르게 쓴 것은?',
      options: [
        correct,
        askMember ? '$ask ∉ C' : '$ask ∈ C',
        'C ∈ $ask',
        'C ⊂ $ask',
      ],
      correctIndex: 0,
      explanation:
          '해설: 사람(원소) ∈ 모임(집합). '
          '$ask 는 C의 목록에 ${askMember ? '있으므로 ∈' : '없으므로 ∉'}.\n'
          '해석: $correct',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 02
  // ══════════════════════════════════════════════════════════

  MathProblem _set02RosterToCond() {
    final hi = 3 + _random.nextInt(4);
    final els = [for (var i = 1; i <= hi; i++) i];
    return _mc(
      stem: '집합 A = ${_setLit(els)} 를 조건제시법으로 바르게 나타낸 것은?',
      options: [
        '{x | x는 1 이상 $hi 이하인 정수}',
        '{x | x는 $hi 이하의 소수}',
        '{x | x² ≤ ${hi * hi}, x는 정수}',
        '{x | x는 짝수}',
      ],
      correctIndex: 0,
      explanation:
          '해설: 막대 뒤 조건에 맞는 x가 곧 원소야. '
          '1 이상 $hi 이하 정수 = ${_setLit(els)}. '
          '제곱 조건은 음수까지 들어가 더 크고, 짝수·소수는 목록과 달라.\n'
          '해석: A = {x | x는 1 이상 $hi 이하인 정수}',
    );
  }

  MathProblem _set02CondToRoster() {
    final lim = 8 + _random.nextInt(5);
    final els = [for (var k = 1; 2 * k < lim; k++) 2 * k];
    final withEnd = [...els, lim.isEven ? lim : lim + 1];
    final odds = [for (var k = 1; 2 * k - 1 < lim; k++) 2 * k - 1];
    return _mc(
      stem:
          'B = {x | x는 $lim 미만의 양의 짝수} 를\n'
          '원소나열법으로 바르게 나타낸 것은?',
      options: [
        _setLit(els),
        _setLit(withEnd),
        _setLit(odds),
        '{x | x는 $lim 미만의 양의 짝수}',
      ],
      correctIndex: 0,
      explanation:
          '해설: | 오른쪽은 “$lim 미만의 양의 짝수”이야. '
          '끝값 $lim 은 미만이라 들어가지 않아. '
          '나열하면 ${_setLit(els)}.\n'
          '해석: B = ${_setLit(els)}',
    );
  }

  MathProblem _set02WrongForm() {
    final m = 3 + _random.nextInt(5); // 3..7
    final last = 2 * m;
    final els = [for (var k = 1; k <= m; k++) 2 * k];
    final tooHi = last + 2;
    return _mc(
      stem: '집합 ${_setLit(els)} 과 같지 않은 것은?',
      options: [
        '{x | x는 $tooHi 이하 양의 짝수}',
        '{x | x는 $tooHi 미만 양의 짝수}',
        '{x | x=2k, k=1,…,$m}',
        '{x | x는 2 이상 $last 이하 짝수}',
      ],
      correctIndex: 0,
      explanation:
          '해설: $tooHi 이하이면 $tooHi 가 들어가 ${_setLit([...els, tooHi])} 가 돼. '
          '나머지는 모두 ${_setLit(els)}이야.\n'
          '해석: {x | x는 $tooHi 이하 양의 짝수} ≠ ${_setLit(els)}',
    );
  }

  MathProblem _set02OddsRoster() {
    final hi = 5 + _random.nextInt(6);
    final odds = [for (var k = 1; 2 * k - 1 <= hi; k++) 2 * k - 1];
    final evens = [for (var k = 1; 2 * k <= hi; k++) 2 * k];
    return _mc(
      stem: 'C = {x | x는 $hi 이하 양의 홀수} 를 원소나열법으로 나타낸 것은?',
      options: [
        _setLit(odds),
        _setLit(evens),
        _setLit([...odds, hi.isOdd ? hi + 2 : hi + 1]),
        '{x | x는 $hi 이하 양의 홀수}',
      ],
      correctIndex: 0,
      explanation:
          '해설: $hi 이하 양의 홀수는 ${_setLit(odds)}이야.\n'
          '해석: C = ${_setLit(odds)}',
    );
  }

  MathProblem _set02BuiltSum() {
    final a0 = 1 + _random.nextInt(4);
    final a = [a0, a0 + 1];
    final bLo = a0 + 2 + _random.nextInt(3);
    final b = [bLo, bLo + 1];
    final sums = <int>{};
    for (final x in a) {
      for (final y in b) {
        sums.add(x + y);
      }
    }
    final sumList = (sums.toList()..sort());
    final pairs = [
      for (final x in a)
        for (final y in b) '($x, $y)',
    ];
    return _mc(
      stem:
          'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때\n'
          r'{x+y | x는 A의 원소, y는 B의 원소} 와 같은 것은?',
      options: [
        _setLit(sumList),
        '{${pairs.join(', ')}}',
        _setLit([...a, ...b]),
        '{x+y}',
      ],
      correctIndex: 0,
      explanation:
          '해설: 원소는 x도 y도 아니고, 만들어지는 값 x+y 이야. '
          '${[for (final x in a)
            for (final y in b) '$x+$y=${x + y}'].join(', ')} '
          '→ ${_setLit(sumList)}. '
          '순서쌍 {(x,y)} 이나 A와 B를 합친 목록이 아니야.\n'
          '해석: {x+y | x∈A, y∈B} = ${_setLit(sumList)}',
    );
  }

  MathProblem _set02BuiltMap() {
    final useSquare = _random.nextBool();
    final start = 1 + _random.nextInt(4);
    final a = [start, start + 1, start + 2];
    final mapped = [for (final x in a) useSquare ? x * x : 2 * x];
    final expr = useSquare ? 'x²' : '2x';
    final steps = [
      for (final x in a) useSquare ? '$x²=${x * x}' : '2·$x=${2 * x}',
    ];
    return _mc(
      stem:
          'A = ${_setLit(a)} 일 때\n'
          '{$expr | x는 A의 원소} 와 같은 것은?',
      options: [
        _setLit(mapped),
        _setLit(a),
        '{$expr}',
        '{${[for (final x in a) '($x)'].join(', ')}}',
      ],
      correctIndex: 0,
      explanation:
          '해설: 막대 앞의 $expr 가 원소야. '
          '${steps.join(', ')} → ${_setLit(mapped)}. '
          'A 자체나 식 $expr 가 원소가 아니야.\n'
          '해석: {$expr | x∈A} = ${_setLit(mapped)}',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 03
  // ══════════════════════════════════════════════════════════

  MathProblem _set03SubsetMc() {
    final nA = 2 + _random.nextInt(2);
    final extra = 1 + _random.nextInt(2);
    final useLetters = _random.nextBool();
    final pool = useLetters
        ? _distinctLetters(nA + extra).cast<Object>()
        : _distinctInts(nA + extra, hi: 15).cast<Object>();
    final a = pool.take(nA).toList();
    final extraEls = pool.skip(nA).take(extra).toList();
    final b = [...a, ...extraEls]..shuffle(_random);
    return _mc(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 옳은 것은?',
      options: ['A = B', 'B ⊂ A', 'A ⊂ B', 'A ⊄ B'],
      correctIndex: 2,
      explanation:
          'A의 원소 ${_setLit(a)} 가 모두 B에 있으므로 A ⊂ B.\n'
          'B에는 A에 없는 원소가 있어 A ≠ B, B ⊂ A 는 거짓.',
      hint: 'A의 것이 전부 B에 있으면 A ⊂ B.',
    );
  }

  MathProblem _set03ProperCount() {
    final k = 2 + _random.nextInt(3); // 2~4
    final total = 1 << k;
    final proper = total - 1;
    final els = _random.nextBool()
        ? _distinctLetters(k)
        : _distinctInts(k).map((e) => '$e').toList();
    return MathProblem(
      question:
          '집합 ${_setLit(els)} 의 진부분집합의 개수는?\n'
          '(공집합 포함, 자기 자신 제외)',
      answer: '$proper',
      explanation:
          'n(A)=$k 이므로 부분집합 전체 2${_sup(k)} = $total.\n'
          '진부분집합은 자기 자신을 빼서 $total − 1 = $proper.',
      horizontalLayout: true,
      hint: '진부분 = 2ⁿ − 1 (자신 제외, ∅ 포함).',
    );
  }

  MathProblem _set03Equal() {
    final kind = _random.nextInt(4);
    late List<Object> a;
    late List<Object> b;
    late bool equal;
    late String why;
    switch (kind) {
      case 0:
        a = _distinctInts(2 + _random.nextInt(2)).cast<Object>();
        b = [...a]..shuffle(_random);
        if (_setLit(a) == _setLit(b)) {
          b = b.reversed.toList();
        }
        equal = true;
        why = '순서가 달라도 원소가 같으면 같은 집합이야.';
      case 1:
        final core = _distinctInts(2);
        a = [core[0], core[0], core[1]];
        b = [core[1], core[0]];
        equal = true;
        why = '같은 원소를 두 번 써도 한 번으로 봐. 중복은 무시해.';
      case 2:
        a = _distinctLetters(2).cast<Object>();
        b = [a[1], a[0]];
        equal = true;
        why = '문자 집합도 순서가 달라도 원소가 같으면 상등이야.';
      default:
        final core = _distinctInts(2);
        a = core.cast<Object>();
        b = [...core, core[0] + 8];
        equal = false;
        why = 'B에만 있는 원소가 있으므로 A ≠ B 이야.';
    }
    final aSubB = _isSubsetOf(a, b);
    final bSubA = _isSubsetOf(b, a);
    final disjoint = _asSet(a).intersection(_asSet(b)).isEmpty;
    final int correct;
    if (equal) {
      correct = 1;
    } else if (disjoint) {
      correct = 2;
    } else if (aSubB && !bSubA) {
      correct = 0;
    } else if (bSubA && !aSubB) {
      correct = 3;
    } else {
      correct = 1;
    }
    return _mc(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A와 B의 관계는?',
      options: ['A ⊂ B 이고 A ≠ B', 'A = B', 'A ∩ B = ∅', 'B ⊂ A 이고 A ≠ B'],
      correctIndex: correct,
      explanation:
          '$why\nA = ${_setLit(_asSet(a))}, B = ${_setLit(_asSet(b))}.',
      hint: '원소가 같고 순서·중복만 다르면 A = B.',
    );
  }

  MathProblem _set03SubsetCount() {
    final k = 1 + _random.nextInt(5); // 1~5
    final ans = 1 << k;
    final listed = _random.nextBool();
    final stem = listed
        ? '집합 ${_setLit(_distinctInts(k))} 의 부분집합의 개수는?'
        : '원소가 $k개인 유한집합의 부분집합의 개수는?';
    return MathProblem(
      question: stem,
      answer: '$ans',
      explanation:
          '각 원소를 넣을지 말지 2가지이므로 2${_sup(k)} = $ans.\n'
          '공집합과 자기 자신도 포함해.',
      horizontalLayout: true,
      hint: '원소 n개 → 부분집합 2ⁿ개.',
    );
  }

  MathProblem _set03EmptySubset() {
    final els = _random.nextBool()
        ? _distinctInts(2 + _random.nextInt(3))
        : _distinctLetters(2 + _random.nextInt(2));
    final yes = _random.nextBool();
    return MathProblem(
      question:
          'A = ${_setLit(els)} 일 때 ∅ ⊂ A 는 ${yes ? '참이다' : '거짓이다'}.\n'
          '이 문장이 옳으면 O, 틀리면 X.',
      answer: yes ? 'O' : 'X',
      explanation:
          '공집합의 원소 중 A에 없는 것을 대라고 하면 대할 원소가 없어.\n'
          '따라서 ∅ ⊂ A 는 항상 참이야.',
      isOxQuiz: true,
      horizontalLayout: true,
      hint: '∅ 는 모든 집합의 부분집합이야.',
    );
  }

  MathProblem _set03SelfSubset() {
    final els = _distinctInts(2 + _random.nextInt(3));
    return _mc(
      stem: 'A = ${_setLit(els)} 일 때 항상 참인 것은?',
      options: ['A ⊂ A', 'A ⊄ A', 'A는 A의 진부분집합이다', 'A = ∅'],
      correctIndex: 0,
      explanation:
          'A의 모든 원소는 A에 있으므로 A ⊂ A 는 항상 참이야.\n'
          '진부분집합은 A ≠ A 가 필요하므로 거짓이야.',
      hint: '부분집합은 자기 자신을 포함해. 진부분은 제외해.',
    );
  }

  MathProblem _set03ElementVsSubset() {
    final els = _distinctInts(3);
    final x = els[_random.nextInt(els.length)];
    return _mc(
      stem: 'A = ${_setLit(els)} 일 때 옳은 것은?',
      options: ['$x ⊂ A', '{$x} ∈ A', '{$x} ⊂ A', 'A ⊂ $x'],
      correctIndex: 2,
      explanation:
          '$x 는 원소이므로 $x ∈ A.\n'
          '집합 {$x} 가 A 안에 들어가므로 {$x} ⊂ A.\n'
          '$x ⊂ A, {$x} ∈ A, A ⊂ $x 는 기호가 뒤바뀐 것이야.',
      hint: '숫자는 ∈, 중괄호 친 집합은 ⊂.',
    );
  }

  MathProblem _set03WhichIsSubset() {
    final a = _distinctInts(4);
    final good = [a[0], a[2]]..shuffle(_random);
    final outsider = _distinctInts(6, hi: 15).firstWhere((e) => !a.contains(e));
    final tooBig = [...a, outsider];
    return _mc(
      stem: 'A = ${_setLit(a)} 의 부분집합인 것은?',
      options: [
        _setLit([a[0], outsider]),
        _setLit(good),
        _setLit(tooBig),
        '$outsider',
      ],
      correctIndex: 1,
      explanation:
          '${_setLit(good)} 의 원소가 모두 A에 있어.\n'
          '다른 보기는 A에 없는 원소가 있거나, 집합이 아니라 원소야.',
      hint: '후보의 원소가 모두 A에 있어야 해.',
    );
  }

  MathProblem _set03CountContaining() {
    final k = 3 + _random.nextInt(3); // 3~5
    final els = _distinctInts(k);
    final x = els[_random.nextInt(els.length)];
    final ans = 1 << (k - 1);
    return MathProblem(
      question: 'A = ${_setLit(els)} 의 부분집합 중 $x 를 포함하는 것의 개수는?',
      answer: '$ans',
      explanation:
          '$x 는 반드시 넣어. 남은 ${k - 1}개는 넣거나 빼거나 2가지.\n'
          '2${_sup(k - 1)} = $ans.',
      horizontalLayout: true,
      hint: '한 원소를 고정하면 나머지 n−1개만 선택 → 2ⁿ⁻¹.',
    );
  }

  MathProblem _set03ListAll() {
    final els = _random.nextBool()
        ? _distinctInts(2)
        : _distinctLetters(2).cast<Object>();
    final x = els[0];
    final y = els[1];
    final full = '∅, {$x}, {$y}, ${_setLit(els)}';
    final missEmpty = '{$x}, {$y}, ${_setLit(els)}';
    final extra = '∅, {$x}, {$y}, ${_setLit(els)}, {$x, $y, $x}';
    final asList = '($x, $y), ($y, $x)';
    return _mc(
      stem: 'A = ${_setLit(els)} 의 부분집합을 빠짐없이 나열한 것은?',
      options: [full, missEmpty, extra, asList],
      correctIndex: 0,
      explanation:
          'n(A)=2 이므로 2²=4개야.\n'
          '∅, {$x}, {$y}, ${_setLit(els)}.\n'
          '순서쌍이나 중복 표기는 부분집합 목록이 아니야.',
      hint: '2원소 집합의 부분집합은 넷이야. ∅ 와 자기 자신을 빼지 마.',
    );
  }

  MathProblem _set03ProperOrNot() {
    final kind = _random.nextInt(3);
    late List<Object> a;
    late List<Object> b;
    late bool proper;
    late String why;
    switch (kind) {
      case 0:
        a = _distinctInts(2).cast<Object>();
        b = [...a, ..._distinctInts(4).where((e) => !a.contains(e)).take(1)];
        proper = true;
        why = 'A ⊂ B 이고 A ≠ B 이므로 진부분집합이야.';
      case 1:
        a = _distinctInts(3).cast<Object>();
        b = [...a]..shuffle(_random);
        proper = false;
        why = '원소가 같아 A = B 이야. 진부분집합이 아니야.';
      default:
        a = _distinctLetters(3).cast<Object>();
        b = _distinctLetters(2).cast<Object>();
        proper = false;
        why = 'A의 원소가 B에 다 들어가지 않아 A ⊂ B 가 아니야.';
    }
    return _mc(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A는 B의 진부분집합인가?',
      options: ['그렇다', '아니다', 'A = ∅ 일 때만 그렇다', '원소 개수가 같으면 그렇다'],
      correctIndex: proper ? 0 : 1,
      explanation: why,
      hint: '진부분 = 포함이면서 서로 다름.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 04
  // ══════════════════════════════════════════════════════════

  MathProblem _set04UnionCount() {
    final inter = 1 + _random.nextInt(3);
    final onlyA = 1 + _random.nextInt(4);
    final onlyB = 1 + _random.nextInt(4);
    final a = onlyA + inter;
    final b = onlyB + inter;
    final union = onlyA + onlyB + inter;
    return MathProblem(
      question: 'n(A)=$a, n(B)=$b, n(A∩B)=$inter 일 때 n(A∪B)는?',
      answer: '$union',
      explanation:
          'n(A)와 n(B)를 더하면 둘 다(A∩B)를 두 번 세.\n'
          '한 번만 세려면 겹친 개수를 빼.\n'
          'n(A∪B)=n(A)+n(B)−n(A∩B)\n'
          '=$a+$b−$inter=$union\n'
          '검산: A에만 ${a - inter} + 둘 다 $inter + B에만 ${b - inter} = $union.',
      horizontalLayout: true,
    );
  }

  MathProblem _set04OnlyA() {
    final inter = 1 + _random.nextInt(3);
    final onlyA = 2 + _random.nextInt(4);
    final a = onlyA + inter;
    return MathProblem(
      question:
          'n(A)=$a, n(A∩B)=$inter 일 때\n'
          'A에만 속하는 원소의 개수 n(A−B)는?',
      answer: '$onlyA',
      explanation:
          'n(A)=$a 는 A 원 전체야. 둘 다(가운데 $inter명)가 들어 있어.\n'
          'A에만은 가운데를 뺀 초승달이므로\n'
          'n(A−B)=n(A)−n(A∩B)=$a−$inter=$onlyA.',
      horizontalLayout: true,
    );
  }

  MathProblem _set04Survey() {
    final both = 2 + _random.nextInt(4);
    final onlyMath = 3 + _random.nextInt(5);
    final onlyEng = 2 + _random.nextInt(5);
    final math = onlyMath + both;
    final eng = onlyEng + both;
    final neither = 1 + _random.nextInt(4);
    final total = onlyMath + onlyEng + both + neither;
    final type = _random.nextInt(3);
    if (type == 0) {
      return MathProblem(
        question:
            '학생 $total명 중 수학 동아리 $math명, 영어 동아리 $eng명,\n'
            '둘 다 $both명일 때, 적어도 한 동아리에 속한 학생 수는?',
        answer: '${onlyMath + onlyEng + both}',
        explanation:
            '적어도 하나 = n(M∪E)=n(M)+n(E)−n(M∩E)\n'
            '=$math+$eng−$both=${math + eng - both}',
        horizontalLayout: true,
      );
    }
    if (type == 1) {
      return MathProblem(
        question:
            '수학 $math명, 영어 $eng명, 둘 다 $both명일 때\n'
            '수학만 하는 학생 수는?',
        answer: '$onlyMath',
        explanation:
            '수학 $math명에는 “둘 다 $both명”이 들어 있어.\n'
            '수학만 = n(수학)−n(둘 다)=$math−$both=$onlyMath.',
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question:
          '전체 $total명, 수학 $math명, 영어 $eng명, 둘 다 $both명일 때\n'
          '어느 동아리에도 안 속한 학생 수는?',
      answer: '$neither',
      explanation:
          '적어도 하나 = ${math + eng - both}\n'
          '안 속함 = $total − ${math + eng - both} = $neither',
      horizontalLayout: true,
    );
  }

  MathProblem _set04RosterUnion() {
    final r = _regions();
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    final union = _unionOf([r.onlyA, r.both, r.onlyB]);
    return _setChoice(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A∪B 는?',
      correct: union,
      wrongs: [
        r.both,
        _unionOf([r.onlyA, r.onlyB]),
        _random.nextBool() ? a : b,
      ],
      explanation:
          'A 또는 B, 적어도 한쪽에 있는 원소야.\n'
          '겹친 원소는 한 번만 적어.\n'
          'A∪B = ${_setLit(union)}.',
      hint: '양쪽을 모으고 중복은 한 번.',
    );
  }

  MathProblem _set04RosterInter() {
    final r = _regions();
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    return _setChoice(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A∩B 는?',
      correct: r.both,
      wrongs: [
        _unionOf([r.onlyA, r.both, r.onlyB]),
        _unionOf([r.onlyA, r.onlyB]),
        _random.nextBool() ? a : b,
      ],
      explanation:
          '둘 다에 있는 원소야.\n'
          'A∩B = ${_setLit(r.both)}.',
      hint: '가운데, 공통 원소.',
    );
  }

  MathProblem _set04Member() {
    final r = _regions();
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    final union = _unionOf([r.onlyA, r.both, r.onlyB]);
    if (_random.nextBool()) {
      final yes = r.both[_random.nextInt(r.both.length)];
      return _memberChoice(
        stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A∩B 의 원소인 것은?',
        yes: yes,
        noes: [...r.onlyA, ...r.onlyB, ..._outsiders(union, 1)],
        explanation:
            '$yes 는 둘 다에 있어.\n'
            'A∩B = ${_setLit(r.both)}.',
        hint: '공통 원소만 교집합.',
      );
    }
    final yes = union[_random.nextInt(union.length)];
    return _memberChoice(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A∪B 의 원소인 것은?',
      yes: yes,
      noes: _outsiders(union, 3),
      explanation:
          '$yes 는 A 또는 B에 있어.\n'
          'A∪B = ${_setLit(union)}.',
      hint: '적어도 한쪽.',
    );
  }

  MathProblem _set04Law() {
    final r = _regions();
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    return _mc(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 합집합과 포함 관계로 옳은 것은?',
      options: ['A ⊂ A ∪ B', 'A ∪ B ⊂ A', 'A ∩ B = A ∪ B', 'A − B = B'],
      correctIndex: 0,
      explanation:
          'A의 원소는 모두 “A 또는 B”에 들어가.\n'
          '그래서 A ⊂ A ∪ B 이야.\n'
          'B에만 있는 원소 ${_setLit(r.onlyB)}은 A에 없어서 A ∪ B는 A보다 커. 그래서 A ∪ B ⊂ A는 거짓이야.',
      hint: '합은 각 집합을 품어.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 05
  // ══════════════════════════════════════════════════════════

  MathProblem _set05Complement() {
    final u = 12 + _random.nextInt(8);
    final a = 3 + _random.nextInt(6);
    return MathProblem(
      question: 'n(U)=$u, n(A)=$a 일 때 n(Aᶜ)는?',
      answer: '${u - a}',
      explanation: 'n(Aᶜ)=n(U)−n(A)=$u−$a=${u - a}',
      horizontalLayout: true,
    );
  }

  MathProblem _set05Difference() {
    final r = _regions();
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    final union = _unionOf([r.onlyA, r.both, r.onlyB]);
    if (_random.nextBool()) {
      return _setChoice(
        stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A−B 는?',
        correct: r.onlyA,
        wrongs: [r.onlyB, r.both, union],
        explanation:
            'A에만. A에는 있고 B에는 없는 원소야.\n'
            'A−B = ${_setLit(r.onlyA)}.',
        hint: '겹친 가운데는 빠져.',
      );
    }
    return _setChoice(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 B−A 는?',
      correct: r.onlyB,
      wrongs: [r.onlyA, r.both, a],
      explanation:
          'B에만. B에는 있고 A에는 없는 원소야.\n'
          'B−A = ${_setLit(r.onlyB)}.',
      hint: '방향이 반대인 초승달.',
    );
  }

  MathProblem _set05RosterComp() {
    final r = _regions(withOutside: true);
    final a = _unionOf([r.onlyA, r.both]);
    final universe = _unionOf([r.onlyA, r.both, r.onlyB, r.outside]);
    final comp = _unionOf([r.onlyB, r.outside]);
    return _setChoice(
      stem: 'U = ${_setLit(universe)}, A = ${_setLit(a)} 일 때 Aᶜ 는?',
      correct: comp,
      wrongs: [a, r.onlyB, r.outside],
      explanation:
          'U 안에서 A에 없는 원소야.\n'
          'Aᶜ = ${_setLit(comp)}.',
      hint: '전체에서 A를 빼.',
    );
  }

  MathProblem _set05Member() {
    final r = _regions(withOutside: true);
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    final universe = _unionOf([r.onlyA, r.both, r.onlyB, r.outside]);
    if (_random.nextBool()) {
      final yes = r.onlyA[_random.nextInt(r.onlyA.length)];
      return _memberChoice(
        stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 A−B 의 원소인 것은?',
        yes: yes,
        noes: [...r.both, ...r.onlyB, ...r.outside],
        explanation:
            '$yes 는 A에만 있어.\n'
            'A−B = ${_setLit(r.onlyA)}.',
        hint: '교집합에 있는 수는 차집합이 아니야.',
      );
    }
    final comp = _unionOf([r.onlyB, r.outside]);
    final yes = comp[_random.nextInt(comp.length)];
    return _memberChoice(
      stem: 'U = ${_setLit(universe)}, A = ${_setLit(a)} 일 때 Aᶜ 의 원소인 것은?',
      yes: yes,
      noes: [...a, ..._outsiders(universe, 1)],
      explanation:
          '$yes 는 U 안에서 A 밖이야.\n'
          'Aᶜ = ${_setLit(comp)}.',
      hint: 'A의 원소는 여집합의 원소가 아니야.',
    );
  }

  MathProblem _set05Law() {
    final r = _regions();
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    return _mc(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 차로 옳은 것은?',
      options: ['A − B ⊂ A', 'A − B ⊂ B', 'A ⊂ A − B', 'A − B = B − A'],
      correctIndex: 0,
      explanation:
          'A−B 는 A에서 고른 원소이므로 A − B ⊂ A 이야.\n'
          'A−B = ${_setLit(r.onlyA)}, B−A = ${_setLit(r.onlyB)}.',
      hint: '차집합은 빼기 전 집합 안에 있어.',
    );
  }

  MathProblem _set05AtLeast() {
    final u = 20 + _random.nextInt(11);
    final neither = 1 + _random.nextInt(4);
    final union = u - neither;
    return MathProblem(
      question:
          '전체 n(U)=$u 이고, A에도 B에도 속하지 않는 원소가 $neither개일 때\n'
          'n(A∪B)는?',
      answer: '$union',
      explanation:
          'A∪B 의 여집합 = A에도 B에도 없음 = Aᶜ∩Bᶜ\n'
          'n(A∪B)=$u−$neither=$union',
      horizontalLayout: true,
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 06
  // ══════════════════════════════════════════════════════════

  MathProblem _set06DeMorgan() {
    final names = [
      ('A', 'B'),
      ('C', 'D'),
      ('P', 'Q'),
      ('X', 'Y'),
    ][_random.nextInt(4)];
    final a = names.$1;
    final b = names.$2;
    final union = _random.nextBool();
    if (union) {
      return _mc(
        stem: '드모르간 법칙으로 ($a∪$b)ᶜ 와 같은 것은?',
        options: ['$aᶜ ∪ $bᶜ', '$aᶜ ∩ $bᶜ', '$a ∩ $b', '($a∩$b)ᶜ'],
        correctIndex: 1,
        explanation:
            '합집합의 바깥 = 둘 다의 바깥.\n'
            '($a∪$b)ᶜ = $aᶜ ∩ $bᶜ',
        hint: '합집합의 여집합은 여집합의 교집합, 교집합의 여집합은 여집합의 합집합.',
      );
    }
    return _mc(
      stem: '드모르간 법칙으로 ($a∩$b)ᶜ 와 같은 것은?',
      options: ['$aᶜ ∩ $bᶜ', '$aᶜ ∪ $bᶜ', '$a ∪ $b', '$a − $b'],
      correctIndex: 1,
      explanation:
          '교집합의 바깥 = 적어도 한쪽의 바깥.\n'
          '($a∩$b)ᶜ = $aᶜ ∪ $bᶜ',
      hint: '합집합의 여집합은 여집합의 교집합, 교집합의 여집합은 여집합의 합집합.',
    );
  }

  MathProblem _set06Simplify() {
    final names = [
      ('A', 'B'),
      ('C', 'D'),
      ('P', 'Q'),
      ('X', 'Y'),
    ][_random.nextInt(4)];
    final a = names.$1;
    final b = names.$2;
    switch (_random.nextInt(3)) {
      case 0:
        return _mc(
          stem: '($aᶜ ∪ $b)ᶜ 와 같은 것은?',
          options: ['$a − $b', '$a ∪ $b', '$aᶜ ∪ $bᶜ', '$b − $a'],
          correctIndex: 0,
          explanation:
              '($aᶜ ∪ $b)ᶜ = ($aᶜ)ᶜ ∩ $bᶜ = $a ∩ $bᶜ.\n'
              '그건 $a 에만 있는 원소, 곧 $a − $b.',
          hint: '여집합을 괄호 안으로 넣으면 합집합은 교집합이 돼.',
        );
      case 1:
        return _mc(
          stem: '$a ∩ $bᶜ 와 같은 것은?',
          options: ['$a − $b', '$a ∪ $b', '$b − $a', '$aᶜ ∩ $b'],
          correctIndex: 0,
          explanation:
              '$a ∩ $bᶜ 는 $a 에 있으면서 $b 의 바깥이야.\n'
              '곧 $a − $b.',
          hint: '차집합은 교집합과 여집합으로 써.',
        );
      default:
        return _mc(
          stem: '($a ∪ $bᶜ)ᶜ 와 같은 것은?',
          options: ['$b − $a', '$a − $b', '$a ∪ $b', '$aᶜ ∩ $bᶜ'],
          correctIndex: 0,
          explanation:
              '($a ∪ $bᶜ)ᶜ = $aᶜ ∩ ($bᶜ)ᶜ = $aᶜ ∩ $b.\n'
              '그건 $b 에만 있는 원소, 곧 $b − $a.',
          hint: '여집합을 괄호 안으로 넣으면 합집합은 교집합이 돼.',
        );
    }
  }

  MathProblem _set06VennRead() {
    final names = [
      ('A', 'B'),
      ('C', 'D'),
      ('P', 'Q'),
      ('X', 'Y'),
    ][_random.nextInt(4)];
    final a = names.$1;
    final b = names.$2;
    final kind = _random.nextInt(4);
    late String stem;
    late List<String> opts;
    late int correct;
    late String left;
    late String right;
    late String mode;
    late String caption;
    switch (kind) {
      case 0:
        stem = '벤에서 $a 와 $b 가 겹친 가운데만 칠하면?';
        opts = ['$a ∪ $b', '$a ∩ $b', '$a − $b', '$aᶜ'];
        correct = 1;
        left = '겹친 부분';
        right = '둘 다에 속하는 영역 = 교집합 $a∩$b.';
        mode = 'intersection';
        caption = '겹친 가운데';
      case 1:
        stem = '벤에서 $a 원 전체(겹친 부분 포함)를 칠하면?';
        opts = ['$a ∩ $b', a, '$a − $b', b];
        correct = 1;
        left = '$a 원 전체';
        right = '겹친 부분도 $a 에 속해. 집합 $a 이야.';
        mode = 'disk_a';
        caption = '$a 원 전체';
      case 2:
        stem = '벤에서 $a 에만 있고 $b 에는 없는 초승달만 칠하면?';
        opts = ['$a ∩ $b', '$a ∪ $b', '$a − $b', '$b − $a'];
        correct = 2;
        left = '$a에만';
        right = '$a − $b (차집합).';
        mode = 'difference';
        caption = '$a 에만';
      default:
        stem = '벤에서 $a 또는 $b 에 속하는 모든 색칠은?';
        opts = ['$a ∩ $b', '$a − $b', '$a ∪ $b', '$aᶜ'];
        correct = 2;
        left = '합집합';
        right = '적어도 한쪽에 속하면 $a∪$b.';
        mode = 'union';
        caption = '적어도 한쪽';
    }
    return _mc(
      stem: stem,
      options: opts,
      correctIndex: correct,
      explanation: _dual(left, right),
      hint: '가운데=둘 다, 초승달=한쪽에만.',
      geometryExtras: _venn(mode, caption, left: a, right: b),
    );
  }

  MathProblem _set06ComplementCount() {
    final u = 20 + _random.nextInt(11); // 20..30
    final a = 6 + _random.nextInt(8);
    final b = 6 + _random.nextInt(8);
    final inter = 1 + _random.nextInt(4);
    final union = a + b - inter;
    if (union >= u) {
      return _set06DeMorgan();
    }
    final outside = u - union;
    final askUnion = _random.nextBool();
    if (askUnion) {
      return MathProblem(
        question:
            'n(U)=$u, n(A)=$a, n(B)=$b, n(A∩B)=$inter 일 때\n'
            'n((A∪B)ᶜ) 의 값은?',
        answer: '$outside',
        explanation: _dual(
          'n(A∪B)=$union\n바깥 $outside',
          'n(A∪B)=n(A)+n(B)−n(A∩B)=$a+$b−$inter=$union.\n'
              '여집합의 개수는 n(U)−n(A∪B)=$u−$union=$outside.\n'
              '드모르간 법칙: (A∪B)ᶜ = Aᶜ∩Bᶜ.',
        ),
        horizontalLayout: true,
        hint: '여집합의 개수 = 전체 − 합집합.',
      );
    }
    return MathProblem(
      question: 'n(U)=$u, n(A∪B)=$union 일 때 n(Aᶜ∩Bᶜ) 의 값은?',
      answer: '$outside',
      explanation: _dual(
        '(A∪B)ᶜ = Aᶜ∩Bᶜ',
        'n(Aᶜ∩Bᶜ)=n(U)−n(A∪B)=$u−$union=$outside.',
      ),
      horizontalLayout: true,
      hint: '드모르간 법칙: 합집합의 여집합 = 여집합의 교집합.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 07
  // ══════════════════════════════════════════════════════════

  MathProblem _set07DiffCount() {
    final a = 6 + _random.nextInt(5);
    final b = 5 + _random.nextInt(5);
    final inter = 1 + _random.nextInt(3);
    final union = a + b - inter;
    final onlyA = a - inter;
    return MathProblem(
      question: 'n(A)=$a, n(B)=$b, n(A∪B)=$union 일 때 n(A−B)는?',
      answer: '$onlyA',
      explanation:
          '먼저 둘 다 n(A∩B)=n(A)+n(B)−n(A∪B)=$a+$b−$union=$inter.\n'
          'A에만은 A 전체에서 둘 다를 뺀 조각이야.\n'
          'n(A−B)=$a−$inter=$onlyA.',
      horizontalLayout: true,
    );
  }

  MathProblem _set07FindInter() {
    final a = 5 + _random.nextInt(5);
    final b = 4 + _random.nextInt(5);
    final inter = 1 + _random.nextInt(3);
    final union = a + b - inter;
    return MathProblem(
      question: 'n(A)=$a, n(B)=$b, n(A∪B)=$union 일 때 n(A∩B)는?',
      answer: '$inter',
      explanation:
          'n(A∩B)=n(A)+n(B)−n(A∪B)\n'
          '=$a+$b−$union=$inter',
      horizontalLayout: true,
    );
  }

  MathProblem _set07ThreeRegions() {
    final onlyA = 2 + _random.nextInt(4);
    final onlyB = 2 + _random.nextInt(4);
    final inter = 1 + _random.nextInt(3);
    return MathProblem(
      question:
          '벤에서 A만 $onlyA명, B만 $onlyB명, 둘 다 $inter명일 때\n'
          'n(A∪B)는?',
      answer: '${onlyA + onlyB + inter}',
      explanation:
          '합집합은 A에만 + 둘 다 + B에만 이야.\n'
          '$onlyA + $inter + $onlyB = ${onlyA + onlyB + inter}.',
      horizontalLayout: true,
    );
  }

  MathProblem _set07Region() {
    final r = _regions(withOutside: true);
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    const labels = ['A에만', '둘 다', 'B에만', '어느 쪽도 아님'];
    final pools = [r.onlyA, r.both, r.onlyB, r.outside];
    final k = _random.nextInt(4);
    final el = pools[k][_random.nextInt(pools[k].length)];
    final why = switch (k) {
      0 => '$el 은 A에는 있고 B에는 없어. A에만, 곧 A−B.',
      1 => '$el 은 A와 B 둘 다에 있어. 교집합 A∩B.',
      2 => '$el 은 B에는 있고 A에는 없어. B에만, 곧 B−A.',
      _ => '$el 은 A에도 B에도 없어.',
    };
    return _mc(
      stem: 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때 $el 은 어디에 속하는가?',
      options: labels,
      correctIndex: k,
      explanation: why,
      hint: 'A에만, 둘 다, B에만, 바깥.',
    );
  }

  MathProblem _set07Law() {
    final r = _regions();
    final a = _unionOf([r.onlyA, r.both]);
    final b = _unionOf([r.onlyB, r.both]);
    final sets = 'A = ${_setLit(a)}, B = ${_setLit(b)}';
    if (_random.nextBool()) {
      return _mc(
        stem: '$sets 일 때 포함으로 옳은 것은?',
        options: ['A ∩ B ⊂ A', 'A ⊂ B', 'A ∪ B = A ∩ B', 'A − B = B − A'],
        correctIndex: 0,
        explanation:
            '둘 다(A∩B)의 원소는 A의 원소야.\n'
            'A ∩ B ⊂ A.\n'
            'A∩B = ${_setLit(r.both)}.',
        hint: '교집합은 각 집합의 부분집합.',
      );
    }
    return _mc(
      stem: '$sets 일 때 연산으로 옳은 것은?',
      options: ['A ⊂ A ∪ B', 'A ∪ B ⊂ A', 'B ⊂ A ∩ B', 'A − B = A ∪ B'],
      correctIndex: 0,
      explanation:
          'A의 원소는 합집합에 모두 있어.\n'
          'A ⊂ A ∪ B.\n'
          'B에만 ${_setLit(r.onlyB)} 때문에 합이 A보다 커.',
      hint: '각 집합은 합집합에 들어가.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 08
  // ══════════════════════════════════════════════════════════

  MathProblem _set08DisjointName() {
    return _mc(
      stem: 'A∩B = ∅ 일 때 A와 B를 무엇이라 하는가?',
      options: ['서로소', '상등', '진부분집합', '전체집합'],
      correctIndex: 0,
      explanation: '교집합이 공집합이면 서로소야.',
      hint: '공통 원소가 없어.',
    );
  }

  MathProblem _set08DisjointCount() {
    final a = 3 + _random.nextInt(5);
    final b = 3 + _random.nextInt(5);
    return MathProblem(
      question: '서로소인 A, B에 대해 n(A)=$a, n(B)=$b 일 때 n(A∪B)는?',
      answer: '${a + b}',
      explanation: '서로소 → n(A∪B)=n(A)+n(B)=$a+$b=${a + b}',
      horizontalLayout: true,
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 01
  // ══════════════════════════════════════════════════════════

  MathProblem _prop01Classify() {
    final n = 2 + _random.nextInt(8);
    final evenTalk = n.isEven
        ? '$n은 2로 나누어떨어지니까 짝수야. 참인지 거짓인지 하나로 정해졌으니 참인 명제야.'
        : '$n은 2로 나누면 나머지가 있어서 짝수가 아니야. 거짓으로 정해졌으니 거짓인 명제야.';
    final opts = <(String, int, String)>[
      ('“$n 은 짝수이다.”', n.isEven ? 0 : 1, evenTalk),
      (
        '“x+$n=${n + 2}”',
        2,
        'x=2를 넣으면 2+$n=${n + 2}라서 참이야. '
            'x=0을 넣으면 $n=${n + 2}가 아니라서 거짓이야. '
            '참도 되고 거짓도 되는 게 아니라, 참인지 거짓인지 구분할 수 없어서 명제가 아니야.',
      ),
      (
        '“$n+$n=${2 * n + 1}”',
        1,
        '$n+$n은 ${2 * n}인데 오른쪽은 ${2 * n + 1}이야. '
            '계산하면 거짓으로 딱 떨어지니까 거짓인 명제야. '
            '거짓이라고 해서 명제가 아닌 건 아니지.',
      ),
      ('“$n² ≥ 0 이다.”', 0, '$n의 제곱은 ${n * n}이라 0보다 작아질 수 없어. 참으로 정해졌으니 명제야.'),
      (
        '“수가 크다.”',
        2,
        '크다의 기준이 문장에 없어. 10을 크다 해도 100 앞에서는 작아. '
            '참인지 거짓인지 구분할 수 없으니까 명제가 아니야.',
      ),
    ];
    final o = opts[_random.nextInt(opts.length)];
    return _mc(
      stem: '다음 문장에 대한 설명으로 알맞은 것은?\n${o.$1}',
      options: ['참인 명제', '거짓인 명제', '명제가 아니다', '참·거짓을 알 수 없는 명제'],
      correctIndex: o.$2,
      explanation: _story('명제인지', o.$3),
      hint: '참인지 거짓인지 하나로 정해지면 명제야.',
    );
  }

  MathProblem _prop01TrueFalse() {
    final bank = <(String, bool, String)>[
      ('√9 = 3 이다.', true, '√9는 3이지. 참이니까 명제야.'),
      ('√4 = 3 이다.', true, '√4는 2야. 3이 아니니까 거짓이야. 거짓으로 정해졌으니 명제야.'),
      (
        'x > 2 이다.',
        false,
        'x=3을 넣으면 참이고, x=0을 넣으면 0>2가 아니라 거짓이야. '
            '구분할 수 없으니까 명제가 아니야.',
      ),
      ('n은 정수이다.', false, 'n=2면 참이고, n=1/2이면 정수가 아니라 거짓이야. 명제가 아니야.'),
      ('2+3=5 이다.', true, '2+3은 5지. 참이니까 명제야.'),
      ('8은 홀수이다.', true, '8은 2로 나누어떨어지니까 홀수가 아니야. 거짓으로 정해졌으니 명제야.'),
      ('키가 크다.', false, '크다의 기준이 없어서 참인지 거짓인지 구분할 수 없어. 명제가 아니야.'),
    ];
    final t = bank[_random.nextInt(bank.length)];
    return MathProblem(
      question: '“${t.$1}” 이 문장은 명제인가? (O/X)',
      answer: t.$2 ? 'O' : 'X',
      explanation: _story('명제인지', t.$3),
      hint: 'O는 명제, X는 명제가 아니야.',
      isOxQuiz: true,
      horizontalLayout: true,
    );
  }

  MathProblem _prop01RealLife() {
    final primes = [5, 7, 11, 13, 17];
    final p = primes[_random.nextInt(primes.length)];
    return _mc(
      stem: '다음 중 수학에서 명제로 쓰기 가장 알맞은 것은?',
      options: ['기분이 좋다', '$p 은 소수이다', 'x+${_random.nextInt(4) + 1}=5', '공부해라'],
      correctIndex: 1,
      explanation: _story(
        '명제로 쓸 문장',
        '$p가 소수인지는 나눠 보면 참이거나 거짓이거나 하나로 정해져. 그래서 명제로 쓸 수 있어. '
            '기분이 좋다는 기준이 사람마다 다르고, 공부해라는 명령이라 참인지 거짓인지가 없어. '
            'x가 들어 있는 식은 수를 넣어야 갈리니까 아직 조건이야.',
      ),
      hint: '참인지 거짓인지 하나로 정해지는 문장을 골라.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 02
  // ══════════════════════════════════════════════════════════

  MathProblem _prop02Line() {
    final k = _random.nextInt(5);
    final strict = _random.nextBool();
    final right = _random.nextBool();
    final ineq = right
        ? (strict ? 'x>$k' : 'x≥$k')
        : (strict ? 'x<$k' : 'x≤$k');
    final correct = right
        ? (strict ? 'x=$k 미포함 오른쪽' : 'x=$k 포함 오른쪽')
        : (strict ? 'x=$k 미포함 왼쪽' : 'x=$k 포함 왼쪽');
    final edge = strict
        ? '$k를 넣으면 등호가 없어서 $k는 빠져. 빈 원이야.'
        : '$k를 넣으면 등호가 있어서 $k도 들어가. 속을 채운 점이야.';
    final side = right ? '$k보다 큰 수는 오른쪽이야.' : '$k보다 작은 수는 왼쪽이야.';
    return _mc(
      stem: '조건 p: $ineq 의 진리집합을 수직선으로 나타낼 때 옳은 것은?',
      options: ['x=$k 포함 오른쪽', 'x=$k 미포함 오른쪽', 'x=$k 포함 왼쪽', 'x=$k 미포함 왼쪽'],
      correctIndex: [
        'x=$k 포함 오른쪽',
        'x=$k 미포함 오른쪽',
        'x=$k 포함 왼쪽',
        'x=$k 미포함 왼쪽',
      ].indexOf(correct),
      explanation: _story('수직선', '$ineq 를 보자. $edge $side'),
      hint: '크다·작다만 있으면 끝점을 빼고, 등호가 있으면 끝점을 넣어.',
    );
  }

  MathProblem _prop02SetExpr() {
    final k = 1 + _random.nextInt(4);
    return _mc(
      stem: '조건 p: x≥$k 의 진리집합으로 알맞은 것은?',
      options: ['{x | x≥$k}', '{x | x>$k}', '{$k}', '{x | x≤$k}'],
      correctIndex: 0,
      explanation: _story(
        '진리집합',
        'x=$k를 넣으면 $k≥$k라서 참이야. '
            'x=${k - 1}을 넣으면 ${k - 1}≥$k가 아니라 거짓이야. '
            '참이 되는 x는 $k 이상이니까 진리집합은 {x | x≥$k}야. '
            '{x | x>$k}는 $k가 빠지고, {$k}는 $k만 있고, {x | x≤$k}는 작은 쪽이라 달라.',
      ),
      hint: '등호가 있으면 끝점도 들어가.',
    );
  }

  MathProblem _prop02SolveTruth() {
    final r1 = 1 + _random.nextInt(4);
    final r2 = r1 + 1 + _random.nextInt(3);
    final sum = r1 + r2;
    final prod = r1 * r2;
    return _mc(
      stem: '조건 q: x²−${sum}x+$prod=0 (x 실수) 의 진리집합은?',
      options: ['{$r1}', '{$r2}', '{$r1, $r2}', '{$sum, $prod}'],
      correctIndex: 2,
      explanation: _story(
        '진리집합',
        'x=$r1을 넣으면 ($r1−$r1)($r1−$r2)=0이라 참이야. '
            'x=$r2를 넣어도 0이야. '
            '다른 수를 넣으면 0이 아니니까, 참이 되는 수는 $r1이랑 $r2뿐이야. '
            '진리집합은 {$r1, $r2}야.',
      ),
      hint: '식을 0으로 만드는 수가 진리집합의 원소야.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 03
  // ══════════════════════════════════════════════════════════

  MathProblem _prop03AllSome() {
    final k = 2 + _random.nextInt(5);
    final sq = k * k;
    final nextSq = (k + 1) * (k + 1);
    final bank = <(String, String, String)>[
      (
        '모든 실수 x에 대하여 x² ≥ 0 이다.',
        'O',
        '3의 제곱은 9, (−2)의 제곱은 4, 0의 제곱은 0이야. 음수가 안 나오니까 깨지는 수가 없어. 참이야.',
      ),
      ('모든 실수 x에 대하여 x > 0 이다.', 'X', '0을 넣으면 0>0이 아니야. 한 번만 깨져도 모두는 거짓이야.'),
      (
        '어떤 정수 n에 대하여 n² = 2 이다.',
        'X',
        '1의 제곱은 1, 2의 제곱은 4야. 제곱이 2가 되는 정수가 없어. 예가 하나도 없으면 어떤은 거짓이야.',
      ),
      (
        '어떤 정수 n에 대하여 n² = $sq 이다.',
        'O',
        'n=$k를 넣으면 제곱이 $sq야. 예가 하나 있으니까 참이야. n=−$k도 되지.',
      ),
      (
        '모든 자연수 n에 대하여 n+1 > n 이다.',
        'O',
        'n=1이면 2>1이고, n=5이면 6>5야. 언제나 1이 더 크니까 깨지는 자연수가 없어. 참이야.',
      ),
      (
        '어떤 실수 x에 대하여 x² + 1 = 0 이다.',
        'X',
        '제곱은 0 이상이라 1을 더하면 적어도 1이야. 0이 되는 실수가 없어. 거짓이야.',
      ),
      (
        '모든 정수 n에 대하여 n² > n 이다.',
        'X',
        'n=0을 넣으면 0>0이 아니야. n=1도 1>1이 아니야. 깨지는 수가 있으니 거짓이야.',
      ),
      (
        '어떤 정수 n에 대하여 n³ = −8 이다.',
        'O',
        'n=−2를 넣으면 (−2)의 세제곱은 −8이야. 예가 있으니까 참이야.',
      ),
      (
        '모든 자연수 n에 대하여 2n > n 이다.',
        'O',
        'n=1이면 2>1이고, n=4이면 8>4야. 자연수는 두 배가 더 크니까 참이야.',
      ),
      (
        '모든 정수 n에 대하여 n+$k > n 이다.',
        'O',
        'n=0이면 $k>0이라 참이야. 항상 $k만큼 더 크니까 깨지는 정수가 없어.',
      ),
      (
        '어떤 자연수 n에 대하여 n² = ${sq + 1} 이다.',
        'X',
        '$k의 제곱은 $sq이고, 그다음 자연수 ${k + 1}의 제곱은 $nextSq야. '
            '${sq + 1}은 그 사이라 자연수의 제곱이 아니야. 예가 없으니까 거짓이야.',
      ),
      (
        '어떤 정수 n에 대하여 |n| = $k 이다.',
        'O',
        'n=$k를 넣으면 절댓값이 $k야. 예가 있으니까 참이야. n=−$k도 되지.',
      ),
    ];
    final t = bank[_random.nextInt(bank.length)];
    return MathProblem(
      question: '“${t.$1}” → (O/X)',
      answer: t.$2,
      explanation: _story('모두·어떤', t.$3),
      hint: 'O는 참, X는 거짓이야.',
      isOxQuiz: true,
      horizontalLayout: true,
    );
  }

  MathProblem _prop03Counterex() {
    final kind = _random.nextInt(3);
    if (kind == 0) {
      return _mc(
        stem: '“모든 정수 n에 대하여 n² > n 이다.” 가 거짓임을 보이려면 반례로 알맞은 것은?',
        options: ['n=3', 'n=0', 'n=5', 'n=10'],
        correctIndex: 1,
        explanation: _story(
          '반례',
          'n=0을 넣으면 0>0이 아니야. 모두는 이 하나로 거짓이 돼. '
              'n=3은 9>3이라 깨지지 않아.',
        ),
        hint: '모두를 깨려면 안 되는 예 하나면 돼.',
      );
    }
    if (kind == 1) {
      return _mc(
        stem: '“모든 실수 x에 대하여 x² > 0 이다.” 가 거짓임을 보이려면 반례로 알맞은 것은?',
        options: ['x=2', 'x=−3', 'x=0', 'x=1/2'],
        correctIndex: 2,
        explanation: _story('반례', 'x=0을 넣으면 0>0이 아니야. x=2는 4>0이라 반례가 아니야.'),
        hint: '등호가 빠졌으면 끝점이 깨지는지 봐.',
      );
    }
    return _mc(
      stem: '“모든 자연수 n에 대하여 n은 짝수이다.” 가 거짓임을 보이려면 반례로 알맞은 것은?',
      options: ['n=2', 'n=4', 'n=3', 'n=10'],
      correctIndex: 2,
      explanation: _story(
        '반례',
        'n=3은 자연수인데 홀수야. 짝수가 아니니까 이 하나로 모두가 거짓이야. '
            'n=2는 짝수라 깨지지 않아.',
      ),
      hint: '안 되는 예 하나를 골라.',
    );
  }

  MathProblem _prop03Example() {
    final a = 1 + _random.nextInt(3);
    return _mc(
      stem: '“어떤 정수 n에 대하여 n²−${a + 1}n+$a=0 이다.” 가 참임을 보이려면 알맞은 예는?',
      options: ['n=${a + 2}', 'n=$a', 'n=${a + 3}', 'n=${a + 4}'],
      correctIndex: 1,
      explanation: _story(
        '예 하나',
        'n=$a를 넣으면 식이 0이 돼. 예가 하나 있으니까 어떤은 참이야. '
            'n=${a + 2}를 넣으면 0이 아니야.',
      ),
      hint: '어떤은 되는 예 하나면 참이야.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 04
  // ══════════════════════════════════════════════════════════

  MathProblem _prop04Negate() {
    final k = 2 + _random.nextInt(8);
    final m = 3 + _random.nextInt(3);
    final bank = <({String stem, List<String> opts, int correct, String left, String right})>[
      (
        stem: 'p: “x > $k 이다” 의 부정 ∼p 로 알맞은 것은?',
        opts: ['x < $k', 'x ≤ $k', 'x ≥ $k', 'x ≠ $k'],
        correct: 1,
        left: '∼(x>$k)\n= x≤$k',
        right:
            'x>$k가 아닌 수는 $k 이하의 수 전체야. 그래서 ∼p는 x≤$k야. '
            'x<$k는 $k가 빠져서 부족하고, x≥$k와 x≠$k는 $k보다 큰 수까지 들어가서 틀려.',
      ),
      (
        stem: 'p: “x ≥ $k 이다” 의 부정 ∼p 로 알맞은 것은?',
        opts: ['x < $k', 'x ≤ $k', 'x > $k', 'x ≠ $k'],
        correct: 0,
        left: '∼(x≥$k)\n= x<$k',
        right:
            'x≥$k가 아닌 수는 $k보다 작은 수야. $k는 x≥$k를 만족하니까 부정에는 들어가지 않아. '
            '그래서 ∼p는 x<$k야. x≤$k는 $k까지 넣어서 틀려.',
      ),
      (
        stem: 'p: “|x| < $k 이다” 의 부정 ∼p 로 알맞은 것은?',
        opts: ['|x| > $k', '|x| ≥ $k', '|x| ≤ $k', '|x| ≠ $k'],
        correct: 1,
        left: '∼(|x|<$k)\n= |x|≥$k',
        right:
            '|x|<$k가 아닌 수는 |x|가 $k 이상인 수야. |x|=$k도 포함해야 해서 ∼p는 |x|≥$k야. '
            '|x|>$k는 $k가 빠져서 부족하고, |x|≤$k와 |x|≠$k는 작은 수까지 들어가서 틀려.',
      ),
      (
        stem: 'p: “정수 x는 $m의 배수이다” 의 부정 ∼p 로 알맞은 것은?',
        opts: [
          '정수 x는 $m의 배수가 아니다',
          '정수 x는 $m의 약수이다',
          '정수 x를 $m으로 나눈 나머지는 1이다',
          '정수 x는 $m보다 작다',
        ],
        correct: 0,
        left: '∼p\n= “$m의 배수가 아니다”',
        right:
            '$m의 배수가 아닌 정수는 $m으로 나눈 나머지가 0이 아닌 수 전체야. '
            '“나머지는 1이다”는 그중 일부만 말한 거라 부정이 아니고, '
            '약수나 크기를 말하는 보기는 배수와 상관이 없어.',
      ),
      (
        stem: 'p: “x > $k 이고 y > $k 이다” 의 부정 ∼p 로 알맞은 것은?',
        opts: [
          'x ≤ $k 또는 y ≤ $k',
          'x ≤ $k 이고 y ≤ $k',
          'x < $k 또는 y < $k',
          'x > $k 또는 y > $k',
        ],
        correct: 0,
        left: '∼(p 이고 q)\n= ∼p 또는 ∼q',
        right:
            '둘 다 $k보다 크다는 말이 깨지려면 한쪽만 $k 이하여도 돼. 그래서 “또는”으로 바꿔서 x≤$k 또는 y≤$k야. '
            '“이고”로 쓰면 둘 다 작아야 해서 너무 좁고, <는 $k가 빠져서 틀려.',
      ),
      (
        stem: 'p: “△ABC는 이등변삼각형이다” 의 부정으로 알맞은 것은?',
        opts: [
          '△ABC는 정삼각형이다',
          '△ABC는 이등변삼각형이 아니다',
          '△ABC는 직각삼각형이다',
          '△ABC는 둔각삼각형이다',
        ],
        correct: 1,
        left: '∼p\n= “이등변이 아니다”',
        right:
            '이등변이 아니라고 해서 직각이 되는 건 아니야. '
            '부정은 “이등변삼각형이 아니다”야.',
      ),
    ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '부정은 “∼가 아니다”로 말해.',
    );
  }

  MathProblem _prop04AllSomeNeg() {
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem: '“모든 학생이 출석했다”의 부정은?',
            opts: [
              '모든 학생이 결석했다',
              '어떤 학생은 출석하지 않았다',
              '어떤 학생은 출석했다',
              '모든 학생이 출석했다',
            ],
            correct: 1,
            left: '∼(모든 p)\n= 어떤 ∼p',
            right:
                '한 명만 빠져도 “모두 출석”은 거짓이 돼. '
                '그래서 부정은 “어떤 학생은 출석하지 않았다”야. 전원 결석은 다른 말이야.',
          ),
          (
            stem: '“어떤 공은 빨간색이다”의 부정은?',
            opts: [
              '어떤 공은 빨간색이 아니다',
              '모든 공은 빨간색이다',
              '모든 공은 빨간색이 아니다',
              '어떤 공은 파란색이다',
            ],
            correct: 2,
            left: '∼(어떤 p)\n= 모든 ∼p',
            right:
                '빨간 공이 하나라도 있다는 말이 거짓이려면, 빨간 공이 하나도 없어야 해. '
                '그래서 “모든 공은 빨간색이 아니다”야.',
          ),
          (
            stem: '“모든 실수 x에 대하여 x² ≥ 0 이다”의 부정은?',
            opts: [
              '모든 실수 x에 대하여 x² < 0 이다',
              '어떤 실수 x에 대하여 x² < 0 이다',
              '어떤 실수 x에 대하여 x² ≥ 0 이다',
              '모든 실수 x에 대하여 x² = 0 이다',
            ],
            correct: 1,
            left: '∼(∀x, p(x))\n= ∃x, ∼p(x)',
            right:
                '0의 제곱은 0, 3의 제곱은 9야. 음수가 되는 예가 없어. '
                '부정의 모양은 “어떤 실수는 제곱이 0보다 작다”야. 그 말은 거짓이고, 원래 말은 참이야.',
          ),
          (
            stem: '“어떤 정수 n에 대하여 n² = 2 이다”의 부정은?',
            opts: [
              '어떤 정수 n에 대하여 n² ≠ 2 이다',
              '모든 정수 n에 대하여 n² = 2 이다',
              '모든 정수 n에 대하여 n² ≠ 2 이다',
              '어떤 정수 n에 대하여 n² = 4 이다',
            ],
            correct: 2,
            left: '∼(∃n, p(n))\n= ∀n, ∼p(n)',
            right:
                '1의 제곱은 1, 2의 제곱은 4야. 제곱이 2인 정수가 없어. '
                '부정은 “모든 정수의 제곱은 2가 아니다”야. 이쪽은 참이지.',
          ),
          (
            stem: '“모든 자연수 n에 대하여 n은 짝수이다”의 부정은?',
            opts: [
              '모든 자연수는 홀수이다',
              '어떤 자연수는 짝수가 아니다',
              '어떤 자연수는 짝수이다',
              '어떤 자연수는 짝수이면서 홀수이다',
            ],
            correct: 1,
            left: '∼(모든 짝수)\n= 어떤 홀수(짝수 아님)',
            right:
                '3을 넣으면 자연수인데 홀수야. 이 하나로 모두가 깨지니까, '
                '부정은 “어떤 자연수는 짝수가 아니다”야. 전원이 홀수일 필요는 없어.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '모두는 어떤으로, 어떤은 모두로 뒤집고 속을 아니야로 말해.',
    );
  }

  MathProblem _prop04DoubleNeg() {
    final k = 2 + _random.nextInt(5);
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem: '명제 p에 대하여 ∼(∼p) 와 같은 것은?',
            opts: ['∼p', 'p', 'p→∼p', '항상 거짓'],
            correct: 1,
            left: '∼(∼p) ⇔ p',
            right: '“짝수가 아닌 것이 아니다”는 다시 짝수야. 두 번 뒤집으면 원래 문장이야.',
          ),
          (
            stem: 'p: “n은 짝수이다” 일 때 ∼(∼p) 와 같은 것은?',
            opts: ['n은 짝수가 아니다', 'n은 짝수이다', 'n은 3의 배수이다', 'n은 양수이다'],
            correct: 1,
            left: '∼(∼p) ⇔ p',
            right:
                '“n은 짝수이다”를 한 번 뒤집으면 “n은 짝수가 아니다”가 되고, '
                '한 번 더 뒤집으면 다시 “n은 짝수이다”야.',
          ),
          (
            stem: '∼(∼(x>$k)) 와 같은 조건은?',
            opts: ['x<$k', 'x>$k', 'x≤$k', 'x≠$k'],
            correct: 1,
            left: '∼(∼(x>$k))\n= x>$k',
            right:
                'x>$k를 한 번 뒤집으면 x≤$k야. 한 번 더 뒤집으면 다시 x>$k야. '
                '${k + 1}을 넣으면 원래도 참이고, 두 번 뒤집은 말도 참이지.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '두 번 뒤집으면 원래 문장이야.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 05
  // ══════════════════════════════════════════════════════════

  _Demo _prop05Demo() {
    switch (_random.nextInt(4)) {
      case 0:
        final k = 2 + _random.nextInt(5);
        return _Demo(
          ifP: 'x=$k이면',
          ifNp: 'x≠$k이면',
          ifQ: 'x²=${k * k}이면',
          ifNq: 'x²≠${k * k}이면',
          p: 'x=$k이다',
          np: 'x≠$k이다',
          q: 'x²=${k * k}이다',
          nq: 'x²≠${k * k}이다',
          why: 'x=−$k이면 x²=${k * k}이지만 x=$k는 아니니까',
        );
      case 1:
        final m = [4, 6, 8][_random.nextInt(3)];
        return _Demo(
          ifP: 'n이 $m의 배수이면',
          ifNp: 'n이 $m의 배수가 아니면',
          ifQ: 'n이 2의 배수이면',
          ifNq: 'n이 2의 배수가 아니면',
          p: 'n은 $m의 배수이다',
          np: 'n은 $m의 배수가 아니다',
          q: 'n은 2의 배수이다',
          nq: 'n은 2의 배수가 아니다',
          why: 'n=2는 2의 배수지만 $m의 배수는 아니니까',
        );
      case 2:
        return const _Demo(
          ifP: '정삼각형이면',
          ifNp: '정삼각형이 아니면',
          ifQ: '이등변삼각형이면',
          ifNq: '이등변삼각형이 아니면',
          p: '정삼각형이다',
          np: '정삼각형이 아니다',
          q: '이등변삼각형이다',
          nq: '이등변삼각형이 아니다',
          why: '두 변만 같은 삼각형은 이등변삼각형이지만 정삼각형은 아니니까',
        );
      default:
        final k = 2 + _random.nextInt(4);
        return _Demo(
          ifP: 'x>${k + 2}이면',
          ifNp: 'x≤${k + 2}이면',
          ifQ: 'x>$k이면',
          ifNq: 'x≤$k이면',
          p: 'x>${k + 2}이다',
          np: 'x≤${k + 2}이다',
          q: 'x>$k이다',
          nq: 'x≤$k이다',
          why: 'x=${k + 1}이면 x>$k이지만 x>${k + 2}는 아니니까',
        );
    }
  }

  MathProblem _prop05Forms() {
    final d = _prop05Demo();
    switch (_random.nextInt(4)) {
      case 0:
        return _mc(
          stem: '명제 p→q 의 대우는?',
          options: ['q→p', '∼p→∼q', '∼q→∼p', '∼p→q'],
          correctIndex: 2,
          explanation: _story(
            '대우\n∼q → ∼p',
            '가정과 결론을 맞바꾸고 둘 다 부정하면 대우야. '
                '예를 들어 “${d.orig}”의 대우는 “${d.contra}”야. '
                '원래가 참이면 대우도 반드시 참이야.',
          ),
          hint: '대우는 자리를 바꾸고 둘 다 부정해.',
        );
      case 1:
        return _mc(
          stem: '명제 p→q 의 역은?',
          options: ['∼q→∼p', 'q→p', '∼p→∼q', 'p→∼q'],
          correctIndex: 1,
          explanation: _story(
            '역\nq → p',
            '가정과 결론의 자리만 바꾸면 역이야. '
                '예를 들어 “${d.orig}”의 역은 “${d.conv}”이고, ${d.why} 이 역은 거짓이야. '
                '원래가 참이라고 역도 참인 건 아니야.',
          ),
          hint: '역은 자리만 바꿔.',
        );
      case 2:
        return _mc(
          stem: '명제 p→q 의 이는?',
          options: ['q→p', '∼q→∼p', '∼p→∼q', 'p→∼q'],
          correctIndex: 2,
          explanation: _story(
            '이\n∼p → ∼q',
            '자리는 그대로 두고 가정과 결론을 각각 부정하면 이야. '
                '예를 들어 “${d.orig}”의 이는 “${d.inv}”야. '
                '이는 역의 대우라서 역과 참·거짓이 늘 같아.',
          ),
          hint: '이는 자리는 두고 둘 다 부정해.',
        );
      default:
        final kind = _random.nextInt(3);
        const names = ['역은', '이는', '대우는'];
        const titles = ['역', '이', '대우'];
        const how = [
          '가정과 결론의 자리만 바꾼 것이 역이야.',
          '가정과 결론을 각각 부정한 것이 이야.',
          '자리를 바꾸고 둘 다 부정한 것이 대우야.',
        ];
        final answers = [d.conv, d.inv, d.contra];
        return _mc(
          stem: '“${d.orig}”의 ${names[kind]}?',
          options: [answers[kind], ...[for (var i = 0; i < 3; i++) if (i != kind) answers[i]], d.mix],
          correctIndex: 0,
          explanation: _story(
            titles[kind],
            '${how[kind]} 정답은 “${answers[kind]}”야. '
                '결론만 부정한 “${d.mix}”는 역도 이도 대우도 아니야.',
          ),
          hint: '역은 자리만, 이는 부정만, 대우는 둘 다.',
        );
    }
  }

  MathProblem _prop05Equivalent() {
    final d = _prop05Demo();
    switch (_random.nextInt(3)) {
      case 0:
        return _mc(
          stem: '명제 p→q 와 항상 참·거짓이 같은 것은?',
          options: ['역 q→p', '이 ∼p→∼q', '대우 ∼q→∼p', 'p→∼q'],
          correctIndex: 2,
          explanation: _story(
            '원 ⇔ 대우',
            '원래와 참·거짓이 항상 같은 건 대우야. '
                '예를 들어 “${d.orig}”가 참이면 대우 “${d.contra}”도 참이야. '
                '역 “${d.conv}”는 ${d.why} 거짓이라 원래와 달라.',
          ),
          hint: '원래와 늘 같이 가는 건 대우야.',
        );
      case 1:
        return _mc(
          stem: '역 q→p 와 항상 참·거짓이 같은 것은?',
          options: ['원 p→q', '이 ∼p→∼q', '대우 ∼q→∼p', 'p→∼q'],
          correctIndex: 1,
          explanation: _story(
            '역 ⇔ 이',
            '역과 이는 서로 대우 관계라서 참·거짓이 같아. '
                '예를 들어 역 “${d.conv}”의 대우가 이 “${d.inv}”야. '
                '원래 “${d.orig}”는 참인데 역은 ${d.why} 거짓이라 원래와는 달라.',
          ),
          hint: '역의 대우가 이야.',
        );
      default:
        return _mc(
          stem: '“${d.orig}”와 참·거짓이 같은 것은?',
          options: [d.contra, d.conv, d.inv, d.mix],
          correctIndex: 0,
          explanation: _story(
            '원 ⇔ 대우',
            '원래와 참·거짓이 같은 건 대우 “${d.contra}”야. '
                '역 “${d.conv}”는 ${d.why} 거짓이야. '
                '이 “${d.inv}”도 역과 같이 거짓이고, 결론만 부정한 “${d.mix}”도 원래와 달라.',
          ),
          hint: '자리를 바꾸고 둘 다 부정한 문장을 찾아.',
        );
    }
  }

  MathProblem _prop05TruthLink() {
    final d = _prop05Demo();
    switch (_random.nextInt(5)) {
      case 0:
        return _mc(
          stem: '명제 p→q 가 참일 때 반드시 참인 것은?',
          options: ['역 q→p', '대우 ∼q→∼p', '이 ∼p→∼q', '∼p→q'],
          correctIndex: 1,
          explanation: _story(
            '참이면 대우',
            '원래가 참이면 반드시 참인 건 대우뿐이야. '
                '예를 들어 “${d.orig}”는 참인데, 역 “${d.conv}”는 ${d.why} 거짓이야. '
                '이도 역과 같이 가서 거짓이지.',
          ),
          hint: '원래가 참이면 대우는 늘 참이야.',
        );
      case 1:
        return _mc(
          stem: '“비가 오면 땅이 젖는다”가 참일 때 반드시 참인 것은?',
          options: [
            '땅이 젖지 않으면 비가 오지 않았다',
            '땅이 젖으면 비가 왔다',
            '비가 오지 않으면 땅이 젖지 않는다',
            '땅이 젖으면 비가 오지 않았다',
          ],
          correctIndex: 0,
          explanation: _story(
            '참이면 대우',
            '땅이 젖는 건 물을 뿌려서일 수도 있어서 역은 틀릴 수 있어. '
                '비가 안 와도 땅이 젖을 수 있으니까 이도 틀릴 수 있어. '
                '반드시 참인 건 대우뿐이야.',
          ),
          hint: '원래가 참이면 대우는 늘 참이야.',
        );
      case 2:
        return _mc(
          stem: '명제 p→q 가 거짓일 때 반드시 거짓인 것은?',
          options: ['역 q→p', '이 ∼p→∼q', '대우 ∼q→∼p', '∼p→q'],
          correctIndex: 2,
          explanation: _story(
            '거짓이면 대우',
            '원래와 대우는 참·거짓이 항상 같아. 그래서 원래가 거짓이면 대우도 거짓이야. '
                '역과 이는 원래와 따로 놀아서 참일 수도 있어.',
          ),
          hint: '원래와 대우는 늘 같이 가.',
        );
      case 3:
        return _mc(
          stem: '“${d.orig}”가 참일 때 반드시 참인 것은?',
          options: [d.contra, d.conv, d.inv, d.mix],
          correctIndex: 0,
          explanation: _story(
            '참이면 대우',
            '원래가 참이면 대우 “${d.contra}”는 반드시 참이야. '
                '역 “${d.conv}”는 ${d.why} 거짓이고, 이 “${d.inv}”도 같은 이유로 거짓이야. '
                '“${d.mix}”는 원래와 반대되는 말이야.',
          ),
          hint: '자리를 바꾸고 둘 다 부정한 문장이 대우야.',
        );
      default:
        return _mc(
          stem: '명제 p→q 가 참이고 그 역이 거짓일 때, 이 ∼p→∼q 는?',
          options: ['반드시 참', '반드시 거짓', '원래 명제와 동치', '알 수 없다'],
          correctIndex: 1,
          explanation: _story(
            '역 ⇔ 이',
            '이는 역의 대우라서 역과 참·거짓이 항상 같아. '
                '예를 들어 역 “${d.conv}”가 거짓이면 이 “${d.inv}”도 거짓이야.',
          ),
          hint: '이는 역의 대우야.',
        );
    }
  }

  // ══════════════════════════════════════════════════════════
  // 명제 06
  // ══════════════════════════════════════════════════════════

  MathProblem _prop06SuffNec() {
    final k = 2 + _random.nextInt(4);
    final kk = k * k;
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem: 'p: x=$k, q: x²=$kk 일 때 p는 q이기 위한 무슨 조건인가?',
            opts: [
              '충분조건이지만 필요조건은 아님',
              '필요조건이지만 충분조건은 아님',
              '필요충분조건',
              '아무 조건도 아님',
            ],
            correct: 0,
            left: 'p→q 참 (충분)\nq→p 거짓',
            right:
                'x=$k만 넣어도 제곱은 $kk야. 이것만으로 되니까 충분조건이야. '
                '−$k를 넣어도 제곱은 $kk라서, $k가 꼭 있어야 하는 건 아니야. 필요조건은 아니지.',
          ),
          (
            stem: 'p: x²=$kk, q: x=$k 일 때 p는 q이기 위한 무슨 조건인가?',
            opts: [
              '충분조건이지만 필요조건은 아님',
              '필요조건이지만 충분조건은 아님',
              '필요충분조건',
              '아무 조건도 아님',
            ],
            correct: 1,
            left: 'p→q 거짓\nq→p 참 (필요)',
            right:
                '제곱이 $kk라고 해서 x=$k는 아니야. −$k도 제곱이 $kk거든. 그래서 충분조건은 아니야. '
                '그런데 x=$k이려면 제곱은 꼭 $kk야. 제곱이 $kk인 것은 x=$k이기 위한 필요조건이야.',
          ),
          (
            stem: 'p: x=$k, q: |x|=$k 일 때 p는 q이기 위한 무슨 조건인가?',
            opts: [
              '충분조건이지만 필요조건은 아님',
              '필요조건이지만 충분조건은 아님',
              '필요충분조건',
              '아무 조건도 아님',
            ],
            correct: 0,
            left: 'p→q 참\nq→p 거짓',
            right:
                'x=$k이면 절댓값은 $k야. 이것만으로 되니까 충분조건이야. '
                '절댓값이 $k인 수는 −$k도 있어서, $k가 꼭 필요한 건 아니야.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '화살표 시작이 충분이고, 끝은 시작을 위한 필요야.',
    );
  }

  MathProblem _prop06Bicond() {
    final k = 2 + _random.nextInt(3);
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem: 'p→q 와 q→p 가 모두 참일 때 p와 q의 관계는?',
            opts: ['충분조건만', '필요조건만', '필요충분조건 (동치)', '아무 조건도 아님'],
            correct: 2,
            left: 'p⇔q\n필요충분',
            right:
                '가면 되고 와도 되면 필요충분이야. x=2이면 2의 두 배는 4고, 두 배가 4이면 x는 2야. 양쪽이 참이지.',
          ),
          (
            stem: 'p: x=$k, q: 2x=${2 * k} 일 때 p와 q의 관계는?',
            opts: ['충분만', '필요만', '필요충분조건', '서로 무관'],
            correct: 2,
            left: 'p→q 참\nq→p 참',
            right:
                'x=$k이면 2x는 ${2 * k}야. 2x가 ${2 * k}이면 x는 $k야. 양쪽이 다 참이라 필요충분이야.',
          ),
          (
            stem: '정삼각형이기 위한 이등변삼각형 조건은?',
            opts: ['필요충분조건', '충분조건이지만 필요는 아님', '필요조건이지만 충분은 아님', '아무 조건도 아님'],
            correct: 2,
            left: '정삼각형 → 이등변 (참)\n이등변 → 정삼각형 (거짓)',
            right:
                '세 변이 같으면 두 변도 같지. 정삼각형이면 이등변이야. '
                '그런데 두 변만 같은 이등변은 나머지 변이 다를 수 있어서 정삼각형이 아니야. '
                '이등변은 정삼각형이 되기 위한 필요조건이지, 이것만으로 되지는 않아.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '양쪽이 다 참이면 필요충분이야.',
    );
  }

  MathProblem _prop06Arrow() {
    final m = _random.nextBool() ? 4 : 6;
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem:
                '“x가 $m의 배수이면 2의 배수이다”에서\n'
                '“2의 배수이다”는 “$m의 배수이다”에 대한?',
            opts: ['충분조건', '필요조건', '필요충분조건', '조건 아님'],
            correct: 1,
            left: 'p→q 참\nq는 p의 필요',
            right:
                '$m은 $m의 배수이고 짝수야. $m의 배수이면 짝수가 되지. '
                '그런데 2는 짝수인데 $m의 배수는 아니야. '
                '짝수는 $m의 배수가 되기 위한 필요조건이야. 이것만으로 되지는 않아.',
          ),
          (
            stem:
                '“x가 $m의 배수이면 2의 배수이다”에서\n'
                '“$m의 배수이다”는 “2의 배수이다”에 대한?',
            opts: ['충분조건', '필요조건', '필요충분조건', '조건 아님'],
            correct: 0,
            left: 'p→q 참\np는 q의 충분',
            right:
                '$m만 넣어도 짝수야. $m의 배수이기만 하면 짝수가 되니까 충분조건이야. '
                '2는 짝수인데 $m의 배수는 아니라서, 필요조건은 아니야.',
          ),
          (
            stem: 'p→q 가 참일 때 “충분”에 해당하는 것은?',
            opts: ['화살표의 끝 q', '화살표의 시작 p', '항상 q→p', '∼p'],
            correct: 1,
            left: '충분 = 시작 p\n필요 = 끝 q',
            right:
                '예를 들어 “x가 $m의 배수이면 2의 배수이다”에서 $m의 배수라는 시작만으로 결론이 나와. 그래서 시작이 충분조건이야. '
                '끝은 그 시작을 위한 필요조건이지.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '화살표를 그리고, 시작이 충분인지 끝이 필요인지 읽어.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 07
  // ══════════════════════════════════════════════════════════

  MathProblem _prop07Contrapose() {
    final k = [4, 6, 8, 10][_random.nextInt(4)];
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem: '“n²이 짝수이면 n은 짝수”를 대우로 증명할 때 보이는 명제는?',
            opts: [
              'n 홀수 → n² 홀수',
              'n 짝수 → n² 짝수',
              'n² 홀수 → n 홀수',
              'n 짝수 → n² 홀수',
            ],
            correct: 0,
            left: '대우\n∼q → ∼p',
            right:
                '“n²이 짝수이면 n은 짝수”를 바로 보이기는 막혀. '
                '대우는 “n이 홀수이면 n²도 홀수”야. n=3이면 3=2×1+1이고 제곱은 9라서 홀수야. '
                '이 대우가 참이면 원래도 참이야.',
          ),
          (
            stem: '“x=0 이면 xy=0” 을 대우로 증명할 때 보이는 명제는?',
            opts: ['xy≠0 → x≠0', 'x≠0 → xy≠0', 'xy=0 → x=0', 'x=0 → xy≠0'],
            correct: 0,
            left: '대우\n∼q → ∼p',
            right:
                'x=0이면 곱은 0이야. 대우는 곱이 0이 아니면 x도 0이 아니라는 거야. '
                'x=0을 넣으면 0×y=0이라, 곱이 0이 아닌 수는 0일 수 없어.',
          ),
          (
            stem: '“정삼각형이면 이등변삼각형이다”의 대우는?',
            opts: [
              '이등변이면 정삼각형이다',
              '이등변이 아니면 정삼각형이 아니다',
              '정삼각형이 아니면 이등변이 아니다',
              '직각이면 이등변이 아니다',
            ],
            correct: 1,
            left: '대우\n∼q → ∼p',
            right:
                '두 변조차 같지 않으면 세 변이 같을 수 없어. '
                '대우는 “이등변이 아니면 정삼각형이 아니다”야.',
          ),
          (
            stem: '“x>0 이면 x³>0” 을 대우로 증명할 때 보이는 명제는?',
            opts: ['x³≤0 → x≤0', 'x≤0 → x³≤0', 'x³>0 → x>0', 'x<0 → x³>0'],
            correct: 0,
            left: '대우 ∼q → ∼p',
            right:
                '대우는 “x³≤0이면 x≤0”이야. 결론을 부정하면 가정도 부정된다는 거지. '
                'x=−1이면 세제곱은 −1이라 양수가 아니고, x도 양수가 아니야.',
          ),
          (
            stem: '“n이 $k의 배수이면 짝수이다”를 대우로 쓴 것은?',
            opts: [
              '홀수이면 $k의 배수가 아니다',
              '짝수이면 $k의 배수이다',
              '$k의 배수가 아니면 홀수이다',
              '짝수가 아니면 $k의 배수이다',
            ],
            correct: 0,
            left: '∼q → ∼p',
            right:
                '$k는 짝수라서 $k의 배수이면 짝수야. '
                '대우는 홀수이면 $k의 배수가 아니라는 거야. '
                '3은 홀수라 $k의 배수가 아니지.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '대우는 화살표를 뒤집고 양쪽을 아니야로 바꾼 문장이야.',
    );
  }

  MathProblem _prop07Contradiction() {
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem: '귀류법의 기본 순서는?',
            opts: [
              '결론을 가정하고 예만 든다',
              '결론의 반대를 가정 → 모순 → 원래 결론 참',
              '항상 대우만 쓴다',
              '그림을 그린다',
            ],
            correct: 1,
            left: '∼P 가정\n→ 모순\n→ P',
            right:
                '보이려는 말의 반대를 일단 맞다고 두고 가다가, 이미 아는 사실과 부딪히면 그 반대가 틀린 거야. '
                '그래서 원래 말이 참이 돼.',
          ),
          (
            stem: '√2 가 무리수임을 귀류로 보일 때 첫 가정은?',
            opts: ['√2 는 유리수이다', '√2 는 정수이다', '√2 > 1 이다', '2는 짝수이다'],
            correct: 0,
            left: '결론의 반대\n= 유리수라고 가정',
            right:
                '√2가 유리수가 아니라는 걸 보이려면, 반대로 유리수라고 둬. '
                '약분이 끝난 a/b로 두면 둘 다 짝수가 되어 그 약속과 부딪혀.',
          ),
          (
            stem: '귀류법에서 모순이 나왔다는 뜻은?',
            opts: ['가정이 참이다', '결론의 반대가 거짓 → 원래 결론이 참', '예가 하나 있다', '대우만 참이다'],
            correct: 1,
            left: '모순 ⇒ ∼P 거짓\n⇒ P 참',
            right: '반대를 맞다고 두었는데 이미 아는 사실과 부딪히면, 그 반대가 틀린 거야. 그래서 원래 말이 참이 돼.',
          ),
          (
            stem: '“√3 은 무리수이다”를 귀류로 보일 때 가정은?',
            opts: ['√3 은 유리수이다', '√3 은 정수이다', '3은 짝수이다', '√3 > 1 이다'],
            correct: 0,
            left: '결론의 반대\n= 유리수 가정',
            right:
                '√3이 유리수가 아니라는 걸 보이려면, 반대로 유리수라고 둬. '
                '약분이 끝난 a/b로 쓰면 3b²=a²라서 a도 b도 3으로 나눠져. 그 약속과 부딪혀.',
          ),
          (
            stem: '“√5 는 무리수이다”를 귀류로 보일 때 첫 가정은?',
            opts: ['√5 는 유리수이다', '√5 는 정수이다', '5는 짝수이다', '√5 < 3 이다'],
            correct: 0,
            left: '결론의 반대',
            right:
                '√5가 유리수라고 두고 약분이 끝난 a/b로 쓰면, 5b²=a²라서 a도 b도 5로 나눠져. '
                '약분했다는 약속과 부딪혀.',
          ),
          (
            stem: '“소수 p가 무한히 많다”를 귀류로 보일 때 가정은?',
            opts: ['소수는 유한하다', '2만 소수이다', '모든 홀수는 소수이다', '1은 소수이다'],
            correct: 0,
            left: '결론의 반대',
            right:
                '소수가 유한하다고 둬 봐. 2와 3만 있다고 하면 2×3+1=7인데, '
                '7은 2로도 3으로도 안 나눠져. 목록에 없는 소수가 생기니까 유한하다는 가정과 부딪혀.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '보이려는 말의 반대부터 둬.',
    );
  }

  MathProblem _prop07Strategy() {
    final bank =
        <
          ({
            String stem,
            List<String> opts,
            int correct,
            String left,
            String right,
          })
        >[
          (
            stem: '원명제가 증명하기 어렵고 대우가 쉬울 때 좋은 전략은?',
            opts: ['역을 증명한다', '대우를 증명한다', '이만 증명한다', '부정만 증명한다'],
            correct: 1,
            left: '원 ⇔ 대우',
            right:
                '원명제와 대우는 참·거짓이 항상 같아서 대우를 증명하면 원명제가 증명돼. '
                '예를 들어 “n²이 짝수이면 n은 짝수”는 대우 “n이 홀수이면 n²도 홀수”를 보이면 끝이야. '
                '역은 원래와 따로 놀아서 역만 보인 걸로는 원래를 증명했다고 할 수 없어.',
          ),
          (
            stem: '직접 구성이 어렵고 “이다/아니다” 한 문장일 때 자주 쓰는 전략은?',
            opts: ['역만 쓴다', '귀류법', '벤다이어그램만', '숫자를 하나만 대입'],
            correct: 1,
            left: '귀류\n∼P 가정 → 모순',
            right:
                '√2가 유리수가 아니라는 말은 그런 수를 직접 만들기 어렵지. '
                '반대로 유리수라고 두었다가 부딪히면 돼. 그게 귀류야.',
          ),
          (
            stem: '“√2 가 무리수”처럼 대상을 직접 만들기 어려울 때 자주 쓰는 것은?',
            opts: ['역만 증명', '귀류법', '벤다이어그램만', '숫자 하나만 대입'],
            correct: 1,
            left: '귀류',
            right:
                '√2가 유리수라고 두면 a와 b가 둘 다 짝수가 되어 약분 약속과 부딪혀. 그래서 반대를 두고 시작하는 귀류를 써.',
          ),
          (
            stem: '함의 p→q 를 보일 때 대우를 쓰는 이유로 알맞은 것은?',
            opts: [
              '역과 동치라서',
              '원과 동치이고 ∼q 쪽이 다루기 쉬울 수 있어서',
              '항상 더 짧은 식이라서',
              '부정이 필요 없어서',
            ],
            correct: 1,
            left: '원 ⇔ 대우',
            right:
                '원명제와 대우는 참·거짓이 항상 같아서, 대우를 보여도 원명제를 보인 거야. '
                '결론을 부정한 ∼q 쪽이 “홀수는 2k+1” 같은 식으로 바로 열리면 대우로 보이는 게 더 쉬워. '
                '역과 동치인 건 아니고, 항상 더 짧은 것도 아니야.',
          ),
          (
            stem: '“n이 소수이면 n은 1이 아니다”를 보일 때 대우로 알맞은 것은?',
            opts: [
              'n이 1이면 n은 소수가 아니다',
              'n이 1이 아니면 n은 소수이다',
              'n이 소수가 아니면 n은 1이다',
              'n이 합성수이면 n은 1이다',
            ],
            correct: 0,
            left: '대우 ∼q → ∼p',
            right:
                '1은 소수가 아니야. 그래서 “1이면 소수가 아니다”가 대우야. '
                '원래는 소수이면 1이 아니라는 말이지.',
          ),
          (
            stem: '원명제가 어렵고 대우가 식으로 잘 열릴 때 하지 말아야 할 것은?',
            opts: [
              '대우를 증명한다',
              '역만 증명하고 원을 참이라 한다',
              '원 ⇔ 대우를 쓴다',
              '∼q 쪽을 직접 구성한다',
            ],
            correct: 1,
            left: '역 ≠ 원',
            right:
                '역은 원래와 참·거짓이 달라질 수 있어. 예를 들어 “x=3이면 x²=9”는 참인데 역 “x²=9이면 x=3”은 x=−3 때문에 거짓이야. '
                '역만 보여 놓고 원래를 보였다고 하면 안 돼.',
          ),
          (
            stem: '“x≥0 이면 |x|=x” 를 대우로 쓰면?',
            opts: ['|x|≠x → x<0', 'x<0 → |x|=x', '|x|=x → x≥0', 'x>0 → |x|≠x'],
            correct: 0,
            left: '∼q → ∼p',
            right:
                'x=3이면 절댓값이 3이라 같아. x=−2이면 절댓값은 2라서 −2와 달라. '
                '절댓값이 x가 아니면 x는 0보다 작아. 이게 대우야.',
          ),
        ];
    final t = bank[_random.nextInt(bank.length)];
    return _mc(
      stem: t.stem,
      options: t.opts,
      correctIndex: t.correct,
      explanation: _story(t.left, t.right),
      hint: '막히면 대우로 문장을 바꾸고, 반대를 맞다고 두면 귀류야.',
    );
  }

  // ══════════════════════════════════════════════════════════

  /// 대우·범위: 절댓값·이차부등식 조건으로 a의 범위를 구한다 (Word 4단원 보강).
  MathProblem _prop05RangeViaContra() {
    final useAbs = _random.nextBool();
    if (useAbs) {
      final h = 1 + _random.nextInt(3);
      final r = 2 + _random.nextInt(2);
      final aAns = h + r;
      final opts = [
        'a ≥ $aAns',
        'a ≤ $aAns',
        'a ≥ ${h - r}',
        'a ≤ ${h - r}',
      ];
      return _mc(
        stem:
            '명제 “x≥a 이면 |x−$h| ≥ $r 이다”가 모든 실수 x에 대해 참이 되도록 하는 a의 범위는?',
        options: opts,
        correctIndex: 0,
        explanation: _story(
          '거리\n|x−$h|≥$r\n⇔ x≤${h - r} 또는 x≥$aAns',
          '원 명제가 참이려면 a 오른쪽의 모든 점이 중심 $h에서 $r 이상 떨어져야 해. '
              '안쪽 (, $aAns)에 점이 하나라도 들어가면 거짓이야. '
              '그래서 a는 $aAns 이상이어야 해. '
              '헷갈리면 절댓값부등식 계산 도움(H-EQ-06)을 보고 와.',
        ),
        hint: '안쪽 구간이 a 오른쪽과 겹치지 않게 보면 돼.',
        shuffleOptions: false,
      );
    }
    final p = 1 + _random.nextInt(2);
    final q = p + 2 + _random.nextInt(2);
    final aAns = q;
    return _mc(
      stem:
          '명제 “x≥a 이면 (x−$p)(x−$q) ≥ 0 이다”가 참이 되도록 하는 a의 범위는?',
      options: [
        'a ≥ $aAns',
        'a ≤ $p',
        'a ≥ $p',
        '$p ≤ a ≤ $q',
      ],
      correctIndex: 0,
      explanation: _story(
        '부호표\n(x−$p)(x−$q)≥ \n⇔ x≤$p 또는 x≥$q',
        'a 이상인 모든 x에서 이차식이 0 이상이어야 해. '
            '사이 ($p, $q)에서는 음수라서, a가 $q보다 작으면 그 구간의 점이 들어가 거짓이야. '
            '따라서 a≥$q. 이차부등식 계산은 H-EQ-05를 보면 돼.',
      ),
      hint: '바깥이 양수인 쪽만 a 오른쪽에 남게 해.',
      shuffleOptions: false,
    );
  }

  /// 역이 참이 되는 a의 범위 (절댓값 조건).
  MathProblem _prop05ConverseAbsRange() {
    final h = 1 + _random.nextInt(3);
    final r = 2 + _random.nextInt(2);
    final aAns = h - r;
    return _mc(
      stem:
          '명제 “x≥a 이면 |x−$h| ≥ $r 이다”의 역이 참이 되도록 하는 a의 범위는?',
      options: [
        'a ≤ $aAns',
        'a ≥ ${h + r}',
        'a ≥ $aAns',
        'a ≤ ${h + r}',
      ],
      correctIndex: 0,
      explanation: _story(
        '역\n|x−$h|≥$r 이면 x≥',
        '역이 참이려면 바깥(또는 경계) 점들이 모두 a 이상이어야 해. '
            '왼쪽 바깥의 점 x=$aAns보다 작은 수도 |x−$h|≥$r이므로, a는 $aAns 이하여야 해. '
            '원 명제가 참이 되는 조건(a≥${h + r})과 달라. 역은 따로 따져.',
      ),
      hint: '역은 자리만 바꾼 문장이야. 원과 참·거짓이 다를 수 있어.',
      shuffleOptions: false,
    );
  }
  // 명제 08
  // ══════════════════════════════════════════════════════════

  MathProblem _prop08AbsIneq() {
    return _mc(
      stem: '절대부등식 a²+b² ≥ 2ab (모든 실수 a, b) 를 증명할 때 핵심이 되는 식은?',
      options: ['(a−b)² ≥ 0 을 전개', 'a, b에 1만 대입', '미분해서 극값 찾기', '벤다이어그램으로 확인'],
      correctIndex: 0,
      explanation: _story(
        '절대부등식',
        '아무 실수나 제곱은 0 이상이야. a−b도 실수니까 그 제곱도 0 이상이지. '
            '풀면 a²−2ab+b²가 0 이상이고, 넘기면 a²+b²는 2ab 이상이야. '
            '등호는 a=b일 때야. 1만 넣는 건 모든 수에서 참이라는 증명이 아니야.',
      ),
      hint: '제곱은 항상 0 이상이야.',
    );
  }

  MathProblem _prop08Numeric() {
    final a = 2 + _random.nextInt(5);
    final b = 1 + _random.nextInt(4);
    final left = a * a + b * b;
    final right = 2 * a * b;
    final diff = left - right;
    return MathProblem(
      question: 'a=$a, b=$b 일 때 a²+b² − 2ab 의 값은?',
      answer: '$diff',
      explanation: _story(
        '검산',
        'a=$a, b=$b를 넣으면 a²+b²는 $left이고 2ab는 $right야. '
            '빼면 $diff이고, 이건 (a−b)의 제곱 ${(a - b) * (a - b)}랑 같아.',
      ),
      hint: 'a²+b²−2ab는 (a−b)²과 같아.',
      horizontalLayout: true,
    );
  }

  MathProblem _prop08Expand() {
    return _mc(
      stem: '(a−b)² ≥ 0 을 전개·이항하면 얻는 절대부등식은?',
      options: ['a²+b² ≥ 2ab', 'a²+b² ≤ 2ab', 'a²+b² ≥ ab', 'a²−b² ≥ 0'],
      correctIndex: 0,
      explanation: _story(
        '전개',
        '(a−b)의 제곱은 a²−2ab+b²야. 이게 0 이상이니까 −2ab를 오른쪽으로 넘기면 '
            'a²+b²는 2ab 이상이야. 부등호를 반대로 하면 안 돼.',
      ),
      hint: '전개한 뒤 −2ab를 넘겨.',
    );
  }

  /// 항상 성립하는 부등식 고르기.
  MathProblem _prop08Pick() {
    switch (_random.nextInt(3)) {
      case 0:
        return _mc(
          stem: '모든 실수 a, b 에 대하여 항상 성립하는 부등식은?',
          options: ['a²+b² ≥ 2ab', 'a²+b² > 2ab', 'a²+b² ≤ 2ab', 'a+b ≥ 2√(ab)'],
          correctIndex: 0,
          explanation: _story(
            '항상 성립',
            '(a−b)² ≥ 0을 전개하면 a²+b² ≥ 2ab가 모든 실수에서 성립해. '
                'a=b이면 등호라서 “>”는 깨져. “≤”는 a=3, b=1에서 10 ≤ 6이 돼서 거짓이야. '
                'a+b ≥ 2√(ab)는 a=b=−1처럼 음수이면 −2 ≥ 2가 돼서 거짓이야.',
          ),
          hint: '(a−b)² ≥ 0 에서 출발해.',
        );
      case 1:
        return _mc(
          stem: '모든 실수 a, b 에 대하여 항상 성립하는 부등식은?',
          options: ['(a+b)² ≥ 4ab', '(a+b)² > 4ab', '(a+b)² ≤ 4ab', 'a+b ≥ 2√(ab)'],
          correctIndex: 0,
          explanation: _story(
            '항상 성립',
            '(a+b)² − 4ab = (a−b)² ≥ 0이라서 (a+b)² ≥ 4ab가 항상 성립해. '
                'a=b이면 등호라서 “>”는 깨져. “≤”는 a=3, b=1에서 16 ≤ 12가 돼서 거짓이야. '
                'a+b ≥ 2√(ab)는 a=b=−1처럼 음수에서 거짓이야.',
          ),
          hint: '(a+b)²−4ab를 정리해 봐.',
        );
      default:
        return _mc(
          stem: '모든 실수 a 에 대하여 항상 성립하는 부등식은?',
          options: ['a²+1 ≥ 2a', 'a²+1 > 2a', 'a²+1 ≤ 2a', 'a+1 ≥ 2√a'],
          correctIndex: 0,
          explanation: _story(
            '항상 성립',
            'a²+1−2a = (a−1)² ≥ 0이라서 a²+1 ≥ 2a가 항상 성립해. '
                'a=1이면 등호라서 “>”는 깨지고, a=3이면 10 ≥ 6이라 “≤”는 거짓이야. '
                'a+1 ≥ 2√a는 a<0이면 √a가 실수가 아니라서 쓸 수 없어.',
          ),
          hint: 'a²+1−2a를 인수분해해 봐.',
        );
    }
  }

  /// a·x + a·t²/x 의 최솟값 (산술·기하평균).
  MathProblem _prop08AmGmMin() {
    final a = 1 + _random.nextInt(3);
    final t = 2 + _random.nextInt(5);
    final c = a * t * t;
    final ans = 2 * a * t;
    final ax = a == 1 ? 'x' : '${a}x';
    return _mc(
      stem: 'x>0 일 때 $ax + $c/x 의 최솟값은?',
      options: _intOptions(ans, [a * t, a + c, a * (t + 1), c]),
      correctIndex: 0,
      explanation: _story(
        '산술·기하평균',
        'x>0이니까 두 항 $ax와 $c/x는 모두 양수야. 산술평균은 기하평균 이상이라서 '
            '$ax + $c/x ≥ 2√(두 항의 곱)이야. 두 항을 곱하면 x가 약분되어 ${a * c}가 되고, '
            '√${a * c}=${a * t}이니까 최솟값은 $ans야. '
            '등호는 $ax=$c/x일 때, 곧 x²=${t * t}에서 x=$t일 때야.',
      ),
      hint: '두 항의 곱이 상수가 되는지 봐.',
    );
  }

  /// x + m²/x 가 최소가 되는 x (등호 조건).
  MathProblem _prop08AmGmEq() {
    final m = 3 + _random.nextInt(4);
    return _mc(
      stem: 'x>0 일 때 x + ${m * m}/x 가 최솟값을 가지는 x의 값은?',
      options: _intOptions(m, [m * m, 2 * m, m - 1]),
      correctIndex: 0,
      explanation: _story(
        '등호 조건',
        'x>0이니까 산술·기하평균을 쓸 수 있어. x + ${m * m}/x ≥ 2√${m * m} = ${2 * m}야. '
            '등호는 두 항이 같을 때, 곧 x=${m * m}/x일 때야. x²=${m * m}이고 x>0이니까 x=$m이야. '
            '${2 * m}은 최솟값이지 x의 값이 아니야.',
      ),
      hint: '등호는 두 항이 같을 때 성립해.',
    );
  }

  /// 합·곱 조건에서 최소·최대.
  MathProblem _prop08SumProd() {
    final m = 2 + _random.nextInt(7);
    if (_random.nextBool()) {
      return _mc(
        stem: 'a>0, b>0 이고 ab=${m * m} 일 때 a+b 의 최솟값은?',
        options: _intOptions(2 * m, [m, m * m, m * m + 1]),
        correctIndex: 0,
        explanation: _story(
          '산술·기하평균',
          'a, b가 양수니까 a+b ≥ 2√(ab)를 쓸 수 있어. ab=${m * m}이니까 '
              '2√${m * m} = ${2 * m}야. 등호는 a=b일 때라서 a=b=$m이야.',
        ),
        hint: 'a+b ≥ 2√(ab) 를 써.',
      );
    }
    return _mc(
      stem: 'a>0, b>0 이고 a+b=${2 * m} 일 때 ab 의 최댓값은?',
      options: _intOptions(m * m, [2 * m, m, m * m - 1]),
      correctIndex: 0,
      explanation: _story(
        '산술·기하평균',
        'a+b ≥ 2√(ab)에 a+b=${2 * m}을 넣으면 ${2 * m} ≥ 2√(ab)야. '
            '양변을 2로 나누면 √(ab) ≤ $m이고, 제곱하면 ab ≤ ${m * m}이야. '
            '등호는 a=b=$m일 때라서 최댓값은 ${m * m}이야.',
      ),
      hint: 'a+b ≥ 2√(ab) 를 거꾸로 읽어.',
    );
  }

  static const _pyth = <List<int>>[
    [3, 4, 5],
    [4, 3, 5],
    [6, 8, 10],
    [8, 6, 10],
    [5, 12, 13],
    [12, 5, 13],
  ];

  /// 코시-슈바르츠: x²+y²=r² 일 때 ax+by 의 최대·최소.
  MathProblem _prop08CauchyMax() {
    final p = _pyth[_random.nextInt(_pyth.length)];
    final a = p[0], b = p[1], c = p[2];
    final r = 1 + _random.nextInt(4);
    final big = _random.nextBool();
    final v = c * r;
    final ans = big ? v : -v;
    final wrongs = big
        ? [(a + b) * r, c, c * c, a * b]
        : [v, -(a + b) * r, -c, 0];
    return _mc(
      stem: 'x, y가 실수이고 x²+y²=${r * r} 일 때 ${a}x+${b}y 의 ${big ? '최댓값' : '최솟값'}은?',
      options: _intOptions(ans, wrongs),
      correctIndex: 0,
      explanation: _story(
        '코시-슈바르츠',
        '($a²+$b²)(x²+y²) ≥ (${a}x+${b}y)²를 써. '
            '${a * a + b * b}×${r * r}=${(a * a + b * b) * r * r}이니까 (${a}x+${b}y)² ≤ ${v * v}이야. '
            '그래서 −$v ≤ ${a}x+${b}y ≤ $v이고 ${big ? '최댓값은 $v' : '최솟값은 −$v'}야. '
            '등호는 x:y=$a:$b일 때야.',
      ),
      hint: '(a²+b²)(x²+y²) ≥ (ax+by)² 를 써.',
    );
  }

  /// 코시-슈바르츠: ax+by=K 일 때 x²+y² 의 최솟값.
  MathProblem _prop08CauchyMin() {
    final p = _pyth[_random.nextInt(_pyth.length)];
    final a = p[0], b = p[1], c = p[2];
    final t = 1 + _random.nextInt(5);
    final kk = c * t;
    return _mc(
      stem: 'x, y가 실수이고 ${a}x+${b}y=$kk 일 때 x²+y² 의 최솟값은?',
      options: _intOptions(t * t, [t, kk, a * b * t]),
      correctIndex: 0,
      explanation: _story(
        '코시-슈바르츠',
        '($a²+$b²)(x²+y²) ≥ (${a}x+${b}y)²를 써. '
            '${c * c}(x²+y²) ≥ ${kk * kk}이니까 x²+y² ≥ ${t * t}야. '
            '등호는 x:y=$a:$b일 때라서 최솟값은 ${t * t}이야.',
      ),
      hint: '(a²+b²)(x²+y²) ≥ (ax+by)² 를 써.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 공통 보조 (심화 유형)
  // ══════════════════════════════════════════════════════════

  String _lit0(Iterable<Object> els) => els.isEmpty ? '∅' : _setLit(els);

  bool _isPrimeN(int n) {
    if (n < 2) return false;
    for (var d = 2; d * d <= n; d++) {
      if (n % d == 0) return false;
    }
    return true;
  }

  List<int> _divisorsOf(int n) => [
    for (var d = 1; d <= n; d++)
      if (n % d == 0) d,
  ];

  List<List<int>> _subsetsOf(List<int> xs) {
    final out = <List<int>>[];
    for (var mask = 0; mask < (1 << xs.length); mask++) {
      out.add([
        for (var i = 0; i < xs.length; i++)
          if ((mask >> i) & 1 == 1) xs[i],
      ]);
    }
    return out;
  }

  String _polyQuad(int b, int c) {
    final bt = b == 0
        ? ''
        : (b > 0
              ? '+${b == 1 ? '' : b}x'
              : '−${b == -1 ? '' : -b}x');
    final ct = c == 0 ? '' : (c > 0 ? '+$c' : '−${-c}');
    return 'x²$bt$ct';
  }

  String _joinNums(Iterable<int> xs) => xs.map(_num).join(', ');

  // ══════════════════════════════════════════════════════════
  // 집합 02 심화 · 조건제시법 ↔ 원소나열법 · 해집합
  // ══════════════════════════════════════════════════════════

  MathProblem _set02CondMultiple() {
    final k = 2 + _random.nextInt(8);
    final c = 3 + _random.nextInt(5);
    final n = k * c + _random.nextInt(k);
    final roster = [
      for (var i = 1; i <= n; i++)
        if (i % k == 0) i,
    ];
    final rem1 = [
      for (var i = 1; i <= n; i++)
        if (i % k == 1) i,
    ];
    return _setChoice(
      stem: 'A = {x | x는 $n 이하의 자연수, x는 $k의 배수} 일 때, A를 원소나열법으로 나타낸 것은?',
      correct: roster,
      wrongs: [
        roster.sublist(0, roster.length - 1),
        [...roster, k * (c + 1)],
        rem1,
        [0, ...roster],
      ],
      explanation: _story(
        '$k의 배수',
        '$k×1=$k, $k×2=${k * 2}, … 이렇게 $n 이하까지 세 보자. '
            '$n 이하인 $k의 배수는 ${_joinNums(roster)}이야. '
            '0은 자연수가 아니라서 넣지 않고, $n보다 큰 ${k * (c + 1)}은 빼. '
            '그래서 A = ${_setLit(roster)}이야.',
      ),
      hint: '$k, ${k * 2}, ${k * 3}, … 순서로 $n 이하까지만.',
    );
  }

  MathProblem _set02Interval() {
    final lo = -3 + _random.nextInt(8);
    final hi = lo + 3 + _random.nextInt(5);
    final loClosed = _random.nextBool();
    final hiClosed = _random.nextBool();
    final natural = _random.nextBool();
    List<int> elems(bool lc, bool hc, bool nat) => [
      for (var x = -30; x <= 30; x++)
        if ((nat ? x > 0 : true) &&
            (lc ? x >= lo : x > lo) &&
            (hc ? x <= hi : x < hi))
          x,
    ];
    final good = elems(loClosed, hiClosed, natural);
    if (good.length < 2 || good.length > 8) return _set02Interval();
    final cond =
        '${_num(lo)} ${loClosed ? '≤' : '<'} x ${hiClosed ? '≤' : '<'} ${_num(hi)}';
    final dom = natural ? '자연수' : '정수';
    final variants = <List<int>>[
      elems(!loClosed, hiClosed, natural),
      elems(loClosed, !hiClosed, natural),
      elems(!loClosed, !hiClosed, natural),
      elems(loClosed, hiClosed, !natural),
    ];
    final why = _story(
      '끝점 확인',
      '$cond 에서 ${loClosed ? '${_num(lo)}은 등호가 있어 들어가' : '${_num(lo)}은 등호가 없어 빠져'}. '
          '${hiClosed ? '${_num(hi)}은 등호가 있어 들어가' : '${_num(hi)}은 등호가 없어 빠져'}. '
          '${natural ? 'x는 자연수라서 0 이하는 안 돼. ' : ''}'
          '그래서 A = ${_lit0(good)}이고 n(A)=${good.length}이야.',
    );
    if (_random.nextBool()) {
      return _setChoice(
        stem: 'A = {x | $cond, x는 $dom} 일 때, A를 원소나열법으로 나타낸 것은?',
        correct: good,
        wrongs: variants,
        explanation: why,
        hint: '등호가 있으면 끝점 포함, 없으면 제외.',
      );
    }
    final alt = [for (final v in variants) v.length];
    return _mc(
      stem: 'A = {x | $cond, x는 $dom} 일 때, n(A)는?',
      options: _intOptions(good.length, alt),
      correctIndex: 0,
      explanation: why,
      hint: '끝점 둘을 먼저 확인하고 나머지는 하나씩 세.',
    );
  }

  MathProblem _set02Quadratic() {
    var r1 = -3 + _random.nextInt(10);
    var r2 = -3 + _random.nextInt(10);
    if (r1 > r2) {
      final t = r1;
      r1 = r2;
      r2 = t;
    }
    final dom = const ['실수', '정수', '자연수'][_random.nextInt(3)];
    final all = {r1, r2}.toList()..sort();
    final good = dom == '자연수' ? [for (final r in all) if (r > 0) r] : all;
    if (good.isEmpty) return _set02Quadratic();
    final poly = _polyQuad(-(r1 + r2), r1 * r2);
    final flipped = ({-r1, -r2}.toList()..sort())
        .where((v) => dom != '자연수' || v > 0)
        .toList();
    return _setChoice(
      stem: 'A = {x | $poly=0, x는 $dom} 일 때, A를 원소나열법으로 나타낸 것은?',
      correct: good,
      wrongs: [all, flipped, [r1 + r2], [r1 * r2]],
      explanation: _story(
        '해집합',
        '$poly=0 을 인수분해하면 (x${r1 == 0 ? '' : (r1 > 0 ? '−$r1' : '+${-r1}')})(x${r2 == 0 ? '' : (r2 > 0 ? '−$r2' : '+${-r2}')})=0이야. '
            '그래서 해는 ${_joinNums(all)}이야. '
            '${dom == '자연수' && good.length != all.length ? 'x는 자연수라서 0 이하는 빼야 해. ' : ''}'
            'A = ${_setLit(good)}이야.',
      ),
      hint: '인수분해로 해를 구하고, x가 어떤 수인지 확인해.',
    );
  }

  MathProblem _set02Divisors() {
    const bank = [12, 18, 20, 24, 28, 30, 36, 40, 42, 45, 48, 60];
    final a = bank[_random.nextInt(bank.length)];
    final nMax = 4 + _random.nextInt(a - 4);
    final good = [for (final d in _divisorsOf(a)) if (d <= nMax) d];
    final count = good.length;
    return _mc(
      stem: 'A = {x | x는 $a의 양의 약수, x ≤ $nMax} 일 때, n(A)는?',
      options: _intOptions(count, [
        _divisorsOf(a).length,
        count + 1,
        count - 1,
        count + 2,
      ]),
      correctIndex: 0,
      explanation: _story(
        '약수 세기',
        '$a의 양의 약수는 ${_joinNums(_divisorsOf(a))}야. '
            '이 중에서 $nMax 이하인 것은 ${_joinNums(good)}이라서 n(A)=$count야.',
      ),
      hint: '약수를 먼저 다 쓰고 조건에 맞는 것만 골라.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 03 심화 · A ⊂ X ⊂ B 개수 · 미지수 · ∅ 와 {∅}
  // ══════════════════════════════════════════════════════════

  MathProblem _set03Between() {
    final m = 4 + _random.nextInt(4);
    final b = _distinctInts(m, lo: 1, hi: 12)..sort();
    final shuffled = [...b]..shuffle(_random);
    final k = 1 + _random.nextInt(2);
    final a = shuffled.take(k).toList()..sort();
    final e = shuffled[k];
    final f = shuffled[k + 1];
    final all = _subsetsOf(b);
    final mode = _random.nextInt(5);
    late final int count;
    late final String stem;
    late final String right;
    final free = m - k;
    switch (mode) {
      case 0:
        count = all.where((x) => a.every(x.contains)).length;
        stem = 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때, A ⊂ X ⊂ B 를 만족하는 집합 X의 개수는?';
        right =
            'X는 A의 원소 ${_joinNums(a)}을 꼭 가져야 해. 나머지 $free개는 넣을지 말지 마음대로니까 2${mmSup(free)}=$count개야.';
      case 1:
        count = all
            .where(
              (x) =>
                  a.every(x.contains) &&
                  x.length > a.length &&
                  x.length < b.length,
            )
            .length;
        stem = 'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때, A ⊊ X ⊊ B 를 만족하는 집합 X의 개수는?';
        right =
            'A ⊂ X ⊂ B 인 X는 2${mmSup(free)}=${1 << free}개야. '
            '그중 X=A인 것과 X=B인 것을 빼야 진부분집합 조건이 맞아. ${1 << free}−2=$count개야.';
      case 2:
        final j = k + 1 + _random.nextInt(free - 1);
        count = all
            .where((x) => a.every(x.contains) && x.length == j)
            .length;
        stem =
            'A = ${_setLit(a)}, B = ${_setLit(b)} 일 때, A ⊂ X ⊂ B 이고 n(X)=$j 인 집합 X의 개수는?';
        right =
            'A의 $k개는 이미 들어 있어. 나머지 $free개 중에서 ${j - k}개를 더 고르면 되니까 '
            '${free}C${j - k}=$count개야.';
      case 3:
        count = all.where((x) => x.contains(e) && !x.contains(f)).length;
        stem = 'B = ${_setLit(b)} 일 때, B의 부분집합 X 중 $e∈X 이고 $f∉X 인 것의 개수는?';
        right =
            '$e는 꼭 넣고 $f는 꼭 빼. 나머지 ${m - 2}개는 자유니까 2${mmSup(m - 2)}=$count개야.';
      default:
        final j = 2 + _random.nextInt(m - 3);
        count = all.where((x) => !x.contains(e) && x.length == j).length;
        stem = 'B = ${_setLit(b)} 일 때, B의 부분집합 X 중 $e∉X 이고 n(X)=$j 인 것의 개수는?';
        right =
            '$e는 빼고, 남은 ${m - 1}개 중에서 $j개를 고르면 돼. ${m - 1}C$j=$count개야.';
    }
    return _mc(
      stem: stem,
      options: _intOptions(count, [
        1 << m,
        1 << free,
        count + 1,
        count - 1,
        count * 2,
      ]),
      correctIndex: 0,
      explanation: _story('조건에 맞는 부분집합', right),
      hint: '꼭 넣는 원소, 꼭 빼는 원소를 먼저 정하고 나머지를 세.',
    );
  }

  MathProblem _set03UnknownA() {
    final kind = _random.nextInt(3);
    if (kind == 0) {
      final s = 1 + _random.nextInt(3);
      final pqr = _distinctInts(3, lo: s + 1, hi: 9);
      final p = pqr[0];
      final q = pqr[1];
      final r = pqr[2];
      var ans = 0;
      var found = 0;
      for (var a = -10; a <= 20; a++) {
        final bs = {p, r, a + s};
        if (bs.containsAll({p, q})) {
          ans = a;
          found++;
        }
      }
      if (found != 1) return _set03UnknownA();
      return _mc(
        stem: 'A = {$p, $q}, B = {$p, $r, a+$s} 일 때, A ⊂ B 가 되도록 하는 a의 값은?',
        options: _intOptions(ans, [q, q + s, r - s, ans + 1]),
        correctIndex: 0,
        explanation: _story(
          '포함 조건',
          'A ⊂ B 이려면 A의 원소 $p, $q가 모두 B에 있어야 해. '
              '$p는 이미 B에 있고, $q는 B의 $r이 될 수 없으니까 a+$s=$q여야 해. '
              '그래서 a=${q - s}이야.',
        ),
        hint: 'A의 원소가 B에 다 들어가려면 a+$s가 어떤 값이어야 할까?',
      );
    }
    if (kind == 1) {
      final t = 1 + _random.nextInt(4);
      final bs = _distinctInts(4, lo: 2, hi: 14)..sort();
      final vals = [
        for (var a = 1; a <= 40; a++)
          if (bs.contains(a + t)) a,
      ];
      if (vals.isEmpty) return _set03UnknownA();
      final sum = vals.fold<int>(0, (x, y) => x + y);
      return _mc(
        stem: 'A = {a+$t}, B = ${_setLit(bs)} 일 때, A ⊂ B 를 만족하는 자연수 a의 값을 모두 더하면?',
        options: _intOptions(sum, [
          sum + vals.length,
          bs.fold<int>(0, (x, y) => x + y),
          sum - 1,
          vals.length,
        ]),
        correctIndex: 0,
        explanation: _story(
          '원소가 B에 들어갈 때',
          'A는 원소가 a+$t 하나뿐이니까 a+$t가 B의 원소이면 돼. '
              'a는 자연수니까 B의 원소 중 $t보다 큰 것에서 $t를 빼면 ${_joinNums(vals)}이야. '
              '다 더하면 $sum이야.',
        ),
        hint: 'a+$t가 B에 있는 수일 때를 하나씩 찾아.',
      );
    }
    final cand = [1, 4, 9, 16, 25, 36, 49];
    final bs = ([...cand]..shuffle(_random)).take(2).toList()
      ..addAll(_distinctInts(2, lo: 2, hi: 14).where((v) => !cand.contains(v)))
      ..sort();
    final vals = [
      for (var a = 1; a <= 10; a++)
        if (bs.contains(a * a)) a,
    ];
    final sum = vals.fold<int>(0, (x, y) => x + y);
    return _mc(
      stem: 'A = {a²}, B = ${_setLit(bs)} 일 때, A ⊂ B 를 만족하는 자연수 a의 값을 모두 더하면?',
      options: _intOptions(sum, [
        sum + 1,
        sum - 1,
        vals.length,
        bs.fold<int>(0, (x, y) => x + y),
      ]),
      correctIndex: 0,
      explanation: _story(
        '제곱수 찾기',
        'a²이 B의 원소가 되어야 해. B에서 제곱수인 것만 보면 '
            '${_joinNums([for (final v in vals) v * v])}이고, '
            '각각 a=${_joinNums(vals)}야. 다 더하면 $sum이야.',
      ),
      hint: 'B의 원소 중 어떤 수가 제곱수인지 봐.',
    );
  }

  MathProblem _set03EmptyVsSet() {
    const pool = ['∅', '{∅}', '1', '2', '{1}', '{1, 2}'];
    const setEls = <String, List<String>>{
      '∅': [],
      '{∅}': ['∅'],
      '{1}': ['1'],
      '{1, 2}': ['1', '2'],
    };
    final idx = _distinctInts(3, lo: 0, hi: pool.length - 1)..sort();
    final s = [for (final i in idx) pool[i]];
    final sText = 'S = ${_setLit(s)}';
    final stmts = <(String, bool)>[];
    for (final e in pool) {
      stmts.add(('$e ∈ S', s.contains(e)));
    }
    for (final e in setEls.keys) {
      stmts.add(('$e ⊂ S', setEls[e]!.every(s.contains)));
    }
    stmts.add(('{{∅}} ⊂ S', s.contains('{∅}')));
    final trues = stmts.where((t) => t.$2).toList()..shuffle(_random);
    final falses = stmts.where((t) => !t.$2).toList()..shuffle(_random);
    final askTrue = _random.nextBool();
    final need = askTrue ? 1 : 3;
    if (trues.length < need || falses.length < 4 - need) {
      return _set03EmptyVsSet();
    }
    final chosen = <(String, bool)>[
      ...trues.take(need),
      ...falses.take(4 - need),
    ];
    final texts = [for (final c in chosen) c.$1];
    if (texts.toSet().length != 4) return _set03EmptyVsSet();
    final target = chosen.firstWhere((c) => c.$2 == askTrue);
    final lines = [
      for (final c in chosen) '${c.$1} → ${c.$2 ? '참' : '거짓'}',
    ].join('\n');
    return _mc(
      stem: '$sText 일 때, 다음 중 ${askTrue ? '옳은' : '옳지 않은'} 것은?',
      options: texts,
      correctIndex: texts.indexOf(target.$1),
      explanation: _story(
        '∈ 와 ⊂',
        '∈는 S의 원소로 적혀 있는지를 보고, ⊂는 안의 원소가 전부 S에 들어 있는지를 봐. '
            '∅는 모든 집합의 부분집합이지만, S의 원소인지는 따로 확인해야 해. '
            '{∅}는 ∅를 원소로 가진 집합이라 ∅와는 달라.\n$lines',
      ),
      hint: '원소로 적혀 있으면 ∈, 안의 것이 다 들어 있으면 ⊂.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 07 심화 · n(A∪B) 최대·최소
  // ══════════════════════════════════════════════════════════

  MathProblem _set07MaxMin() {
    final u = 20 + _random.nextInt(31);
    int pickN() => (u * 0.35).round() + _random.nextInt((u * 0.4).round());
    final a = pickN();
    final b = pickN();
    final inters = <int>[
      for (var i = 0; i <= min(a, b); i++)
        if (a + b - i <= u) i,
    ];
    if (inters.length < 2) return _set07MaxMin();
    final iMin = inters.first;
    final iMax = inters.last;
    final uMin = a + b - iMax;
    final uMax = a + b - iMin;
    final kind = _random.nextInt(8);
    late final String what;
    late final int ans;
    late final String why;
    switch (kind) {
      case 0:
        what = 'n(A∪B) 의 최댓값';
        ans = uMax;
        why = '겹침이 가장 적을 때 합집합이 가장 커. n(A∩B)의 최솟값은 $iMin이라서 $a+$b−$iMin=$ans야.';
      case 1:
        what = 'n(A∪B) 의 최솟값';
        ans = uMin;
        why = '겹침이 가장 클 때 합집합이 가장 작아. n(A∩B)의 최댓값은 $iMax이라서 $a+$b−$iMax=$ans야.';
      case 2:
        what = 'n(A∩B) 의 최댓값';
        ans = iMax;
        why = '교집합은 작은 쪽 집합보다 클 수 없어. 그래서 ${min(a, b)}이야.';
      case 3:
        what = 'n(A∩B) 의 최솟값';
        ans = iMin;
        why = '합집합이 U를 넘을 수 없어서 n(A∩B)≥$a+$b−$u야. 0보다 작을 수는 없으니 최솟값은 $iMin이야.';
      case 4:
        what = 'n(Aᶜ∩Bᶜ) 의 최댓값';
        ans = u - uMin;
        why = 'Aᶜ∩Bᶜ=(A∪B)ᶜ라서 n=$u−n(A∪B)야. 합집합이 최소 $uMin일 때 최대로 $ans가 돼.';
      case 5:
        what = 'n(Aᶜ∩Bᶜ) 의 최솟값';
        ans = u - uMax;
        why = 'Aᶜ∩Bᶜ=(A∪B)ᶜ라서 n=$u−n(A∪B)야. 합집합이 최대 $uMax일 때 최소로 $ans가 돼.';
      case 6:
        what = 'n(A−B) 의 최댓값';
        ans = a - iMin;
        why = 'n(A−B)=$a−n(A∩B)야. 교집합이 최소 $iMin일 때 최대로 $ans가 돼.';
      default:
        what = 'n(A−B) 의 최솟값';
        ans = a - iMax;
        why = 'n(A−B)=$a−n(A∩B)야. 교집합이 최대 $iMax일 때 최소로 $ans가 돼.';
    }
    return _mc(
      stem: 'n(U) = $u, n(A) = $a, n(B) = $b 일 때, $what은?',
      options: _intOptions(ans, [uMax, uMin, iMax, iMin, a + b, u - uMin]),
      correctIndex: 0,
      explanation: _story('겹침의 범위', why),
      hint: 'n(A∪B)=n(A)+n(B)−n(A∩B) 에서 겹침이 클수록 합집합은 작아.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 집합 08 종합 · 여러 단계
  // ══════════════════════════════════════════════════════════

  // ── 교과서 빈출 유형 보강 (조사 후 추가) ──────────────────

  /// 분배법칙: A∪B, A∪C 를 주고 A∪(B∩C) (또는 A∩B, A∩C 를 주고 A∩(B∪C)).
  MathProblem _set06Distrib() {
    final u = [for (var i = 1; i <= 9; i++) i];
    List<int> pick(int lo, int hi) {
      final k = lo + _random.nextInt(hi - lo + 1);
      return ([...u]..shuffle(_random)).take(k).toList()..sort();
    }

    while (true) {
      final a = pick(2, 5), b = pick(2, 5), c = pick(2, 5);
      List<int> un(List<int> x, List<int> y) => ({...x, ...y}.toList()..sort());
      List<int> it(List<int> x, List<int> y) =>
          x.where(y.contains).toList()..sort();
      final useUnion = _random.nextBool();
      final g1 = useUnion ? un(a, b) : it(a, b);
      final g2 = useUnion ? un(a, c) : it(a, c);
      final ans = useUnion ? it(g1, g2) : un(g1, g2);
      if (ans.isEmpty || g1.isEmpty || g2.isEmpty) continue;
      final alt1 = useUnion ? un(g1, g2) : it(g1, g2);
      final alt2 = useUnion ? g1 : g2;
      final alt3 = useUnion ? g2 : g1;
      final target = useUnion ? 'A∪(B∩C)' : 'A∩(B∪C)';
      final cond = useUnion
          ? 'A∪B = ${_setLit(g1)}, A∪C = ${_setLit(g2)}'
          : 'A∩B = ${_setLit(g1)}, A∩C = ${_setLit(g2)}';
      final law = useUnion
          ? 'A∪(B∩C) = (A∪B)∩(A∪C)'
          : 'A∩(B∪C) = (A∩B)∪(A∩C)';
      final how = useUnion ? '공통인 원소' : '합친 원소';
      return _setChoice(
        stem: '전체집합 U = {1, 2, 3, 4, 5, 6, 7, 8, 9} 의 세 부분집합 A, B, C 에 대하여 '
            '$cond 일 때, $target 는?',
        correct: ans,
        wrongs: [alt1, alt2, alt3],
        explanation: _story(
          '분배법칙',
          '분배법칙으로 $law 야. '
              '그래서 두 집합 ${_setLit(g1)}, ${_setLit(g2)} 의 $how 를 모으면 ${_setLit(ans)} 야.',
        ),
        hint: '분배법칙으로 주어진 두 집합만 써서 나타내 봐.',
      );
    }
  }

  /// A⊂B 일 때 항상 성립하는 식.
  MathProblem _set08Equiv() {
    final names = _random.nextBool() ? ['A', 'B'] : ['X', 'Y'];
    final a = names[0], b = names[1];
    final trues = [
      '$a∩$b = $a',
      '$a∪$b = $b',
      '$a−$b = ∅',
      '$b${'ᶜ'} ⊂ $a${'ᶜ'}',
      '$a∩$b${'ᶜ'} = ∅',
    ];
    final falses = [
      '$a∩$b = $b',
      '$a∪$b = $a',
      '$b−$a = ∅',
      '$a${'ᶜ'} ⊂ $b${'ᶜ'}',
      '$a∩$b = ∅',
      '$b ⊂ $a',
    ];
    final yes = trues[_random.nextInt(trues.length)];
    final nos = ([...falses]..shuffle(_random)).take(3).toList();
    return _mc(
      stem: '$a ⊂ $b 일 때, 항상 성립하는 것은?',
      options: [yes, ...nos],
      correctIndex: 0,
      explanation: _story(
        '포함 관계',
        '$a ⊂ $b 이면 $a의 원소는 모두 $b에도 있어. 그래서 $yes 가 항상 성립해. '
            '나머지는 $a={1}, $b={1, 2} 를 넣으면 깨져.',
      ),
      hint: '$a={1}, $b={1, 2} 를 넣어서 하나씩 확인해 봐.',
    );
  }

  /// 역·이가 참일 때 항상 참인 명제.
  MathProblem _prop05Implied() {
    final vars = (['p', 'q', 'r']..shuffle(_random)).take(2).toList();
    // 문장: (변수0 부호, 변수1 부호, 방향)
    // 한 문장 = (앞 리터럴) → (뒤 리터럴), 리터럴 = (변수 인덱스, 부정 여부)
    String lit(List<int> l) => '${l[1] == 1 ? '∼' : ''}${vars[l[0]]}';
    String st(List<List<int>> s) => '${lit(s[0])} → ${lit(s[1])}';
    String sp(List<List<int>> s) => '${lit(s[0])}이면 ${lit(s[1])}이다';
    List<int> neg(List<int> l) => [l[0], 1 - l[1]];
    List<List<int>> contra(List<List<int>> s) => [neg(s[1]), neg(s[0])];
    // 제외되는 행: 앞 리터럴이 참, 뒤 리터럴이 거짓인 진리값 배정.
    String cls(List<List<int>> s) {
      final row = [-1, -1];
      row[s[0][0]] = s[0][1] == 1 ? 0 : 1;
      row[s[1][0]] = s[1][1] == 1 ? 1 : 0;
      return row.join();
    }

    final all = <List<List<int>>>[];
    for (final v0 in [0, 1]) {
      for (final n0 in [0, 1]) {
        for (final n1 in [0, 1]) {
          all.add([
            [v0, n0],
            [1 - v0, n1],
          ]);
        }
      }
    }
    final base = all[_random.nextInt(all.length)];
    final isConverse = _random.nextBool();
    final given = isConverse
        ? [base[1], base[0]]
        : [neg(base[0]), neg(base[1])];
    final target = contra(given);
    final classes = <String, List<List<List<int>>>>{};
    for (final s in all) {
      classes.putIfAbsent(cls(s), () => []).add(s);
    }
    final givenKey = cls(given);
    assert(cls(target) == givenKey);
    final others = [
      for (final e in classes.entries)
        if (e.key != givenKey) e.value[_random.nextInt(e.value.length)],
    ];
    final what = isConverse ? '역' : '이';
    return _mc(
      stem: '명제 ‘${st(base)}’의 $what가 참일 때, 항상 참인 명제는?',
      options: [st(target), for (final s in others) st(s)],
      correctIndex: 0,
      explanation: _story(
        '역·이·대우',
        '‘${sp(base)}’의 $what는 ‘${sp(given)}’ 야. 참인 명제의 대우도 참이니까 '
            '‘${sp(target)}’ 가 항상 참이야. 나머지 세 명제는 이 참·거짓만으로는 정할 수 없어.',
      ),
      hint: '주어진 명제를 먼저 쓰고, 그 대우를 찾아.',
    );
  }

  /// 충분·필요조건의 연결 (세 조건).
  MathProblem _prop06ChainRel() {
    final names = (['p', 'q', 'r']..shuffle(_random));
    final x = names[0], m = names[1], z = names[2];
    String suff(String s, String t) => _random.nextBool()
        ? '$s는 $t이기 위한 충분조건이다'
        : '$t는 $s이기 위한 필요조건이다';
    final kind = _random.nextInt(4);
    // kind 0: x⇒m⇒z, 1: z⇒m⇒x, 2: x⇒m, z⇒m, 3: m⇒x, m⇒z
    final edges = switch (kind) {
      0 => [suff(x, m), suff(m, z)],
      1 => [suff(z, m), suff(m, x)],
      2 => [suff(x, m), suff(z, m)],
      _ => [suff(m, x), suff(m, z)],
    };
    if (_random.nextBool()) edges.insert(0, edges.removeLast());
    final opts = [
      '$x는 $z이기 위한 충분조건이다',
      '$x는 $z이기 위한 필요조건이다',
      '$x는 $z이기 위한 필요충분조건이다',
      '$x와 $z 사이의 관계는 알 수 없다',
    ];
    final ans = switch (kind) { 0 => 0, 1 => 1, _ => 3 };
    final why = switch (kind) {
      0 => '$x ⇒ $m 이고 $m ⇒ $z 니까 $x ⇒ $z 야. 그래서 $x는 $z이기 위한 충분조건이야. '
          '거꾸로 $z ⇒ $x 인지는 몰라.',
      1 => '$z ⇒ $m 이고 $m ⇒ $x 니까 $z ⇒ $x 야. 그래서 $x는 $z이기 위한 필요조건이야. '
          '$x ⇒ $z 인지는 몰라.',
      2 => '$x ⇒ $m 과 $z ⇒ $m 은 둘 다 $m으로 들어가기만 해서 $x와 $z가 이어지지 않아. '
          '어느 쪽도 정할 수 없어.',
      _ => '$m ⇒ $x 와 $m ⇒ $z 는 둘 다 $m에서 나가기만 해서 $x와 $z가 이어지지 않아. '
          '어느 쪽도 정할 수 없어.',
    };
    return _mc(
      stem: '세 조건 p, q, r 에 대하여 ${edges[0]}, ${edges[1]}. '
          '이때 항상 옳은 것은?',
      options: opts,
      correctIndex: ans,
      explanation: _story('조건 연결', why),
      hint: '화살표(⇒)로 그려서 이어지는지 봐.',
    );
  }

  /// (pa+qb)(r/a+s/b) 의 최솟값.
  MathProblem _prop08ProdRecip() {
    while (true) {
      final p = 1 + _random.nextInt(4);
      final q = 1 + _random.nextInt(4);
      final r = 1 + _random.nextInt(4);
      final s = 1 + _random.nextInt(4);
      final prod = p * q * r * s;
      var k = 0;
      while (k * k < prod) {
        k++;
      }
      if (k * k != prod) continue;
      final ans = p * r + q * s + 2 * k;
      String co(int c, String v) => c == 1 ? v : '$c$v';
      return _mc(
        stem: 'a>0, b>0 일 때 (${co(p, 'a')}+${co(q, 'b')})($r/a+$s/b) 의 최솟값은?',
        options: _intOptions(ans, [p * r + q * s, (p + q) * (r + s), ans + k, 2 * k]),
        correctIndex: 0,
        explanation: _story(
          '산술·기하평균',
          '전개하면 ${p * r + q * s} + ${p * s}·a/b + ${q * r}·b/a 야. '
              '뒤의 두 항은 양수이고 곱이 $prod이라서 합은 2√$prod = ${2 * k} 이상이야. '
              '그래서 최솟값은 ${p * r + q * s}+${2 * k} = $ans 야.',
        ),
        hint: '전개한 뒤 b/a 와 a/b 의 곱이 1임을 이용해.',
      );
    }
  }

  /// x>c 일 때 x + m²/(x−c) 의 최솟값.
  MathProblem _prop08Shifted() {
    final c = 1 + _random.nextInt(3);
    final m = 2 + _random.nextInt(4);
    final ans = 2 * m + c;
    return _mc(
      stem: 'x>$c 일 때 x + ${m * m}/(x−$c) 의 최솟값은?',
      options: _intOptions(ans, [2 * m, m * m + c, 2 * m + 2 * c, m + c]),
      correctIndex: 0,
      explanation: _story(
        '산술·기하평균',
        'x>$c 이니까 x−$c 가 양수야. x = (x−$c) + $c 로 쓰면 '
            'x + ${m * m}/(x−$c) = (x−$c) + ${m * m}/(x−$c) + $c 야. '
            '앞의 두 항은 양수이고 곱이 ${m * m} 이라서 합은 2√${m * m} = ${2 * m} 이상이야. '
            '그래서 최솟값은 ${2 * m}+$c = $ans 이고, 등호는 x−$c=$m, 곧 x=${m + c} 일 때야.',
      ),
      hint: 'x−$c 를 한 덩어리로 보고 x를 (x−$c)+$c 로 써.',
    );
  }

  MathProblem _set08Law() {
    return _mc(
      stem: 'n(A∪B)=n(A)+n(B) 가 항상 성립하려면?',
      options: ['A∩B = ∅', 'A ⊂ B', 'A = B', 'A ∪ B = U'],
      correctIndex: 0,
      explanation: '교집합이 비면 빼는 수가 0이라 합은 그냥 더해.',
      hint: '서로소일 때 교집합은 0개.',
    );
  }

  MathProblem _set08Roster() {
    const bank = [12, 18, 20, 24, 28, 30, 36, 40, 42, 45, 48, 60, 72, 90];
    final i = _random.nextInt(bank.length);
    var j = _random.nextInt(bank.length - 1);
    if (j >= i) j++;
    final m1 = min(bank[i], bank[j]);
    final m2 = max(bank[i], bank[j]);
    final a = _divisorsOf(m1);
    final b = _divisorsOf(m2);
    final inter = [for (final x in a) if (b.contains(x)) x];
    final uni = {...a, ...b}.toList()..sort();
    final aOnly = [for (final x in a) if (!b.contains(x)) x];
    final kind = _random.nextInt(4);
    late final String what;
    late final int ans;
    late final String why;
    switch (kind) {
      case 0:
        what = 'n(A∩B)';
        ans = inter.length;
        why = '공통 약수 ${_joinNums(inter)}을 세면 $ans개야.';
      case 1:
        what = 'n(A∪B)';
        ans = uni.length;
        why =
            'n(A)=${a.length}, n(B)=${b.length}, n(A∩B)=${inter.length}라서 '
            '${a.length}+${b.length}−${inter.length}=$ans야.';
      case 2:
        what = 'n(A−B)';
        ans = aOnly.length;
        why = 'A에만 있는 원소는 ${_lit0(aOnly)}이라서 $ans개야.';
      default:
        what = 'A∩B 의 모든 원소의 합';
        ans = inter.fold<int>(0, (x, y) => x + y);
        why = '공통 약수 ${_joinNums(inter)}을 더하면 $ans야.';
    }
    return _mc(
      stem: 'A = {x | x는 $m1의 양의 약수}, B = {x | x는 $m2의 양의 약수} 일 때, $what 은?',
      options: _intOptions(ans, [
        inter.length,
        uni.length,
        aOnly.length,
        a.length + b.length,
        ans + 1,
        ans - 1,
      ]),
      correctIndex: 0,
      explanation: _story(
        '약수를 나열해 비교',
        '$m1의 약수는 ${_joinNums(a)}이고, $m2의 약수는 ${_joinNums(b)}야. $why',
      ),
      hint: '두 집합을 먼저 나열한 다음 겹치는 것을 찾아.',
    );
  }

  MathProblem _set08TwoMultiples() {
    final n = 20 + _random.nextInt(41);
    final k1 = 2 + _random.nextInt(4);
    final k2 = k1 + 1 + _random.nextInt(5);
    final u = [for (var x = 1; x <= n; x++) x];
    final a = [for (final x in u) if (x % k1 == 0) x];
    final b = [for (final x in u) if (x % k2 == 0) x];
    final inter = [for (final x in a) if (b.contains(x)) x];
    final uni = {...a, ...b}.length;
    final kind = _random.nextInt(4);
    late final String what;
    late final int ans;
    late final String why;
    switch (kind) {
      case 0:
        what = 'n(A∪B)';
        ans = uni;
        why = 'n(A)=${a.length}, n(B)=${b.length}, n(A∩B)=${inter.length}라서 ${a.length}+${b.length}−${inter.length}=$ans야.';
      case 1:
        what = 'n(A∩B)';
        ans = inter.length;
        why = 'A∩B는 $k1과 $k2의 공배수야. ${_joinNums(inter)}라서 $ans개야.';
      case 2:
        what = 'n(A−B)';
        ans = a.length - inter.length;
        why = 'n(A−B)=n(A)−n(A∩B)=${a.length}−${inter.length}=$ans야.';
      default:
        what = 'n(Aᶜ∩Bᶜ)';
        ans = n - uni;
        why = 'Aᶜ∩Bᶜ=(A∪B)ᶜ라서 $n−$uni=$ans야.';
    }
    return _mc(
      stem:
          'U = {x | x는 $n 이하의 자연수}, A = {x | x는 $k1의 배수}, B = {x | x는 $k2의 배수} 일 때, $what 은?',
      options: _intOptions(ans, [
        uni,
        inter.length,
        a.length + b.length,
        n - uni,
        a.length - inter.length,
      ]),
      correctIndex: 0,
      explanation: _story(
        '배수 개수 세기',
        '$n 이하의 $k1의 배수는 ${a.length}개, $k2의 배수는 ${b.length}개야. $why',
      ),
      hint: '각 집합의 원소 수와 겹치는 수를 먼저 구해.',
    );
  }

  MathProblem _set08Survey() {
    final u = 30 + _random.nextInt(31);
    final a = 12 + _random.nextInt(u ~/ 3);
    final b = 12 + _random.nextInt(u ~/ 3);
    final c = 2 + _random.nextInt(min(a, b) - 4);
    final uni = a + b - c;
    if (uni > u - 2) return _set08Survey();
    final kind = _random.nextInt(3);
    late final String what;
    late final int ans;
    late final String why;
    switch (kind) {
      case 0:
        what = '두 과목 모두 좋아하지 않는 학생 수는?';
        ans = u - uni;
        why = '적어도 한 과목을 좋아하는 학생이 $a+$b−$c=$uni명이야. 전체 $u명에서 빼면 $ans명이야.';
      case 1:
        what = '한 과목만 좋아하는 학생 수는?';
        ans = a + b - 2 * c;
        why = '수학만은 $a−$c=${a - c}명, 영어만은 $b−$c=${b - c}명이야. 더하면 $ans명이야.';
      default:
        what = '수학만 좋아하는 학생 수는?';
        ans = a - c;
        why = '수학을 좋아하는 $a명 중 둘 다 좋아하는 $c명을 빼면 $ans명이야.';
    }
    return _mc(
      stem: '학생 $u명 중 수학을 좋아하는 학생이 $a명, 영어를 좋아하는 학생이 $b명, 둘 다 좋아하는 학생이 $c명일 때, $what',
      options: _intOptions(ans, [uni, u - uni, a + b - 2 * c, a - c, b - c]),
      correctIndex: 0,
      explanation: _story('벤 다이어그램 칸 채우기', why),
      hint: '겹친 칸부터 채우고 바깥 칸을 구해.',
    );
  }

  MathProblem _set08Chain() {
    final kind = _random.nextInt(3);
    if (kind == 0) {
      final a = 10 + _random.nextInt(15);
      final b = 8 + _random.nextInt(15);
      final c = 2 + _random.nextInt(min(a, b) - 3);
      final uni = a + b - c;
      return _mc(
        stem: 'n(A) = $a, n(B) = $b, n(A∪B) = $uni 일 때, n(A−B)는?',
        options: _intOptions(a - c, [c, b - c, uni - a, a + b]),
        correctIndex: 0,
        explanation: _story(
          '두 단계',
          '먼저 n(A∩B)=n(A)+n(B)−n(A∪B)=$a+$b−$uni=$c야. '
              '그다음 n(A−B)=n(A)−n(A∩B)=$a−$c=${a - c}야.',
        ),
        hint: '먼저 교집합 개수를 구하고 나서 A−B를 구해.',
      );
    }
    if (kind == 1) {
      final x = 3 + _random.nextInt(8);
      final y = 3 + _random.nextInt(8);
      final z = 2 + _random.nextInt(8);
      return _mc(
        stem: 'n(A−B) = $x, n(B−A) = $y, n(A∪B) = ${x + y + z} 일 때, n(A∩B)는?',
        options: _intOptions(z, [x + y, x + y + z, x + z, y + z]),
        correctIndex: 0,
        explanation: _story(
          '세 칸으로 나누기',
          'A∪B는 A−B, A∩B, B−A 세 칸으로 나뉘어. '
              '${x + y + z}=$x+n(A∩B)+$y 이니까 n(A∩B)=$z야.',
        ),
        hint: '합집합을 세 칸으로 나눠서 빈 칸을 구해.',
      );
    }
    final a = 10 + _random.nextInt(15);
    final c = 2 + _random.nextInt(8);
    final extra = 3 + _random.nextInt(12);
    final uni = a + extra;
    final b = c + extra;
    return _mc(
      stem: 'n(A) = $a, n(A∩B) = $c, n(A∪B) = $uni 일 때, n(B)는?',
      options: _intOptions(b, [uni - a, uni - c, a + c, b + 1]),
      correctIndex: 0,
      explanation: _story(
        '공식 거꾸로',
        'n(A∪B)=n(A)+n(B)−n(A∩B) 에 넣으면 $uni=$a+n(B)−$c야. '
            '그래서 n(B)=$uni−$a+$c=$b야.',
      ),
      hint: '합집합 공식에 아는 값을 넣고 n(B)를 구해.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 01 심화 · 명제 개수 · 참인 명제 개수
  // ══════════════════════════════════════════════════════════

  /// (문장, 명제 여부, 참 여부, 이유)
  (String, bool, bool, String) _genProposition() {
    final kind = _random.nextInt(6);
    final truth = _random.nextBool();
    switch (kind) {
      case 0:
        final a = 2 + _random.nextInt(9);
        final b = 2 + _random.nextInt(9);
        final s = truth ? a + b : a + b + (_random.nextBool() ? 1 : -1) * (1 + _random.nextInt(2));
        return ('$a+$b=$s', true, s == a + b, '$a+$b=${a + b}라서 ${s == a + b ? '참' : '거짓'}이야.');
      case 1:
        final primes = [2, 3, 5, 7, 11, 13, 17, 19, 23];
        final composites = [4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 21, 25];
        final n = truth
            ? primes[_random.nextInt(primes.length)]
            : composites[_random.nextInt(composites.length)];
        return ('$n은 소수이다.', true, _isPrimeN(n), '$n은 ${_isPrimeN(n) ? '약수가 1과 자기 자신뿐이라 소수야' : '1과 자기 자신 말고도 약수가 있어서 소수가 아니야'}.');
      case 2:
        final k = 2 + _random.nextInt(6);
        final n = truth ? k * (2 + _random.nextInt(6)) : k * (2 + _random.nextInt(6)) + 1;
        return ('$n은 $k의 배수이다.', true, n % k == 0, '$n÷$k의 나머지가 ${n % k}라서 ${n % k == 0 ? '참' : '거짓'}이야.');
      case 3:
        final a = 2 + _random.nextInt(9);
        final b = truth ? a * a : a * a + (_random.nextBool() ? 1 : -1) * (1 + _random.nextInt(3));
        return ('$a²=$b', true, b == a * a, '$a²=${a * a}라서 ${b == a * a ? '참' : '거짓'}이야.');
      case 4:
        final n = [6, 8, 10, 12, 15, 16, 18, 20][_random.nextInt(8)];
        final c = _divisorsOf(n).length;
        final shown = truth ? c : c + (_random.nextBool() ? 1 : -1);
        return ('$n의 양의 약수는 $shown개이다.', true, shown == c, '$n의 약수는 ${_joinNums(_divisorsOf(n))}로 $c개라서 ${shown == c ? '참' : '거짓'}이야.');
      default:
        final r = 2 + _random.nextInt(9);
        final shown = truth ? r : r + (_random.nextBool() ? 1 : -1);
        return ('√${r * r}=$shown', true, shown == r, '√${r * r}=$r라서 ${shown == r ? '참' : '거짓'}이야.');
    }
  }

  (String, bool, bool, String) _genNonProposition() {
    final k = 2 + _random.nextInt(7);
    final bank = <(String, String)>[
      ('x+$k=${k + 4}', '문자 x에 따라 참거짓이 달라지는 조건이야.'),
      ('x는 $k의 배수이다.', 'x가 정해지지 않아서 조건이야.'),
      ('x²≥$k', 'x에 따라 참거짓이 갈리는 조건이야.'),
      ('$k는 큰 수이다.', '‘크다’의 기준이 없어서 참거짓을 정할 수 없어.'),
      ('수학은 재미있다.', '재미는 사람마다 달라서 참거짓을 정할 수 없어.'),
      ('이 꽃은 아름답다.', '아름다움의 기준이 달라서 참거짓을 정할 수 없어.'),
      ('x는 $k보다 작다.', 'x에 따라 참거짓이 갈리는 조건이야.'),
      ('문을 닫아라.', '명령문이라 참거짓을 따질 수 없어.'),
      ('2x−$k는 짝수이다.', 'x에 따라 참거짓이 갈리는 조건이야.'),
      ('$k에 가까운 수', '문장이 아니고 기준도 모호해서 참거짓을 정할 수 없어.'),
    ];
    final t = bank[_random.nextInt(bank.length)];
    return (t.$1, false, false, t.$2);
  }

  MathProblem _prop01CountProp() {
    final items = <(String, bool, bool, String)>[];
    final texts = <String>{};
    while (items.length < 4) {
      final it = _random.nextInt(5) < 3 ? _genProposition() : _genNonProposition();
      if (texts.add(it.$1)) items.add(it);
    }
    final count = items.where((e) => e.$2).length;
    const names = ['(가)', '(나)', '(다)', '(라)'];
    final lines = [for (var i = 0; i < 4; i++) '${names[i]} ${items[i].$1}'].join('\n');
    final why = [for (var i = 0; i < 4; i++) '${names[i]}는 ${items[i].$2 ? '명제' : '명제가 아니'}야. ${items[i].$4}'].join(' ');
    return _mc(
      stem: '다음 (가)~(라) 중 명제인 것의 개수는?\n$lines',
      options: _intOptions(count, [count + 1, count - 1, 4 - count, 2]),
      correctIndex: 0,
      explanation: _story('참거짓이 하나로 정해지는지', why),
      hint: '참인지 거짓인지 하나로 정해지면 명제야. 거짓이어도 명제야.',
    );
  }

  MathProblem _prop01CountTrue() {
    final items = <(String, bool, bool, String)>[];
    final texts = <String>{};
    while (items.length < 4) {
      final it = _genProposition();
      if (texts.add(it.$1)) items.add(it);
    }
    final count = items.where((e) => e.$3).length;
    const names = ['(가)', '(나)', '(다)', '(라)'];
    final lines = [for (var i = 0; i < 4; i++) '${names[i]} ${items[i].$1}'].join('\n');
    final why = [for (var i = 0; i < 4; i++) '${names[i]} ${items[i].$4}'].join(' ');
    return _mc(
      stem: '다음 (가)~(라) 중 참인 명제의 개수는?\n$lines',
      options: _intOptions(count, [count + 1, count - 1, 4 - count, 2]),
      correctIndex: 0,
      explanation: _story('하나씩 계산해서 확인', why),
      hint: '식이 맞는지 직접 계산해서 참거짓을 정해.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 02 심화 · 진리집합
  // ══════════════════════════════════════════════════════════

  /// 조건 종류와 파라미터로 (문장, 판정 함수)를 만든다.
  (String, bool Function(int)) _truthCond(int kind, int p) {
    switch (kind) {
      case 0:
        return ('x는 $p의 배수', (x) => x % p == 0);
      case 1:
        return ('x>$p', (x) => x > p);
      case 2:
        return ('x≥$p', (x) => x >= p);
      case 3:
        return ('x<$p', (x) => x < p);
      case 4:
        return ('x≤$p', (x) => x <= p);
      case 5:
        return ('x²≥$p', (x) => x * x >= p);
      case 6:
        return ('x는 $p의 약수', (x) => p % x == 0);
      default:
        return ('$p≤x≤${p + 3}', (x) => x >= p && x <= p + 3);
    }
  }

  int _truthParam(int kind) {
    switch (kind) {
      case 0:
        return 2 + _random.nextInt(4);
      case 5:
        return 4 + _random.nextInt(30);
      case 6:
        return [6, 8, 9, 10, 12][_random.nextInt(5)];
      default:
        return 2 + _random.nextInt(7);
    }
  }

  MathProblem _prop02TruthRoster() {
    final n = 8 + _random.nextInt(7);
    final kind = _random.nextInt(8);
    final p = _truthParam(kind);
    final u = [for (var x = 1; x <= n; x++) x];
    final good = [for (final x in u) if (_truthCond(kind, p).$2(x)) x];
    if (good.isEmpty || good.length == n) return _prop02TruthRoster();
    final wrongs = <List<int>>[
      for (final d in [1, -1, 2])
        [for (final x in u) if (_truthCond(kind, p + d).$2(x)) x],
      [for (final x in u) if (!_truthCond(kind, p).$2(x)) x],
    ].where((w) => w.isNotEmpty).toList();
    return _setChoice(
      stem: '전체집합 U = {x | x는 $n 이하의 자연수} 에서 조건 p: ${_truthCond(kind, p).$1} 의 진리집합은?',
      correct: good,
      wrongs: wrongs,
      explanation: _story(
        '하나씩 넣어 보기',
        'U의 원소 1부터 $n까지를 조건에 넣어서 참이 되는 것만 모으면 ${_setLit(good)}이야. '
            '진리집합은 U 안에서 조건을 참이 되게 하는 원소들의 모임이야.',
      ),
      hint: '1부터 차례로 넣어서 참이 되는 것만 골라.',
    );
  }

  MathProblem _prop02Combine() {
    final n = 8 + _random.nextInt(7);
    final k1 = _random.nextInt(8);
    var k2 = _random.nextInt(8);
    if (k2 == k1) k2 = (k2 + 1) % 8;
    final p1 = _truthParam(k1);
    final p2 = _truthParam(k2);
    final u = [for (var x = 1; x <= n; x++) x];
    final c1 = _truthCond(k1, p1);
    final c2 = _truthCond(k2, p2);
    final bp = [for (final x in u) c1.$2(x)];
    final bq = [for (final x in u) c2.$2(x)];
    List<int> make(bool Function(bool, bool) f) => [
      for (var i = 0; i < n; i++)
        if (f(bp[i], bq[i])) u[i],
    ];
    final forms = <(String, bool Function(bool, bool))>[
      ('p 그리고 q', (a, b) => a && b),
      ('p 또는 q', (a, b) => a || b),
      ('∼p 그리고 q', (a, b) => !a && b),
      ('p 그리고 ∼q', (a, b) => a && !b),
      ('∼p', (a, b) => !a),
    ];
    final f = forms[_random.nextInt(forms.length)];
    final good = make(f.$2);
    if (good.isEmpty) return _prop02Combine();
    final wrongs = [
      for (final o in forms)
        if (o.$1 != f.$1) make(o.$2),
    ].where((w) => w.isNotEmpty).toList();
    final pSet = make((a, b) => a);
    final qSet = make((a, b) => b);
    return _setChoice(
      stem:
          '전체집합 U = {x | x는 $n 이하의 자연수} 에서 p: ${c1.$1}, q: ${c2.$1} 일 때, 조건 “${f.$1}” 의 진리집합은?',
      correct: good,
      wrongs: wrongs,
      explanation: _story(
        '진리집합의 연산',
        'p의 진리집합은 P=${_lit0(pSet)}, q의 진리집합은 Q=${_lit0(qSet)}이야. '
            '“그리고”는 교집합, “또는”은 합집합, ∼p는 여집합에 해당해. '
            '그래서 “${f.$1}”의 진리집합은 ${_setLit(good)}이야.',
      ),
      hint: '먼저 P, Q를 구하고, 그리고=∩, 또는=∪, ∼=여집합.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 03 심화 · 모든/어떤과 정수 범위 · 반례 개수
  // ══════════════════════════════════════════════════════════

  MathProblem _prop03BoundK() {
    final size = 3 + _random.nextInt(2);
    final u = _distinctInts(size, lo: -3, hi: 9)..sort();
    final forall = _random.nextBool();
    final m = 1 + _random.nextInt(4);
    final lhsKind = _random.nextInt(3);
    final op = _random.nextInt(4);
    int lhs(int x) => lhsKind == 0 ? x : (lhsKind == 1 ? x * x : x + m);
    final lhsText = lhsKind == 0 ? 'x' : (lhsKind == 1 ? 'x²' : 'x+$m');
    const opText = ['>', '≥', '<', '≤'];
    bool cmp(int l, int k) => switch (op) {
      0 => l > k,
      1 => l >= k,
      2 => l < k,
      _ => l <= k,
    };
    bool truth(int k, bool fa) =>
        fa ? u.every((x) => cmp(lhs(x), k)) : u.any((x) => cmp(lhs(x), k));
    final range = [for (var k = -40; k <= 120; k++) k];
    List<int> trueKs(bool fa) => [for (final k in range) if (truth(k, fa)) k];
    final t = trueKs(forall);
    final other = trueKs(!forall);
    if (t.isEmpty || other.isEmpty) return _prop03BoundK();
    final lowerSide = op >= 2;
    final wantMax = t.first == range.first && t.last != range.last;
    final wantMin = t.last == range.last && t.first != range.first;
    if (!wantMax && !wantMin) return _prop03BoundK();
    if (other.first == range.first && other.last == range.last) {
      return _prop03BoundK();
    }
    final ans = wantMax ? t.last : t.first;
    final otherAns = other.first == range.first ? other.last : other.first;
    if (ans == otherAns) return _prop03BoundK();
    final quant = forall ? '모든' : '어떤';
    return _mc(
      stem:
          'U = ${_setLit(u)} 일 때, 명제 “$quant x∈U 에 대하여 $lhsText ${opText[op]} k” 가 참이 되도록 하는 정수 k의 ${wantMax ? '최댓값' : '최솟값'}은?',
      options: _intOptions(ans, [otherAns, ans + 1, ans - 1, lowerSide ? ans + 2 : ans - 2]),
      correctIndex: 0,
      explanation: _story(
        forall ? '모든 x에서 성립' : '하나만 성립하면 돼',
        '${forall ? '모든 원소에서 성립해야 하니까 가장 까다로운 원소를 기준으로 k를 잡아.' : '어떤 한 원소에서만 성립해도 되니까 가장 유리한 원소를 기준으로 k를 잡아.'} '
            'U의 원소를 $lhsText에 넣은 값은 ${_joinNums([for (final x in u) lhs(x)])}이야. '
            '이 값들과 k를 ${opText[op]}로 비교해서 따져 보면 k의 ${wantMax ? '최댓값' : '최솟값'}은 $ans야.',
      ),
      hint: '${forall ? '모든' : '어떤'}이 붙으면 어느 원소가 기준이 되는지 먼저 정해.',
    );
  }

  MathProblem _prop03CounterexCount() {
    final size = 5 + _random.nextInt(3);
    final u = _distinctInts(size, lo: 1, hi: 15)..sort();
    final kind = _random.nextInt(3);
    final k = 2 + _random.nextInt(4);
    late final String text;
    late final bool Function(int) pred;
    switch (kind) {
      case 0:
        text = 'x는 $k의 배수이다';
        pred = (x) => x % k == 0;
      case 1:
        final t = 3 + _random.nextInt(6);
        text = 'x>$t';
        pred = (x) => x > t;
      default:
        text = 'x는 홀수이다';
        pred = (x) => x.isOdd;
    }
    final bad = [for (final x in u) if (!pred(x)) x];
    if (bad.isEmpty || bad.length == size) return _prop03CounterexCount();
    final cnt = bad.length;
    return _mc(
      stem: 'U = ${_setLit(u)} 일 때, 명제 “모든 x∈U 에 대하여 $text” 의 반례가 되는 원소는 모두 몇 개인가?',
      options: _intOptions(cnt, [size - cnt, cnt + 1, cnt - 1, size]),
      correctIndex: 0,
      explanation: _story(
        '반례 찾기',
        '반례는 조건을 만족하지 않는 U의 원소야. 하나씩 넣어 보면 ${_joinNums(bad)}가 조건을 만족하지 않아. '
            '모두 $cnt개야. 반례가 하나라도 있으면 이 명제는 거짓이야.',
      ),
      hint: '조건이 거짓이 되는 원소만 세어.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 04 심화 · 부정
  // ══════════════════════════════════════════════════════════

  String _negOp(String op) => switch (op) {
    '>' => '≤',
    '≥' => '<',
    '<' => '≥',
    '≤' => '>',
    '=' => '≠',
    _ => '=',
  };

  MathProblem _prop04NegCompound() {
    const ops = ['>', '≥', '<', '≤'];
    final o1 = ops[_random.nextInt(4)];
    final o2 = ops[_random.nextInt(4)];
    final c1 = -3 + _random.nextInt(9);
    var c2 = -3 + _random.nextInt(9);
    if (c1 == c2) c2 = c2 + 1;
    final isOr = _random.nextBool();
    final withQuant = _random.nextBool();
    final forall = _random.nextBool();
    String atom(String o, int c) => 'x$o${_num(c)}';
    String conn(bool or) => or ? '또는' : '그리고';
    String body(String a, String b, bool or) => '$a ${conn(or)} $b';
    final pText = body(atom(o1, c1), atom(o2, c2), isOr);
    final correctBody = body(atom(_negOp(o1), c1), atom(_negOp(o2), c2), !isOr);
    final wrongBodies = <String>[
      body(atom(_negOp(o1), c1), atom(_negOp(o2), c2), isOr),
      body(atom(o1, c1), atom(o2, c2), !isOr),
      body(atom(_negOp(o1), c1), atom(o2, c2), !isOr),
    ];
    if (!withQuant) {
      final opts = ['“$correctBody”', for (final w in wrongBodies) '“$w”'];
      if (opts.toSet().length != 4) return _prop04NegCompound();
      return _mc(
        stem: '조건 p: $pText 의 부정 ∼p 는?',
        options: opts,
        correctIndex: 0,
        explanation: _story(
          '드모르간',
          '“${conn(isOr)}”의 부정은 “${conn(!isOr)}”로 바꾸고, 각각의 부등호도 반대로 바꿔. '
              '${atom(o1, c1)}의 부정은 ${atom(_negOp(o1), c1)}, ${atom(o2, c2)}의 부정은 ${atom(_negOp(o2), c2)}야. '
              '그래서 ∼p: $correctBody 이야.',
        ),
        hint: '또는 ↔ 그리고, 부등호도 반대로.',
      );
    }
    final q1 = forall ? '모든' : '어떤';
    final q2 = forall ? '어떤' : '모든';
    String full(String q, String b) => '“$q 실수 x에 대하여 $b”';
    final opts = [
      full(q2, correctBody),
      full(q2, wrongBodies[0]),
      full(q1, correctBody),
      full(q2, wrongBodies[1]),
    ];
    if (opts.toSet().length != 4) return _prop04NegCompound();
    return _mc(
      stem: '명제 “$q1 실수 x에 대하여 $pText” 의 부정은?',
      options: opts,
      correctIndex: 0,
      explanation: _story(
        '모든·어떤과 드모르간',
        '“$q1”은 “$q2”로 바꾸고, “${conn(isOr)}”은 “${conn(!isOr)}”로 바꾸고, 부등호는 반대로 바꿔. '
            '그래서 부정은 ${full(q2, correctBody)}야.',
      ),
      hint: '모든 ↔ 어떤, 또는 ↔ 그리고, 부등호 반대.',
    );
  }

  MathProblem _prop04NegBound() {
    final size = 3 + _random.nextInt(2);
    final u = _distinctInts(size, lo: -3, hi: 9)..sort();
    final forall = _random.nextBool();
    final op = _random.nextInt(4);
    const opText = ['>', '≥', '<', '≤'];
    bool cmp(int x, int k) => switch (op) {
      0 => x > k,
      1 => x >= k,
      2 => x < k,
      _ => x <= k,
    };
    bool p(int k) => forall ? u.every((x) => cmp(x, k)) : u.any((x) => cmp(x, k));
    final range = [for (var k = -30; k <= 40; k++) k];
    final negTrue = [for (final k in range) if (!p(k)) k];
    final pTrue = [for (final k in range) if (p(k)) k];
    if (negTrue.isEmpty || pTrue.isEmpty) return _prop04NegBound();
    final wantMax = negTrue.first == range.first;
    if (!wantMax && negTrue.last != range.last) return _prop04NegBound();
    if (wantMax && negTrue.last == range.last) return _prop04NegBound();
    final ans = wantMax ? negTrue.last : negTrue.first;
    final pAns = pTrue.first == range.first ? pTrue.last : pTrue.first;
    final quant = forall ? '모든' : '어떤';
    final negQuant = forall ? '어떤' : '모든';
    return _mc(
      stem:
          'U = ${_setLit(u)} 일 때, 명제 p: “$quant x∈U 에 대하여 x ${opText[op]} k” 의 부정 ∼p 가 참이 되도록 하는 정수 k의 ${wantMax ? '최댓값' : '최솟값'}은?',
      options: _intOptions(ans, [pAns, ans + 1, ans - 1, pAns + (pAns > ans ? 1 : -1)]),
      correctIndex: 0,
      explanation: _story(
        '부정을 먼저 쓰기',
        '∼p는 “$negQuant x∈U 에 대하여 x ${_negOp(opText[op])} k”야. '
            'U의 원소는 ${_joinNums(u)}이니까, 이 부정이 참이 되는 k를 따져 보면 k의 ${wantMax ? '최댓값' : '최솟값'}은 $ans야.',
      ),
      hint: '먼저 ∼p를 쓰고, 그 명제가 참이 되는 k를 찾아.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 05 심화 · 수치 명제의 역·이·대우
  // ══════════════════════════════════════════════════════════

  MathProblem _prop05NumForms() {
    final k = 2 + _random.nextInt(6);
    final kk = k * k;
    final a = 1 + _random.nextInt(4);
    final b = a + 1 + _random.nextInt(4);
    // (명제, 원래 참, 역 참, 원래 이유, 역 이유)
    final bank = <(String, bool, bool, String, String)>[
      ('x=$k 이면 x²=$kk 이다', true, false, 'x=$k이면 x²=$kk라서 참이야.', 'x²=$kk이어도 x=−$k일 수 있어서 거짓이야. 반례는 x=−$k야.'),
      ('x>$k 이면 x>${k - 1} 이다', true, false, '$k보다 크면 ${k - 1}보다도 커서 참이야.', 'x=${k - 1}.5는 x>${k - 1}이지만 x>$k가 아니라서 거짓이야.'),
      ('x가 ${2 * k}의 배수이면 x는 $k의 배수이다', true, false, '${2 * k}의 배수는 $k의 배수이기도 해서 참이야.', '$k는 $k의 배수지만 ${2 * k}의 배수가 아니라서 거짓이야.'),
      ('x²−${a + b}x+${a * b}=0 이면 x=$a 또는 x=$b 이다', true, true, '인수분해하면 (x−$a)(x−$b)=0이라 참이야.', 'x=$a나 x=$b를 넣으면 식이 0이 되어 참이야.'),
      ('x>$k 이면 x²>$kk 이다', true, false, 'x>$k>0이면 제곱해도 커져서 참이야.', 'x=−${k + 1}이면 x²>$kk지만 x>$k가 아니라서 거짓이야.'),
      ('x²>$kk 이면 x>$k 이다', false, true, 'x=−${k + 1}이면 x²>$kk지만 x>$k가 아니라서 거짓이야.', 'x>$k이면 x²>$kk라서 참이야.'),
      ('x<$k 이면 x²<$kk 이다', false, true, 'x=−${k + 1}이면 x<$k지만 x²<$kk가 아니라서 거짓이야.', 'x²<$kk이면 −$k<x<$k라서 x<$k가 돼. 참이야.'),
      ('x=$k 또는 x=−$k 이면 x²=$kk 이다', true, true, '$k도 −$k도 제곱하면 $kk라서 참이야.', 'x²=$kk이면 x=$k 또는 x=−$k라서 참이야.'),
      ('x가 $k의 배수이면 x는 ${2 * k}의 배수이다', false, true, '$k는 $k의 배수지만 ${2 * k}의 배수가 아니라서 거짓이야.', '${2 * k}의 배수이면 $k의 배수라서 참이야.'),
      ('x²=$kk 이면 x=$k 이다', false, true, 'x=−$k도 x²=$kk라서 거짓이야.', 'x=$k이면 x²=$kk라서 참이야.'),
    ];
    final t = bank[_random.nextInt(bank.length)];
    final o = t.$2;
    final c = t.$3;
    const opts = ['대우만', '역과 이만', '역, 이, 대우 모두', '없음'];
    final correct = o && c ? 2 : (o ? 0 : (c ? 1 : 3));
    return _mc(
      stem: '명제 “${t.$1}” 의 역, 이, 대우 중 참인 것을 모두 고른 것은?',
      options: opts,
      correctIndex: correct,
      explanation: _story(
        '원래 명제와 역으로 판단',
        '원래 명제: ${t.$4} 역: ${t.$5} '
            '대우는 원래 명제와 참거짓이 같고, 이는 역과 참거짓이 같아. '
            '그래서 참인 것은 “${opts[correct]}”야.',
      ),
      hint: '대우는 원래 명제와, 이는 역과 참거짓이 같아.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 06 심화 · 충분·필요 판별 · 범위
  // ══════════════════════════════════════════════════════════

  static final List<double> _gridXs = [
    for (var t = -160; t <= 160; t++) t / 2,
  ];

  MathProblem _prop06Param() {
    final k = 2 + _random.nextInt(6);
    final s = 1 + _random.nextInt(3);
    final kind = _random.nextInt(10);
    late final String p;
    late final String q;
    late final bool Function(double) fp;
    late final bool Function(double) fq;
    switch (kind) {
      case 0:
        p = 'x=$k';
        q = 'x²=${k * k}';
        fp = (x) => x == k;
        fq = (x) => x * x == k * k;
      case 1:
        p = 'x>$k';
        q = 'x²>${k * k}';
        fp = (x) => x > k;
        fq = (x) => x * x > k * k;
      case 2:
        p = '|x|<$k';
        q = 'x<$k';
        fp = (x) => x.abs() < k;
        fq = (x) => x < k;
      case 3:
        p = 'x(x−$k)=0';
        q = 'x=$k';
        fp = (x) => x * (x - k) == 0;
        fq = (x) => x == k;
      case 4:
        p = '(x−$k)²=0';
        q = 'x=$k';
        fp = (x) => (x - k) * (x - k) == 0;
        fq = (x) => x == k;
      case 5:
        p = 'x>$k';
        q = 'x>${k - s}';
        fp = (x) => x > k;
        fq = (x) => x > k - s;
      case 6:
        p = '0<x<$k';
        q = 'x<$k';
        fp = (x) => x > 0 && x < k;
        fq = (x) => x < k;
      case 7:
        p = 'x≥$k';
        q = 'x>${k + s}';
        fp = (x) => x >= k;
        fq = (x) => x > k + s;
      case 8:
        p = 'x²≤${k * k}';
        q = '|x|≤$k';
        fp = (x) => x * x <= k * k;
        fq = (x) => x.abs() <= k;
      default:
        p = 'x<$k';
        q = 'x<${k + s}';
        fp = (x) => x < k;
        fq = (x) => x < k + s;
    }
    final pq = _gridXs.every((x) => !fp(x) || fq(x));
    final qp = _gridXs.every((x) => !fq(x) || fp(x));
    const opts = ['충분조건이지만 필요조건은 아님', '필요조건이지만 충분조건은 아님', '필요충분조건', '충분조건도 필요조건도 아님'];
    final correct = pq && qp ? 2 : (pq ? 0 : (qp ? 1 : 3));
    return _mc(
      stem: 'p: $p, q: $q 일 때, p는 q이기 위한 무슨 조건인가?',
      options: opts,
      correctIndex: correct,
      explanation: _story(
        '진리집합의 포함 관계',
        'p의 진리집합을 P, q의 진리집합을 Q라 하자. '
            '${pq ? 'P가 Q 안에 들어가니까 p⇒q가 참이야. ' : 'P가 Q 안에 다 들어가지 않으니까 p⇒q는 거짓이야. '}'
            '${qp ? 'Q가 P 안에 들어가니까 q⇒p도 참이야. ' : 'Q가 P 안에 다 들어가지 않으니까 q⇒p는 거짓이야. '}'
            '그래서 정답은 “${opts[correct]}”야.',
      ),
      hint: '수직선에 P와 Q를 그려서 어느 쪽이 안에 들어가는지 봐.',
    );
  }

  MathProblem _prop06Range() {
    final lower = _random.nextBool();
    final suff = _random.nextBool();
    final m = -4 + _random.nextInt(11);
    final o1 = lower ? (_random.nextBool() ? '>' : '≥') : (_random.nextBool() ? '<' : '≤');
    final o2 = lower ? (_random.nextBool() ? '>' : '≥') : (_random.nextBool() ? '<' : '≤');
    bool test(String op, double x, num c) => switch (op) {
      '>' => x > c,
      '≥' => x >= c,
      '<' => x < c,
      _ => x <= c,
    };
    bool holds(int a) {
      for (final x in _gridXs) {
        final inP = test(o1, x, a);
        final inQ = test(o2, x, m);
        if (suff && inP && !inQ) return false;
        if (!suff && inQ && !inP) return false;
      }
      return true;
    }
    final good = [for (var a = -30; a <= 30; a++) if (holds(a)) a];
    if (good.isEmpty) return _prop06Range();
    final wantMin = good.last == 30 && good.first != -30;
    final wantMax = good.first == -30 && good.last != 30;
    if (!wantMin && !wantMax) return _prop06Range();
    final ans = wantMin ? good.first : good.last;
    final condName = suff ? '충분조건' : '필요조건';
    return _mc(
      stem: '조건 p: x${o1}a, q: x$o2${_num(m)} 에 대하여 p가 q이기 위한 $condName이 되도록 하는 정수 a의 ${wantMin ? '최솟값' : '최댓값'}은?',
      options: _intOptions(ans, [m, ans + 1, ans - 1, -ans]),
      correctIndex: 0,
      explanation: _story(
        suff ? 'P ⊂ Q' : 'Q ⊂ P',
        '${suff ? 'p가 q이기 위한 충분조건이면 p⇒q라서 P⊂Q여야 해.' : 'p가 q이기 위한 필요조건이면 q⇒p라서 Q⊂P여야 해.'} '
            '수직선에 P와 Q를 그리고 끝점의 등호까지 따져 보면, 조건을 만족하는 정수 a의 ${wantMin ? '최솟값' : '최댓값'}은 $ans야.',
      ),
      hint: '${suff ? '충분조건은 P⊂Q' : '필요조건은 Q⊂P'}. 끝점의 등호를 꼭 확인해.',
    );
  }

  MathProblem _prop06SetTruth() {
    final base = _distinctInts(3 + _random.nextInt(2), lo: 1, hi: 8)..sort();
    final extra = _outsiders(base, 2 + _random.nextInt(2)).where((v) => v <= 9).toList();
    if (extra.isEmpty) return _prop06SetTruth();
    final rel = _random.nextInt(4);
    late final List<int> pSet;
    late final List<int> qSet;
    switch (rel) {
      case 0:
        pSet = base;
        qSet = [...base, ...extra]..sort();
      case 1:
        pSet = [...base, ...extra]..sort();
        qSet = base;
      case 2:
        pSet = base;
        qSet = base;
      default:
        pSet = [...base, extra.first]..sort();
        qSet = [...base.take(base.length - 1), ...extra.skip(extra.length > 1 ? 1 : 0).take(1).where((v) => v != extra.first), 10]..sort();
    }
    final pq = pSet.every(qSet.contains);
    final qp = qSet.every(pSet.contains);
    const opts = ['충분조건이지만 필요조건은 아님', '필요조건이지만 충분조건은 아님', '필요충분조건', '충분조건도 필요조건도 아님'];
    final correct = pq && qp ? 2 : (pq ? 0 : (qp ? 1 : 3));
    return _mc(
      stem: '조건 p, q의 진리집합이 P = ${_setLit(pSet)}, Q = ${_setLit(qSet)} 일 때, p는 q이기 위한 무슨 조건인가?',
      options: opts,
      correctIndex: correct,
      explanation: _story(
        '포함 관계 보기',
        '${pq ? 'P의 원소가 전부 Q에 있으니까 P⊂Q, 즉 p⇒q야. ' : 'P의 원소 중 Q에 없는 것이 있으니까 p⇒q는 거짓이야. '}'
            '${qp ? 'Q의 원소가 전부 P에 있으니까 Q⊂P, 즉 q⇒p야. ' : 'Q의 원소 중 P에 없는 것이 있으니까 q⇒p는 거짓이야. '}'
            '그래서 정답은 “${opts[correct]}”야.',
      ),
      hint: 'P⊂Q면 충분, Q⊂P면 필요, 둘 다면 필요충분.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // 명제 07 심화 · 대우·귀류 증명 빈칸
  // ══════════════════════════════════════════════════════════

  MathProblem _prop07BlankContra() {
    final m = [2, 3, 5, 7, 11, 13][_random.nextInt(6)];
    final kind = _random.nextInt(3);
    final head =
        '명제 “자연수 n에 대하여 n²이 $m의 배수이면 n은 $m의 배수이다” 를 대우를 이용하여 증명하는 과정이다.';
    if (kind == 0) {
      return _mc(
        stem: '$head\n대우: (가) 를 증명하면 된다. (가)에 알맞은 것은?',
        options: [
          'n이 $m의 배수가 아니면 n²은 $m의 배수가 아니다',
          'n이 $m의 배수이면 n²은 $m의 배수이다',
          'n²이 $m의 배수가 아니면 n은 $m의 배수가 아니다',
          'n이 $m의 배수이면 n²은 $m의 배수가 아니다',
        ],
        correctIndex: 0,
        explanation: _story(
          '대우 쓰기',
          '“p이면 q이다”의 대우는 “∼q이면 ∼p이다”야. '
              'p: n²이 $m의 배수, q: n이 $m의 배수니까 대우는 “n이 $m의 배수가 아니면 n²은 $m의 배수가 아니다”야.',
        ),
        hint: '가정과 결론을 바꾸고 둘 다 부정해.',
      );
    }
    if (kind == 1) {
      return _mc(
        stem:
            '$head\nn이 $m의 배수가 아니면 n=${m}k+r (k는 정수, 1≤r≤${m - 1}) 로 놓을 수 있다. '
            '이때 n² = (나) 이다. (나)에 알맞은 것은?',
        options: [
          '$m(${m}k²+2kr)+r²',
          '$m(${m}k²+kr)+r²',
          '$m²k²+r²',
          '$m(${m}k²+2kr)',
        ],
        correctIndex: 0,
        explanation: _story(
          '완전제곱 전개',
          '(${m}k+r)²=$m²k²+2·$m·k·r+r²야. 앞의 두 항에서 $m을 묶으면 $m(${m}k²+2kr)+r²이야.',
        ),
        hint: '(a+b)²=a²+2ab+b² 로 전개하고 $m으로 묶어.',
      );
    }
    return _mc(
      stem:
          '$head\nn²=$m(${m}k²+2kr)+r² 에서 $m은 소수이고 1≤r≤${m - 1}이므로 r²은 $m의 배수가 아니다. '
          '따라서 n²은 (다) 이다. (다)에 알맞은 것은?',
      options: ['$m의 배수가 아니다', '$m의 배수이다', '$m²의 배수이다', '짝수이다'],
      correctIndex: 0,
      explanation: _story(
        '나머지 보기',
        '$m(${m}k²+2kr)은 $m의 배수고 r²은 $m의 배수가 아니야. 그러니 합 n²은 $m으로 나눈 나머지가 r²의 나머지와 같아서 $m의 배수가 아니야.',
      ),
      hint: '(m의 배수)+(m의 배수가 아닌 수)는 m의 배수가 아니야.',
    );
  }

  MathProblem _prop07BlankSum() {
    final t = 2 + _random.nextInt(19);
    final s = 2 * t;
    final head = '명제 “두 실수 a, b 에 대하여 a+b≥$s 이면 a≥$t 또는 b≥$t 이다” 를 대우를 이용하여 증명하는 과정이다.';
    if (_random.nextBool()) {
      return _mc(
        stem: '$head\n대우: (가) 를 증명하면 된다. (가)에 알맞은 것은?',
        options: [
          'a<$t 이고 b<$t 이면 a+b<$s 이다',
          'a<$t 또는 b<$t 이면 a+b<$s 이다',
          'a≥$t 또는 b≥$t 이면 a+b≥$s 이다',
          'a+b<$s 이면 a<$t 이고 b<$t 이다',
        ],
        correctIndex: 0,
        explanation: _story(
          '대우 쓰기',
          '결론 “a≥$t 또는 b≥$t”의 부정은 “a<$t 이고 b<$t”야(또는 ↔ 그리고). '
              '가정 “a+b≥$s”의 부정은 “a+b<$s”야. 이 둘을 바꿔 놓은 것이 대우야.',
        ),
        hint: '결론의 부정이 새 가정, 가정의 부정이 새 결론.',
      );
    }
    return _mc(
      stem: '$head\na<$t, b<$t 이면 a+b < $t+$t = (나) 이다. (나)에 알맞은 수는?',
      options: _intOptions(s, [t, s + t, s + 2, s - 2]),
      correctIndex: 0,
      explanation: _story(
        '부등식 더하기',
        'a<$t, b<$t 를 변끼리 더하면 a+b<$t+$t야. $t+$t=$s라서 (나)는 $s야.',
      ),
      hint: '같은 방향의 부등식은 변끼리 더할 수 있어.',
    );
  }

  MathProblem _prop07BlankIrr() {
    final p = [2, 3, 5, 7, 11, 13][_random.nextInt(6)];
    final kind = _random.nextInt(3);
    final head = '“√$p는 무리수이다” 를 귀류법으로 증명하는 과정이다.';
    if (kind == 0) {
      return _mc(
        stem: '$head\n(가) 라고 가정하자. (가)에 알맞은 것은?',
        options: ['√$p가 유리수이다', '√$p가 무리수이다', '$p가 합성수이다', '√$p가 자연수이다'],
        correctIndex: 0,
        explanation: _story(
          '귀류법의 시작',
          '귀류법은 증명하려는 결론이 거짓이라고 가정해. “무리수이다”의 반대는 “유리수이다”야.',
        ),
        hint: '결론을 부정하는 것에서 시작해.',
      );
    }
    if (kind == 1) {
      return _mc(
        stem:
            '$head\n√$p=a/b (a, b는 서로소인 자연수) 로 놓으면 a²=${p}b²이다. 따라서 a는 $p의 배수이므로 a=${p}k 로 놓으면 '
            'b²=(나) 이다. (나)에 알맞은 것은?',
        options: ['${p}k²', '${p * p}k²', 'k²', '${p * p}k'],
        correctIndex: 0,
        explanation: _story(
          '대입해서 정리',
          'a=${p}k를 a²=${p}b²에 넣으면 ${p * p}k²=${p}b²야. 양변을 $p로 나누면 b²=${p}k²이야.',
        ),
        hint: 'a=${p}k를 a²=${p}b²에 대입해.',
      );
    }
    return _mc(
      stem:
          '$head\nb²=${p}k² 이므로 b도 $p의 배수이다. 그러면 a, b가 모두 $p의 배수가 되어 (다) 와 모순이다. (다)에 알맞은 것은?',
      options: ['a, b가 서로소라는 가정', '√$p가 유리수라는 가정', 'a가 자연수라는 사실', '$p가 소수라는 사실'],
      correctIndex: 0,
      explanation: _story(
        '모순 찾기',
        'a, b가 둘 다 $p의 배수면 공약수 $p가 있어서 서로소가 아니야. 처음에 서로소로 놓은 것과 부딪쳐.',
      ),
      hint: '둘 다 $p의 배수면 서로소일 수 있을까?',
    );
  }
}

class _WellDefinedExample {
  const _WellDefinedExample(this.text, this.isSet, this.why);

  final String text;
  final bool isSet;
  final String why;
}

const _wellDefinedYes = <_WellDefinedExample>[
  _WellDefinedExample('5의 약수', true, '1과 5로 대상이 정해져.'),
  _WellDefinedExample('10 이하의 양의 짝수', true, '2, 4, 6, 8, 10으로 정해져.'),
  _WellDefinedExample('한 반에서 가장 키가 큰 학생(동점 없음)', true, '동점이 없으니 그 반에서 한 명으로 특정돼.'),
  _WellDefinedExample('한 반에서 성적이 1등인 학생(동점 없음)', true, '한 명으로 특정돼.'),
  _WellDefinedExample('대한민국의 수도', true, '서울로 정해져.'),
  _WellDefinedExample('한글의 자음', true, 'ㄱ, ㄴ, ㄷ, … 으로 정해져.'),
  _WellDefinedExample('2의 배수인 정수', true, '짝수 전체로 기준이 분명해. 무한해도 집합이야.'),
  _WellDefinedExample('한 학급에서 키가 170cm 이상인 학생', true, '170cm라는 숫자가 기준이야.'),
  _WellDefinedExample('{1, 2, 3}의 원소', true, '1, 2, 3으로 정해져.'),
  _WellDefinedExample('12의 양의 약수', true, '1, 2, 3, 4, 6, 12로 정해져.'),
  _WellDefinedExample('한 자리 자연수', true, '1부터 9까지로 정해져.'),
  _WellDefinedExample('2022 개정 교육과정의 고등학교 공통 과목', true, '과목 목록이 정해져 있어.'),
];

const _wellDefinedNo = <_WellDefinedExample>[
  _WellDefinedExample('예쁜 사람의 모임', false, '‘예쁘다’는 사람마다 달라 특정할 수 없어.'),
  _WellDefinedExample('키 큰 학생의 모임', false, '‘크다’의 기준이 없어 누구를 넣을지 정해지지 않아.'),
  _WellDefinedExample('재미있는 책의 모임', false, '재미의 기준이 사람마다 달라.'),
  _WellDefinedExample('착한 사람의 모임', false, '‘착하다’는 애매해.'),
  _WellDefinedExample('큰 수의 모임', false, '얼마나 커야 ‘큰 수’인지 정해지지 않아.'),
  _WellDefinedExample('맛있는 음식의 모임', false, '맛의 기준이 사람마다 달라.'),
  _WellDefinedExample('훌륭한 선수의 모임', false, '훌륭함의 기준이 정해지지 않아.'),
  _WellDefinedExample('어려운 문제의 모임', false, '어려움의 기준이 사람마다 달라.'),
  _WellDefinedExample('좋은 친구의 모임', false, '‘좋다’는 애매해.'),
  _WellDefinedExample('적당한 온도의 모임', false, '적당함의 기준이 없어.'),
  _WellDefinedExample('유명한 사람의 모임', false, '유명함의 기준이 정해지지 않아.'),
  _WellDefinedExample('재미있는 영화의 모임', false, '재미의 기준이 사람마다 달라.'),
];

/// 대우·역·이 설명용 예시(원명제는 참, 역·이는 거짓).
class _Demo {
  const _Demo({
    required this.ifP,
    required this.ifNp,
    required this.ifQ,
    required this.ifNq,
    required this.p,
    required this.np,
    required this.q,
    required this.nq,
    required this.why,
  });

  final String ifP;
  final String ifNp;
  final String ifQ;
  final String ifNq;
  final String p;
  final String np;
  final String q;
  final String nq;
  final String why;

  String get orig => '$ifP $q';
  String get conv => '$ifQ $p';
  String get inv => '$ifNp $nq';
  String get contra => '$ifNq $np';
  String get mix => '$ifP $nq';
}
