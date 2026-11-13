import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 초등 교육과정 결손 유형 문제 생성기 (E-RND / E-MIX / E-TIME / E-UNIT / E-ANG / E-DATA).
class ElementaryCurriculumGapGenerator {
  List<MathProblem> generate(String levelId, int count) {
    if (!_handles(levelId)) return const [];
    if (levelId == 'E-ANG-01') return _angleClassifySet(count);
    return [for (var i = 0; i < count; i++) _one(levelId, i)];
  }

  bool _handles(String levelId) =>
      levelId.startsWith('E-RND-') ||
      levelId.startsWith('E-MIX-') ||
      levelId.startsWith('E-TIME-') ||
      levelId.startsWith('E-UNIT-') ||
      levelId.startsWith('E-ANG-') ||
      levelId.startsWith('E-DATA-');

  MathProblem _one(String levelId, int offset) {
    final r = Random(_seed(levelId) + offset * 97);
    return switch (levelId) {
      'E-RND-01' => _rangeWords(r),
      'E-RND-02' => _roundUp(r),
      'E-RND-03' => _roundDown(r),
      'E-RND-04' => _roundHalf(r),
      'E-RND-05' => _roundMixed(r),
      'E-MIX-01' => _mixedNoParen(r),
      'E-MIX-02' => _mixedWithParen(r),
      'E-MIX-03' => _mixedWord(r),
      'E-TIME-01' => _timeHourMin(r),
      'E-TIME-02' => _timeWithSec(r),
      'E-TIME-03' => _timeAfterBefore(r),
      'E-TIME-04' => _timeAddSub(r),
      'E-TIME-05' => _timeWord(r),
      'E-UNIT-01' => _unitLength(r),
      'E-UNIT-02' => _unitCapacity(r),
      'E-UNIT-03' => _unitMass(r),
      'E-UNIT-04' => _unitLengthOps(r),
      'E-UNIT-05' => _unitCapMassOps(r),
      'E-UNIT-06' => _unitWord(r),
      'E-ANG-02' => _angleSumDiff(r),
      'E-ANG-03' => _triangleAngleSum(r),
      'E-ANG-04' => _quadAngleSum(r),
      'E-ANG-05' => _perpParallel(r),
      'E-DATA-01' => _dataClassify(r),
      'E-DATA-02' => _dataTable(r),
      'E-DATA-03' => _dataBar(r),
      'E-DATA-04' => _dataLine(r),
      'E-DATA-05' => _dataMean(r),
      'E-DATA-06' => _likelihoodWords(r),
      'E-DATA-07' => _likelihoodFraction(r),
      'E-DATA-08' => _dataReview(r),
      _ => MathProblem(
        question: '지원되지 않는 레벨: $levelId',
        answer: '0',
        explanation: '',
      ),
    };
  }

  // ── E-RND ──

  MathProblem _rangeWords(Random r) {
    final base = 10 + r.nextInt(80);
    final kind = r.nextInt(4);
    // 0 이상 1 이하 2 초과 3 미만 — 포함 개수 또는 판정
    if (r.nextBool()) {
      final lo = base;
      final hi = base + 5 + r.nextInt(10);
      return switch (kind) {
        0 => MathProblem(
          question: '$lo 이상 $hi 이하인 자연수는 모두 몇 개인가요?',
          answer: '${hi - lo + 1}',
          explanation: '$lo부터 $hi까지 포함하므로 ${hi - lo + 1}개입니다.',
        ),
        1 => MathProblem(
          question: '$lo 초과 $hi 미만인 자연수는 모두 몇 개인가요?',
          answer: '${hi - lo - 1}',
          explanation: '초과·미만은 끝을 포함하지 않으므로 ${hi - lo - 1}개입니다.',
        ),
        2 => MathProblem(
          question: '$lo 이상 $hi 미만인 자연수는 모두 몇 개인가요?',
          answer: '${hi - lo}',
          explanation: '이상은 포함, 미만은 제외 → ${hi - lo}개입니다.',
        ),
        _ => MathProblem(
          question: '$lo 초과 $hi 이하인 자연수는 모두 몇 개인가요?',
          answer: '${hi - lo}',
          explanation: '초과는 제외, 이하는 포함 → ${hi - lo}개입니다.',
        ),
      };
    }
    final x = base + r.nextInt(5);
    final bound = base + 2;
    final labels = ['이상', '이하', '초과', '미만'];
    final ok = switch (kind) {
      0 => x >= bound,
      1 => x <= bound,
      2 => x > bound,
      _ => x < bound,
    };
    return MathProblem(
      question: '$x는 $bound ${labels[kind]}인가요? (O/X)',
      answer: ok ? 'O' : 'X',
      explanation: ok
          ? '$x는 $bound ${labels[kind]}에 해당합니다.'
          : '$x는 $bound ${labels[kind]}에 해당하지 않습니다.',
      isOxQuiz: true,
    );
  }

  int _roundPlace(Random r) => const [10, 100, 1000][r.nextInt(3)];

