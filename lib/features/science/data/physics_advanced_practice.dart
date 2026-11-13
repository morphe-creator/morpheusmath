import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 물리1·2 실전서 연습. 문항마다 보기 4개, 숫자 내신, why는 짧은 계산.
class PhysicsAdvancedPractice {
  PhysicsAdvancedPractice._();

  static List<SciencePredictItem> forTopic(String id) {
    return switch (id) {
      'P-ME-P1-01' => momentum,
      'P-ME-P1-02' => impulse,
      'P-ME-P1-03' => collision,
      'P-ME-P1-04' => circular,
      'P-ME-P2-01' => shm,
      'P-ME-P2-02' => gravity,
      'P-ME-P2-03' => angular,
      'P-EM-P1-01' => efield,
      'P-EM-P1-02' => potential,
      'P-EM-P2-01' => gauss,
      'P-EM-P2-02' => induction,
      'P-EM-P2-03' => ac,
      'P-TH-P1-01' => internal,
      'P-TH-P2-01' => firstLaw,
      'P-TH-P2-02' => heatEngine,
      'P-WV-P1-01' => interference,
      'P-WV-P2-01' => diffraction,
      'P-MD-01' => photoelectric,
      'P-MD-02' => deBroglie,
      'P-MD-03' => nucleus,
      _ => const [],
    };
  }

  static const List<SciencePredictItem> momentum = [
    SciencePredictItem(
      id: 'P-ME-P1-01-P-1',
      question: '질량 2 kg인 수레가 5 m/s로 간다. 운동량 p=mv의 값은?',
      choices: ['10 kg·m/s', '7 kg·m/s', '25 kg·m/s', '2.5 kg·m/s'],
      correctIndex: 0,
      why: '2×5=10. 더하면 7, 제곱하면 25.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-P-2',
      question: '같은 방향으로 4 m/s로 가는 질량 3 kg 수레의 운동량은?',
      choices: ['12', '7', '1', '16'],
      correctIndex: 0,
      why: '3×4=12.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-P-3',
      question: '운동량이 18 kg·m/s이고 질량이 3 kg인 수레의 속력은?',
      choices: ['6 m/s', '21 m/s', '54 m/s', '15 m/s'],
      correctIndex: 0,
      why: 'v=p/m=18/3=6.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-P-4',
      question: '오른쪽으로 운동량이 +8인 수레와 같은 속력·질량으로 왼쪽을 가는 수레의 운동량은?',
      choices: ['−8', '8', '0', '16'],
      correctIndex: 0,
      why: '방향이 반대면 부호가 뒤집힌다.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-P-5',
      question: '속력은 그대로이고 질량만 2배가 되었다. 운동량은 어떻게 되는가?',
      choices: ['2배', '4배', '½배', '그대로'],
      correctIndex: 0,
      why: 'p=mv라 m에 비례한다. ½mv²과 섞지 않는다.',
    ),
  ];

  static const List<SciencePredictItem> impulse = [
    SciencePredictItem(
      id: 'P-ME-P1-02-P-1',
      question: '알짜힘 10 N이 2 s 동안 작용한다. 충격량 J=FΔt의 값은?',
      choices: ['20 N·s', '12 N·s', '5 N·s', '8 N·s'],
      correctIndex: 0,
      why: '10×2=20.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-02-P-2',
      question: '운동량이 15만큼 바뀌는 데 3 s가 걸렸다. 그동안의 평균 알짜힘은?',
      choices: ['5 N', '45 N', '18 N', '12 N'],
      correctIndex: 0,
      why: 'F=Δp/Δt=15/3=5.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-02-P-3',
      question: '같은 운동량 변화 10을 5 s에 나누어 받았다. 평균 알짜힘은?',
      choices: ['2 N', '50 N', '15 N', '10 N'],
      correctIndex: 0,
      why: '10/5=2. 시간을 늘리면 힘이 작다.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-02-P-4',
      question: '질량 2 kg인 수레가 3 m/s에서 8 m/s로 빨라졌다. 운동량 변화량은?',
      choices: ['10', '5', '16', '11'],
      correctIndex: 0,
      why: 'Δv=5, Δp=2×5=10.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-02-P-5',
      question: '충격량이 12이고 처음 운동량이 4이다. 나중 운동량은?',
      choices: ['16', '8', '3', '48'],
      correctIndex: 0,
      why: 'p후=p전+J=4+12=16.',
    ),
  ];

