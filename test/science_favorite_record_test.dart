import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/science/data/science_favorite_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('다시 볼래요 항목은 공용 즐겨찾기에 한 번만 들어간다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final record = ScienceFavoriteRecord(prefs);

    expect(await record.add('IS2-CD-01-SC-1-1'), isTrue);
    expect(await record.add('IS2-CD-01-SC-1-1'), isFalse);
    expect(record.all(), {'IS2-CD-01-SC-1-1'});
  });

  test('종류가 없는 예전 즐겨찾기는 id 모양으로 종류를 짐작하고 그대로 남는다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.scienceFavorites: [
        'IS2-CD-01-SC-1-1',
        'ST-IRDX-001',
        'IS2-CD-01-X3',
        'P-TH-01-PM2',
        'C-ST-02-A1',
        'FG-IECO-01',
        'MYSTERY-1',
      ],
    });
    final prefs = await SharedPreferences.getInstance();
    final record = ScienceFavoriteRecord(prefs);

    expect(record.all(), hasLength(7));
    expect(record.typeOf('IS2-CD-01-SC-1-1'), ScienceFavoriteType.shortCheck);
    expect(record.typeOf('ST-IRDX-001'), ScienceFavoriteType.statement);
    expect(record.typeOf('IS2-CD-01-X3'), ScienceFavoriteType.exam);
    expect(record.typeOf('P-TH-01-PM2'), ScienceFavoriteType.practice);
    expect(record.typeOf('C-ST-02-A1'), ScienceFavoriteType.advanced);
    expect(record.typeOf('FG-IECO-01'), ScienceFavoriteType.figure);
    expect(record.typeOf('MYSTERY-1'), ScienceFavoriteType.other);
    expect(record.byType().keys.first, ScienceFavoriteType.shortCheck);
    expect(prefs.getString(ScienceFavoriteRecord.typesKey), isNull);
  });

  test('명시한 종류는 저장되고 제거하면 지워지며 id 목록은 건드리지 않는다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.scienceFavorites: ['ST-IRDX-001'],
    });
    final prefs = await SharedPreferences.getInstance();
    final record = ScienceFavoriteRecord(prefs);

    await record.add('X-UNKNOWN', type: ScienceFavoriteType.practice);
    expect(record.typeOf('X-UNKNOWN'), ScienceFavoriteType.practice);
    expect(record.all(), {'ST-IRDX-001', 'X-UNKNOWN'});

    expect(await record.toggle('X-UNKNOWN'), isFalse);
    expect(record.all(), {'ST-IRDX-001'});
    expect(record.typeOf('X-UNKNOWN'), ScienceFavoriteType.other);
  });

  test('종류 기록이 깨져 있어도 즐겨찾기 id는 잃지 않는다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.scienceFavorites: ['ST-IRDX-001', 'IS2-CD-01-SC-1-1'],
      ScienceFavoriteRecord.typesKey: '{깨진 json',
    });
    final prefs = await SharedPreferences.getInstance();
    final record = ScienceFavoriteRecord(prefs);

    expect(record.all(), {'ST-IRDX-001', 'IS2-CD-01-SC-1-1'});
    expect(record.typeOf('ST-IRDX-001'), ScienceFavoriteType.statement);
    await record.add('IS2-CD-01-X1');
    expect(record.all(), hasLength(3));
    expect(record.typeOf('IS2-CD-01-X1'), ScienceFavoriteType.exam);
  });
}