  int _roundSample(Random r, int place) => switch (place) {
        10 => 11 + r.nextInt(80),
        100 => 101 + r.nextInt(800),
        _ => 1001 + r.nextInt(8000),
      };

  String _placeUntil(int place) => switch (place) {
        10 => '십의 자리',
        100 => '백의 자리',
        1000 => '천의 자리',
        _ => '$place의 자리',
      };

  MathProblem _roundUp(Random r) {
    final place = _roundPlace(r);
    final n = _roundSample(r, place);
    final ans = ((n + place - 1) ~/ place) * place;
    return MathProblem(
      question:
          '${eulReul('$n')} 올림하여 ${_placeUntil(place)}까지 나타내면 얼마인가요?',
      answer: '$ans',
      explanation: '올림은 해당 자리 아래를 버리고 위를 한 칸 올립니다. $n → $ans',
    );
  }

  MathProblem _roundDown(Random r) {
    final place = _roundPlace(r);
    final n = _roundSample(r, place);
    final ans = (n ~/ place) * place;
    return MathProblem(
      question:
          '${eulReul('$n')} 버림하여 ${_placeUntil(place)}까지 나타내면 얼마인가요?',
      answer: '$ans',
      explanation: '버림은 해당 자리 아래를 버립니다. $n → $ans',
    );
  }

  MathProblem _roundHalf(Random r) {
    final place = _roundPlace(r);
    final n = _roundSample(r, place);
    final ans = ((n + place ~/ 2) ~/ place) * place;
    return MathProblem(
      question:
          '${eulReul('$n')} 반올림하여 ${_placeUntil(place)}까지 나타내면 얼마인가요?',
      answer: '$ans',
      explanation: '반올림: 아래 자리가 ${place ~/ 2} 이상이면 올리고, 아니면 버립니다. $n → $ans',
    );
  }

  MathProblem _roundMixed(Random r) {
    final mode = r.nextInt(3);
    return switch (mode) {
      0 => _roundUp(r),
      1 => _roundDown(r),
      _ => _roundHalf(r),
    };
  }

  // ── E-MIX ──

  MathProblem _mixedNoParen(Random r) {
    final a = 2 + r.nextInt(12);
    final b = 2 + r.nextInt(9);
    final c = 2 + r.nextInt(9);
    final d = 1 + r.nextInt(8);
    final kind = r.nextInt(4);
    late int ans;
    late String expr;
    late String exp;
    switch (kind) {
      case 0:
        // a + b × c
        ans = a + b * c;
        expr = '$a + $b × $c';
        exp = '곱셈 먼저: $b × $c = ${b * c}, 그다음 $a + ${b * c} = $ans';
      case 1:
        // a × b − c
        ans = a * b - c;
        if (ans < 0) return _mixedNoParen(r);
        expr = '$a × $b − $c';
        exp = '곱셈 먼저: $a × $b = ${a * b}, 그다음 ${a * b} − $c = $ans';
      case 2:
        // a × b + c × d
        ans = a * b + c * d;
        expr = '$a × $b + $c × $d';
        exp = '$a×$b=${a * b}, $c×$d=${c * d}, 합 $ans';
      default:
        // (a×b)÷c + d  with exact div
        final product = a * b;
        final div = [2, 3, 4, 5, 6].where((x) => product % x == 0).toList();
        if (div.isEmpty) return _mixedNoParen(r);
        final den = div[r.nextInt(div.length)];
        ans = product ~/ den + d;
        expr = '$a × $b ÷ $den + $d';
        exp =
            '×÷ 왼쪽부터: $a×$b=${product}, ${product}÷$den=${product ~/ den}, +$d → $ans';
    }
    return MathProblem(
      question: '$expr = ?',
      answer: '$ans',
      explanation: exp,
      hint: '곱셈·나눗셈을 덧셈·뺄셈보다 먼저 계산합니다.',
    );
  }

  MathProblem _mixedWithParen(Random r) {
    final a = 2 + r.nextInt(15);
    final b = 2 + r.nextInt(12);
    final c = 2 + r.nextInt(8);
    final d = 2 + r.nextInt(8);
    final kind = r.nextInt(3);
    late int ans;
    late String expr;
    late String exp;
    switch (kind) {
      case 0:
        ans = (a + b) * c;
        expr = '($a + $b) × $c';
        exp = '괄호 먼저: $a+$b=${a + b}, ×$c → $ans';
      case 1:
        ans = a * (b + c);
        expr = '$a × ($b + $c)';
        exp = '괄호 먼저: $b+$c=${b + c}, ×$a → $ans';
      default:
        final inner = b - c;
        if (inner <= 0) return _mixedWithParen(r);
        ans = a * inner + d;
        expr = '$a × ($b − $c) + $d';
        exp = '괄호: $b−$c=$inner, ×$a=${a * inner}, +$d → $ans';
    }
    return MathProblem(
      question: '$expr = ?',
      answer: '$ans',
      explanation: exp,
      hint: '괄호 → 곱·나눗셈 → 덧·뺄셈 순서입니다.',
    );
  }