  static const List<SciencePredictItem> collision = [
    SciencePredictItem(
      id: 'P-ME-P1-03-P-1',
      question: '질량 2 kg인 수레가 6 m/s로 정지해 있던 4 kg 수레에 붙어 함께 간다. 나중 공통 속력은?',
      choices: ['2 m/s', '6 m/s', '3 m/s', '12 m/s'],
      correctIndex: 0,
      why: '합 p=12, 합 m=6, v=2.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-03-P-2',
      question: '질량 3 kg인 수레가 +4 m/s, 1 kg인 수레가 −4 m/s로 다가와 붙어 간다. 나중 공통 속력은?',
      choices: ['2 m/s', '0', '8 m/s', '4 m/s'],
      correctIndex: 0,
      why: '합 p=12−4=8, 합 m=4, v=2.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-03-P-3',
      question: '질량 1 kg인 수레가 10 m/s로 정지해 있던 1 kg 수레에 붙어 간다. 나중 공통 속력은?',
      choices: ['5 m/s', '10 m/s', '0', '20 m/s'],
      correctIndex: 0,
      why: '합 p=10, 합 m=2, v=5.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-03-P-4',
      question: '충돌 전 운동량 합이 9이다. 보존된다면, 충돌 후 한쪽 운동량이 4일 때 다른 쪽은?',
      choices: ['5', '13', '36', '0'],
      correctIndex: 0,
      why: '9−4=5.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-03-P-5',
      question: '붙어 가는 충돌에서 질량 합이 8 kg, 운동량 합이 24이다. 공통 속력은?',
      choices: ['3 m/s', '4 m/s', '16 m/s', '32 m/s'],
      correctIndex: 0,
      why: '24/8=3.',
    ),
  ];

  static const List<SciencePredictItem> circular = [
    SciencePredictItem(
      id: 'P-ME-P1-04-P-1',
      question: '속력 10 m/s로 반지름 5 m인 원을 돈다. 구심가속도 a=v²/r의 값은?',
      choices: ['20 m/s²', '2 m/s²', '50 m/s²', '15 m/s²'],
      correctIndex: 0,
      why: '100/5=20. 10/5=2는 제곱을 뺀 값.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-04-P-2',
      question: '한 바퀴 주기 T=2 s인 등속 원운동에서 각속력 ω=2π/T는?',
      choices: ['π rad/s', '2 rad/s', '4π rad/s', '2π rad/s'],
      correctIndex: 0,
      why: '2π/2=π.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-04-P-3',
      question: '각속력 ω=π rad/s, 반지름 4 m인 원운동의 속력 v=ωr는?',
      choices: ['4π m/s', 'π/4 m/s', '4 m/s', '8 m/s'],
      correctIndex: 0,
      why: 'π×4=4π.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-04-P-4',
      question: '질량 2 kg인 물체가 속력 6 m/s, 반지름 3 m로 원을 돈다. 구심력 F=mv²/r는?',
      choices: ['24 N', '12 N', '4 N', '36 N'],
      correctIndex: 0,
      why: 'v²=36, 36/3=12, ×m=24.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-04-P-5',
      question: '속력은 같고 원의 반지름만 2배가 되었다. 구심가속도는 어떻게 되는가?',
      choices: ['½배', '2배', '4배', '그대로'],
      correctIndex: 0,
      why: 'a=v²/r라 r에 반비례.',
    ),
  ];

