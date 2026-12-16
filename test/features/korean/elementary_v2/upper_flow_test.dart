// 초3~6 개념 교실: 단원 한 바퀴 + 다해상도 × 글자 배율 오버플로 0.
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers.dart';

int _checks = 0;

void _clean(WidgetTester t, String where) {
  _checks++;
  expect(t.takeException(), isNull, reason: '오버플로/예외: $where');
}

Future<void> _tap(WidgetTester t, String key, String where) async {
  await tapKey(t, key);
  _clean(t, '$where > $key');
}

/// 오답 → 힌트 → 다시 → (짝수 문제) 두 번째 오답으로 정답 공개 / (홀수 문제) 정답.
Future<void> _answer(WidgetTester t, UpperProblem p, {required bool right}) async {
  if (p.type == ProblemType.order) {
    final seq = right ? List.generate(p.options.length, (i) => i) : p.display;
    for (final i in seq) {
      await tapKey(t, 'upper-ord-$i');
    }
  } else {
    final i = right ? p.answer : (p.answer == 0 ? 1 : 0);
    await tapKey(t, 'upper-opt-$i');
  }
}

Future<UpperResult?> walkUnit(WidgetTester t, UpperKoUnit u, String label, {bool full = true}) async {
  _clean(t, '$label 시작');
  expectKeyVisible(t, 'upper-close', where: label);
  for (var c = 0; c < u.cards.length; c++) {
    for (var l = 0; l < u.cards[c].lines.length; l++) {
      expectKeyVisible(t, 'upper-next', where: '$label 개념 $c-$l');
      if (l == u.cards[c].lines.length - 1) {
        expectKeyVisible(t, 'upper-kind-${u.cards[c].kind.name}', where: '$label 카드 종류');
        expect(find.byKey(ValueKey('upper-line-$c-$l')), findsOneWidget);
      }
      await _tap(t, 'upper-next', '$label 개념');
    }
  }
  for (var i = 0; i < u.problems.length; i++) {
    final p = u.problems[i];
    expect(find.byKey(ValueKey('upper-problem-$i')), findsOneWidget, reason: '$label 문제 $i');
    if (full || i.isEven) {
      await _answer(t, p, right: false);
      _clean(t, '$label 문제 $i 오답');
      expectKeyVisible(t, 'upper-retry', where: '$label 문제 $i');
      await _tap(t, 'upper-retry', '$label 문제 $i');
    }
    if (i.isEven) {
      await _answer(t, p, right: false);
      expect(find.byKey(const ValueKey('upper-feedback-revealed')), findsOneWidget, reason: '$label 문제 $i 공개');
    } else {
      await _answer(t, p, right: true);
      expect(find.byKey(const ValueKey('upper-feedback-correct')), findsOneWidget, reason: '$label 문제 $i 정답');
    }
    _clean(t, '$label 문제 $i 피드백');
    expectKeyVisible(t, 'upper-next', where: '$label 문제 $i 다음');
    await _tap(t, 'upper-next', '$label 문제 $i');
  }
  expect(find.byKey(const ValueKey('upper-summary')), findsOneWidget);
  expectKeyVisible(t, 'upper-done', where: '$label 정리');
  expectKeyVisible(t, 'upper-score', where: '$label 점수');
  _clean(t, '$label 정리');
  return null;
}