  MathProblem _mixedWord(Random r) {
    final packs = 2 + r.nextInt(5);
    final each = 3 + r.nextInt(8);
    final extra = 2 + r.nextInt(10);
    final used = 1 + r.nextInt(packs * each);
    final kind = r.nextInt(3);
    if (kind == 0) {
      final ans = packs * each + extra;
      return MathProblem(
        question:
            '한 상자에 $each개씩 들어 있는 상자가 $packs개 있고, '
            '추가로 $extra개가 있습니다. 모두 몇 개인가요?',
        answer: '$ans',
        explanation: '$packs × $each + $extra = $ans',
      );
    }
    if (kind == 1) {
      final total = packs * each;
      final ans = total - used;
      if (ans < 0) return _mixedWord(r);
      return MathProblem(
        question:
            '한 줄에 $each명씩 $packs줄이 앉았고, 그중 $used명이 나갔습니다. '
            '남은 사람은 몇 명인가요?',
        answer: '$ans',
        explanation: '$packs × $each − $used = $ans',
      );
    }
    final price = 100 + r.nextInt(9) * 100;
    final qty = 2 + r.nextInt(6);
    final pay = price * qty + 500;
    final ans = pay; // 총액
    return MathProblem(
      question:
          '한 개에 ${price}원인 물건을 $qty개 사고 배송비 500원을 냈습니다. '
          '낸 돈은 모두 얼마인가요?',
      answer: '$ans',
      explanation: '$price × $qty + 500 = $ans',
    );
  }

  // ── E-TIME ──

  MathProblem _timeHourMin(Random r) {
    final h = 1 + r.nextInt(5);
    final m = r.nextInt(60);
    final kind = r.nextInt(3);
    if (kind == 0) {
      final total = h * 60 + m;
      return MathProblem(
        question: '$h시간 $m분은 모두 몇 분인가요?',
        answer: '$total',
        explanation: '1시간 = 60분이므로 $h×60+$m = $total(분)',
      );
    }
    if (kind == 1) {
      final total = 60 + r.nextInt(240);
      final hh = total ~/ 60;
      final mm = total % 60;
      return MathProblem(
        question: '${total}분은 몇 시간 몇 분인가요? (예: 1시간 20분이면 1 20)',
        answer: '$hh $mm',
        explanation: '$total ÷ 60 = $hh시간 나머지 $mm분',
      );
    }
    final total = h * 60;
    return MathProblem(
      question: '$h시간은 몇 분인가요?',
      answer: '$total',
      explanation: '1시간 = 60분 → $h×60 = $total',
    );
  }

  MathProblem _timeWithSec(Random r) {
    final m = 1 + r.nextInt(5);
    final s = r.nextInt(60);
    final kind = r.nextInt(2);
    if (kind == 0) {
      final total = m * 60 + s;
      return MathProblem(
        question: '$m분 $s초는 모두 몇 초인가요?',
        answer: '$total',
        explanation: '1분 = 60초 → $m×60+$s = $total',
      );
    }
    final total = 70 + r.nextInt(200);
    final mm = total ~/ 60;
    final ss = total % 60;
    return MathProblem(
      question: '${total}초는 몇 분 몇 초인가요? (예: 2분 5초면 2 5)',
      answer: '$mm $ss',
      explanation: '$total ÷ 60 = $mm분 나머지 $ss초',
    );
  }

  MathProblem _timeAfterBefore(Random r) {
    final h = r.nextInt(12);
    final m = r.nextInt(50);
    final delta = 5 + r.nextInt(40);
    final after = r.nextBool();
    if (after) {
      var nh = h;
      var nm = m + delta;
      nh += nm ~/ 60;
      nm %= 60;
      nh %= 24;
      return MathProblem(
        question:
            '${_fmtTime(h, m)}에서 $delta분 후의 시각은? '
            '(시 분 형식으로, 예: 3 15)',
        answer: '$nh $nm',
        explanation: '${m}분 + $delta분 = ${m + delta}분 → ${_fmtTime(nh, nm)}',
      );
    }
    var total = h * 60 + m - delta;
    if (total < 0) total += 24 * 60;
    final nh = (total ~/ 60) % 24;
    final nm = total % 60;
    return MathProblem(
      question:
          '${_fmtTime(h, m)}에서 $delta분 전의 시각은? '
          '(시 분 형식으로, 예: 3 15)',
      answer: '$nh $nm',
      explanation: '${_fmtTime(h, m)}에서 $delta분 전 → ${_fmtTime(nh, nm)}',
    );
  }

