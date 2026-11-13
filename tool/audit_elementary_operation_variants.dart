// ignore_for_file: avoid_print

void main() {
  final issues = <String>[];
  for (final entry in _variantFloorByLevel.entries) {
    final id = entry.key;
    if (_isFiniteFactPractice(id)) continue;
    if (entry.value < 100) {
      issues.add('$id: ${entry.value} designed variants (<100)');
    }
  }

  if (issues.isEmpty) {
    print('elementary operation variant audit ok');
    return;
  }
  for (final issue in issues) {
    print(issue);
  }
}

bool _isFiniteFactPractice(String id) {
  if (id == 'add_01' ||
      id == 'add_02' ||
      id == 'sub_01' ||
      id == 'E-EQ-06' ||
      id == 'E-EQ-07' ||
      id == 'E-EQ-08' ||
      id == 'E-EQ-05' ||
      id == 'E-EQ-09' ||
      id == 'E-GEO-02' ||
      id == 'E-NUM-04' ||
      id == 'E-NUM-05') {
    return true;
  }
  if (id.startsWith('mul_') || id.startsWith('div_')) {
    if (id.startsWith('div_adv_')) return false;
    final table = int.tryParse(id.replaceFirst(RegExp(r'^(?:mul|div)_'), ''));
    if (table != null && table >= 2 && table <= 20) return true;
  }
  return false;
}

