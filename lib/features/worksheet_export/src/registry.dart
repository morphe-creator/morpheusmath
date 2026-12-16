import 'adapters/adapter_base.dart';
import 'adapters/elem_social_adapter.dart';
import 'adapters/high_elective_sci_adapter.dart';
import 'adapters/high_mech_energy_adapter.dart';
import 'adapters/high_social_core_adapter.dart';
import 'adapters/high_social_hist_geo_adapter.dart';
import 'adapters/high_social_world_hist_adapter.dart';
import 'adapters/mid_sci_v2_adapter.dart';
import 'adapters/mid_social_v2_adapter.dart';
import 'model/worksheet_capacity.dart';
import 'model/worksheet_model.dart';

/// 학습지 추출 대상 레지스트리.
///
/// 새 과목 패키지 = 어댑터 하나를 [standard] 목록에 한 줄 추가. 같은 패키지 안의 새 단원은 catalog 에만 추가하면 자동 반영.
class WorksheetRegistry {
  WorksheetRegistry(List<WorksheetContentAdapter> adapters) : _adapters = List.unmodifiable(adapters);

  factory WorksheetRegistry.standard() => WorksheetRegistry([
        HighSocialCoreAdapter(),
        HighSocialHistGeoAdapter(),
        HighSocialWorldHistAdapter(),
        HighElectiveSciAdapter(),
        HighMechEnergyAdapter(),
        // MidMathAdvancedAdapter(): 중등 수학 심화(mid_math_advanced_pilot)는 아직 앱 미이식 — 이식 때 한 줄 추가
        MidSciV2Adapter(),
        MidSocialV2Adapter(),
        ElemSocialAdapter(),
      ]);

  final List<WorksheetContentAdapter> _adapters;
  List<WorksheetContentAdapter> get adapters => _adapters;

  List<WorksheetUnitSpec> get allUnits => [for (final a in _adapters) ...a.units];

  WorksheetUnitSpec? unitById(String id) {
    for (final a in _adapters) {
      for (final u in a.units) {
        if (u.id == id) return u;
      }
    }
    return null;
  }

  List<WorksheetUnitSpec> unitsOfCourse(String courseId) => [for (final u in allUnits) if (u.course.id == courseId) u];

  /// 단원별 자동 상한 표 (보고 · 설정 화면용)
  Map<String, WorksheetCapacity> capacities() => {for (final u in allUnits) u.id: WorksheetCapacity.of(u)};
}