  MathProblem _timeAddSub(Random r) {
    final h1 = r.nextInt(3);
    final m1 = 10 + r.nextInt(40);
    final h2 = r.nextInt(2);
    final m2 = 5 + r.nextInt(40);
    if (r.nextBool()) {
      var th = h1 + h2;
      var tm = m1 + m2;
      th += tm ~/ 60;
      tm %= 60;
      return MathProblem(
        question:
            '$h1시간 $m1분 + $h2시간 $m2분 = ? '
            '(시 분, 예: 2 15)',
        answer: '$th $tm',
        explanation: '분끼리 더해 60분이 넘으면 1시간으로 올립니다.',
      );
    }
    var t1 = h1 * 60 + m1;
    var t2 = h2 * 60 + m2;
    if (t1 < t2) {
      final t = t1;
      t1 = t2;
      t2 = t;
    }
    final diff = t1 - t2;
    final th = diff ~/ 60;
    final tm = diff % 60;
    return MathProblem(
      question:
          '${t1 ~/ 60}시간 ${t1 % 60}분 − ${t2 ~/ 60}시간 ${t2 % 60}분 = ? '
          '(시 분, 예: 1 20)',
      answer: '$th $tm',
      explanation: '분 단위로 바꿔 뺀 뒤 다시 시·분으로 나타냅니다.',
    );
  }

  MathProblem _timeWord(Random r) {
    final startH = 8 + r.nextInt(4);
    final startM = r.nextInt(6) * 10;
    final dur = 30 + r.nextInt(90);
    final endTotal = startH * 60 + startM + dur;
    final eh = (endTotal ~/ 60) % 24;
    final em = endTotal % 60;
    final kind = r.nextInt(2);
    if (kind == 0) {
      return MathProblem(
        question:
            '${_fmtTime(startH, startM)}에 시작해 $dur분 동안 공부했습니다. '
            '끝난 시각은? (시 분, 예: 10 20)',
        answer: '$eh $em',
        explanation: '시작 + $dur분 = ${_fmtTime(eh, em)}',
      );
    }
    final bus = 15 + r.nextInt(40);
    final walk = 5 + r.nextInt(20);
    final ans = bus + walk;
    return MathProblem(
      question:
          '버스를 $bus분 타고 걸어 $walk분 걸었습니다. '
          '이동에 걸린 시간은 모두 몇 분인가요?',
      answer: '$ans',
      explanation: '$bus + $walk = $ans(분)',
    );
  }

  String _fmtTime(int h, int m) =>
      m == 0 ? '$h시' : '$h시 ${m.toString().padLeft(2, '0')}분';

  // ── E-UNIT ──

  MathProblem _unitLength(Random r) {
    final kind = r.nextInt(4);
    switch (kind) {
      case 0:
        final m = 1 + r.nextInt(9);
        return MathProblem(
          question: '${m}m는 몇 cm인가요?',
          answer: '${m * 100}',
          explanation: '1m = 100cm → $m × 100 = ${m * 100}',
        );
      case 1:
        final cm = 100 + r.nextInt(900);
        final whole = cm ~/ 100;
        final rem = cm % 100;
        return MathProblem(
          question: '${cm}cm는 몇 m 몇 cm인가요? (예: 2m 30cm면 2 30)',
          answer: '$whole $rem',
          explanation: '$cm ÷ 100 = $whole(m) 나머지 $rem(cm)',
        );
      case 2:
        final km = 1 + r.nextInt(8);
        return MathProblem(
          question: '${km}km는 몇 m인가요?',
          answer: '${km * 1000}',
          explanation: '1km = 1000m',
        );
      default:
        final cm = 2 + r.nextInt(20);
        return MathProblem(
          question: '${cm}cm는 몇 mm인가요?',
          answer: '${cm * 10}',
          explanation: '1cm = 10mm',
        );
    }
  }

  MathProblem _unitCapacity(Random r) {
    if (r.nextBool()) {
      final l = 1 + r.nextInt(5);
      return MathProblem(
        question: '${l}L는 몇 mL인가요?',
        answer: '${l * 1000}',
        explanation: '1L = 1000mL',
      );
    }
    final ml = 500 + r.nextInt(2500);
    final whole = ml ~/ 1000;
    final rem = ml % 1000;
    return MathProblem(
      question: '${ml}mL는 몇 L 몇 mL인가요? (예: 1 250)',
      answer: '$whole $rem',
      explanation: '$ml ÷ 1000 = $whole(L) 나머지 $rem(mL)',
    );
  }

  MathProblem _unitMass(Random r) {
    final kind = r.nextInt(3);
    if (kind == 0) {
      final kg = 1 + r.nextInt(9);
      return MathProblem(
        question: '${kg}kg는 몇 g인가요?',
        answer: '${kg * 1000}',
        explanation: '1kg = 1000g',
      );
    }
    if (kind == 1) {
      final g = 1200 + r.nextInt(3800);
      final whole = g ~/ 1000;
      final rem = g % 1000;
      return MathProblem(
        question: '${g}g는 몇 kg 몇 g인가요? (예: 2 300)',
        answer: '$whole $rem',
        explanation: '$g ÷ 1000 = $whole(kg) 나머지 $rem(g)',
      );
    }
    final t = 1 + r.nextInt(5);
    return MathProblem(
      question: '${t}t는 몇 kg인가요?',
      answer: '${t * 1000}',
      explanation: '1t = 1000kg',
    );
  }

