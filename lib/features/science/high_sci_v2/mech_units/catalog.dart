// 고등 진로선택 「역학과 에너지」 v2 — 6단원. 새 단원은 데이터 파일을 만들고 여기 한 줄만 추가한다.
// 화면(UI) 코드는 공용 반응형 템플릿 그대로, 인터랙션 실험실은 UnitSpec.lab 로 Step 1 뒤에 끼운다.
import '../template/spec.dart';
import 'm01_torque_equilibrium.dart';
import 'm02_projectile_circular.dart';
import 'm03_gravity_kepler.dart';
import 'm04_work_energy.dart';
import 'm05_thermo_engine.dart';
import 'm06_relativity.dart';
import 'plus/mechanics_plus.dart';
import '../units/plus/plus_kit.dart';

// 2026-12-04 보강: 원고 파일은 그대로 두고 enrich() 로 핵심 용어 카드 · 호롱이 길잡이 · 모의고사형 심화를 덧붙인다.
final List<UnitSpec> mechEnergy = [
  enrich(torqueEquilibriumUnit, m01Plus),
  enrich(projectileCircularUnit, m02Plus),
  enrich(gravityKeplerUnit, m03Plus),
  enrich(workEnergyUnit, m04Plus),
  enrich(thermoEngineUnit, m05Plus),
  enrich(relativityUnit, m06Plus),
];

final List<UnitSpec> allUnits = [...mechEnergy];