  static const List<SciencePredictItem> shm = [
    SciencePredictItem(
      id: 'P-ME-P2-01-P-1',
      question: '단진동의 주기 T=2 s이다. 각진동수 ω=2π/T의 값은?',
      choices: ['π rad/s', '2 rad/s', '2π rad/s', '4π rad/s'],
      correctIndex: 0,
      why: '2π/2=π.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-01-P-2',
      question: '질량 4 kg, 용수철 상수 100 N/m인 진동자의 주기 T = 2π × (m ÷ k의 제곱근)는?',
      choices: ['0.4π s', '0.08π s', '8π s', '2 s'],
      correctIndex: 0,
      why: '4 ÷ 100 = 0.04, 제곱근은 0.2. T = 2π × 0.2 = 0.4π.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-01-P-3',
      question: '각진동수 ω=5 rad/s인 단진동의 주기 T=2π/ω는?',
      choices: ['2π/5 s', '5 s', '10π s', 'π s'],
      correctIndex: 0,
      why: 'T=2π/5.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-01-P-4',
      question: '실 길이 10 m, g=10인 단진자 주기 T = 2π × (l ÷ g의 제곱근)는?',
      choices: ['2π s', 'π s', '20π s', '1 s'],
      correctIndex: 0,
      why: '10 ÷ 10 = 1이고 1의 제곱근은 1. T=2π.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-01-P-5',
      question: '용수철 상수는 같고 질량만 4배가 되었다. 주기는 어떻게 되는가?',
      choices: ['2배', '4배', '½배', '그대로'],
      correctIndex: 0,
      why: '주기는 질량의 제곱근에 비례한다. 4의 제곱근은 2이므로 2배.',
    ),
  ];

  static const List<SciencePredictItem> gravity = [
    SciencePredictItem(
      id: 'P-ME-P2-02-P-1',
      question: '장난감 상수 GM=400, 궤도 반지름 r=4일 때 v²=GM/r이다. 속력 v는?',
      choices: ['10', '100', '400', '16'],
      correctIndex: 0,
      why: '400/4=100, v=10.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-02-P-2',
      question: '같은 GM=400에서 반지름이 r=16이면 v²의 값은?',
      choices: ['25', '10', '400', '64'],
      correctIndex: 0,
      why: '400/16=25. v=5.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-02-P-3',
      question: 'GMm=400, r=4일 때 중력 위치E Ep=−GMm/r의 값은?',
      choices: ['−100', '100', '−1600', '0'],
      correctIndex: 0,
      why: '−400/4=−100.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-02-P-4',
      question: '원궤도에서 반지름 r만 4배로 키웠다. 속력 v는 어떻게 되는가?',
      choices: ['½배', '4배', '2배', '16분의 1배'],
      correctIndex: 0,
      why: '속력은 반지름의 제곱근에 반비례한다. 4의 제곱근은 2이므로 ½배.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-02-P-5',
      question: '장난감 상수 GM=400, 반지름 r=1인 원궤도의 속력 v는?',
      choices: ['20', '400', '200', '10'],
      correctIndex: 0,
      why: 'v²=400, v=20.',
    ),
  ];

  static const List<SciencePredictItem> angular = [
    SciencePredictItem(
      id: 'P-ME-P2-03-P-1',
      question: '관성모멘트 I=2, 각속력 ω=5일 때 각운동량 L=Iω는?',
      choices: ['10', '7', '25', '3'],
      correctIndex: 0,
      why: '2×5=10.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-03-P-2',
      question: '각운동량 L=12가 보존된다. I가 4에서 2로 줄면 나중 각속력은?',
      choices: ['6', '3', '24', '8'],
      correctIndex: 0,
      why: '12/2=6. 처음 ω=3에서 두 배.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-03-P-3',
      question: '돌림힘 τ=8이 2 s 동안 작용한다. 각운동량 변화 ΔL=τΔt는?',
      choices: ['16', '4', '10', '6'],
      correctIndex: 0,
      why: '8×2=16.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-03-P-4',
      question: '관성모멘트 I=5, 각운동량 L=20일 때 각속력 ω는?',
      choices: ['4', '25', '15', '100'],
      correctIndex: 0,
      why: '20/5=4.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-03-P-5',
      question: '바깥 돌림힘이 0이고 I가 ⅓로 줄면 각속력은 어떻게 되는가?',
      choices: ['3배', '⅓배', '그대로', '9배'],
      correctIndex: 0,
      why: 'L=Iω 보존이면 ω가 3배.',
    ),
  ];