  MathProblem _unitLengthOps(Random r) {
    final aM = r.nextInt(3);
    final aCm = 20 + r.nextInt(70);
    final bM = r.nextInt(2);
    final bCm = 10 + r.nextInt(50);
    if (r.nextBool()) {
      var tm = aM + bM;
      var tcm = aCm + bCm;
      tm += tcm ~/ 100;
      tcm %= 100;
      return MathProblem(
        question: '$aM m $aCm cm + $bM m $bCm cm = ? (m cm, 예: 3 20)',
        answer: '$tm $tcm',
        explanation: 'cm끼리 더해 100cm가 되면 1m로 올립니다.',
      );
    }
    var t1 = aM * 100 + aCm;
    var t2 = bM * 100 + bCm;
    if (t1 < t2) {
      final t = t1;
      t1 = t2;
      t2 = t;
    }
    final d = t1 - t2;
    return MathProblem(
      question:
          '${t1 ~/ 100} m ${t1 % 100} cm − ${t2 ~/ 100} m ${t2 % 100} cm = ? '
          '(m cm, 예: 1 30)',
      answer: '${d ~/ 100} ${d % 100}',
      explanation: '모두 cm로 바꿔 뺀 뒤 다시 m·cm로 나타냅니다.',
    );
  }

  MathProblem _unitCapMassOps(Random r) {
    if (r.nextBool()) {
      final a = 200 + r.nextInt(600);
      final b = 100 + r.nextInt(400);
      final sum = a + b;
      return MathProblem(
        question: '${a}mL + ${b}mL = 몇 mL인가요?',
        answer: '$sum',
        explanation: '$a + $b = $sum',
      );
    }
    final a = 1500 + r.nextInt(2000);
    final b = 300 + r.nextInt(800);
    final d = a - b;
    return MathProblem(
      question: '${a}g − ${b}g = 몇 g인가요?',
      answer: '$d',
      explanation: '$a − $b = $d',
    );
  }

  MathProblem _unitWord(Random r) {
    final kind = r.nextInt(3);
    if (kind == 0) {
      final ribbonM = 2 + r.nextInt(4);
      final pieceCm = 20 + r.nextInt(30);
      final totalCm = ribbonM * 100;
      final ans = totalCm ~/ pieceCm;
      return MathProblem(
        question:
            '길이가 ${ribbonM}m인 리본을 ${pieceCm}cm씩 자르면 '
            '몇 도막을 얻을 수 있나요? (나머지 없음)',
        answer: '$ans',
        explanation: '${ribbonM}m = ${totalCm}cm, $totalCm ÷ $pieceCm = $ans',
      );
    }
    if (kind == 1) {
      final bottles = 3 + r.nextInt(5);
      final each = 200 + r.nextInt(4) * 50;
      final total = bottles * each;
      return MathProblem(
        question: '${each}mL짜리 주스가 $bottles병 있습니다. 모두 몇 mL인가요?',
        answer: '$total',
        explanation: '$each × $bottles = $total',
      );
    }
    final kg = 2 + r.nextInt(5);
    final used = 300 + r.nextInt(500);
    final left = kg * 1000 - used;
    return MathProblem(
      question:
          '${kg}kg짜리 밀가루에서 ${used}g을 사용했습니다. '
          '남은 밀가루는 몇 g인가요?',
      answer: '$left',
      explanation: '${kg}kg = ${kg * 1000}g, ${kg * 1000} − $used = $left',
    );
  }

  // ── E-ANG ──

  List<MathProblem> _angleClassifySet(int count) {
    if (count <= 0) return const [];
    final random = Random(_seed('E-ANG-01'));
    final common = [30, 45, 60, 90, 120, 135, 150]..shuffle(random);
    final problems = <MathProblem>[
      const MathProblem(
        question: '직각은 몇 도인가요?',
        answer: '90',
        explanation: '직각은 90°입니다.',
      ),
      for (final degrees in common.take(count - 1)) _angleClassify(degrees),
    ];
    // 대표 각도는 한 번씩만 출제한다. 일반 각도도 풀을 모두 사용하기
    // 전까지 중복 없이 뽑는다.
    final otherAngles = [
      for (var degrees = 1; degrees <= 179; degrees++)
        if (!common.contains(degrees)) degrees,
    ];
    while (problems.length < count) {
      otherAngles.shuffle(random);
      for (final degrees in otherAngles) {
        if (problems.length == count) break;
        problems.add(_angleClassify(degrees));
      }
    }
    return problems..shuffle(random);
  }

  MathProblem _angleClassify(int degrees) {
    final label = degrees < 90
        ? '예각'
        : degrees == 90
        ? '직각'
        : '둔각';
    const options = ['예각', '직각', '둔각', '평각'];
    return MathProblem(
      question:
          '${degrees}°인 각은 무엇인가요?\n'
          '① 예각  ② 직각  ③ 둔각  ④ 평각',
      answer: '${options.indexOf(label) + 1}',
      explanation:
          '90° 미만 예각, 90° 직각, 90° 초과 180° 미만 둔각, 180° 평각. '
          '${degrees}° → $label',
    );
  }

