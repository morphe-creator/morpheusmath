import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_g1_quiz_art.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_session.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_practice_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 초1 과학 문항 그림 전수 검사: 모든 문항이 문제 내용에 맞는 고유한 그림을 갖고,
/// 좌우 2단 학습 화면 왼쪽에 꽉 차게 나오며 해상도별로 넘침이 없다.

class _Mute implements ElemSciSpeaker {
  @override
  Future<void> speak(String text, {double volume = 1.0}) async {}

  @override
  Future<void> stop() async {}
}

final _units = ElemScienceCourses.grade1.units;
List<ElemScienceProblem> get _all => [for (final u in _units) ...u.allProblems];

String _sig(ElemSciArt a) => [
  a.bg.name,
  a.moon?.name ?? '-',
  for (final s in a.stickers) '${s.emoji}@${s.x},${s.y},${s.size}',
].join('|');

String _text(ElemScienceProblem p) => '${p.prompt} ${p.item ?? ''}';

bool _has(ElemSciArt a, List<String> glyphs) => a.stickers.any((s) => glyphs.contains(s.emoji) || glyphs.contains(s.glyph));

/// 발문 속 사물 → 그림에 꼭 나와야 하는 스티커(하나 이상).
final _objectGlyphs = <Pattern, List<String>>{
  '종소리': ['🔔'],
  RegExp('(?<!솜)사탕'): ['🍬', '🍭'],
  '무지개': ['🌈'],
  '곰 인형': ['🧸'],
  '레몬': ['🍋'],
  '빵': ['🍞'],
  '신호등': ['🚦'],
  '얼음이': ['🧊'],
  '냄비': ['🍲'],
  '연필': ['✏️'],
  '모래': ['🪣'],
  '귤': ['🍊'],
  RegExp('북(소리|을)'): ['🥁'],
  '약병': ['🧴'],
  '고슴도치': ['🦔'],
  '솜사탕': ['@cotton'],
  '눈사람': ['⛄'],
  '반팔': ['👕'],
  '장화': ['👢'],
  '연이': ['🪁'],
  '강아지': ['🐶'],
  '돌멩이': ['🪨'],
  '나무도': ['🌳'],
  '자동차': ['🚗'],
  '개미': ['🐜'],
  '로봇': ['🤖'],
  '해바라기': ['🌻'],
  '참새': ['🐦'],
  '물고기': ['🐟'],
  '토끼': ['🐰'],
  '달팽이': ['🐌'],
  '거북': ['🐢'],
  '유리컵': ['@glass'],
  '도마': ['@board'],
  '숟가락': ['🥄'],
  '수건': ['@towel'],
  '플라스틱 바구니': ['🧺'],
  '나무토막': ['@wood'],
  '나무 블록': ['@wood'],
  '쇠못': ['@nail'],
  '나뭇잎은': ['🍃'],
  '동전': ['🪙'],
  '스펀지': ['🧽'],
  '쇠공': ['@ironball'],
  '탁구공': ['🏓'],
  '쇠 열쇠': ['🔑'],
  '고무 오리': ['🦆'],
  '손전등': ['🔦'],
  '실로폰': ['@xylo'],
  '고무줄': ['@band'],
  '아기': ['👶'],
  '부엉이': ['🦉'],
  '책을': ['📖'],
  '도서관': ['📚'],
};

/// 발문 속 장소·상황 → 배경.
final _sceneBgs = <String, List<ElemSciBg>>{
  '수조': [ElemSciBg.tank],
  '밤하늘': [ElemSciBg.night],
  '미끄럼틀': [ElemSciBg.playground],
  '깜깜한': [ElemSciBg.dark, ElemSciBg.night],
  '비 오는': [ElemSciBg.rain],
  '물에 넣': [ElemSciBg.tank],
  '물에 뜨는 배': [ElemSciBg.pond],
};

/// 달 이름 → 달 모양.
const _moons = <String, ElemSciMoon>{
  '보름달': ElemSciMoon.full,
  '초승달': ElemSciMoon.crescent,
  '반달': ElemSciMoon.half,
};

/// 장면 자체가 문제인 문항(계절·날씨·하늘)만 스티커 없는 배경 그림을 쓴다.
const _sceneOnly = {'w1-c2', 'w1-c3', 'w2-c1', 'w2-c2', 'w2-c3', 'd1-c1', 'd1-c2', 'd2-c1', 'd2-c3'};

