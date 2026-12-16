import 'mid3_geo3_verify.dart';
import 'mid3_unit_checks.dart';

// 중3 2학기 원의 성질: 화면 글과 그림 좌표만으로 정답을 다시 구해 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-circle',
    title: '원의 성질',
    term: 2,
    treeIds: const ['중3-원의성질-01', '중3-원의성질-02', '중3-원의성질-03', '중3-원의성질-04'],
    appliedId: '중3-원의성질-응용',
    codes: const ['9수03-18', '9수03-19'],
    legacy: const {'M-GEO-47', 'M-GEO-79', 'M-GEO-48', 'M-GEO-51', 'M-GEO-49', 'M-GEO-26', 'M-GEO-50'},
    prereqLabels: const ['중1 평면도형과 입체도형', '중2 삼각형의 성질', '중2 피타고라스 정리'],
    internalCode: 'M3-CIR',
    verify: verifyGeo3,
    requireTypedRadical: true,
  );
}
