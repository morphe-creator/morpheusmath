import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_view.dart';

ScienceFigure _figure(String id, double width, double height) => ScienceFigure(
      asset: 'assets/science/high1/infographics/$id.webp',
      placeholder: id,
      caption: '전체 개념도',
      canvasWidth: width,
      canvasHeight: height,
    );

Future<ScienceFigure> _wired(String topicId, String figureId) async {
  await ScienceHigh1Json.loadTopic(topicId);
  final pages = ScienceHigh1Json.pagesForTopic(topicId);
  return pages
      .expand((page) => page.figures)
      .firstWhere((figure) => figure.asset.contains(figureId));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('긴 과학 개념도는 원본을 보존한 다섯 가로 카드 구간이다', () {
    final slices = scienceConceptMapCardSlices(
      _figure('FG-H1S2-02-MAP', 1600, 3358),
    );
    expect(slices, hasLength(5));
    expect(slices.first.top, 0);
    expect(slices.last.bottom, 1);
    for (var i = 0; i < slices.length; i++) {
      expect(slices[i].left, 0);
      expect(slices[i].right, 1);
      expect(slices[i].height, greaterThan(0));
      if (i > 0) expect(slices[i - 1].bottom, slices[i].top);
    }
  });

  test('FG-H1S2-02-MAP 경계는 빈 여백 가운데 값이다', () {
    expect(scienceH1s2MapCardBoundaries, [0.0, 0.229, 0.414, 0.626, 0.823, 1.0]);
    final slices = scienceConceptMapCardSlices(
      _figure('FG-H1S2-02-MAP', 1600, 3358),
    );
    expect([for (final s in slices) s.top], scienceH1s2MapCardBoundaries.take(5));
  });

  test('단원 마지막 SUM 함축 개념도는 가로형 한 장이다', () {
    final slices = scienceConceptMapCardSlices(
      _figure('FG-H1S2-02-SUM', 1600, 1000),
    );
    expect(slices, const [Rect.fromLTWH(0, 0, 1, 1)]);
  });

  test('일반 과학 그림은 분할하지 않는다', () {
    final slices = scienceConceptMapCardSlices(
      const ScienceFigure(
        asset: 'assets/science/high1/infographics/FG-IECO-01.webp',
        placeholder: '생태계 그림',
        canvasWidth: 1600,
        canvasHeight: 1000,
      ),
    );
    expect(slices, const [Rect.fromLTWH(0, 0, 1, 1)]);
  });

  test('개념도 WebP와 라벨이 앱 자산에 있다', () async {
    for (final id in ['FG-H1S2-02-MAP', 'FG-H1S2-02-SUM', 'FG-IRDA-MAP']) {
      final image = await rootBundle.load(
        'assets/science/high1/infographics/$id.webp',
      );
      expect(image.lengthInBytes, inInclusiveRange(10000, 120000), reason: id);
      final labels = jsonDecode(
        await rootBundle.loadString('assets/science/high1/labels/$id.json'),
      ) as Map<String, dynamic>;
      expect(labels['figureId'], id);
      expect((labels['labels'] as List), isNotEmpty, reason: id);
    }
  });

  test('카드 경계는 바탕 그림과 라벨 모두 빈 여백에 있다', () async {
    final cases = <String, List<double>>{
      'FG-H1S2-02-MAP': scienceH1s2MapCardBoundaries,
      'FG-IRDA-MAP': scienceIrdaMapCardBoundaries,
    };
    for (final entry in cases.entries) {
      final id = entry.key;
      final inner = entry.value.sublist(1, entry.value.length - 1);

      // 글자가 없는 바탕 그림: 경계 행과 위아래 2행이 배경색 한 가지뿐이어야 한다.
      final data = await rootBundle.load(
        'assets/science/high1/infographics/$id.webp',
      );
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      final bytes = (await image.toByteData())!.buffer.asUint8List();
      int diff(int a, int b) {
        var sum = 0;
        for (var c = 0; c < 3; c++) {
          sum += (bytes[a + c] - bytes[b + c]).abs();
        }
        return sum;
      }

      for (final boundary in inner) {
        final y = (boundary * image.height).round();
        for (var row = y - 2; row <= y + 2; row++) {
          for (var x = 0; x < image.width; x++) {
            expect(
              diff((row * image.width + x) * 4, 0),
              lessThanOrEqualTo(30),
              reason: '$id 경계 $boundary 행 $row x=$x',
            );
          }
        }
      }

      // 라벨 글자: 경계 위아래 12px(1600 기준) 안에 글자 중심이 없어야 한다.
      final labels = jsonDecode(
        await rootBundle.loadString('assets/science/high1/labels/$id.json'),
      ) as Map<String, dynamic>;
      final canvasHeight = ((labels['canvas'] as List)[1] as num).toDouble();
      for (final label in labels['labels'] as List) {
        final y = ((label as Map)['y'] as num).toDouble();
        for (final boundary in inner) {
          expect(
            (y - boundary).abs() * canvasHeight,
            greaterThan(12),
            reason: '$id 라벨 "${label['text']}"이 경계 $boundary 근처',
          );
        }
      }
    }
  });

  test('U02 개념도 3장이 단원 JSON에 연결된다', () async {
    final map = await _wired('IS2-CD-07', 'FG-H1S2-02-MAP');
    final sum = await _wired('IS2-CD-07', 'FG-H1S2-02-SUM');
    final irda = await _wired('IS2-CD-06', 'FG-IRDA-MAP');

    expect(map.asset, 'assets/science/high1/infographics/FG-H1S2-02-MAP.webp');
    expect(map.canvasWidth, 1600);
    expect(map.canvasHeight, 3358);
    expect(map.labels, isNotEmpty);
    expect(scienceConceptMapCardSlices(map), hasLength(5));

    expect(sum.canvasHeight, 1000);
    expect(sum.labels, isNotEmpty);
    expect(scienceConceptMapCardSlices(sum), hasLength(1));

    expect(irda.canvasHeight, 3710);
    expect(irda.labels, isNotEmpty);
    expect(scienceConceptMapCardSlices(irda), hasLength(5));

    // 본문 그림(FG-IRDX-09)은 그대로 첫 번째, 개념도는 그 뒤에 붙는다.
    final lastPage = ScienceHigh1Json.pagesForTopic('IS2-CD-07').last;
    expect(lastPage.figures.map((f) => f.asset.split('/').last), [
      'FG-IRDX-09.webp',
      'FG-H1S2-02-MAP.webp',
      'FG-H1S2-02-SUM.webp',
    ]);
  });

  testWidgets('연결된 개념도: MAP은 카드, SUM은 한 장으로 보인다', (tester) async {
    final map = (await tester.runAsync(() => _wired('IS2-CD-07', 'FG-H1S2-02-MAP')))!;
    final sum = (await tester.runAsync(() => _wired('IS2-CD-07', 'FG-H1S2-02-SUM')))!;

    Widget host(ScienceFigure figure) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 800,
                child: ScienceFigureViewer(figure: figure),
              ),
            ),
          ),
        );

    await tester.pumpWidget(host(map));
    await tester.pump();
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('1 / 5  좌우로 넘겨 보기'), findsOneWidget);

    await tester.pumpWidget(host(sum));
    await tester.pump();
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('개념도 카드는 좌우 PageView와 현재 카드 수를 표시한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 800,
              child: ScienceFigureViewer(
                figure: _figure('FG-IRDA-MAP', 1600, 3710),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('1 / 5  좌우로 넘겨 보기'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 5  좌우로 넘겨 보기'), findsOneWidget);
  });
}