  static const List<SciencePredictItem> efield = [
    SciencePredictItem(
      id: 'P-EM-P1-01-P-1',
      question: '전하 2 C에 알짜힘 10 N이 작용한다. 전기장 E=F/q의 값은?',
      choices: ['5 N/C', '20 N/C', '8 N/C', '12 N/C'],
      correctIndex: 0,
      why: '10/2=5.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-01-P-2',
      question: '전기장 4 N/C 속에 전하 3 C가 있다. 알짜힘 F=qE는?',
      choices: ['12 N', '7 N', '1.3 N', '16 N'],
      correctIndex: 0,
      why: '3×4=12.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-01-P-3',
      question: '같은 전기장에서 전하가 −2 C일 때 힘의 크기는 +2 C일 때와 어떻게 다른가?',
      choices: ['같다(방향만 반대)', '0', '4배', '항상 더 크다'],
      correctIndex: 0,
      why: '크기는 |q|E, 방향만 뒤집힌다.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-01-P-4',
      question: '전기장 6 N/C에서 알짜힘 18 N을 받는 전하량은?',
      choices: ['3 C', '24 C', '12 C', '108 C'],
      correctIndex: 0,
      why: 'q=F/E=18/6=3.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-01-P-5',
      question: '전하는 그대로이고 전기장만 2배가 되었다. 알짜힘은 어떻게 되는가?',
      choices: ['2배', '½배', '4배', '그대로'],
      correctIndex: 0,
      why: 'F=qE라 E에 비례.',
    ),
  ];

  static const List<SciencePredictItem> potential = [
    SciencePredictItem(
      id: 'P-EM-P1-02-P-1',
      question: '균일 전기장 10 N/C에서 2 m를 이동했다. 전위차 V=Ed는?',
      choices: ['20 V', '5 V', '12 V', '8 V'],
      correctIndex: 0,
      why: '10×2=20.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-02-P-2',
      question: '전하 2 C를 전위차 20 V만큼 옮겼다. 한 일 W=qV는?',
      choices: ['40 J', '10 J', '22 J', '18 J'],
      correctIndex: 0,
      why: '2×20=40.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-02-P-3',
      question: '전위차 12 V가 거리 3 m에 걸쳐 있다. 균일 전기장은?',
      choices: ['4 N/C', '36 N/C', '15 N/C', '9 N/C'],
      correctIndex: 0,
      why: 'E=V/d=12/3=4.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-02-P-4',
      question: '전기장은 같고 옮긴 거리만 3배가 되었다. 전위차는 어떻게 되는가?',
      choices: ['3배', '⅓배', '그대로', '9배'],
      correctIndex: 0,
      why: 'V=Ed라 d에 비례.',
    ),
    SciencePredictItem(
      id: 'P-EM-P1-02-P-5',
      question: '전하 5 C를 옮기는 데 일 30 J을 했다. 전위차는?',
      choices: ['6 V', '35 V', '150 V', '25 V'],
      correctIndex: 0,
      why: 'V=W/q=30/5=6.',
    ),
  ];

  static const List<SciencePredictItem> gauss = [
    SciencePredictItem(
      id: 'P-EM-P2-01-P-1',
      question: '전기장 5가 넓이 4인 면에 수직으로 통과한다. 선속 Φ=EA는?',
      choices: ['20', '9', '1.25', '16'],
      correctIndex: 0,
      why: '5×4=20.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-01-P-2',
      question: '장난감 ε0=1이고 속 전하 Q=12이다. 닫힌 면의 총 선속은?',
      choices: ['12', '1', '0', '24'],
      correctIndex: 0,
      why: 'Φ=Q/ε0=12.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-01-P-3',
      question: '균일 전기장이 넓이 4인 면에 수직이고 선속이 12이다. 전기장 세기는?',
      choices: ['3', '48', '16', '8'],
      correctIndex: 0,
      why: 'E=Φ/A=12/4=3.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-01-P-4',
      question: '속 전하가 0인 닫힌 면의 총 전기 선속은?',
      choices: ['0', 'ε0', '무한', '면적과 같음'],
      correctIndex: 0,
      why: 'Φ=Q/ε0=0.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-01-P-5',
      question: '속 전하는 같고 가우스 구면만 키워 넓이가 4배가 되었다. 총 선속은?',
      choices: ['그대로', '4배', '¼배', '2배'],
      correctIndex: 0,
      why: '총 선속은 속 전하만 따른다. E만 약해진다.',
    ),
  ];