  MathProblem _angleSumDiff(Random r) {
    if (r.nextBool()) {
      final a = 20 + r.nextInt(60);
      final b = 180 - a;
      return MathProblem(
        question:
            '한 직선 위의 이웃한 두 각 중 한 각이 ${a}°일 때, '
            '다른 각은 몇 도인가요?',
        answer: '$b',
        explanation: '평각(직선)은 180°이므로 180 − $a = $b',
      );
    }
    final a = 30 + r.nextInt(50);
    final b = 20 + r.nextInt(40);
    return MathProblem(
      question: '${a}°와 ${b}°를 이어 붙인 각의 크기는 몇 도인가요?',
      answer: '${a + b}',
      explanation: '$a + $b = ${a + b}',
    );
  }

  MathProblem _triangleAngleSum(Random r) {
    final a = 30 + r.nextInt(50);
    final b = 30 + r.nextInt(50);
    final c = 180 - a - b;
    if (c <= 0 || c >= 180) return _triangleAngleSum(r);
    final hide = r.nextInt(3);
    final known = hide == 0
        ? '두 내각이 ${b}°, ${c}°'
        : hide == 1
        ? '두 내각이 ${a}°, ${c}°'
        : '두 내각이 ${a}°, ${b}°';
    final ans = hide == 0
        ? a
        : hide == 1
        ? b
        : c;
    return MathProblem(
      question: '삼각형에서 $known일 때, 나머지 한 내각은 몇 도인가요?',
      answer: '$ans',
      explanation: '삼각형 내각의 합은 180°입니다. 180 − (두 각의 합) = $ans',
    );
  }

  MathProblem _quadAngleSum(Random r) {
    final a = 60 + r.nextInt(40);
    final b = 70 + r.nextInt(40);
    final c = 80 + r.nextInt(40);
    final d = 360 - a - b - c;
    if (d <= 0 || d >= 180) return _quadAngleSum(r);
    return MathProblem(
      question:
          '사각형의 세 내각이 ${a}°, ${b}°, ${c}°일 때, '
          '나머지 한 내각은 몇 도인가요?',
      answer: '$d',
      explanation: '사각형 내각의 합은 360°입니다. 360−($a+$b+$c)=$d',
    );
  }

  MathProblem _perpParallel(Random r) {
    // 이 레벨은 수직·평행의 뜻과 판별을 모두 객관식으로 연습해.
    // 예전에는 한 유형이 단답형으로 섞여 화면과 채점 방식이 달랐어.
    final questions = <(String, String, List<String>, String)>[
      (
        '두 직선이 만나서 이루는 각이 90°일 때 두 직선의 관계는?',
        '수직',
        const ['평행', '수직', '일치', '서로 만나지 않는다'],
        '직각으로 만나면 서로 수직이야.',
      ),
      (
        '같은 평면 위에서 아무리 늘여도 만나지 않는 두 직선은?',
        '평행',
        const ['수직', '평행', '교차', '일치'],
        '같은 평면에서 만나지 않는 두 직선은 평행이야.',
      ),
      (
        '다음 중 옳은 설명은?',
        '수직인 두 직선이 이루는 각은 90°이다',
        const ['평행한 두 직선은 한 점에서 만난다', '수직인 두 직선이 이루는 각은 90°이다', '모든 두 직선은 수직이다', '평행선은 반드시 수직이다'],
        '수직인 두 직선은 직각, 즉 90°를 이루어.',
      ),
      (
        '수직인 두 직선이 이루는 각의 크기는?',
        '90°',
        const ['45°', '90°', '180°', '360°'],
        '수직인 두 직선은 직각으로 만나서 90°를 이루어.',
      ),
      (
        '다음 중 서로 평행한 두 직선을 설명한 것은?',
        '같은 평면에서 만나지 않는 두 직선',
        const ['한 점에서 만나는 두 직선', '같은 평면에서 만나지 않는 두 직선', '항상 직각인 두 직선', '한 직선 위에 겹친 두 직선'],
        '같은 평면에서 아무리 늘여도 만나지 않으면 평행이야.',
      ),
      (
        '두 직선이 한 점에서 만나고 이루는 각이 90°가 아니면?',
        '수직이 아니다',
        const ['수직이다', '수직이 아니다', '평행이다', '항상 일치한다'],
        '수직은 반드시 90°로 만나야 해.',
      ),
      (
        '두 평행선에 한 직선이 가로질러 만날 때 생기는 관계로 옳은 것은?',
        '두 평행선은 서로 만나지 않는다',
        const ['두 평행선은 서로 만나지 않는다', '두 평행선은 반드시 겹친다', '두 평행선은 항상 수직이다', '두 평행선은 한 점에서만 만난다'],
        '평행선은 같은 평면에서 아무리 늘여도 만나지 않아.',
      ),
      (
        '다음 중 수직인 두 직선의 모습은?',
        '직각으로 만나는 두 직선',
        const ['직각으로 만나는 두 직선', '나란히 있는 두 직선', '한 직선만 있는 모습', '곡선으로 만나는 두 선'],
        '수직인 두 직선은 직각으로 만나.',
      ),
      (
        '평행한 두 직선 사이의 거리는 어디서 재도?',
        '항상 같다',
        const ['항상 같다', '점점 커진다', '점점 작아진다', '항상 90°이다'],
        '평행선 사이의 수직거리는 어디서 재도 같아.',
      ),
    ];
    final item = questions[r.nextInt(questions.length)];
    final options = [...item.$3]..shuffle(r);
    final buffer = StringBuffer('${item.$1}\n(답: 번호만 1~4)');
    for (var i = 0; i < options.length; i++) {
      buffer.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: buffer.toString(),
      answer: '${options.indexOf(item.$2) + 1}',
      explanation: item.$4,
    );
  }

