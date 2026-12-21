/// Subject projections for the upper-school entry. Unit IDs remain canonical.
enum ElemHighSubject {
  calculus1('미적분Ⅰ', 11, {'h2-limit', 'h2-diff', 'h2-integ', 'h2-absfn'}),
  calculus2('미적분Ⅱ', 12, {'h3-seqlim', 'h3-diff2', 'h3-integ2'}),
  probability('확률과 통계', 12, {'h3-comb', 'h3-prob', 'h3-stat'}),
  geometry('기하와 벡터', 12, {'h3-conic', 'h3-vec', 'h3-space'});

  const ElemHighSubject(this.label, this.grade, this.unitIds);

  final String label;
  final int grade;
  final Set<String> unitIds;

  String get description => switch (this) {
    ElemHighSubject.calculus1 => '함수의 극한과 연속 · 미분 · 적분',
    ElemHighSubject.calculus2 => '수열의 극한 · 여러 가지 미분법과 적분법',
    ElemHighSubject.probability => '경우의 수 · 확률 · 통계',
    ElemHighSubject.geometry => '이차곡선 · 평면벡터 · 공간도형',
  };
}