  static const List<SciencePredictItem> induction = [
    SciencePredictItem(
      id: 'P-EM-P2-02-P-1',
      question: '감은 수 1인 코일에서 선속이 2 s 동안 10만큼 변했다. 유도 기전력은?',
      choices: ['5 V', '20 V', '8 V', '12 V'],
      correctIndex: 0,
      why: '10/2=5.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-02-P-2',
      question: '한 바퀴에서 5 V가 생기는 같은 변화인데 감은 수가 4이다. 유도 기전력은?',
      choices: ['20 V', '5 V', '9 V', '1.25 V'],
      correctIndex: 0,
      why: '4×5=20.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-02-P-3',
      question: '선속이 3 s 동안 6만큼 변하고 감은 수가 2이다. 유도 기전력은?',
      choices: ['4 V', '2 V', '18 V', '1 V'],
      correctIndex: 0,
      why: '6/3=2, ×2=4.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-02-P-4',
      question: '자석을 코일 속에 가만히 두면 유도 기전력은?',
      choices: ['0', '항상 최대', 'N과 같음', '무한'],
      correctIndex: 0,
      why: 'ΔΦ=0이면 ε=0.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-02-P-5',
      question: '같은 선속 변화를 1 s에서 2 s로 늘려 주었다. 유도 기전력의 크기는?',
      choices: ['½배', '2배', '그대로', '4배'],
      correctIndex: 0,
      why: 'ε∝1/Δt.',
    ),
  ];

  static const List<SciencePredictItem> ac = [
    SciencePredictItem(
      id: 'P-EM-P2-03-P-1',
      question: '실효 전압 10 V를 저항 2 Ω에 걸었다. 실효 전류 I=V/R는?',
      choices: ['5 A', '20 A', '8 A', '12 A'],
      correctIndex: 0,
      why: '10/2=5.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-03-P-2',
      question: '교류 주파수 f=50 Hz이다. 주기 T=1/f는?',
      choices: ['1/50 s', '50 s', '100 s', '2 s'],
      correctIndex: 0,
      why: 'T=1/50.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-03-P-3',
      question: '전류 4 A가 저항 3 Ω을 지난다. 전압은?',
      choices: ['12 V', '7 V', '1.3 V', '16 V'],
      correctIndex: 0,
      why: 'V=IR=12.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-03-P-4',
      question: '교류 주파수 f=50 Hz이다. 각진동수 ω=2πf는?',
      choices: ['100π rad/s', '50 rad/s', '2π/50 rad/s', '25 rad/s'],
      correctIndex: 0,
      why: '2π×50=100π.',
    ),
    SciencePredictItem(
      id: 'P-EM-P2-03-P-5',
      question: '저항은 같고 전압만 2배가 되었다. 전류는 어떻게 되는가?',
      choices: ['2배', '½배', '4배', '그대로'],
      correctIndex: 0,
      why: 'I=V/R.',
    ),
  ];

