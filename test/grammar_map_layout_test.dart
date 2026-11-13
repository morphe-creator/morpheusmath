import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_layout.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  final geom = GrammarMapLayout(grammarBasicUnit1Levels);

  test('메인 스파인은 가로 직선이다', () {
    const height = 520.0;
    final mains = geom.mainLevels;
    expect(mains.length, greaterThan(10));
    final y0 = geom.spineY(height);
    for (var i = 0; i < mains.length; i++) {
      final fi = geom.fullIndexOf(mains[i].id);
      final p = geom.nodeCenter(fi, height);
      expect(p.dy, y0, reason: mains[i].id);
      if (i > 0) {
        final prev = geom.nodeCenter(geom.fullIndexOf(mains[i - 1].id), height);
        expect(p.dx, greaterThan(prev.dx), reason: mains[i].id);
      }
    }
  });

  test('명사 가지는 아래로 떨어지고 전치사·수량표현이 오른쪽으로 이어진다', () {
    const height = 520.0;
    GrammarLevel byId(String id) =>
        grammarBasicUnit1Levels.firstWhere((l) => l.id == id);

    expect(byId('E-GR-B-NOUN-T').branchFromUnitIndex, 4);
    expect(byId('E-GR-B-PREP-T').branchFromUnitIndex, 4);
    expect(byId('E-GR-B-QTY-T').branchFromUnitIndex, 4);
    expect(byId('E-GR-B-FIVE-T').branchFromUnitIndex, isNull);

    final siblings = geom.branchSiblings(4).map((l) => l.id).toList();
    expect(siblings, [
      'E-GR-B-NOUN-T',
      'E-GR-B-NOUN-P',
      'E-GR-B-PREP-T',
      'E-GR-B-PREP-P',
      'E-GR-B-QTY-T',
      'E-GR-B-QTY-P',
    ]);

    final artb = geom.nodeCenter(geom.fullIndexOf('E-GR-B-ARTB-T'), height);
    final noun = geom.nodeCenter(geom.fullIndexOf('E-GR-B-NOUN-T'), height);
    final prep = geom.nodeCenter(geom.fullIndexOf('E-GR-B-PREP-T'), height);
    final qty = geom.nodeCenter(geom.fullIndexOf('E-GR-B-QTY-T'), height);
    final junction = geom.junctionOf(4, height);

    expect(noun.dy, greaterThan(artb.dy));
    expect(noun.dy, closeTo(junction.dy + geom.dropForHeight(height), 0.5));
    expect(noun.dx, closeTo(junction.dx, 0.5));
    expect(prep.dy, closeTo(noun.dy, 0.5));
    expect(prep.dx, greaterThan(noun.dx));
    expect(qty.dy, closeTo(prep.dy, 0.5));
    expect(qty.dx, greaterThan(prep.dx));

    final spurs = geom.spurPaths(height);
    expect(spurs, isNotEmpty);
    final tine = spurs.first;
    expect(tine.first.dy, closeTo(junction.dy, 0.5));
    expect(tine.last.dx, greaterThan(tine.first.dx));
    expect(tine.last.dy, greaterThan(tine.first.dy));
  });

  test('노드 안 단원명은 숫자 접두를 떼고 연습 노드도 같은 단원명을 쓴다', () {
    final nounT = grammarBasicUnit1Levels
        .firstWhere((l) => l.id == 'E-GR-B-NOUN-T');
    final nounP = grammarBasicUnit1Levels
        .firstWhere((l) => l.id == 'E-GR-B-NOUN-P');
    expect(geom.unitNameInside(nounT), '명사 종류의 길');
    expect(geom.unitNameInside(nounP), '명사 종류의 길');
    expect(
      geom.unitNameInside(
        grammarBasicUnit1Levels.firstWhere((l) => l.id == 'E-GR-B-QTY-T'),
      ),
      '수량표현',
    );
    expect(
      geom.unitNameInside(
        grammarBasicUnit1Levels.firstWhere((l) => l.id == 'E-GR-B-15B-T'),
      ),
      '조동사2',
    );
    expect(
      geom.unitNameInside(
        grammarBasicUnit1Levels.firstWhere((l) => l.id == 'E-GR-D-57B-T'),
      ),
      '화법',
    );
  });
}
