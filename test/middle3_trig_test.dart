import 'mid3_geo3_verify.dart';
import 'mid3_unit_checks.dart';

// 중3 2학기 삼각비: 화면 글과 그림 좌표만으로 정답을 다시 구해 대조한다.
void main() {
  mid3UnitChecks(
    unitId: 'm3-trig',
    title: '삼각비',
    term: 2,
    treeIds: const ['중3-삼각비-01', '중3-삼각비-02', '중3-삼각비-03', '중3-삼각비-04'],
    appliedId: '중3-삼각비-응용',
    codes: const ['9수03-16', '9수03-17'],
    legacy: const {'M-GEO-37', 'M-GEO-38', 'M-GEO-77', 'M-GEO-78', 'M-GEO-36'},
    prereqLabels: const ['중2 도형의 닮음', '중2 피타고라스 정리', '중3 근호를 포함한 식의 계산'],
    internalCode: 'M3-TRG',
    verify: verifyGeo3,
  );
}