  static const List<SciencePredictItem> internal = [
    SciencePredictItem(
      id: 'P-TH-P1-01-P-1',
      question: '질량 2, 비열 1인 물체의 온도가 10만큼 올랐다. 열량 Q=mcΔT는?',
      choices: ['20', '13', '5', '8'],
      correctIndex: 0,
      why: '2×1×10=20.',
    ),
    SciencePredictItem(
      id: 'P-TH-P1-01-P-2',
      question: '같은 비열과 온도 변화에서 질량만 4이다. 위 문항의 20과 비교할 때 Q는?',
      choices: ['40', '20', '10', '24'],
      correctIndex: 0,
      why: '질량 2배면 Q=40.',
    ),
    SciencePredictItem(
      id: 'P-TH-P1-01-P-3',
      question: '열량 30을 질량 3, 비열 1인 물체에 주었다. 온도 변화는?',
      choices: ['10', '90', '28', '33'],
      correctIndex: 0,
      why: 'ΔT=Q/(mc)=30/3=10.',
    ),
    SciencePredictItem(
      id: 'P-TH-P1-01-P-4',
      question: '질량 2인 물체에 열량 12를 주어 온도가 4만큼 올랐다. 비열은?',
      choices: ['1.5', '6', '8', '24'],
      correctIndex: 0,
      why: 'c=Q/(mΔT)=12/8=1.5.',
    ),
    SciencePredictItem(
      id: 'P-TH-P1-01-P-5',
      question: '같은 열량과 비열에서 질량만 2배가 되었다. 온도 변화는?',
      choices: ['½배', '2배', '그대로', '4배'],
      correctIndex: 0,
      why: 'ΔT=Q/(mc)라 m에 반비례.',
    ),
  ];

  static const List<SciencePredictItem> firstLaw = [
    SciencePredictItem(
      id: 'P-TH-P2-01-P-1',
      question: '계가 열 30을 받고 일 10을 했다. 내부에너지 변화 ΔU=Q−W는?',
      choices: ['20', '40', '3', '10'],
      correctIndex: 0,
      why: '30−10=20.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-01-P-2',
      question: '단열 과정이라 열이 0이고 계가 일 8을 했다. 내부에너지 변화는?',
      choices: ['−8', '8', '0', '16'],
      correctIndex: 0,
      why: 'ΔU=−W=−8.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-01-P-3',
      question: '등온이라 내부에너지 변화가 0이고 계가 일 12를 했다. 받은 열은?',
      choices: ['12', '0', '−12', '24'],
      correctIndex: 0,
      why: 'Q=W=12.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-01-P-4',
      question: '부피가 고정되어 일이 0이고 열 15를 받았다. 내부에너지 변화는?',
      choices: ['15', '0', '−15', '30'],
      correctIndex: 0,
      why: 'ΔU=Q=15.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-01-P-5',
      question: '열 10을 받아 내부에너지가 4만큼 늘었다. 계가 한 일은?',
      choices: ['6', '14', '40', '2.5'],
      correctIndex: 0,
      why: 'W=Q−ΔU=6.',
    ),
  ];

  static const List<SciencePredictItem> heatEngine = [
    SciencePredictItem(
      id: 'P-TH-P2-02-P-1',
      question: '열이 100 들어오고 일이 20인 열기관의 효율 e=W/Qh는?',
      choices: ['0.20', '0.25', '5', '80'],
      correctIndex: 0,
      why: '20/100=0.20. 20/80이 아니다.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-02-P-2',
      question: '고온에서 50을 받고 저온으로 30을 버린다. 한 일은?',
      choices: ['20', '80', '50', '30'],
      correctIndex: 0,
      why: 'W=Qh−Qc=20.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-02-P-3',
      question: '고온에서 50을 받고 저온으로 30을 버린다. 효율은?',
      choices: ['0.40', '0.60', '20', '1.5'],
      correctIndex: 0,
      why: '20/50=0.40.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-02-P-4',
      question: '효율이 0.25인 열기관이 고온에서 80을 받는다. 한 일은?',
      choices: ['20', '25', '60', '4'],
      correctIndex: 0,
      why: '0.25×80=20.',
    ),
    SciencePredictItem(
      id: 'P-TH-P2-02-P-5',
      question: '일이 12이고 효율이 0.30이다. 고온에서 받은 열은?',
      choices: ['40', '3.6', '12.3', '36'],
      correctIndex: 0,
      why: 'Qh=W/e=12/0.30=40.',
    ),
  ];

