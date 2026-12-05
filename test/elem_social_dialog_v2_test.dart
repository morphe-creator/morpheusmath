// 초등 사회 UX v2 — 호롱이 대화형 개념 템플릿 + 초3 1단원 시범 검사.
//
// - 초3 1단원 원고: 11스텝 · 말풍선 2~3문장 · 반응 단추 1~2개 · 개념 확인 정답 1개 · 캡션 20자 이하
// - WebP 6장 + 호롱이 초상: 파일 존재 · 150KB 이하 · 실제 디코드
// - 스텝 전환 · 버튼 반응 · 개념 확인 오답 도움말/재선택 · 마무리 단추(연습/인터랙션/끝)
// - 가로 800×360 · 915×412 · 1280×800 × 글씨 100%·130%: 오버플로 0 + 오른쪽 대화 칸 세로 스크롤 불필요
// - 24단원: 원고 입력 23단원(그림 3장씩 69장) + 시범 1단원 → 파일·크기·연결·pubspec 무결성,
//   공용 변환 14스텝 구성, 전 단원 끝까지 오버플로 0 · 단원 맵 → 대화 → 진도 저장
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialog_builder.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialog_g3u1.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialog_specs.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_dialogs.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_progress.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_models.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_art.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_calm_art.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_dialog_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_horong.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_practice_screen.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_unit_map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _landscape = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const _scales = [1.0, 1.3];

final _units = [for (final c in ElemSocialCourses.all) ...c.units];
ElemSocialUnit _u(String id) => ElemSocialCourses.unitById(id)!;

Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false});
  return SharedPreferences.getInstance();
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(SharedPreferences prefs, Widget home, {double scale = 1.0}) => ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        elemSocialProgressProvider.overrideWithValue(ElemSocialProgressStore(prefs: prefs)),
        elemSocialSpeakerProvider.overrideWithValue(const ElemSocialSilentSpeaker()),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      ),
    );

Future<void> _settle(WidgetTester tester, [int ms = 500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await _settle(tester, 500);
}

void _noOverflow(WidgetTester tester, String where) {
  final e = tester.takeException();
  expect(e, isNull, reason: '$where: $e');
}

String _bubble(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('elem-soc-dialog-bubble')).last).data!;

String _progress(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('elem-soc-dialog-progress'))).data!;

/// 오른쪽 대화 칸이 스크롤 없이 다 보이는지(넘칠 거리 0).
double _overScroll(WidgetTester tester) {
  final s = tester.state<ScrollableState>(
    find.descendant(of: find.byKey(const ValueKey('elem-soc-dialog-scroll')), matching: find.byType(Scrollable)).first,
  );
  return s.position.maxScrollExtent;
}

