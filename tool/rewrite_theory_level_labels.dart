// 이론 본문의 내부 레벨 코드(LvN, H-PE-xx 등) → 학습용 자연어.
// Run: dart run tool/rewrite_theory_level_labels.dart
import 'dart:io';

void main() {
  // Longer keys first so Lv10 is not partially eaten by Lv1.
  final peCbPairs = <String, String>{
    // full IDs
    'H-PE-16': '순열 「확률 2」',
    'H-PE-15': '순열 「확률 1」',
    'H-PE-14': '순열 「팀·대표」',
    'H-PE-13': '순열 「비밀번호·번호판」',
    'H-PE-12': '순열 「자리 배치」',
    'H-PE-11': '순열 「같은 것」',
    'H-PE-10': '순열 「중복순열」',
    'H-PE-09': '순열 「원순열」',
    'H-PE-08': '순열 「복합 조건 2」',
    'H-PE-07': '순열 「복합 조건 1」',
    'H-PE-06': '순열 「인접·비인접」',
    'H-PE-05': '순열 「사이 조건」',
    'H-PE-04': '순열 「번갈아」',
    'H-PE-03': '순열 「위치 고정」',
    'H-PE-02': '순열 「공식 응용」',
    'H-PE-01': '순열 「기본 계산」',
    'H-CB-13': '조합 「확률 2」',
    'H-CB-12': '조합 「확률 1」',
    'H-CB-11': '조합 「이항계수」',
    'H-CB-10': '조합 「그룹 나누기」',
    'H-CB-09': '조합 「카드·물건」',
    'H-CB-08': '조합 「로또」',
    'H-CB-07': '조합 「팀·위원회」',
    'H-CB-06': '조합 「같은 물건」',
    'H-CB-05': '조합 「중복조합」',
    'H-CB-04': '조합 「여러 조건」',
    'H-CB-03': '조합 「포함·제외」',
    'H-CB-02': '조합 「기본 계산」',
    'H-CB-01': '조합 「순열과 구분」',
    'H-PR': '합·곱의 법칙',
    // ranges before single
    'Lv15~16': '순열 확률',
    'Lv12~14': '실생활 응용',
    'Lv12~13': '조합 확률',
    'Lv8~10': '로또·카드·분할',
    'Lv7~8': '복합 조건',
    'Lv3~8': '조건 순열',
    'Lv3~6': '조건 순열',
    'Lv3~4': '포함·제외·여러 조건',
    'Lv2~4': '기본·조건 조합',
    'Lv1~14': '순열 계산·응용',
    'Lv1~11': '순열 계산',
    'Lv1~9': '순열 도구',
    // PE context Lv (when file is PE — see per-file maps)
  };

  // PE-specific Lv labels (more precise)
  final peLv = <String, String>{
    'Lv16': '순열 확률 2',
    'Lv15': '순열 확률 1',
    'Lv14': '팀·대표 응용',
    'Lv13': '비밀번호·번호판',
    'Lv12': '자리 배치 응용',
    'Lv11': '같은 것 순열',
    'Lv10': '중복순열',
    'Lv9': '원순열',
    'Lv8': '복합 조건 2',
    'Lv7': '복합 조건 1',
    'Lv6': '인접·비인접',
    'Lv5': '사이 조건',
    'Lv4': '번갈아 세우기',
    'Lv3': '위치 고정',
    'Lv2': '순열 공식 응용',
    'Lv1': '순열 기본',
  };

  final cbLv = <String, String>{
    'Lv13': '조합 확률 2',
    'Lv12': '조합 확률 1',
    'Lv11': '이항계수',
    'Lv10': '그룹 나누기',
    'Lv9': '카드·물건',
    'Lv8': '로또·복권',
    'Lv7': '팀·위원회',
    'Lv6': '같은 물건',
    'Lv5': '중복조합',
    'Lv4': '여러 조건',
    'Lv3': '포함·제외',
    'Lv2': '조합 기본 계산',
    'Lv1': '순열·조합 구분',
  };

  // common math2 generic
  final genericLv = <String, String>{
    'Lv8': '8단계',
    'Lv7': '7단계',
    'Lv6': '6단계',
    'Lv5': '5단계',
    'Lv4': '4단계',
    'Lv3': '3단계',
    'Lv2': '2단계',
    'Lv1': '1단계',
  };

  void rewrite(String path, Map<String, String> lvMap) {
    final file = File(path);
    var text = file.readAsStringSync();
    final original = text;

    // Only touch content inside single-quoted strings that look like dual pages
    // Safer: apply to whole file but protect switch keys by temporary tokens.
    final protected = <String, String>{};
    var i = 0;
    text = text.replaceAllMapped(
      RegExp(
        r"'(H-(?:PE|CB|PR|LIM|DER|INT|CONT|MAT|CPX|EQ|FN|GEO)-\d{2}(?:-\d+)?)'",
      ),
      (m) {
        final key = '@@ID${i++}@@';
        protected[key] = m.group(0)!;
        return key;
      },
    );
    // also protect // ── H-PE-01 ── style comments
    text = text.replaceAllMapped(RegExp(r'// ── H-(?:PE|CB)-\d{2} ──'), (m) {
      final key = '@@CM${i++}@@';
      protected[key] = m.group(0)!;
      return key;
    });
    // class doc comments with H-PE-01~16 OK to rephrase lightly
    for (final e in peCbPairs.entries) {
      text = text.replaceAll(e.key, e.value);
    }
    for (final e in lvMap.entries) {
      text = text.replaceAll(e.key, e.value);
    }
    for (final e in protected.entries) {
      text = text.replaceAll(e.key, e.value);
    }

    if (text != original) {
      file.writeAsStringSync(text);
      stdout.writeln('updated $path');
    } else {
      stdout.writeln('no change $path');
    }
  }

  rewrite(
    'lib/features/math_training/data/high_permutation_theory_pages.dart',
    peLv,
  );
  rewrite(
    'lib/features/math_training/data/high_combination_theory_pages.dart',
    cbLv,
  );
  rewrite(
    'lib/features/math_training/data/high_common_math2_theory_pages.dart',
    genericLv,
  );
}
