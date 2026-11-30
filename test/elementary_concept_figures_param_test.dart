import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

void main() {
  test('원고 그림 아이디: 매개변수형이 알맞은 그림으로 바뀐다', () {
    expect(ElemConceptFigures.lookup('fraction:6/5'), isA<ElemFractionFigure>());
    expect((ElemConceptFigures.lookup('fraction:6/5')! as ElemFractionFigure).wholes, 2);
    expect(ElemConceptFigures.lookup('array:3x4'), isA<ElemArrayFigure>());
    expect(ElemConceptFigures.lookup('numberline:115,125,120'), isA<ElemNumberLineFigure>());
    expect(ElemConceptFigures.lookup('bar:1회=12,2회=15'), isA<ElemBarGraphFigure>());
    expect(ElemConceptFigures.lookup('pie:가=40,나=60'), isA<ElemRatioGraphFigure>());
    expect(ElemConceptFigures.lookup('band:가=40,나=60'), isA<ElemRatioGraphFigure>());
    expect(ElemConceptFigures.lookup('cuboid:5cm,3cm,2cm'), isA<ElemCuboidFigure>());
    expect(ElemConceptFigures.lookup('cube:4cm'), isA<ElemCuboidFigure>());
    expect(ElemConceptFigures.lookup('prism:5'), isA<ElemSolidFigure>());
    expect(ElemConceptFigures.lookup('pyramid:4'), isA<ElemSolidFigure>());
    for (final id in const ['rect:5cm,3cm', 'para:6cm,4cm', 'tri:8cm,5cm', 'trap:4cm,8cm,5cm', 'rhomb:6cm,10cm']) {
      expect(ElemConceptFigures.lookup(id), isA<ElemPolyFigure>(), reason: id);
    }
    final add = ElemConceptFigures.lookup('vadd:385+467')! as ElemVerticalCalcFigure;
    expect(add.op, '+');
    expect(add.a, 385);
    expect(add.b, 467);
    expect(add.step, isNull);
    final add1 = ElemConceptFigures.lookup('vadd:385+467,step=1')! as ElemVerticalCalcFigure;
    expect(add1.step, 1);
    expect(ElemConceptFigures.lookup('vsub:652-287'), isA<ElemVerticalCalcFigure>());
    expect(ElemConceptFigures.lookup('vmul:325x24'), isA<ElemVerticalCalcFigure>());
    expect((ElemConceptFigures.lookup('vmul:325x24')! as ElemVerticalCalcFigure).op, '×');
    expect(ElemConceptFigures.lookup('vdiv:486/3'), isA<ElemVerticalCalcFigure>());
    expect((ElemConceptFigures.lookup('vdiv:486/3')! as ElemVerticalCalcFigure).op, '÷');
  });

  test('원고 그림 아이디: 잘못된 값은 null', () {
    expect(ElemConceptFigures.lookup('fraction:abc'), isNull);
    expect(ElemConceptFigures.lookup('array:3'), isNull);
    expect(ElemConceptFigures.lookup('unknown:1'), isNull);
    expect(ElemConceptFigures.lookup('nothing'), isNull);

    expect(ElemConceptFigures.lookup('place:385'), isA<ElemPlaceValueFigure>());
    final place = ElemConceptFigures.lookup('place:385')! as ElemPlaceValueFigure;
    expect(place.hundreds, 3);
    expect(place.tens, 8);
    expect(place.ones, 5);
    expect(ElemConceptFigures.lookup('clock:9,40'), isA<ElemClockFigure>());
    expect(ElemConceptFigures.lookup('gauge:beaker,600,1000'), isA<ElemGaugeFigure>());
    expect(ElemConceptFigures.lookup('picgraph:가 마을=32,나 마을=25'), isA<ElemPictureGraphFigure>());
    expect(ElemConceptFigures.lookup('linegraph:9시=12,10시=14,unit=°C,step=2'), isA<ElemLineGraphFigure>());
    expect(ElemConceptFigures.lookup('groups:candy=5,candy=2'), isA<ElemGroupsFigure>());
    expect(ElemConceptFigures.lookup('tile:rot90'), isA<ElemTileFigure>());
    expect(ElemConceptFigures.lookup('gridmove:6x4,1,3,4,1'), isA<ElemGridMoveFigure>());

    expect(ElemConceptFigures.lookup('vadd:abc'), isNull);
    expect(ElemConceptFigures.lookup('vsub:12-20'), isNull);
  });
}