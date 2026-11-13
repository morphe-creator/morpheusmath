/// 구구단(줄넘김) 곱셈·나눗셈 2~20단 공통 명칭·출제 규칙.
abstract final class TimesTableConfig {
  static const minTable = 2;
  static const maxTable = 20;

  /// 2~10단: ×1~×9 / 11~20단: ×1~×10
  static int multiplierCount(int table) => table >= 11 ? 10 : 9;

  static int levelNumberForTable(int table) => table - 1;

  static double sGradeSecondsForTable(int table) {
    if (table <= 9) return 1.5;
    if (table == 10) return 2.0;
    if (table <= 15) return 2.5;
    return 3.0;
  }

  static String multiplicationTitleKo(int table) =>
      'Lv${levelNumberForTable(table)} 곱셈(줄넘김)\n$table단';

  static String divisionTitleKo(int table) =>
      'Lv${levelNumberForTable(table)} 나눗셈(줄넘김)\n$table단';

  static String multiplicationTitleEn(int table) =>
      'Lv${levelNumberForTable(table)} × (skip)\n$table table';

  static String divisionTitleEn(int table) =>
      'Lv${levelNumberForTable(table)} ÷ (skip)\n$table table';
}