  // ── E-DATA ──

  MathProblem _dataClassify(Random r) {
    final red = 3 + r.nextInt(8);
    final blue = 2 + r.nextInt(8);
    final green = 1 + r.nextInt(6);
    final total = red + blue + green;
    final kind = r.nextInt(3);
    if (kind == 0) {
      return MathProblem(
        question:
            '구슬이 빨강 $red개, 파랑 $blue개, 초록 $green개 있습니다. '
            '모두 몇 개인가요?',
        answer: '$total',
        explanation: '$red + $blue + $green = $total',
      );
    }
    if (kind == 1) {
      return MathProblem(
        question:
            '구슬이 빨강 $red개, 파랑 $blue개, 초록 $green개 있습니다. '
            '가장 많은 색깔의 개수는?',
        answer: '${[red, blue, green].reduce((a, b) => a > b ? a : b)}',
        explanation: '각 색깔 개수를 비교합니다.',
      );
    }
    return MathProblem(
      question:
          '구슬이 빨강 $red개, 파랑 $blue개, 초록 $green개 있습니다. '
          '빨강과 파랑을 합치면 몇 개인가요?',
      answer: '${red + blue}',
      explanation: '$red + $blue = ${red + blue}',
    );
  }

  MathProblem _dataTable(Random r) {
    final mon = 5 + r.nextInt(10);
    final tue = 4 + r.nextInt(10);
    final wed = 6 + r.nextInt(10);
    final kind = r.nextInt(3);
    final table =
        '요일별 도서관 이용 학생 수\n'
        '월: $mon명  화: $tue명  수: $wed명';
    if (kind == 0) {
      return MathProblem(
        question: '$table\n사흘 동안 이용한 학생은 모두 몇 명인가요?',
        answer: '${mon + tue + wed}',
        explanation: '$mon + $tue + $wed = ${mon + tue + wed}',
      );
    }
    if (kind == 1) {
      final maxV = [mon, tue, wed].reduce((a, b) => a > b ? a : b);
      final day = maxV == mon
          ? '월'
          : maxV == tue
          ? '화'
          : '수';
      return MathProblem(
        question: '$table\n이용 학생이 가장 많은 요일은? (월/화/수)',
        answer: day,
        explanation: '표에서 가장 큰 수를 찾습니다.',
      );
    }
    return MathProblem(
      question:
          '$table\n월요일보다 수요일에 몇 명 더 이용했나요? '
          '(수−월, 음수면 절댓값으로 적은 수)',
      answer: '${(wed - mon).abs()}',
      explanation: '|$wed − $mon| = ${(wed - mon).abs()}',
    );
  }

  MathProblem _dataBar(Random r) {
    final apple = 4 + r.nextInt(8);
    final pear = 3 + r.nextInt(8);
    final grape = 2 + r.nextInt(8);
    // 텍스트 막대: ■ = 1
    final bar =
        '좋아하는 과일 (■ = 1명)\n'
        '사과 ${'■' * apple} ($apple)\n'
        '배   ${'■' * pear} ($pear)\n'
        '포도 ${'■' * grape} ($grape)';
    final kind = r.nextInt(3);
    if (kind == 0) {
      return MathProblem(
        question: '$bar\n조사한 학생은 모두 몇 명인가요?',
        answer: '${apple + pear + grape}',
        explanation: '막대 길이를 모두 더합니다.',
      );
    }
    if (kind == 1) {
      final maxV = [apple, pear, grape].reduce((a, b) => a > b ? a : b);
      final name = maxV == apple
          ? '사과'
          : maxV == pear
          ? '배'
          : '포도';
      return MathProblem(
        question: '$bar\n가장 많은 학생이 고른 과일은?',
        answer: name,
        explanation: '가장 긴 막대를 찾습니다.',
      );
    }
    return MathProblem(
      question:
          '$bar\n사과를 고른 학생은 배를 고른 학생보다 몇 명 더 많거나 적나요? '
          '(절댓값)',
      answer: '${(apple - pear).abs()}',
      explanation: '|$apple − $pear| = ${(apple - pear).abs()}',
    );
  }