  static const List<SciencePredictItem> interference = [
    SciencePredictItem(
      id: 'P-WV-P1-01-P-1',
      question: '파장 4, 경로차가 8인 자리다. 이 자리는 보강인가 상쇄인가?',
      choices: ['보강 (2λ)', '상쇄', '회절 최소', '정지파 아님'],
      correctIndex: 0,
      why: '8=2×4, 정수 배라 보강.',
    ),
    SciencePredictItem(
      id: 'P-WV-P1-01-P-2',
      question: '파장 6, 경로차가 3인 자리다. 이 자리는 보강인가 상쇄인가?',
      choices: ['상쇄 (½λ)', '보강', 'ε=3', 'p=3'],
      correctIndex: 0,
      why: '3=½×6, 반 파장 어긋남.',
    ),
    SciencePredictItem(
      id: 'P-WV-P1-01-P-3',
      question: '파장이 5일 때 보강이 되려면 경로차로 알맞은 것은?',
      choices: ['10', '2.5', '7.5', '1'],
      correctIndex: 0,
      why: '10=2λ. 2.5와 7.5는 반정수.',
    ),
    SciencePredictItem(
      id: 'P-WV-P1-01-P-4',
      question: '파장 8, 경로차 12라서 12/8=1.5이다. 이 자리는?',
      choices: ['상쇄', '보강', 'E=12', 'T=8'],
      correctIndex: 0,
      why: '1.5λ는 (m+½)λ.',
    ),
    SciencePredictItem(
      id: 'P-WV-P1-01-P-5',
      question: '경로차가 6이고 파장이 3이다. 이 자리는 보강인가 상쇄인가?',
      choices: ['보강', '상쇄', '0', '핵붕괴'],
      correctIndex: 0,
      why: '6=2×3, 정수 배.',
    ),
  ];

  static const List<SciencePredictItem> diffraction = [
    SciencePredictItem(
      id: 'P-WV-P2-01-P-1',
      question: '틈 너비 a=4, 파장 λ=2이다. 첫 최소의 sinθ=λ/a는?',
      choices: ['1/2', '2', '8', '6'],
      correctIndex: 0,
      why: '2/4=1/2.',
    ),
    SciencePredictItem(
      id: 'P-WV-P2-01-P-2',
      question: '같은 파장 2에서 틈 너비가 2이다. 첫 최소의 sinθ는?',
      choices: ['1', '4', '0', '1/2'],
      correctIndex: 0,
      why: '2/2=1. 틈이 파장과 같으면 크게 퍼진다.',
    ),
    SciencePredictItem(
      id: 'P-WV-P2-01-P-3',
      question: '파장 3, 첫 최소의 sinθ=1/3이다. 틈 너비 a는?',
      choices: ['9', '1', '3', '6'],
      correctIndex: 0,
      why: 'a=λ/sinθ=3/(1/3)=9.',
    ),
    SciencePredictItem(
      id: 'P-WV-P2-01-P-4',
      question: '파장은 같고 틈 너비만 반으로 줄였다. 첫 최소의 sinθ는?',
      choices: ['2배', '½배', '그대로', '4배'],
      correctIndex: 0,
      why: 'sinθ=λ/a.',
    ),
    SciencePredictItem(
      id: 'P-WV-P2-01-P-5',
      question: '틈 너비 10, 파장 1이다. 첫 최소의 sinθ는?',
      choices: ['0.1', '10', '11', '9'],
      correctIndex: 0,
      why: '1/10=0.1. 틈이 넓으면 직진에 가깝다.',
    ),
  ];