void main() {
  setUpAll(loadFonts);

  testWidgets('단원 한 바퀴: 첫 도전 점수·보상·완료 콜백', (t) async {
    final u = kUpperUnits.first;
    UpperResult? got;
    var closed = false;
    RewardItem? tapped;
    await pumpAt(t, UpperUnitFlow(unit: u, onCompleted: (r) => got = r, onClose: () => closed = true, onRewardTap: (r) => tapped = r), previewPhone);
    await walkUnit(t, u, '${u.unitCode} 한 바퀴', full: false);
    // 홀수 문제만 정답, 그중 짝수 칸은 오답 없이 바로 → 첫 도전 정답 = 홀수 문제 수
    expect(got, isNotNull);
    expect(got!.total, u.problems.length);
    expect(got!.firstTry, u.problems.length ~/ 2);
    expect(find.byKey(const ValueKey('upper-reward-orb')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('upper-reward-orb')));
    expect(tapped?.kind, RewardKind.orb);
    await _tap(t, 'upper-done', '닫기');
    expect(closed, isTrue);
  });

  testWidgets('심화 문제에는 심화 배지, 정리에는 심화 알림', (t) async {
    final u = kUpperUnits.firstWhere((u) => u.problems.any((p) => p.advanced));
    await pumpAt(t, UpperUnitFlow(unit: u), previewTablet);
    await walkUnit(t, u, '${u.unitCode} 심화', full: false);
    expect(find.byKey(const ValueKey('upper-advanced-note')), findsOneWidget);
  });

  testWidgets('복습 단원은 보상 없이 기록만', (t) async {
    final u = kUpperUnits[7];
    await pumpAt(t, UpperUnitFlow(unit: u, reviewOnly: true), previewPhone);
    await walkUnit(t, u, '${u.unitCode} 복습', full: false);
    expect(find.byKey(const ValueKey('upper-reward-orb')), findsNothing);
  });

  testWidgets('통합 코스: 학년군 바꾸기 → 단원 열기 → 마치면 다음 단원이 열리고 진도가 남는다', (t) async {
    await pumpAt(t, const ElemKoAllCourse(), previewTablet);
    expect(find.byKey(const ValueKey('chapter-select')), findsOneWidget);
    expect(find.byKey(const ValueKey('term-tab-P')), findsOneWidget);
    await _tap(t, 'band-56', '학년군');
    expect(find.byKey(const ValueKey('upper-select')), findsOneWidget);
    await _tap(t, 'uterm-tab-6-2', '학기');
    expectKeyVisible(t, 'uunit-state-6-2-01-open');
    await _tap(t, 'uunit-card-6-2-02', '잠긴 단원');
    expect(find.byKey(const ValueKey('upper-locked-hint')), findsOneWidget);
    await _tap(t, 'uunit-card-6-2-01', '단원 열기');
    await walkUnit(t, kUpper56Terms[3].units[0], '6-2-01 코스', full: false);
    await _tap(t, 'upper-done', '고르기로');
    expectKeyVisible(t, 'uunit-state-6-2-01-done');
    expectKeyVisible(t, 'uunit-state-6-2-02-open');
    await _tap(t, 'band-34', '학년군');
    expect(find.text('3·4학년 국어 개념 교실'), findsOneWidget);
    await _tap(t, 'band-56', '학년군');
    await _tap(t, 'uterm-tab-6-2', '학기');
    expectKeyVisible(t, 'uunit-state-6-2-01-done');
  });

  // 문제 모양이 다 들어 있고 지문이 가장 긴 단원을 학년군마다 골라 전 해상도 × 배율로 지난다.
  UpperKoUnit heaviest(List<UpperKoTerm> terms) {
    final all = [for (final t in terms) ...t.units];
    int weight(UpperKoUnit u) =>
        u.problems.fold(0, (n, p) => n + (p.passage?.length ?? 0) + p.stem.length + p.options.join().length + p.explain.length) +
        u.cards.fold(0, (n, c) => n + c.lines.join().length + c.board.join().length);
    all.sort((a, b) => weight(b).compareTo(weight(a)));
    return all.first;
  }

  final picks = {heaviest(kUpper34Terms), heaviest(kUpper56Terms)};
  for (final u in picks) {
    for (final size in sizes) {
      for (final scale in scales) {
        final label = '${u.unitCode} ${size.width.toInt()}x${size.height.toInt()} @${scale}x';
        testWidgets('오버플로 0: $label', (t) async {
          await pumpAt(t, UpperUnitFlow(unit: u), size, scale: scale);
          await walkUnit(t, u, label);
        });
      }
    }
  }

  // 48단원 전부: 가장 좁은 폰 가로 큰 글자 + 좁은 태블릿 큰 글자.
  for (final size in const [Size(844, 390), Size(390, 844), Size(1024, 768)]) {
    testWidgets('오버플로 0: 48단원 전부 ${size.width.toInt()}x${size.height.toInt()} @1.3x', (t) async {
      for (final u in kUpperUnits) {
        await pumpAt(t, UpperUnitFlow(key: ValueKey(u.id), unit: u), size, scale: 1.3);
        await walkUnit(t, u, '${u.unitCode} ${size.width.toInt()}x${size.height.toInt()}', full: false);
      }
    });
  }

  for (final size in sizes) {
    for (final scale in scales) {
      final label = '${size.width.toInt()}x${size.height.toInt()} @${scale}x';
      testWidgets('오버플로 0 (단원 고르기·학년군): $label', (t) async {
        await pumpAt(t, const ElemKoAllCourse(), size, scale: scale);
        _clean(t, '$label 1·2');
        await _tap(t, 'term-tab-P', label);
        for (final band in ['band-34', 'band-56']) {
          await _tap(t, band, label);
          for (final term in band == 'band-34' ? kUpper34Terms : kUpper56Terms) {
            await _tap(t, 'uterm-tab-${term.code}', label);
            final grid = find.descendant(of: find.byKey(ValueKey('upper-grid-${term.code}')), matching: find.byType(Scrollable)).first;
            for (final u in term.units) {
              await t.scrollUntilVisible(find.byKey(ValueKey('uunit-title-${u.unitCode}')), 120, scrollable: grid);
              await settle(t);
              _clean(t, '$label ${u.unitCode}');
            }
            await t.drag(grid, const Offset(0, 2000));
            await settle(t);
          }
          await _tap(t, 'uunit-card-${band == 'band-34' ? '4-2-02' : '6-2-02'}', '$label 잠금 안내');
          expect(find.byKey(const ValueKey('upper-locked-hint')), findsOneWidget);
        }
      });
    }
  }

  // O·X: 넓은 화면에서 쌓아도 들어가면 위아래, 넘치면 좌우. 가장 긴 O·X 문제로 전 해상도 × 배율.
  List<(UpperKoUnit, int)> ofType(ProblemType ty) => [
    for (final u in kUpperUnits)
      for (var i = 0; i < u.problems.length; i++)
        if (u.problems[i].type == ty) (u, i),
  ];
  final oxAll = ofType(ProblemType.ox);
  int oxLen((UpperKoUnit, int) e) {
    final p = e.$1.problems[e.$2];
    return p.stem.length + (p.passage?.length ?? 0) * 2 + p.options.join().length + [p.hint, p.explain].map((x) => x.length).reduce((a, b) => a > b ? a : b);
  }

  // 고르기·문장 찾기도 같은 규칙: 가장 긴 것과 가장 짧은 것.
  final extra = <(UpperKoUnit, int)>{};
  for (final ty in [ProblemType.choice, ProblemType.pick]) {
    final all = ofType(ty)..sort((a, b) => oxLen(b).compareTo(oxLen(a)));
    extra
      ..add(all.first)
      ..add(all.last);
  }

  final oxLong = ([...oxAll]..sort((a, b) => oxLen(b).compareTo(oxLen(a)))).first;
  final oxShort = ([...oxAll]..sort((a, b) => oxLen(a).compareTo(oxLen(b)))).first;
  for (final e in {oxLong, oxShort, ...extra}) {
    for (final size in sizes) {
      for (final scale in scales) {
        final label = '${e.$1.problems[e.$2].type.name} ${e.$1.unitCode}#${e.$2 + 1} ${size.width.toInt()}x${size.height.toInt()} @${scale}x';
        testWidgets('오버플로 0: $label', (t) async {
          await pumpAt(t, UpperUnitFlow(unit: e.$1), size, scale: scale);
          await toOxRevealed(t, e.$1, e.$2, label);
        });
      }
    }
  }

  testWidgets('O·X: 태블릿에서는 좌우로 나누지 않고 위아래로 쌓는다', (t) async {
    final u = kUpperUnits.first;
    final i = u.problems.indexWhere((p) => p.type == ProblemType.ox);
    await pumpAt(t, UpperUnitFlow(unit: u), previewTablet);
    await toOxRevealed(t, u, i, 'OX 태블릿');
    expect(find.byKey(const ValueKey('upper-stacked')), findsOneWidget);
    // 쌓으면 O·X 단추가 문제 카드 아래에 온다.
    final q = t.getRect(find.byKey(ValueKey('upper-problem-$i')));
    final o = t.getRect(find.byKey(const ValueKey('upper-opt-0')));
    expect(o.top, greaterThan(q.bottom - 1));
  });

  testWidgets('O·X: 지문이 길어 쌓으면 넘치는 폰 가로에서는 좌우로 나눈다', (t) async {
    final base = kUpperUnits.first;
    final long = UpperKoUnit(
      id: base.id,
      unitCode: base.unitCode,
      grade: base.grade,
      semester: base.semester,
      title: base.title,
      goal: base.goal,
      standards: base.standards,
      domains: base.domains,
      cards: base.cards,
      learnedWords: base.learnedWords,
      problems: [
        UpperProblem(
          type: ProblemType.ox,
          stem: '다음 글에서 밑줄 친 두 낱말은 서로 뜻이 반대인 말이다.',
          passage: List.filled(4, '봄이 오면 들판에 새싹이 돋고, 겨울이 오면 나무는 잎을 떨군다. 높은 산과 낮은 언덕이 이어진다.').join(' '),
          options: const ['O', 'X'],
          answer: 0,
          explain: '높다와 낮다는 뜻이 서로 맞서는 반대말이에요.',
          hint: '두 낱말의 뜻이 같은 방향인지, 맞서는지 살펴봐요.',
        ),
      ],
    );
    Future<void> skipConcept() async {
      for (var i = 0; i < base.cards.fold(0, (a, c) => a + c.lines.length); i++) {
        await tapKey(t, 'upper-next');
      }
    }

    await pumpAt(t, UpperUnitFlow(unit: long), const Size(844, 390), scale: 1.3);
    await skipConcept();
    await tapKey(t, 'upper-opt-1');
    _clean(t, 'OX 긴 지문');
    expect(find.byKey(const ValueKey('upper-stacked')), findsNothing);
    expectKeyVisible(t, 'upper-retry', where: 'OX 긴 지문');
    _clean(t, 'OX 긴 지문 분할 오버플로');
    await pumpAt(t, UpperUnitFlow(key: const ValueKey('tab'), unit: long), previewTablet);
    await skipConcept();
    expect(find.byKey(const ValueKey('upper-stacked')), findsOneWidget);
    _clean(t, 'OX 긴 지문 태블릿');
  });

  testWidgets('동작 줄이기(disableAnimations)에서도 한 바퀴가 그대로 돈다', (t) async {
    final u = kUpperUnits[3];
    await pumpAt(
      t,
      Builder(
        builder: (ctx) => MediaQuery(
          data: MediaQuery.of(ctx).copyWith(disableAnimations: true),
          child: UpperUnitFlow(unit: u),
        ),
      ),
      previewPhone,
    );
    await walkUnit(t, u, '${u.unitCode} 동작 줄이기', full: false);
  });

  testWidgets('눌림 효과: 누르는 동안 작아졌다가 떼면 돌아온다', (t) async {
    await pumpAt(t, UpperUnitFlow(unit: kUpperUnits.first), previewTablet);
    final btn = find.byKey(const ValueKey('upper-next'));
    final scaleOf = () => t.widget<AnimatedScale>(find.descendant(of: btn, matching: find.byType(AnimatedScale)).first).scale;
    expect(scaleOf(), 1);
    final g = await t.startGesture(t.getCenter(btn));
    await t.pump(const Duration(milliseconds: 100));
    expect(scaleOf(), lessThan(1));
    await g.up();
    await t.pump(const Duration(milliseconds: 300));
    expect(scaleOf(), 1);
  });

  testWidgets('순서 맞추기 좌우 분할에서도 문제와 보기 윗단이 같다', (t) async {
    final u = kUpperUnits.firstWhere((u) => u.problems.any((p) => p.type == ProblemType.order));
    final i = u.problems.indexWhere((p) => p.type == ProblemType.order);
    await pumpAt(t, UpperUnitFlow(unit: u), previewTablet);
    final n = u.cards.fold(0, (a, c) => a + c.lines.length);
    for (var k = 0; k < n; k++) {
      await tapKey(t, 'upper-next');
    }
    for (var k = 0; k < i; k++) {
      final p = u.problems[k];
      if (p.type == ProblemType.order) {
        for (var j = 0; j < p.options.length; j++) {
          await tapKey(t, 'upper-ord-$j');
        }
      } else {
        await tapKey(t, 'upper-opt-${p.answer}');
      }
      await tapKey(t, 'upper-next');
    }
    expect(find.byKey(const ValueKey('upper-split')), findsOneWidget);
    final q = t.getRect(find.byKey(ValueKey('upper-problem-$i')));
    final o = t.getRect(find.byKey(const ValueKey('upper-ord-slots')));
    expect((q.top - o.top).abs(), lessThanOrEqualTo(1.5), reason: '순서 윗단 q=${q.top} o=${o.top}');
  });

  tearDownAll(() => debugPrint('초3~6 오버플로 검증 지점 수: $_checks'));
}