/// 정답(또는 첫) 단추를 눌러 스텝을 푼다.
int _solveIndex(ElemSocDialogStep s) {
  if (s.kind == ElemSocDialogKind.check) return s.replies.indexWhere((r) => r.correct == true);
  return 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('초3 1단원 원고', () {
    final steps = g3SocUnit1Dialog.steps;

    test('11스텝: 말 걸기 7 · 개념 확인 3 · 마무리 1, id 중복 없음', () {
      expect(steps.length, 11);
      expect(steps.where((s) => s.kind == ElemSocDialogKind.talk).length, 7);
      expect(steps.where((s) => s.kind == ElemSocDialogKind.check).length, 3);
      expect(steps.last.kind, ElemSocDialogKind.finale);
      expect(steps.map((s) => s.id).toSet().length, steps.length);
      expect(elemSocialDialogFor(_u('g3-soc-1')), same(g3SocUnit1Dialog));
    });

    test('말풍선 2~3문장 이내·짧게, 반응 단추 1~2개, 해요체, 캡션 20자 이하', () {
      final sentence = RegExp(r'[.!?](\s|$)');
      for (final s in steps) {
        final text = s.lines.join(' ');
        expect(sentence.allMatches(text).length, inInclusiveRange(1, 3), reason: s.id);
        expect(text.length, lessThanOrEqualTo(80), reason: s.id);
        expect(s.visual.caption.length, lessThanOrEqualTo(20), reason: s.id);
        expect(s.visual.asset, isNotNull, reason: s.id);
        if (s.kind == ElemSocDialogKind.finale) {
          expect(s.replies, isEmpty);
          continue;
        }
        expect(s.replies.length, inInclusiveRange(1, 2), reason: s.id);
        for (final r in s.replies) {
          expect(r.label.length, lessThanOrEqualTo(15), reason: '${s.id} ${r.label}');
          expect(r.reaction.length, lessThanOrEqualTo(60), reason: '${s.id} ${r.reaction}');
          expect(sentence.allMatches(r.reaction).length, inInclusiveRange(1, 3), reason: r.reaction);
          expect(r.reaction.contains('다.') && !r.reaction.contains('요'), isFalse, reason: '해요체 ${r.reaction}');
        }
        if (s.kind == ElemSocDialogKind.check) {
          expect(s.replies.where((r) => r.correct == true).length, 1, reason: s.id);
          expect(s.replies.where((r) => r.correct == false).length, s.replies.length - 1, reason: s.id);
        }
      }
    });

    test('개념 확인 정답 자리가 한쪽으로 쏠리지 않는다', () {
      final pos = [for (final s in steps.where((s) => s.kind == ElemSocDialogKind.check)) _solveIndex(s)];
      expect(pos.toSet().length, greaterThan(1));
    });

    test('WebP 6장 + 호롱이 초상: 파일 존재 · ≤150KB · RIFF/WEBP 머리', () {
      expect(kG3U1Assets.length, 6);
      for (final s in steps) {
        expect(kG3U1Assets, contains(s.visual.asset));
      }
      for (final p in [...kG3U1Assets, kElemSocHorongAvatar]) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: p);
        final bytes = f.readAsBytesSync();
        expect(bytes.length, lessThanOrEqualTo(150 * 1024), reason: p);
        expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: p);
        expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: p);
      }
    });
  });

  group('24단원 원고 · 그림 연결', () {
    final specUnits = _units.where((u) => kElemSocialDialogSpecs.containsKey(u.id)).toList();

    test('원고 입력 23단원 + 시범 1단원 = 24단원 전부 실제 WebP 대화(자동 변환 단원 0)', () {
      expect(_units.length, 24);
      expect(kElemSocialDialogSpecs.length, 23);
      expect(specUnits.length, 23);
      for (final u in _units) {
        expect(elemSocialDialogFor(u).handcrafted, isTrue, reason: u.id);
        expect(elemSocialCoverAsset(u.id), isNotNull, reason: u.id);
      }
    });

    test('원고 입력: 그림 3장 · 캡션 20자 이하 · 그림 배치 0~2 · 파일 이름 규칙', () {
      for (final u in specUnits) {
        final spec = kElemSocialDialogSpecs[u.id]!;
        expect(spec.unitId, u.id);
        expect(spec.images.length, 3, reason: u.id);
        expect(spec.stepImage.length, u.steps.length, reason: u.id);
        expect(spec.stepImage.every((i) => i >= 0 && i < 3), isTrue, reason: u.id);
        expect(spec.stepImage.toSet().length, 3, reason: '${u.id}: 그림 3장을 모두 쓴다');
        expect(spec.assetDir, 'assets/images/elem_social/g${u.grade}/unit${u.number.toString().padLeft(2, '0')}');
        for (final im in spec.images) {
          expect(im.caption.length, lessThanOrEqualTo(20), reason: im.caption);
          expect(im.file, matches(RegExp('^${RegExp.escape(u.id)}_[a-z_]+\\.webp\$')), reason: im.file);
        }
      }
    });

    test('24단원 WebP 69장 + 시범 6장: 파일 존재 · ≤256KB · RIFF/WEBP · 1280×720(VP8 머리) · 중복 없음', () {
      final all = <String>[];
      for (final u in _units) {
        final assets = elemSocialDialogAssets(u.id);
        expect(assets.length, u.id == 'g3-soc-1' ? 6 : 3, reason: u.id);
        all.addAll(assets);
      }
      expect(all.length, 75);
      expect(all.toSet().length, 75);
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final p in all) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: p);
        final bytes = f.readAsBytesSync();
        expect(bytes.length, lessThanOrEqualTo(256 * 1024), reason: p);
        expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: p);
        expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: p);
        expect(pubspec, contains('- ${p.substring(0, p.lastIndexOf('/') + 1)}'), reason: 'pubspec: $p');
        if (!p.contains('/g3/unit01/')) {
          // 손실 압축(VP8 ) 머리에서 가로·세로 읽기.
          expect(String.fromCharCodes(bytes.sublist(12, 16)), 'VP8 ', reason: p);
          final w = (bytes[26] | (bytes[27] << 8)) & 0x3fff;
          final h = (bytes[28] | (bytes[29] << 8)) & 0x3fff;
          expect([w, h], [1280, 720], reason: p);
        }
      }
      // 폴더 안에 쓰지 않는 그림이 남아 있지 않다.
      for (final dir in all.map((p) => p.substring(0, p.lastIndexOf('/'))).toSet()) {
        for (final f in Directory(dir).listSync().whereType<File>()) {
          expect(all, contains(f.path.replaceAll('\\', '/')), reason: '남는 파일: ${f.path}');
        }
      }
    });

    test('공용 변환: 첫인사 1 + 개념 10 + 개념 확인 2 + 마무리 1 = 14스텝, 개념·예시·해설 보존', () {
      for (final u in specUnits) {
        final spec = kElemSocialDialogSpecs[u.id]!;
        final d = elemSocialDialogFor(u);
        expect(d.steps.length, 14, reason: u.id);
        expect(d.steps.map((s) => s.id).toSet().length, 14, reason: u.id);
        expect(d.steps.first.lines.first, startsWith('안녕하세요, 저는 호롱이에요!'));
        expect(d.steps.first.lines.last, spec.hello);
        expect(d.steps.first.visual.asset, spec.assetAt(0));
        final concept = d.steps.where((s) => s.tag == '생활 장면' || s.tag == '핵심 개념').toList();
        expect(concept.length, 10, reason: u.id);
        for (var i = 0; i < u.steps.length; i++) {
          final a = concept[i * 2];
          final b = concept[i * 2 + 1];
          expect(a.lines, u.steps[i].story);
          expect(a.visual.asset, spec.assetAt(spec.stepImage[i]));
          expect(a.replies.first.reaction, contains(u.steps[i].question));
          expect(b.lines, [u.steps[i].point]);
          expect(b.replies.first.reaction, u.steps[i].example);
          if (u.steps[i].data != null) expect(b.visual.data, same(u.steps[i].data));
        }
        final checks = d.steps.where((s) => s.kind == ElemSocDialogKind.check).toList();
        expect(checks.length, 2, reason: u.id);
        // 참 1 · 거짓 1 → 정답 자리가 한쪽으로 쏠리지 않는다.
        expect(checks.map((c) => c.replies.indexWhere((r) => r.correct == true)).toSet(), {0, 1}, reason: u.id);
        final picked = elemSocCheckProblems(u);
        for (var k = 0; k < 2; k++) {
          expect(checks[k].lines.last, picked[k].prompt);
          expect(checks[k].replies.where((r) => r.correct == true).single.reaction, contains(picked[k].explain));
          expect(checks[k].replies.where((r) => r.correct == false).single.reaction, kElemSocCheckRetry);
          expect(checks[k].visual.asset, isNotNull);
        }
        expect(d.steps.last.kind, ElemSocDialogKind.finale);
        expect(d.steps.last.lines.last, contains(spec.recap));
        for (final s in d.steps) {
          expect(s.visual.caption.length, lessThanOrEqualTo(20), reason: s.id);
          for (final r in s.replies) {
            expect(r.reaction, matches(RegExp(r'(요|다|요\.|요!|요\?|[.!?)」])$')), reason: '${s.id} ${r.reaction}');
          }
        }
      }
    });

    test('하위 호환: 원고가 없는 단원은 기존 5단계 자동 변환(11스텝)', () {
      final u = _units[1];
      final d = elemSocialDialogFromLegacy(u);
      expect(d.handcrafted, isFalse);
      expect(d.steps.length, u.steps.length * 2 + 1);
    });

    test('차분한 안내 카드: 장면 40종 모두 아이콘 하나', () {
      for (final s in ElemSocScene.values) {
        expect(elemSocSceneEmoji(s), isNotEmpty);
      }
    });
  });

  group('화면 동작', () {
    testWidgets('WebP 실제 디코드: 6장 + 호롱이 초상', (tester) async {
      _size(tester, const Size(1280, 800));
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final ctx = tester.element(find.byType(SizedBox));
      await tester.runAsync(() async {
        for (final p in [...kG3U1Assets, kElemSocHorongAvatar]) {
          var failed = false;
          await precacheImage(AssetImage(p), ctx, onError: (_, _) => failed = true);
          expect(failed, isFalse, reason: p);
        }
      });
    });

    testWidgets('초3 1단원: 반응 단추 → 맞춤 반응 → 다음, 개념 확인 오답 도움말·재선택, 마무리', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      final exits = <ElemSocDialogExit>[];
      await tester.pumpWidget(_app(prefs, ElemSocialDialogScreen(unit: _u('g3-soc-1'), onFinished: exits.add)));
      await _settle(tester);
      final steps = g3SocUnit1Dialog.steps;

      // 위 막대: 진행 점 11개 + n / N, 설정 단추.
      expect(_progress(tester), '1 / 11');
      for (var i = 0; i < 11; i++) {
        expect(find.byKey(ValueKey('elem-soc-dialog-dot-$i')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('study-settings')), findsOneWidget);
      expect(tester.getSize(find.byKey(const ValueKey('elem-soc-dialog-topbar'))).height, inInclusiveRange(44, 52));

      // 좌우 비율 약 46 : 54, 왼쪽은 그림 + 캡션만.
      final left = tester.getSize(find.byKey(const ValueKey('elem-soc-dialog-visual')));
      final right = tester.getSize(find.byKey(const ValueKey('elem-soc-dialog-pane')));
      expect(right.width / (left.width + right.width), inInclusiveRange(0.5, 0.6));
      expect(find.byKey(ValueKey('elem-soc-dialog-img-${steps[0].visual.asset}')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-soc-dialog-caption')), findsOneWidget);

      for (var i = 0; i < steps.length; i++) {
        final s = steps[i];
        expect(_progress(tester), '${i + 1} / 11');
        expect(_bubble(tester), s.lines.join('\n'));
        expect(find.byKey(ValueKey('elem-soc-horong-${s.mood.name}')), findsOneWidget);
        expect(find.text(s.visual.caption), findsOneWidget);
        if (s.kind == ElemSocDialogKind.finale) break;
        // 반응 전에는 「다음으로」가 없다.
        expect(find.byKey(const ValueKey('elem-soc-dialog-next')), findsNothing);
        if (s.kind == ElemSocDialogKind.check) {
          final wrong = s.replies.indexWhere((r) => r.correct == false);
          await _tap(tester, 'elem-soc-dialog-reply-$wrong');
          expect(_bubble(tester), s.replies[wrong].reaction);
          expect(find.byKey(const ValueKey('elem-soc-dialog-next')), findsNothing);
          // 틀린 단추는 다시 누를 수 없다.
          await tester.tap(find.byKey(ValueKey('elem-soc-dialog-reply-$wrong')));
          await tester.pump();
          expect(_bubble(tester), s.replies[wrong].reaction);
        }
        final k = s.kind == ElemSocDialogKind.check ? _solveIndex(s) : i % s.replies.length;
        await _tap(tester, 'elem-soc-dialog-reply-$k');
        expect(_bubble(tester), s.replies[k].reaction);
        expect(find.text('나: ${s.replies[k].label}'), findsOneWidget);
        expect(find.byKey(ValueKey('elem-soc-horong-${s.replies[k].mood.name}')), findsOneWidget);
        _noOverflow(tester, s.id);
        await _tap(tester, 'elem-soc-dialog-next');
      }

      // 이전으로 돌아가면 이미 고른 반응이 그대로 보인다.
      await _tap(tester, 'elem-soc-dialog-prev');
      expect(_progress(tester), '10 / 11');
      expect(find.byKey(const ValueKey('elem-soc-dialog-next')), findsOneWidget);
      await _tap(tester, 'elem-soc-dialog-next');

      expect(find.byKey(const ValueKey('elem-soc-dialog-go-practice')), findsOneWidget);
      expect(find.text('지도 찍기'), findsOneWidget);
      await _tap(tester, 'elem-soc-dialog-go-act');
      await _tap(tester, 'elem-soc-dialog-go-practice');
      await _tap(tester, 'elem-soc-dialog-done');
      expect(exits, [ElemSocDialogExit.interaction, ElemSocDialogExit.practice, ElemSocDialogExit.done]);
      _noOverflow(tester, 'flow');
      await _clear(tester);
    });

    testWidgets('그림 탭 → 전체 화면 확대 → 닫기, 스텝이 바뀌면 왼쪽 그림이 페이드 전환', (tester) async {
      _size(tester, const Size(915, 412));
      final prefs = await _prefs();
      await tester.pumpWidget(_app(prefs, ElemSocialDialogScreen(unit: _u('g3-soc-1'), initialStep: 1)));
      await _settle(tester);
      await _tap(tester, 'elem-soc-dialog-visual');
      expect(find.byKey(const ValueKey('elem-soc-dialog-zoom')), findsOneWidget);
      await _tap(tester, 'elem-soc-dialog-zoom-close');
      expect(find.byKey(const ValueKey('elem-soc-dialog-zoom')), findsNothing);
      // 2 → 3 스텝: 마을 그림 → 그림지도.
      await _tap(tester, 'elem-soc-dialog-reply-0');
      await tester.tap(find.byKey(const ValueKey('elem-soc-dialog-next')));
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.byType(FadeTransition), findsWidgets);
      expect(find.byKey(const ValueKey('elem-soc-dialog-visual-$kG3U1PictureMap')), findsOneWidget);
      await _settle(tester);
      expect(find.byKey(const ValueKey('elem-soc-dialog-visual-$kG3U1Town')), findsNothing);
      _noOverflow(tester, 'zoom');
      await _clear(tester);
    });

    testWidgets('단원 맵 → 호롱이 대화 → 마무리 「연습 문제 풀기」 → 진도 저장 + 연습 1 열림', (tester) async {
      _size(tester, const Size(1280, 800));
      final prefs = await _prefs();
      await tester.pumpWidget(_app(prefs, ElemSocialUnitMapScreen(unit: _u('g3-soc-1'))));
      await _settle(tester, 600);
      expect(find.byKey(const ValueKey('elem-soc-unit-cover-webp')), findsOneWidget);
      expect(find.text('호롱이와 개념 대화'), findsOneWidget);
      await _tap(tester, 'elem-soc-node-concept');
      await _settle(tester, 600);
      expect(find.byType(ElemSocialDialogScreen), findsOneWidget);
      for (final s in g3SocUnit1Dialog.steps) {
        if (s.kind == ElemSocDialogKind.finale) break;
        await _tap(tester, 'elem-soc-dialog-reply-${_solveIndex(s)}');
        await _tap(tester, 'elem-soc-dialog-next');
      }
      await _tap(tester, 'elem-soc-dialog-go-practice');
      await _settle(tester, 800);
      expect(prefs.getBool('elem_social_v1:g3-soc-1:concept'), isTrue);
      expect(find.byType(ElemSocialPracticeScreen), findsOneWidget);
      await _tap(tester, 'study-back');
      await _settle(tester, 800);
      expect(tester.widget<Text>(find.byKey(const ValueKey('elem-soc-unit-progress'))).data, '진도 1 / 6');
      _noOverflow(tester, 'map flow');
      await _clear(tester);
    });
  });

  group('레이아웃: 가로 3종 × 글씨 100%·130%', () {
    testWidgets('초3 1단원 11스텝(반응 전·후): 오버플로 0 · 오른쪽 대화 칸 세로 스크롤 0', (tester) async {
      final prefs = await _prefs();
      final steps = g3SocUnit1Dialog.steps;
      final report = <String>[];
      for (final size in _landscape) {
        for (final scale in _scales) {
          _size(tester, size);
          await tester.pumpWidget(_app(prefs, ElemSocialDialogScreen(unit: _u('g3-soc-1')), scale: scale));
          await _settle(tester);
          for (var i = 0; i < steps.length; i++) {
            final s = steps[i];
            final tag = '${s.id} $size ×$scale';
            _noOverflow(tester, tag);
            expect(_overScroll(tester), 0, reason: '반응 전 스크롤 필요: $tag');
            // 세로 2단이 아니라 가로 2단인지.
            final v = tester.getRect(find.byKey(const ValueKey('elem-soc-dialog-visual')));
            final p = tester.getRect(find.byKey(const ValueKey('elem-soc-dialog-pane')));
            expect(v.right, lessThanOrEqualTo(p.left), reason: tag);
            if (s.kind == ElemSocDialogKind.finale) break;
            if (s.kind == ElemSocDialogKind.check) {
              await _tap(tester, 'elem-soc-dialog-reply-${s.replies.indexWhere((r) => r.correct == false)}');
              _noOverflow(tester, '$tag wrong');
              expect(_overScroll(tester), 0, reason: '오답 도움말 스크롤 필요: $tag');
            }
            await _tap(tester, 'elem-soc-dialog-reply-${s.kind == ElemSocDialogKind.check ? _solveIndex(s) : s.replies.length - 1}');
            _noOverflow(tester, '$tag after');
            expect(_overScroll(tester), 0, reason: '반응 후 스크롤 필요: $tag');
            await _tap(tester, 'elem-soc-dialog-next');
          }
          report.add('$size ×$scale ok');
          await _clear(tester);
        }
      }
      expect(report.length, _landscape.length * _scales.length);
    });

    testWidgets('세로 360×740 · 420×860 × 130%: 위 그림 · 아래 대화로 쌓여도 오버플로 0', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(360, 740), Size(420, 860)]) {
        _size(tester, size);
        await tester.pumpWidget(_app(prefs, ElemSocialDialogScreen(unit: _u('g3-soc-1')), scale: 1.3));
        await _settle(tester);
        for (final s in g3SocUnit1Dialog.steps) {
          _noOverflow(tester, '${s.id} $size');
          final v = tester.getRect(find.byKey(const ValueKey('elem-soc-dialog-visual')));
          final p = tester.getRect(find.byKey(const ValueKey('elem-soc-dialog-pane')));
          expect(v.bottom, lessThanOrEqualTo(p.top), reason: '${s.id} $size');
          if (s.kind == ElemSocDialogKind.finale) break;
          await _tap(tester, 'elem-soc-dialog-reply-${_solveIndex(s)}');
          _noOverflow(tester, '${s.id} $size after');
          await _tap(tester, 'elem-soc-dialog-next');
        }
        await _clear(tester);
      }
    });

    testWidgets('24단원 전부 대화 끝까지 · 800×360 / 915×412 / 360×740 × 130% 오버플로 0', (tester) async {
      final prefs = await _prefs();
      for (final size in const [Size(800, 360), Size(915, 412), Size(360, 740)]) {
        _size(tester, size);
        for (final u in _units) {
          await tester.pumpWidget(_app(prefs, ElemSocialDialogScreen(unit: u), scale: 1.3));
          await _settle(tester, 300);
          final d = elemSocialDialogFor(u);
          for (final s in d.steps) {
            _noOverflow(tester, '${s.id} $size');
            if (s.kind == ElemSocDialogKind.finale) break;
            await _tap(tester, 'elem-soc-dialog-reply-${_solveIndex(s)}');
            _noOverflow(tester, '${s.id} $size after');
            await _tap(tester, 'elem-soc-dialog-next');
          }
          expect(find.byKey(const ValueKey('elem-soc-dialog-done')), findsOneWidget, reason: u.id);
          // 임시 CustomPaint 장면(물건 흩뿌림)은 대화 화면에 나오지 않는다.
          expect(find.byType(ElemSocialArtView), findsNothing, reason: u.id);
          await _clear(tester);
        }
      }
    });

    testWidgets('24단원 전 스텝(반응 전·후) × 가로 3종 × 글씨 100%·130%: 오른쪽 대화 칸 세로 스크롤 0', (tester) async {
      final prefs = await _prefs();
      for (final size in _landscape) {
        for (final scale in _scales) {
          _size(tester, size);
          final need = <String>[];
          for (final u in _units) {
            await tester.pumpWidget(_app(prefs, ElemSocialDialogScreen(unit: u), scale: scale));
            await _settle(tester, 300);
            for (final s in elemSocialDialogFor(u).steps) {
              if (_overScroll(tester) > 0) need.add('${s.id}:${_overScroll(tester).round()}');
              if (s.kind == ElemSocDialogKind.finale) break;
              await _tap(tester, 'elem-soc-dialog-reply-${_solveIndex(s)}');
              if (_overScroll(tester) > 0) need.add('${s.id}+:${_overScroll(tester).round()}');
              await _tap(tester, 'elem-soc-dialog-next');
            }
            await _clear(tester);
          }
          expect(need, isEmpty, reason: '$size ×$scale 스크롤 필요: ${need.join(' ')}');
        }
      }
    });
  });
}