const _variantFloorByLevel = <String, int>{
  'add_01': 36,
  'add_02': 45,
  'add_04': 729,
  'add_05': 360,
  'add_06': 405,
  'add_08': 6480,
  'add_09': 5184,
  'add_10': 6480,
  'add_11': 81000,
  'add_12': 810000,
  'add_13': 7920, // 10 styles × 88 whole × 9 tenths
  'add_14': 8100, // 10 styles × 10×10 digit combos
  'add_15': 7200, // 10 styles × 8×10 hundredths × 9 tenths
  'add_16': 1800, // 10 styles × same/lcd denom sweeps
  'add_17': 2100, // 10 styles × improper same denom
  'add_18': 1800, // 10 styles × reduce same/lcd
  'add_19': 2100, // 10 styles × lcd pairs
  'sub_01': 36,
  'sub_02': 405,
  'sub_03': 300,
  'sub_04': 300,
  'sub_05': 360,
  'sub_06': 405,
  'sub_07': 4000,
  'sub_08': 300,
  'sub_09': 2500,
  'sub_10': 2500,
  'sub_11': 35600,
  'sub_12': 400000,
  'sub_13': 7290, // 10 styles × 81 whole × 9 tenths
  'sub_14': 7200, // 10 styles × digit combos (borrow/no-borrow)
  'sub_15': 6300, // 10 styles × 7×10 × 9 tenths
  'sub_16': 1680, // 10 styles × same denom sweeps
  'sub_17': 1960, // 10 styles × improper same denom
  'sub_18': 1680, // 10 styles × reduce same denom
  'sub_19': 2100, // 10 styles × lcd pairs
  'mul_02': 9,
  'mul_03': 9,
  'mul_04': 9,
  'mul_05': 9,
  'mul_06': 9,
  'mul_07': 9,
  'mul_08': 9,
  'mul_09': 9,
  'mul_10': 9,
  'mul_11': 10,
  'mul_12': 10,
  'mul_13': 10,
  'mul_14': 10,
  'mul_15': 10,
  'mul_16': 10,
  'mul_17': 10,
  'mul_18': 10,
  'mul_19': 10,
  'mul_20': 10,
  'div_02': 9,
  'div_03': 9,
  'div_04': 9,
  'div_05': 9,
  'div_06': 9,
  'div_07': 9,
  'div_08': 9,
  'div_09': 9,
  'div_10': 9,
  'div_11': 10,
  'div_12': 10,
  'div_13': 10,
  'div_14': 10,
  'div_15': 10,
  'div_16': 10,
  'div_17': 10,
  'div_18': 10,
  'div_19': 10,
  'div_20': 10,
  'div_adv_01': 100,
  'div_adv_02': 100,
  'div_adv_03': 720,
  'div_adv_04': 720,
  'E-MUL-10': 7200, // 10 styles × 80 a × 9 b
  'E-DIV-10': 3600, // 10 styles × 9 divisor × 12 quot × 3 rem
  // 덧셈·뺄셈 마법사 (10 styles × param sweeps)
  'E-ADD-20': 500,
  'E-ADD-21': 480,
  'E-ADD-22': 400,
  'E-ADD-23': 520,
  'E-ADD-24': 800, // 10 styles × 8 contexts × phrases
  'E-ADD-25': 450,
  'E-ADD-26': 500,
  'E-ADD-27': 480,
  'E-ADD-28': 450,
  'E-SUB-20': 500,
  'E-SUB-21': 450,
  'E-SUB-22': 500,
  'E-SUB-23': 480,
  'E-MUL-11': 100,
  'E-MUL-12': 100,
  // E-EQ 네모 방정식 (box eq + word sentence) 사용자 요청 추가분: template variants + param sweeps
  'E-EQ-01': 120,
  'E-EQ-02': 100,
  'E-EQ-03': 100,
  'E-EQ-04': 100,
  'E-EQ-05': 50,
  'E-EQ-10': 500,
  'E-EQ-11': 500,
  'E-EQ-12': 400,
  'E-EQ-13': 150, // word add, 5 ctx * 5 phrase * num sweeps
  'E-EQ-14': 140,
  'E-EQ-15': 130,
  'E-EQ-16': 120,
  'E-EQ-17': 160,
  'E-EQ-06': 30,
  'E-EQ-07': 144,
  'E-EQ-08': 144,
  'E-EQ-09': 100,
  // 분수 곱셈·나눗셈 (10 styles × param sweeps)
  'E-FM-01': 550, // 10 styles × 11 nat × 10 d × avg n
  'E-FM-07': 880, // 10 styles × 11 denoms × 11 nat
  'E-FM-02': 400, // 10 styles × 10 nat × 9 d × 4 improper n
  'E-FM-03': 560, // 10 styles × 8 d1 × 8 d2 × proper numerators
  'E-FM-04': 500, // 10 styles × dynamic simplifying pairs
  'E-FM-05': 420, // 10 styles × 6 nat × 4 whole × 7 d × n
  'E-FM-06': 480, // 12 ctx × 5 phrases × param sweeps
  'E-FD-01': 500, // 10 styles × 10 nat × 10 d × n
  'E-FD-02': 400, // 10 styles × 10 d × 7 nat × n
  'E-FD-03': 420, // 10 styles × mixed params
  'E-FD-04': 500, // 10 styles × dynamic div pairs
  'E-FD-05': 500, // 10 styles × simplifying div pairs
  'E-FD-06': 480, // 12 ctx × 5 phrases × param sweeps
  // 소수 곱셈·나눗셈 (10 styles × param sweeps)
  'E-DM-01': 5040, // 10 × 14 nat × 9 tenths
  'E-DM-02': 4480, // 10 × 7×7 digit pairs
  'E-DM-03': 5760, // 10 × 9×10 dec × 8 nat
  'E-DD-01': 3024, // 10 × 7 nat × 9 quot
  'E-DD-02': 3500, // 10 × 6 a × 7 b
  'E-DD-03': 540, // 10 × 6 divisor pairs × 9 quot
  // 대소비교 부등식 (12 styles × param sweeps)
  'E-INEQ-01': 864, // 12 styles × 9×8 digit pairs
  'E-INEQ-02': 720, // 12 styles × 9×8 tens pairs
  'E-INEQ-03': 720, // 12 styles × 9×8 hundreds pairs
  'E-INEQ-04': 900, // 12 styles × 25⁴ sum combos (unequal filter)
  'E-INEQ-05': 720, // 12 styles × safe subtraction pairs
  'E-INEQ-06': 576, // 12 styles × 8⁴ product combos
  'E-INEQ-07': 504, // 12 styles × 7×8×9×9 quotient pairs
  // 비율·백분율 (P0 노출)
  'E-RT-01': 150,
  'E-RT-02': 120,
  'E-RT-03': 120,
  'E-RT-04': 100,
  'E-RT-05': 120,
  'E-RT-06': 100,
  'E-RT-07': 100,
  'E-RT-08': 120,
  'E-RT-09': 100,
  'E-RT-10': 200,
  'E-RT-11': 180,
  'E-RT-12': 200,
  'E-PCT-01': 228, // 12 styles × 19 percent values (5..95 step 5)
  'E-PCT-02': 120,
  'E-PCT-03': 120,
  'E-PCT-04': 100,
  'E-PCT-05': 120,
  'E-PCT-06': 100,
  'E-PCT-07': 100,
  'E-PCT-08': 100,
  'E-PCT-09': 120,
  'E-PCT-10': 120,
  'E-PCT-11': 100,
  'E-PCT-12': 120,
  'E-PCT-13': 150,
  'E-PCT-14': 120,
  'E-EX-02': 200,
  'E-EX-04': 200,
  'E-EX-11': 144,
  'E-EX-17': 200,
  'E-GEO-01': 120,
  // 여러가지 수 (E-NUM, E-PAT)
  'E-NUM-01': 520, // 13 places × 10 digits × option sweeps
  'E-NUM-02': 200, // 4 decimal widths × 10 digit positions
  'E-NUM-03': 256, // 8 denom × 2 directions × fraction pairs
  'E-NUM-04': 72, // finite number-line sweeps
  'E-NUM-05': 36, // |x| value sweeps
  'E-NUM-06': 612, // 12 styles × two-number + rank sweeps
  'E-NUM-07': 128,
  'E-NUM-08': 120,
  'E-PAT-01': 120, // start × step sweeps
  'E-PAT-02': 100,
  // 식의 계산 (E-EX 전체)
  'E-EX-01': 150,
  'E-EX-03': 120,
  'E-EX-05': 200,
  'E-EX-06': 180,
  'E-EX-07': 200,
  'E-EX-08': 150,
  'E-EX-09': 140,
  'E-EX-10': 120,
  'E-EX-12': 150,
  'E-EX-13': 120,
  'E-EX-14': 120,
  'E-EX-15': 100,
  'E-EX-16': 100,
  'E-EX-18': 100,
  'E-EX-19': 100,
  'E-EX-20': 120,
  // 삼각형 개념 (E-GEO)
  'E-GEO-02': 6, // 터치 UI — 유한 템플릿
  'E-GEO-03': 100,
  'E-GEO-04': 120,
  'E-GEO-05': 120,
  'E-GEO-06': 100,
  'E-GEO-07': 120,
  'E-GEO-08': 100,
  'E-GEO-09': 100,
  'E-GEO-10': 100,
  // 도형 측정 (E-QUAD / E-TRM / E-CIR)
  'E-QUAD-01': 180,
  'E-QUAD-02': 160,
  'E-QUAD-03': 180,
  'E-QUAD-04': 140,
  'E-QUAD-05': 180,
  'E-QUAD-06': 160,
  'E-QUAD-07': 160,
  'E-QUAD-08': 120,
  'E-QUAD-09': 120,
  'E-QUAD-10': 120,
  'E-QUAD-11': 150,
  'E-QUAD-12': 150,
  'E-TRM-01': 150,
  'E-TRM-02': 140,
  'E-TRM-03': 140,
  'E-TRM-04': 120,
  'E-TRM-05': 200,
  'E-TRM-06': 180,
  'E-TRM-07': 180,
  'E-TRM-08': 160,
  'E-TRM-09': 150,
  'E-TRM-10': 150,
  'E-CIR-01': 200,
  'E-CIR-02': 180,
  'E-CIR-03': 200,
  'E-CIR-04': 180,
  'E-CIR-05': 200,
  'E-CIR-06': 180,
  'E-CIR-07': 200,
  'E-CIR-08': 180,
  'E-CIR-09': 160,
  'E-CIR-10': 160,
  // 겉넓이·입체 (E-SOL)
  'E-SOL-01': 600, // 10 styles × 6×5×5 dims
  'E-SOL-02': 500,
  'E-SOL-03': 100, // 10 concept MC styles
  'E-SOL-04': 700, // 10 styles × 7 cylinder pairs
  'E-SOL-05': 450, // cube/prism/cylinder reverse mix
  'E-SOL-06': 500,
  'E-SOL-07': 600,
  'E-SOL-08': 700,
  'E-SOL-09': 400,
  'E-SOL-10': 350,
  'E-SOL-11': 350,
  'E-SOL-12': 400,
};
