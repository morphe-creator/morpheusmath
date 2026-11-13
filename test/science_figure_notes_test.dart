import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_view.dart';

const _topics = ['P-FL-01', 'P-FL-03'];

/// 그림 안의 색 약속(그림을 그린 색)과 범례 색이 같아야 한다.
const _legend = <ScienceFigureMark, int>{
  ScienceFigureMark.coralDown: 0xFFEC7063, // 중력
  ScienceFigureMark.tealUp: 0xFF26A69A, // 부력
  ScienceFigureMark.blueArrow: 0xFF608CD6, // 물이 누르는 힘
  ScienceFigureMark.purpleDown: 0xFF9C70CC, // 막대가 물을 미는 힘
  ScienceFigureMark.goldArrow: 0xFFFFC446, // 그 밖의 힘, 방향
  ScienceFigureMark.waterBox: 0xFF8BC9EC,
  ScienceFigureMark.saltBox: 0xFF78CDD7,
  ScienceFigureMark.honeyBox: 0xFFE8962C,
};

const _colorWord = <ScienceFigureMark, String>{
  ScienceFigureMark.coralDown: '코랄',
  ScienceFigureMark.tealUp: '청록',
  ScienceFigureMark.blueArrow: '파랑',
  ScienceFigureMark.purpleDown: '보라',
  ScienceFigureMark.goldArrow: '노랑',
};

List<ScienceDualPage> _allPages() => [
      for (final t in _topics) ...PhysicsCurriculumPages.forTopic(t),
    ];

List<ScienceFigure> _allFigures() => [
      for (final p in _allPages()) ...p.figures,
    ];

Future<void> _pump(WidgetTester tester, Widget child, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await tester.pump();
}