  MathProblem _dataLine(Random r) {
    final t1 = 10 + r.nextInt(10);
    final t2 = t1 + r.nextInt(8) - 2;
    final t3 = t2 + r.nextInt(8) - 2;
    final t4 = t3 + r.nextInt(8) - 2;
    final chart =
        '기온 변화 (°C)\n'
        '9시: $t1  12시: $t2  15시: $t3  18시: $t4';
    final kind = r.nextInt(3);
    if (kind == 0) {
      final maxV = [t1, t2, t3, t4].reduce((a, b) => a > b ? a : b);
      return MathProblem(
        question: '$chart\n가장 높았던 기온은 몇 °C인가요?',
        answer: '$maxV',
        explanation: '네 시각 중 최댓값을 찾습니다.',
      );
    }
    if (kind == 1) {
      return MathProblem(
        question: '$chart\n9시에서 12시까지 기온은 몇 °C 변했나요? (절댓값)',
        answer: '${(t2 - t1).abs()}',
        explanation: '|$t2 − $t1| = ${(t2 - t1).abs()}',
      );
    }
    return MathProblem(
      question: '$chart\n18시의 기온은 몇 °C인가요?',
      answer: '$t4',
      explanation: '표(그래프 값)에서 18시를 읽습니다.',
    );
  }

  MathProblem _dataMean(Random r) {
    final n = 3 + r.nextInt(3);
    final vals = [for (var i = 0; i < n; i++) 2 + r.nextInt(15)];
    // ensure integer mean
    final sum0 = vals.reduce((a, b) => a + b);
    final adj = n - (sum0 % n);
    if (adj != n) vals[0] += adj;
    final sum = vals.reduce((a, b) => a + b);
    final mean = sum ~/ n;
    final list = vals.join(', ');
    return MathProblem(
      question: '수 $list 의 평균은?',
      answer: '$mean',
      explanation: '평균 = (합) ÷ (개수) = $sum ÷ $n = $mean',
    );
  }

  MathProblem _likelihoodWords(Random r) {
    final kind = r.nextInt(4);
    const opts =
        '(답: 번호만 1~4)\n'
        '1. 확실하다\n'
        '2. 불가능하다\n'
        '3. 반반이다\n'
        '4. 가능성이 높다';
    return switch (kind) {
      0 => MathProblem(
        question: '내일 해가 동쪽에서 뜰 가능성은?\n$opts',
        answer: '1',
        explanation: '반드시 일어나는 일은 「확실하다」고 합니다.',
      ),
      1 => MathProblem(
        question: '주사위를 한 번 던져 7이 나올 가능성은?\n$opts',
        answer: '2',
        explanation: '주사위 눈은 1~6이므로 7은 나올 수 없습니다.',
      ),
      2 => MathProblem(
        question: '동전을 던져 앞면이 나올 가능성은?\n$opts',
        answer: '3',
        explanation: '앞·뒤 두 가지가 비슷하게 일어날 수 있습니다.',
      ),
      _ => MathProblem(
        question:
            '다음 중 「가능성이 높다」에 가장 가까운 상황은?\n'
            '(답: 번호만 1~4)\n'
            '1. 주사위에서 7이 나온다\n'
            '2. 맑은 날 우산을 안 가져와도 비를 안 맞는다\n'
            '3. 내일 해가 서쪽에서 뜬다\n'
            '4. 동전을 던져 앞과 뒤가 동시에 나온다',
        answer: '2',
        explanation: '맑은 날 비가 올 가능성은 낮아 2번이 가깝습니다.',
      ),
    };
  }

  MathProblem _likelihoodFraction(Random r) {
    final total = [4, 5, 6, 8, 10][r.nextInt(5)];
    final fav = 1 + r.nextInt(total - 1);
    final g = _gcd(fav, total);
    final fn = fav ~/ g;
    final fd = total ~/ g;
    final ans = fd == 1 ? '$fn' : '$fn/$fd';
    final items = ['빨간 공', '당첨 쪽지', '흰 구슬'][r.nextInt(3)];
    return MathProblem(
      question:
          '주머니에 $items이(가) $fav개, 전체가 $total개 있습니다. '
          '하나를 꺼낼 때 $items을(를) 뽑을 가능성을 기약분수로 나타내면?',
      answer: ans,
      explanation:
          '가능성 = (해당 개수) / (전체) = $fav/$total'
          '${g > 1 ? ' = $ans' : ''}',
    );
  }

  MathProblem _dataReview(Random r) {
    final mode = r.nextInt(4);
    return switch (mode) {
      0 => _dataMean(r),
      1 => _dataTable(r),
      2 => _likelihoodFraction(r),
      _ => _dataBar(r),
    };
  }

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a.abs();
  }

  int _seed(String id) => id.codeUnits.fold(0, (s, c) => s + c);
}