  static const List<SciencePredictItem> photoelectric = [
    SciencePredictItem(
      id: 'P-MD-01-P-1',
      question: '광자 에너지 hf=8, 일함수 W=3이다. 나온 전자의 운동E 최댓값 K=hf−W는?',
      choices: ['5', '11', '24', '3'],
      correctIndex: 0,
      why: '8−3=5.',
    ),
    SciencePredictItem(
      id: 'P-MD-01-P-2',
      question: '광자 에너지 hf=2, 일함수 W=3이다. 전자는 어떻게 되는가?',
      choices: ['안 나온다 (K<0)', 'K=1로 나온다', 'K=5', '항상 나온다'],
      correctIndex: 0,
      why: '2<3이라 문턱 아래.',
    ),
    SciencePredictItem(
      id: 'P-MD-01-P-3',
      question: '일함수 6, 광자 에너지 9이다. 나온 전자의 운동E 최댓값은?',
      choices: ['3', '15', '54', '6'],
      correctIndex: 0,
      why: '9−6=3.',
    ),
    SciencePredictItem(
      id: 'P-MD-01-P-4',
      question: '문턱에서 운동E가 0이다. 일함수가 6이면 광자 에너지는?',
      choices: ['6', '0', '12', '3'],
      correctIndex: 0,
      why: 'hf=W.',
    ),
    SciencePredictItem(
      id: 'P-MD-01-P-5',
      question: '진동수는 같고 세기만 2배가 되었다. 한 전자의 운동E 최댓값은?',
      choices: ['그대로', '2배', '½배', '0'],
      correctIndex: 0,
      why: 'K는 hf−W. 세기는 개수다.',
    ),
  ];

  static const List<SciencePredictItem> deBroglie = [
    SciencePredictItem(
      id: 'P-MD-02-P-1',
      question: '장난감 상수 h=12, 운동량 p=4이다. 물질파 파장 λ=h/p는?',
      choices: ['3', '48', '16', '8'],
      correctIndex: 0,
      why: '12/4=3.',
    ),
    SciencePredictItem(
      id: 'P-MD-02-P-2',
      question: '같은 h=12에서 운동량이 8이다. 물질파 파장은?',
      choices: ['1.5', '4', '96', '20'],
      correctIndex: 0,
      why: '12/8=1.5. p 2배면 λ ½.',
    ),
    SciencePredictItem(
      id: 'P-MD-02-P-3',
      question: '물질파 파장 2, 장난감 상수 h=12이다. 운동량은?',
      choices: ['6', '24', '10', '14'],
      correctIndex: 0,
      why: 'p=h/λ=6.',
    ),
    SciencePredictItem(
      id: 'P-MD-02-P-4',
      question: '질량 2, 속력 3, 장난감 상수 h=12이다. 물질파 파장은?',
      choices: ['2', '6', '18', '7'],
      correctIndex: 0,
      why: 'p=6, λ=12/6=2.',
    ),
    SciencePredictItem(
      id: 'P-MD-02-P-5',
      question: '질량은 같고 속력만 3배가 되었다. 물질파 파장은?',
      choices: ['⅓배', '3배', '그대로', '9배'],
      correctIndex: 0,
      why: 'λ=h/(mv)라 v에 반비례.',
    ),
  ];

  static const List<SciencePredictItem> nucleus = [
    SciencePredictItem(
      id: 'P-MD-03-P-1',
      question: '양성자 수 Z=8, 중성자 수 N=8이다. 질량수 A=Z+N는?',
      choices: ['16', '64', '0', '4'],
      correctIndex: 0,
      why: '8+8=16.',
    ),
    SciencePredictItem(
      id: 'P-MD-03-P-2',
      question: '질량수 14, 양성자 수 6인 핵의 중성자 수는?',
      choices: ['8', '20', '84', '2'],
      correctIndex: 0,
      why: 'N=A−Z=8.',
    ),
    SciencePredictItem(
      id: 'P-MD-03-P-3',
      question: '질량수 238, 양성자 수 92인 핵이 α(A−4, Z−2)를 낸다. 자식 핵의 A, Z는?',
      choices: ['234, 90', '236, 90', '234, 94', '242, 94'],
      correctIndex: 0,
      why: '238−4=234, 92−2=90.',
    ),
    SciencePredictItem(
      id: 'P-MD-03-P-4',
      question: 'β− 붕괴에서 질량수는 그대로이다. 양성자 수는 어떻게 되는가?',
      choices: ['1 증가', '1 감소', '4 감소', '그대로'],
      correctIndex: 0,
      why: '중성자→양성자라 Z+1, A 유지.',
    ),
    SciencePredictItem(
      id: 'P-MD-03-P-5',
      question: '질량수 12, 중성자 수 6인 핵의 양성자 수는?',
      choices: ['6', '18', '72', '2'],
      correctIndex: 0,
      why: 'Z=A−N=6.',
    ),
  ];
}