void main() {
  test('범례 색은 그림의 색 약속과 같다', () {
    for (final e in _legend.entries) {
      expect(e.key.argb, e.value, reason: '${e.key}');
    }
    final arrows = [
      for (final m in _colorWord.keys) m.argb,
    ];
    expect(arrows.toSet().length, arrows.length, reason: '화살표 색은 서로 달라야 한다');
  });

  test('25장 모두 그림 설명이 1~4줄 있고 화살표 이름은 색 약속을 따른다', () {
    final figs = _allFigures();
    expect(figs.length, 25);
    var lines = 0;
    for (final f in figs) {
      expect(f.notes, isNotEmpty, reason: f.asset);
      expect(f.notes.length, lessThanOrEqualTo(4), reason: f.asset);
      final labels = <String>{};
      for (final n in f.notes) {
        lines++;
        expect(labels.add(n.label), isTrue, reason: '${f.asset} 이름 중복 ${n.label}');
        expect(n.text.trim().endsWith('.'), isTrue, reason: '${f.asset} ${n.label}');
        final word = _colorWord[n.mark];
        if (word != null) {
          expect(n.label.startsWith(word), isTrue,
              reason: '${f.asset} ${n.label} 은(는) $word로 시작해야 한다');
        }
        switch (n.mark) {
          case ScienceFigureMark.coralDown:
            expect(n.text.contains('중력'), isTrue, reason: '${f.asset} ${n.text}');
          case ScienceFigureMark.tealUp:
            expect(n.text.contains('부력') || n.text.contains('받치는 힘'), isTrue,
                reason: '${f.asset} ${n.text}');
          case ScienceFigureMark.blueArrow:
            expect(n.text.contains('누르'), isTrue, reason: '${f.asset} ${n.text}');
          case ScienceFigureMark.purpleDown:
            expect(n.text.contains('미는'), isTrue, reason: '${f.asset} ${n.text}');
          default:
            break;
        }
      }
    }
    expect(lines, greaterThanOrEqualTo(60));
  });

  test('25장 모두 「그림이 말해 주는 것」이 반말 한두 문장이다', () {
    for (final f in _allFigures()) {
      final s = f.takeaway.trim();
      expect(s, isNotEmpty, reason: f.asset);
      expect(s.length, lessThanOrEqualTo(90), reason: '${f.asset} $s');
      final sentences = RegExp(r'[.?!](?=\s|$)').allMatches(s).length;
      expect(sentences, inInclusiveRange(1, 2), reason: '${f.asset} $s');
      expect(s.endsWith('.'), isTrue, reason: f.asset);
      expect(RegExp(r'다[.?!](\s|$)').hasMatch(s), isFalse,
          reason: '~다. 로 끝나는 글말 ${f.asset} $s');
    }
  });

  test('밀도 쪽1 그림 둘의 시사점은 「같은 부피면 밀도가 큰 것이 더 무거워」로 모인다', () {
    final figs = PhysicsCurriculumPages.forTopic('P-FL-01').first.figures;
    expect(figs.length, 2);
    for (final f in figs) {
      expect(f.takeaway.contains('같은 부피면 밀도가 큰 것이 더 무거워'), isTrue,
          reason: f.takeaway);
    }
    expect(figs.first.takeaway.contains('밀도가 크면'), isTrue);
  });

  test('이야기 칸은 목록·상자를 뺀 문단이 170자 이하다', () {
    for (final p in _allPages()) {
      for (final para in p.story.split('\n\n')) {
        expect(para.trim(), isNotEmpty, reason: p.title);
        if (para.contains('\n· ') || para.startsWith('「')) continue;
        expect(para.length, lessThanOrEqualTo(170), reason: '${p.title} / $para');
      }
    }
  });

  for (final w in [360.0, 320.0, 700.0]) {
    testWidgets('그림 설명 영역은 폭 ${w.toInt()}dp에서 25장 모두 오버플로 없이 나온다',
        (tester) async {
      for (final f in _allFigures()) {
        await _pump(
          tester,
          SingleChildScrollView(child: ScienceFigureNotes(notes: f.notes)),
          Size(w, 560),
        );
        expect(tester.takeException(), isNull, reason: f.asset);
        expect(find.text('그림 설명'), findsOneWidget, reason: f.asset);
      }
    });
  }

  testWidgets('그림 확대 창에서 그림 캡션 아래에 그림 설명이 나온다', (tester) async {
    final page = PhysicsCurriculumPages.forTopic('P-FL-03')
        .firstWhere((p) => p.figures.any((f) => f.notes.any(
            (n) => n.mark == ScienceFigureMark.coralDown)));
    final fig = page.figures
        .firstWhere((f) => f.notes.any((n) => n.mark == ScienceFigureMark.coralDown));
    final idx = page.figures.indexOf(fig);
    await _pump(tester, ScienceDualPaneView(page: page), const Size(780, 360));
    await tester.tap(find.text('그림${idx + 1}'));
    await tester.pump();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('그림 설명'), findsOneWidget);
    for (final n in fig.notes) {
      expect(find.textContaining(n.label, findRichText: true), findsWidgets,
          reason: n.label);
      expect(find.textContaining(n.text, findRichText: true), findsWidgets,
          reason: n.text);
    }
    expect(find.text('그림이 말해 주는 것'), findsOneWidget);
    expect(find.text(fig.takeaway), findsOneWidget);
    expect(
      tester.getRect(find.text('그림이 말해 주는 것')).top,
      greaterThan(tester.getRect(find.text('그림 설명')).top),
      reason: '시사점은 그림 설명 다음에 나온다',
    );
    if (fig.caption.trim().isNotEmpty) {
      final cap = tester.getRect(find.text(fig.caption));
      final head = tester.getRect(find.text('그림 설명'));
      expect(head.top, greaterThanOrEqualTo(cap.bottom - 1));
    }
    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  for (final size in const [Size(360, 560), Size(780, 360), Size(320, 560)]) {
    testWidgets('그림 확대 창이 ${size.width.toInt()}×${size.height.toInt()}dp에서 오버플로 없이 열린다',
        (tester) async {
      final page = PhysicsCurriculumPages.forTopic('P-FL-03')[1];
      await _pump(tester, ScienceDualPaneView(page: page), size);
      for (var i = 0; i < page.figures.length; i++) {
        await tester.tap(find.text('그림${i + 1}'));
        await tester.pump();
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '그림${i + 1}');
        expect(find.text('그림 설명'), findsOneWidget);
        expect(find.text('그림이 말해 주는 것'), findsOneWidget);
        await tester.tap(find.byTooltip('닫기'));
        await tester.pumpAndSettle();
      }
    });
  }

  for (final size in const [Size(360, 560), Size(780, 360)]) {
    testWidgets('이야기 칸 문단 표시: 쪽 ${size.width.toInt()}×${size.height.toInt()}dp 오버플로 없음',
        (tester) async {
      for (final p in _allPages()) {
        await _pump(tester, ScienceDualPaneView(page: p), size);
        expect(tester.takeException(), isNull, reason: p.title);
        expect(find.byType(ScienceParagraphs), findsOneWidget, reason: p.title);
      }
    });
  }

  testWidgets('문단·목록·상자가 섞인 이야기가 모두 그려진다', (tester) async {
    const page = ScienceDualPage(
      title: '시험 쪽',
      points: '요점',
      story: '첫 문단이야. 둘째 문장이야.\n\n'
          '둘째 문단이야.\n· 첫째 줄이야.\n· 둘째 줄이야.\n\n'
          '「이걸 더 알고 싶다면」\n· 상자 속 줄이야.',
    );
    await _pump(tester, const ScienceDualPaneView(page: page), const Size(360, 560));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('첫 문단이야.'), findsOneWidget);
    expect(find.textContaining('둘째 문단이야.'), findsOneWidget);
    expect(find.textContaining('첫째 줄이야.'), findsOneWidget);
    expect(find.text('「이걸 더 알고 싶다면」'), findsOneWidget);
    expect(find.textContaining('상자 속 줄이야.'), findsOneWidget);
    final a = tester.getRect(find.textContaining('첫 문단이야.'));
    final b = tester.getRect(find.textContaining('둘째 문단이야.'));
    expect(b.top - a.bottom, greaterThan(6), reason: '문단 사이가 띄워져야 한다');
  });
}
