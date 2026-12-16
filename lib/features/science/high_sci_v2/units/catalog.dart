// 고등 선택과학 전체 단원 목록 (물리학Ⅰ · 화학Ⅰ · 생명과학Ⅰ · 지구과학Ⅰ 각 6단원 = 24단원).
// 새 단원은 데이터 파일을 만들고 여기 한 줄만 추가한다. 화면(UI) 코드는 공용 반응형 템플릿 그대로.
import '../template/spec.dart';
import 'c1_01_mole.dart';
import 'c1_02_stoichiometry.dart';
import 'c1_03_periodic.dart';
import 'c1_04_bonding.dart';
import 'c1_05_acid_base.dart';
import 'c1_06_redox_heat.dart';
import 'e1_01_plate_tectonics.dart';
import 'e1_02_rocks_geology.dart';
import 'e1_03_atmo_ocean.dart';
import 'e1_04_climate.dart';
import 'e1_05_stars.dart';
import 'e1_06_cosmos.dart';
import 'l1_01_metabolism.dart';
import 'l1_02_neuron_muscle.dart';
import 'l1_03_homeostasis.dart';
import 'l1_04_immunity.dart';
import 'l1_05_cell_genetics.dart';
import 'l1_06_ecosystem.dart';
import 'p1_01_force_motion.dart';
import 'p1_02_momentum_energy.dart';
import 'p1_03_relativity.dart';
import 'p1_04_electromagnetism.dart';
import 'p1_05_materials.dart';
import 'p1_06_wave_quantum.dart';
import 'plus/chemistry1_plus.dart';
import 'plus/earth1_plus.dart';
import 'plus/life1_plus.dart';
import 'plus/physics1_plus.dart';
import 'plus/plus_kit.dart';

// 2026-12-04 보강: 원고 파일은 그대로 두고 enrich() 로 핵심 용어 카드 · 호롱이 길잡이 · 모의고사형 심화를 덧붙인다.
final List<UnitSpec> physics1 = [
  enrich(forceMotionUnit, p101Plus),
  enrich(momentumEnergyUnit, p102Plus),
  enrich(relativityUnit, p103Plus),
  enrich(electroUnit, p104Plus),
  enrich(materialsUnit, p105Plus),
  enrich(waveQuantumUnit, p106Plus),
];
final List<UnitSpec> chemistry1 = [enrich(moleUnit, c101Plus), enrich(stoichUnit, c102Plus), enrich(periodicUnit, c103Plus), enrich(bondingUnit, c104Plus), enrich(acidBaseUnit, c105Plus), enrich(redoxHeatUnit, c106Plus)];
final List<UnitSpec> life1 = [enrich(metabolismUnit, l101Plus), enrich(neuronMuscleUnit, l102Plus), enrich(homeostasisUnit, l103Plus), enrich(immunityUnit, l104Plus), enrich(cellGeneticsUnit, l105Plus), enrich(ecosystemUnit, l106Plus)];
final List<UnitSpec> earth1 = [enrich(plateUnit, e101Plus), enrich(rocksUnit, e102Plus), enrich(atmoOceanUnit, e103Plus), enrich(climateUnit, e104Plus), enrich(starsUnit, e105Plus), enrich(cosmosUnit, e106Plus)];

final List<UnitSpec> allUnits = [...physics1, ...chemistry1, ...life1, ...earth1];
