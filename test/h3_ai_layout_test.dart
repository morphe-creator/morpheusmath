// 고3 「인공지능 수학」 화면 넘침 검사.
//
// - 네 단원의 모든 개념 나무: 대화형 개념 화면(왼쪽 그림 · 오른쪽 호롱이 물음)을
//   처음부터 끝까지 버튼으로 답하며 넘긴다(틀린 답 반응 · 정답 반응 포함).
// - AI 실험 3종(픽셀 · 스팸 거르개 · 경사 하강): 탭 · 슬라이더 · 자동 걸음까지 조작한다.
// - 800×360 · 915×412 · 1280×800 × 글자 100% · 130%에서 넘침(RenderFlex overflow 등) 0.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_data.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_intro.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_opt.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_ai_pred.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_ai_lab.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const _scales = [1.0, 1.3];

late SharedPreferences _prefs;

Future<void> _initPrefs() async {
  // 읽어 주기는 끄고 글자 크기 설정은 기본(1.0)으로 둔다.
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false});
  _prefs = await SharedPreferences.getInstance();
}

/// 시스템 글자 배율만 [scale]로 바꾼 앱.
Widget _wrap(Widget home, double scale) => ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(_prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (c, ch) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: ch!),
        home: home,
      ),
    );

Future<Widget> _app(Widget home, double scale) async {
  await _initPrefs();
  return _wrap(home, scale);
}

void _size(WidgetTester t, Size s) {
  t.view.physicalSize = s;
  t.view.devicePixelRatio = 1;
}

Future<void> _settle(WidgetTester t, [int n = 4]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _clear(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 1));
}

bool _enabled(WidgetTester t, String key) {
  final f = find.byKey(ValueKey(key));
  if (f.evaluate().isEmpty) return false;
  final w = t.widget(f);
  if (w is ButtonStyleButton) return w.onPressed != null;
  if (w is InkWell) return w.onTap != null;
  return true;
}

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  await t.ensureVisible(f);
  await t.tap(f, warnIfMissed: false);
  await _settle(t, 3);
}

ElemLessonPlan? _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().firstOrNull;

/// 넘침 등 예외를 모은다(한 화면에서 멈추지 않고 끝까지 돌며 모두 찾는다).
final _problems = <String>[];

void _ok(WidgetTester t, String where) {
  final e = t.takeException();
  if (e != null) _problems.add('$where: ${e.toString().split('\n').first}');
}

final _units = [unitH3AiIntro, unitH3AiData, unitH3AiPred, unitH3AiOpt];

/// 개념 화면을 끝까지 넘기며 화면마다 넘침을 확인한다. 넘긴 화면 수를 돌려준다.
Future<int> _walk(WidgetTester t, String where) async {
  var pages = 0;
  for (var guard = 0; guard < 400; guard++) {
    _ok(t, '$where 화면 $pages');
    final gated = find.byKey(const ValueKey('elem-concept-progress-blocked')).evaluate().isNotEmpty;
    if (!gated && _enabled(t, 'elem-concept-finish')) break;
    if (!gated && _enabled(t, 'elem-concept-next')) {
      await _tap(t, 'elem-concept-next');
      pages++;
      continue;
    }
    // 물음에 답한다: 보기 버튼은 앞에서부터(틀린 답 반응도 지나간다), 입력형은 1을 넣는다.
    var answered = false;
    for (var i = 0; i < 8 && !answered; i++) {
      final k = 'elem-step-choice-$i';
      if (_enabled(t, k)) {
        await _tap(t, k);
        _ok(t, '$where 화면 $pages 보기 $i');
        answered = true;
      }
    }
    if (!answered && _enabled(t, 'elem-key-1')) {
      await _tap(t, 'elem-key-1');
      _ok(t, '$where 화면 $pages 입력');
      if (_enabled(t, 'elem-key-ok')) await _tap(t, 'elem-key-ok');
      answered = true;
    }
    if (!answered) {
      final keys = [for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String>).evaluate()) '${(e.widget.key! as ValueKey<String>).value}:${e.widget.runtimeType}'];
      fail('$where 화면 $pages: 넘길 수도, 답할 수도 없음 $keys');
    }
  }
  expect(find.byKey(const ValueKey('elem-concept-finish')), findsOneWidget, reason: where);
  return pages;
}