/// O·X 문제까지 가서 두 번 틀려 정답 공개(가장 긴 상태)까지 간다.
Future<void> toOxRevealed(WidgetTester t, UpperKoUnit u, int idx, String label) async {
  final n = u.cards.fold(0, (a, c) => a + c.lines.length);
  for (var i = 0; i < n; i++) {
    await tapKey(t, 'upper-next');
  }
  for (var i = 0; i < idx; i++) {
    final p = u.problems[i];
    if (p.type == ProblemType.order) {
      for (var k = 0; k < p.options.length; k++) {
        await tapKey(t, 'upper-ord-$k');
      }
    } else {
      await tapKey(t, 'upper-opt-${p.answer}');
    }
    await tapKey(t, 'upper-next');
  }
  final p = u.problems[idx];
  final wrong = p.answer == 0 ? 1 : 0;
  await tapKey(t, 'upper-opt-$wrong');
  _clean(t, '$label 힌트');
  expectKeyVisible(t, 'upper-retry', where: '$label');
  await tapKey(t, 'upper-retry');
  await tapKey(t, 'upper-opt-$wrong');
  _clean(t, '$label 공개');
  expectKeyVisible(t, 'upper-next', where: '$label 다음');
  // 공개 상태(가장 긴 상태)에서 모든 답 단추가 화면에 보이는지(필요하면 스크롤해서).
  for (var k = 0; k < p.options.length; k++) {
    await t.ensureVisible(find.byKey(ValueKey('upper-opt-$k')));
    await t.pump();
    expectKeyVisible(t, 'upper-opt-$k', where: '$label 답 $k');
  }
  final stacked = find.byKey(const ValueKey('upper-stacked')).evaluate().isNotEmpty;
  final split = find.byKey(const ValueKey('upper-split')).evaluate().isNotEmpty;
  if (stacked) {
    // 쌓았을 때 빈자리가 지나치게 크지 않은지: 문제~피드백 묶음이 본문 높이의 30% 이상.
    final view = t.view.physicalSize / t.view.devicePixelRatio;
    final top = t.getRect(find.byKey(ValueKey('upper-problem-$idx'))).top;
    final bottom = t.getRect(find.byKey(const ValueKey('upper-feedback-revealed'))).bottom;
    expect(bottom - top, greaterThan(view.height * 0.3), reason: '$label 쌓기 빈자리');
    // 넘치지 않아 스크롤 없이 다음 버튼까지 한 화면에 들어간다.
    expect(bottom, lessThanOrEqualTo(view.height), reason: '$label 쌓기 높이');
  }
  if (split) {
    final scroll = find.descendant(of: find.byKey(const ValueKey('upper-answers')), matching: find.byType(Scrollable));
    if (scroll.evaluate().isNotEmpty) {
      t.state<ScrollableState>(scroll).position.jumpTo(0);
      await t.pump();
    }
    final q = t.getRect(find.byKey(ValueKey('upper-problem-$idx')));
    final o = t.getRect(find.byKey(const ValueKey('upper-answers')));
    expect((q.top - o.top).abs(), lessThanOrEqualTo(1.5), reason: '$label 윗단 맞춤 q=${q.top} o=${o.top}');
  }
  debugPrint('LAYOUT $label ${stacked ? 'stacked' : (split ? 'split' : 'column')}');
}