Future<Widget> _app(WidgetTester tester, Widget home, Size size) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      elemSciSpeakerProvider.overrideWithValue(_Mute()),
    ],
    child: MaterialApp(home: home),
  );
}

Future<void> _settle(WidgetTester tester, [int ms = 300]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 단원 전체 문항을 한 번에 도는 연습 트리.
ElemScienceTree _everyProblem(ElemScienceUnit u) => ElemScienceTree(
  id: '${u.id}-all-art',
  title: '그림 전수 확인',
  subtitle: u.title,
  pool: u.allProblems,
  oxPerSession: u.allProblems.where((p) => p.isOx).length,
  otherPerSession: u.allProblems.where((p) => !p.isOx).length,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('초1 과학 문항 그림 데이터', () {
    test('192문항 전부 그림이 있고, 그림 조합이 문항마다 서로 다르다', () {
      expect(_all.length, 192);
      final ids = {for (final p in _all) p.id};
      expect(g1QuizArt.keys.toSet(), ids, reason: '그림 표와 문항 id가 1:1로 맞아야 한다');
      final seen = <String, String>{};
      for (final p in _all) {
        expect(p.art, isNotNull, reason: '${p.id} 그림 없음');
        final sig = _sig(p.art!);
        expect(seen.containsKey(sig), isFalse, reason: '${p.id} 그림이 ${seen[sig]}와 같음');
        seen[sig] = p.id;
      }
    });

    test('스티커 없는 배경만 쓰는 문항은 장면 자체를 묻는 문항뿐이다', () {
      for (final p in _all) {
        if (p.art!.stickers.isEmpty && p.art!.moon == null) {
          expect(_sceneOnly, contains(p.id), reason: '${p.id}: 두루뭉술한 배경만 있음');
        }
      }
    });

    test('스티커는 그림 안에 있고, 글자 단서·고양이·말풍선이 없으며, 소품 이름이 올바르다', () {
      for (final p in _all) {
        for (final s in p.art!.stickers) {
          expect(s.x, inInclusiveRange(0.05, 0.95), reason: p.id);
          expect(s.y, inInclusiveRange(0.05, 0.95), reason: p.id);
          expect(s.size, inExclusiveRange(0, 0.4), reason: p.id);
          expect(s.glyph.contains(RegExp('[가-힣A-Za-z0-9]')) && !ElemSciProp.isProp(s.emoji), isFalse, reason: '${p.id}: 글자 단서');
          for (final banned in ['🐱', '🐈', '😺', '😸', '💬', '🗨️', '💭']) {
            expect(s.emoji.contains(banned), isFalse, reason: '${p.id}: 금지 그림 $banned');
          }
          if (ElemSciProp.isProp(s.emoji)) {
            expect(ElemSciProp.aspects.keys, contains(ElemSciProp.codeOf(s.emoji)), reason: p.id);
          }
        }
      }
    });

    test('발문 속 사물·장소·달 모양이 그림에 그대로 나온다', () {
      var checked = 0;
      for (final p in _all) {
        final text = _text(p);
        final a = p.art!;
        _objectGlyphs.forEach((key, glyphs) {
          if (text.contains(key)) {
            checked++;
            expect(_has(a, glyphs), isTrue, reason: '${p.id} 「${p.prompt}」 그림에 $glyphs 없음');
          }
        });
        _sceneBgs.forEach((key, bgs) {
          if (text.contains(key)) {
            checked++;
            expect(bgs, contains(a.bg), reason: '${p.id} 「${p.prompt}」 배경이 ${a.bg}');
          }
        });
        _moons.forEach((key, moon) {
          if (p.isOx && p.prompt.startsWith(key)) {
            checked++;
            expect(a.moon, moon, reason: '${p.id} 「${p.prompt}」 달 모양');
          }
        });
        if (p.choices.contains('🛟 물에 떠요')) {
          checked++;
          expect(a.bg, ElemSciBg.tank, reason: p.id);
        }
      }
      expect(checked, greaterThanOrEqualTo(70));
    });

    test('뜰까·가라앉을까 O/X와 분류는 물에 넣기 전(수조 위) 모습만 그린다', () {
      for (final p in _all.where((p) => p.id.startsWith('m2-o') || p.id.startsWith('m2-s'))) {
        expect(p.art!.bg, ElemSciBg.tank, reason: p.id);
        for (final s in p.art!.stickers) {
          expect(s.y, lessThan(0.2), reason: '${p.id}: 물속(수면 아래)에 그리면 답이 드러남');
        }
      }
    });
  });

  group('초1 과학 문항 그림 배치', () {
    const sizes = [Size(1280, 800), Size(1024, 600), Size(2000, 1200), Size(420, 860)];
    for (final size in sizes) {
      testWidgets('모든 문항: 왼쪽 그림 칸에 꽉 차고 넘침 없음 (${size.width.toInt()}×${size.height.toInt()})', (tester) async {
        final wide = size.width > size.height;
        final props = <String>{};
        for (final unit in _units) {
          await tester.pumpWidget(
            await _app(
              tester,
              ElemSciencePracticeScreen(key: ValueKey('all-${unit.id}'), unit: unit, tree: _everyProblem(unit), isCheck: true, random: Random(5)),
              size,
            ),
          );
          await _settle(tester);
          final shown = <String>{};
          final session = ElemScienceSession.build(_everyProblem(unit), random: Random(5));
          expect(session.length, unit.allProblems.length, reason: unit.id);
          for (final p in session) {
            final art = find.byKey(ValueKey('art-${p.id}'));
            final prompt = find.byKey(const ValueKey('elem-sci-prompt'));
            final choice = find.byKey(const ValueKey('elem-sci-choice-0'));
            expect(art, findsOneWidget, reason: '${p.id} 그림 없음');
            final view = tester.widget(art);
            final id = (view.key! as ValueKey<String>).value.replaceFirst('art-', '');
            if (elemSciWebpFor(p.id) != null) {
              expect(view, isA<ElemSciWebpOr>());
            } else {
              expect(view, isA<ElemSciArtView>());
            }
            expect(id, p.id);
            shown.add(id);
            final r = tester.getRect(art);
            final pr = tester.getRect(prompt);
            expect(r.left, greaterThanOrEqualTo(0), reason: id);
            expect(r.right, lessThanOrEqualTo(size.width), reason: id);
            expect(r.width, greaterThanOrEqualTo(pr.width - 1), reason: '$id: 그림이 왼쪽 칸 너비를 꽉 채운다');
            expect(r.height, greaterThanOrEqualTo(wide ? size.height * 0.33 : 200), reason: '$id: 그림이 또렷하게 크다');
            if (wide) {
              expect(r.right, lessThanOrEqualTo(tester.getRect(choice).left), reason: '$id: 그림은 왼쪽, 보기는 오른쪽');
              expect(r.bottom, lessThanOrEqualTo(size.height), reason: id);
            }
            for (final s in (view is ElemSciArtView ? view.art.stickers : <ElemSciSticker>[]).where((s) => ElemSciProp.isProp(s.emoji))) {
              final code = ElemSciProp.codeOf(s.emoji);
              props.add(code);
              final prop = find.descendant(of: art, matching: find.byKey(ValueKey('elem-sci-prop-$code')));
              expect(prop, findsWidgets, reason: '$id: 소품 $code');
              final pr2 = tester.getRect(prop.first);
              expect(pr2.left, greaterThanOrEqualTo(r.left - 1), reason: '$id: 소품 $code가 그림 밖');
              expect(pr2.right, lessThanOrEqualTo(r.right + 1), reason: '$id: 소품 $code가 그림 밖');
            }
            expect(find.byKey(const ValueKey('elem-sci-art-mark')), findsNothing, reason: '$id: 채점 전 설명 표시 금지');
            final pick = find.byKey(ValueKey('elem-sci-choice-${p.answer}'));
            await tester.ensureVisible(pick);
            await tester.pump();
            await tester.tap(pick);
            await _settle(tester, 200);
            expect(tester.takeException(), isNull, reason: id);
            final next = find.byKey(const ValueKey('elem-sci-next'));
            await tester.ensureVisible(next);
            await tester.pump();
            await tester.tap(next);
            await _settle(tester, 200);
          }
          expect(shown, {for (final p in unit.allProblems) p.id}, reason: '${unit.id}: 모든 문항을 돌아봄');
          expect(tester.takeException(), isNull, reason: unit.id);
        }
        expect(props, ElemSciProp.aspects.keys.toSet(), reason: '모든 소품이 실제로 그려진다');
      });
    }
  });
}