void main() {
  group('대화형 개념 화면 넘침 0', () {
    for (final unit in _units) {
      testWidgets('${unit.id}: 모든 나무 × 3해상도 × 100%/130%', (t) async {
        addTearDown(t.view.reset);
        _problems.clear();
        var trees = 0;
        var walked = 0;
        for (final tree in unit.trees) {
          final plan = _plan(tree);
          if (plan == null) continue;
          trees++;
          for (final size in _sizes) {
            for (final scale in _scales) {
              final where = '${tree.id} ${size.width.toInt()}×${size.height.toInt()} ×$scale';
              _size(t, size);
              await t.pumpWidget(await _app(ElemStepConceptView(key: ValueKey(where), title: tree.title, plan: plan), scale));
              await _settle(t);
              // Step 칩으로 각 화면 첫 장면을 한 번씩 연다.
              for (var i = 0; i < plan.steps.length; i++) {
                if (find.byKey(ValueKey('elem-step-chip-$i')).evaluate().isEmpty) continue;
                await _tap(t, 'elem-step-chip-$i');
                _ok(t, '$where 칩 $i');
              }
              await _tap(t, 'elem-step-chip-0');
              final pages = await _walk(t, where);
              walked += pages;
              expect(pages, greaterThan(plan.steps.length - 1), reason: where);
              await _clear(t);
            }
          }
        }
        expect(trees, greaterThan(0), reason: unit.id);
        debugPrint('[넘침 검사] ${unit.id}: 개념 나무 $trees개 × 6환경 · 넘긴 화면 $walked개 · 문제 ${_problems.length}건');
        expect(_problems, isEmpty, reason: _problems.join('\n'));
      });
    }
  });

  group('AI 실험 넘침 0 · 조작', () {
    for (final kind in H3AiLabKinds.all) {
      testWidgets('$kind 실험 × 3해상도 × 100%/130%', (t) async {
        addTearDown(t.view.reset);
        _problems.clear();
        for (final size in _sizes) {
          for (final scale in _scales) {
            final where = '$kind ${size.width.toInt()}×${size.height.toInt()} ×$scale';
            _size(t, size);
            await t.pumpWidget(await _app(Scaffold(body: SafeArea(child: H3AiLabPanel(kind: kind, title: 'AI 실험'))), scale));
            await _settle(t);
            expect(find.byKey(ValueKey('h3-ai-lab-$kind')), findsOneWidget);
            _ok(t, '$where 처음');
            switch (kind) {
              case H3AiLabKinds.pixel:
                for (final (i, j) in [(0, 0), (1, 2), (3, 4), (6, 0)]) {
                  await _tap(t, 'h3-pixel-$i-$j');
                }
                await _tap(t, 'h3-pixel-check');
                _ok(t, '$where 확인');
                await _tap(t, 'h3-pixel-clear');
                await _tap(t, 'h3-pixel-next');
                await _tap(t, 'h3-pixel-classify');
                expect(find.textContaining('거리 8: 1칸'), findsNothing);
                await _tap(t, 'h3-pixel-guess-8');
                expect(find.textContaining('거리 8: 1칸'), findsOneWidget);
                _ok(t, '$where 분류');
                await _tap(t, 'h3-pixel-4-0');
                await _tap(t, 'h3-pixel-5-0');
                expect(find.textContaining('거리 8: 1칸'), findsNothing);
                await _tap(t, 'h3-pixel-guess--1');
                expect(find.textContaining('동률이에요'), findsOneWidget);
                _ok(t, '$where 동률');
                await _tap(t, 'h3-pixel-sample');
                expect(find.textContaining('동률이에요'), findsNothing);
                await _tap(t, 'h3-pixel-trace');
                expect(find.byKey(const ValueKey('h3-pixel-check')), findsOneWidget);
              case H3AiLabKinds.spam:
                for (var round = 0; round < 3; round++) {
                  final words = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('h3-spam-word-'));
                  final ks = [for (final e in words.evaluate()) (e.widget.key! as ValueKey<String>).value];
                  for (final k in ks.take(2)) {
                    await _tap(t, k);
                  }
                  await _tap(t, round.isEven ? 'h3-spam-guess-spam' : 'h3-spam-guess-ham');
                  _ok(t, '$where 판정 $round');
                  await _tap(t, 'h3-spam-next');
                }
              case H3AiLabKinds.descent:
                for (final dx in [-400.0, 120.0, 400.0]) {
                  final s = find.byKey(const ValueKey('h3-descent-eta'));
                  await t.ensureVisible(s);
                  await t.drag(s, Offset(dx, 0), warnIfMissed: false);
                  await _settle(t, 2);
                  await _tap(t, 'h3-descent-step');
                  await _tap(t, 'h3-descent-auto');
                  _ok(t, '$where η 끌기 $dx');
                }
                await _tap(t, 'h3-descent-reset');
            }
            _ok(t, '$where 끝');
            await _clear(t);
          }
        }
        expect(_problems, isEmpty, reason: _problems.join('\n'));
      });
    }
  });

  group('실험 모델', () {
    test('픽셀: 숫자 0~9 모양 · 차이 칸 수', () {
      for (var d = 0; d <= 9; d++) {
        final m = H3PixelLogic.matrix(d);
        expect(m.length, H3PixelLogic.rows);
        expect(m.every((r) => r.length == H3PixelLogic.cols), isTrue);
        expect(H3PixelLogic.diff(m, m), 0);
        expect(H3PixelLogic.diff(H3PixelLogic.empty(), m), H3PixelLogic.ones(m));
      }
    });
    test('스팸: 모든 예시 메일이 이름표와 같게 분류된다', () {
      for (final (on, spam) in H3SpamModel.mails) {
        expect(H3SpamModel.isSpam(on), spam, reason: '$on');
        expect(H3SpamModel.posterior(on), inInclusiveRange(0, 1));
      }
      expect(H3SpamModel.posterior(const []), closeTo(H3SpamModel.prior, 1e-9));
    });
    test('경사 하강: η에 따라 수렴 · 진동 · 발산', () {
      expect(H3DescentModel.step(0, 0.25), closeTo(1.5, 1e-9));
      final conv = H3DescentModel.path(0.25, 20);
      expect((conv.last - H3DescentModel.p).abs(), lessThan(1e-3));
      final div = H3DescentModel.path(1.2, 10);
      expect((div.last - H3DescentModel.p).abs(), greaterThan(10));
      expect(H3DescentModel.factor(0.5), closeTo(0, 1e-9));
    });
  });
}
