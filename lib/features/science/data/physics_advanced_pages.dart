import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 물리1·2 실전서 개념. 장마다 DualPane. 4 의미 + 2 계산.
class PhysicsAdvancedPages {
  PhysicsAdvancedPages._();

  static List<ScienceDualPage> forTopic(String id) {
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

  static const List<ScienceDualPage> momentum = [
    ScienceDualPage(title: '1. 멈추기 어려운 묶음', points: '질량이 있고\n속도가 있으면\n둘을 한 줄로 묶는다\np = mv', story: '은설이 같은 빠르기로 온 탁구공과 볼링공을 받아 본다. 볼링공 쪽이 손을 더 민다. 질량과 속도가 한 이야기로 모인 것이 운동량이다.'),
    ScienceDualPage(title: '2. 방향이 붙어 있다', points: 'p는 화살표\n속도 방향이 곧 p 방향\n반대면 부호가 바뀜\n스칼라가 아니다', story: '흑설이 오른쪽 5 m/s로 가면 p도 오른쪽. 돌아서 왼쪽이면 p의 부호가 뒤집힌다. 숫자만 보고 방향을 버리면 충돌에서 틀린다.'),
    ScienceDualPage(title: '3. 왜 이 칸이 필요한가', points: '힘만으로는\n짧은 부딪힘을 세기 어렵다\n운동량은 전과 후를 잇는다\n충격량의 이웃', story: '공이 벽에 0.02 s만 닿는다. 그때 힘을 재기보다, 운동량이 얼마나 바뀌었는지를 세는 편이 장면이 또렷하다.'),
    ScienceDualPage(title: '요약', points: '① p=mv\n② 단위 kg·m/s, 방향 있음\n③ 무겁고 빠를수록 큼\n④ ½mv²과 섞지 말 것', story: '운동량은 얼마나 밀고 가는 묶음이다. 다음 별에서 시간이 이 칸을 바꾼다.'),
    ScienceDualPage(title: '5. 숫자: p=mv', points: 'm = 2 kg\nv = 5 m/s\np = 2 × 5\n= 10 kg·m/s', story: '은설 수레 질량 2 kg, 속력 5 m/s. 운동량은 10. 더해서 7을 쓰면 틀린다. 곱이 이 별의 식이다.'),
    ScienceDualPage(title: '6. 숫자: 두 배', points: '같은 m, v가 2배면\np도 2배\n같은 v, m이 3배면\np도 3배', story: '4 kg가 5 m/s면 p=20. 처음 10의 두 배다. ½mv²과 섞지 마. 여기는 운동량이지 운동에너지가 아니다.'),
  ];

  static const List<ScienceDualPage> impulse = [
    ScienceDualPage(title: '1. 시간에 걸친 손', points: '힘이 한순간에만\n있는 게 아니다\n닿아 있는 시간만큼\n운동량이 바뀐다', story: '은설이 공을 짧게 툭 치거나, 오래 밀어 보낸다. 같은 힘이라도 시간이 길면 속도가 더 바뀐다. 그게 충격량이다.'),
    ScienceDualPage(title: '2. J = FΔt = Δp', points: '충격량 J = FΔt\n그건 곧 Δp\n받은 만큼 p가 바뀜\n뉴턴 2법칙의 짧은 적분', story: '흑설이 10 N으로 2 s 밀면 J=20. 그 수레의 운동량이 20만큼 는다. 힘과 시간의 곱이 운동량 변화다.'),
    ScienceDualPage(title: '3. 에어백이 하는 일', points: '같은 Δp라도\nΔt를 늘리면 F가 작다\n쿠션, 착지 굽히기\n세기를 나누는 장면', story: '은설이 높은 곳에서 내려올 때 무릎을 굽히면 멈추는 시간이 길어진다. 운동량 변화는 같은데 손이 덜 아프다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'J = FΔt\nJ = Δp\n시간을 나누면 힘이 줄어\n충돌 별의 입구', story: '충격량은 ‘힘이 시간에 남긴 자국’이다. 다음엔 두 물체가 그 자국을 주고받는 충돌로 간다.'),
    ScienceDualPage(title: '5. 숫자: J=FΔt', points: 'F = 10 N\nΔt = 2 s\nJ = 10 × 2\n= 20 N·s', story: '은설이 수레를 10 N으로 2 s 민다. 충격량은 20. 더해서 12를 쓰면 틀린다.'),
    ScienceDualPage(title: '6. 숫자: Δp', points: '처음 p = 4\n나중 p = 14\nΔp = 10\n같은 J가 필요하다', story: '질량 2 kg가 2 m/s에서 7 m/s로. Δp = 2×5 = 10. F=5 N이면 Δt=2 s. J와 Δp가 같은 숫자다.'),
  ];

  static const List<ScienceDualPage> collision = [
    ScienceDualPage(title: '1. 짧은 만남', points: '두 덩어리가 부딪힘\n서로에게 충격량을 줌\n바깥 손이 짧으면\n운동량 합이 남는다', story: '은설 수레와 흑설 수레가 레일에서 만난다. 바닥 마찰을 잊으면, 둘이 주고받은 손만 남는다. 합 p는 그대로다.'),
    ScienceDualPage(title: '2. 붙는 충돌', points: '달라붙어 같이 가면\nm1v1 + m2v2\n= (m1+m2)v\n운동에너지는 줄어들 수 있다', story: '점토를 붙인 수레가 딱 붙는다. 운동량은 지키지만, 움직임 속 일 일부는 변형과 열로 샌다.'),
    ScienceDualPage(title: '3. 튕기는 충돌', points: '완전히 튕기면\n상대속도 부호가 뒤집힘\n운동량도 남고\n운동에너지도 남는다', story: '용수철 범퍼끼리 만나면 서로 밀어 갈라진다. 합 p는 같고, ½mv² 합도 거의 같다. 붙는 장면과 가른다.'),
    ScienceDualPage(title: '4. 한눈에', points: '외력이 짧으면 Σp 보존\n붙으면 한 속도로\n튕기면 갈라짐\n에너지는 별 검사', story: '충돌은 운동량 장의 대화다. 먼저 합 p를 쓰고, 붙었는지 튕겼는지를 다음에 본다.'),
    ScienceDualPage(title: '5. 숫자: 붙는 충돌', points: '2 kg, 6 m/s\n정지 4 kg에 붙어\n합 p = 12\nv = 12/6 = 2 m/s', story: '은설 2 kg가 6 m/s, 흑설 4 kg는 정지. 붙으면 6 kg가 2 m/s. 6을 그대로 쓰면 질량을 잊은 것이다.'),
    ScienceDualPage(title: '6. 숫자: 반대에서', points: '3 kg가 +4\n1 kg가 −4\n합 p = 8\n붙으면 v = 2 m/s', story: '마주 오면 부호를 붙여라. 12−4=8, 전체 4 kg면 v=2. 속력만 더해 8을 속도로 쓰면 틀린다.'),
  ];

  static const List<ScienceDualPage> circular = [
    ScienceDualPage(title: '1. 빠르기는 같고 길이 굽음', points: '등속원운동\n속력은 일정\n방향이 계속 꺾임\n그래서 가속도가 있다', story: '은설이 실에 추를 묶어 수평으로 돌린다. 초침처럼 박자는 고른데, 화살표 방향이 돈다. 등속이어도 직선 등속은 아니다.'),
    ScienceDualPage(title: '2. 중심을 부르는 손', points: '남는 손은 중심 쪽\n구심력\na = v²/r\nF = ma = mv²/r', story: '실이 끊어지면 추는 접선으로 날아간다. 실이 당기는 손이 방향을 꺾어 원에 붙든다.'),
    ScienceDualPage(title: '3. 주기와 각속도', points: '한 바퀴 시간 T\nω = 2π/T\nv = ωr = 2πr/T\n박자와 반지름', story: '흑설이 더 빨리 돌리면 T가 짧아지고 ω가 커진다. 같은 r에서 v가 커지면 a=v²/r도 커져 실이 더 팽팽하다.'),
    ScienceDualPage(title: '4. 한눈에', points: '속력 일정, 방향 변화\na = v²/r\nω = 2π/T\n중심 쪽 손', story: '원운동은 ‘꺾이는 등속’이다. 숫자 별에서 v와 r만 깨끗이 넣자.'),
    ScienceDualPage(title: '5. 숫자: a=v²/r', points: 'v = 10 m/s\nr = 5 m\na = 100/5\n= 20 m/s²', story: '은설 추 속력 10, 반지름 5. a=20. 10/5=2로 나누면 제곱을 잊은 것이다. v²을 먼저.'),
    ScienceDualPage(title: '6. 숫자: ω=2π/T', points: 'T = 2 s\nω = 2π/2 = π\nr = 4 m면\nv = ωr = 4π m/s', story: '2초에 한 바퀴. 각속도는 π rad/s. 원주 8π를 2로 나눠도 v=4π. 두 길이 같은 답이다.'),
  ];

  static const List<ScienceDualPage> shm = [
    ScienceDualPage(title: '1. 되돌아오는 자리', points: '중심에서 멀면\n되돌리는 손이 커짐\n왔다 갔다\n단진동', story: '은설이 용수철에 매달린 추를 조금 당겼다 놓는다. 추는 중심을 지나 반대쪽으로 갔다가 돌아온다. 그게 단진동의 장면이다.'),
    ScienceDualPage(title: '2. 복원력', points: 'F = −kx\n변위에 비례해 반대\n관성 때문에 중심에서\n속력이 가장 크다', story: '흑설이 최대로 늘인 자리에서 속력은 0. 중심을 지날 때 위치에너지는 운동에너지로 옮긴다. 흔들림과 에너지 별이 만난다.'),
    ScienceDualPage(title: '3. 주기', points: '용수철 T = 2π × (m ÷ k의 제곱근)\n진자는 작게 흔들 때\nT = 2π × (l ÷ g의 제곱근)\nω = 2π ÷ T', story: '질량이 커지거나 용수철이 무르면 T가 길어진다. 진자는 길이가 길수록 느리다. g=10으로 센다.'),
    ScienceDualPage(title: '4. 한눈에', points: '복원력이 중심을 부름\n주기와 ω\n진폭은 에너지\n원 투영과 이웃', story: '단진동은 원운동의 그림자를 곧은 줄에 옮긴 느낌이다. ω=2π/T를 먼저 기억해.'),
    ScienceDualPage(title: '5. 숫자: ω=2π/T', points: 'T = 2 s\nω = 2π/2\n= π rad/s\n한 주기에 2π', story: '은설 추가 2초마다 왕복. 각진동수는 π. T를 그대로 ω라 쓰면 2π를 잊은 것이다.'),
    ScienceDualPage(title: '6. 숫자: 용수철의 주기', points: 'm = 4 kg\nk = 100 N/m\nm ÷ k = 0.04\n0.04의 제곱근 = 0.2\nT = 2π × 0.2 = 0.4π s', story: '4 ÷ 100 = 0.04, 제곱근은 0.2. T = 2π × 0.2 = 0.4π s. 0.04를 그대로 T로 두면 2π와 제곱근을 빼먹은 것이다.'),
  ];

  static const List<ScienceDualPage> gravity = [
    ScienceDualPage(title: '1. 서로를 당기는 손', points: '질량이 있으면 당긴다\nF = GMm/r²\n멀면 급히 약해짐\n만유인력', story: '은설이 사과를 놓으면 아래로 간다. 지구가 사과를 당기는 그 손이, 달을 궤도에 붙드는 손과 한 가족이다.'),
    ScienceDualPage(title: '2. 궤도 속력', points: '원운동이면\nmv²/r = GMm/r²\nv² = GM/r\n가까이일수록 빠르다', story: '흑설이 같은 행성에서 낮은 궤도를 고르면 v가 크다. 높이만 올리면 도는 박자가 느려진다.'),
    ScienceDualPage(title: '3. 케플러', points: '타원 궤도\n가까운 곳에서 빠르다\nT² ∝ r³\n한 태양 아래 박자', story: '멀리 도는 행성일수록 한 바퀴가 길다. r이 커지면 T가 그보다 더 길어진다. 원의 경우 r³/T²가 같다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'v² = GM/r\nEp = −GMm/r\n가깝면 속력↑, Ep↓\n숫자에는 장난감 GM', story: '위치에너지는 음의 칸이다. r이 커지면 −GMm/r이 0에 가까워진다. 계산은 GM을 깨끗한 수로 둔다.'),
    ScienceDualPage(title: '5. 숫자: v²=GM/r', points: 'GM = 400\nr = 4\nv² = 100\nv = 10', story: '장난감 행성. 400/4=100, v=10. 400/4를 제곱하지 마. 이미 v²이다.'),
    ScienceDualPage(title: '6. 숫자: Ep', points: 'GMm = 400\nr = 4\nEp = −400/4\n= −100', story: '같은 GM=400, 작은 질량까지 곱해 400이라 두면 Ep=−100. 부호를 빼면 퍼텐셜 우물을 잊은 것이다.'),
  ];

  static const List<ScienceDualPage> angular = [
    ScienceDualPage(title: '1. 돌며 남기는 이야기', points: '직선 p = mv처럼\n회전에는 L = Iω\n돌리기 어려운 정도 I\n각속도 ω', story: '은설이 팽이를 돌린다. 같은 각속도라도 질량이 바깥에 있으면 멈추기 어렵다. 그게 관성모멘트 I다.'),
    ScienceDualPage(title: '2. 돌리는 손', points: '토크 τ = rF⊥\nτ = Iα\n각운동량 변화\nΔL = τΔt', story: '흑설이 문을 경첩 가까이에서 밀면 잘 안 돌아간다. 같은 힘도 팔이 길수록 돌리는 이야기가 크다.'),
    ScienceDualPage(title: '3. 각운동량 보존', points: '바깥 토크가 없으면\nL이 남는다\n팔 오므리면 ω 커짐\n피겨 회전', story: '은설이 회전의자에서 팔을 오므리면 I가 줄고 ω가 는다. L=Iω 곱이 거의 같다. 운동량 보존의 회전 형제다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'L = Iω\nτ가 L을 바꿈\nI가 줄면 ω가 늘음\n직선 역학의 거울', story: '각운동은 힘역학의 회전 칸이다. 숫자 별에서는 I와 ω만 곱하자.'),
    ScienceDualPage(title: '5. 숫자: L=Iω', points: 'I = 2 kg·m²\nω = 5 rad/s\nL = 10\n단위 kg·m²/s', story: '은설 원판 I=2, ω=5. L=10. 더해서 7을 쓰면 틀린다.'),
    ScienceDualPage(title: '6. 숫자: 팔 오므리기', points: '처음 I=4, ω=3, L=12\n나중 I=2\nω = 12/2 = 6\nL은 그대로', story: 'I가 반이면 ω가 두 배. 합이 12로 남는다. 에너지를 먼저 보존시키면 이 장면과 어긋날 수 있다. 여기는 L이다.'),
  ];

  static const List<ScienceDualPage> efield = [
    ScienceDualPage(title: '1. 전하 둘레의 자리', points: '전하가 있으면\n그 둘레에 밀고 당길 자리\n그걸 전기장이라 한다\nE = F/q', story: '은설이 +전하를 공간에 둔다. 시험 전하를 가져가면 밀린다. 힘 나누기 그 전하가 그 자리의 전기장이다.'),
    ScienceDualPage(title: '2. 화살표 그림', points: '+에서 나와 −로 들어감\n빽빽할수록 E가 크다\n같은 줄에서 힘 방향\nF = qE', story: '흑설이 +를 놓으면 화살표가 바깥으로 퍼진다. −를 놓으면 화살표가 빨려 들어간다. q가 −면 힘 방향이 E와 반대다.'),
    ScienceDualPage(title: '3. 왜 장을 쓰는가', points: '멀리 있는 손처럼 보여도\n자리가 먼저 준비된다\n힘을 장 × 전하로 나눔\n전위의 이웃', story: '두 전하가 서로를 만지기 전에, 공간이 이미 밀고 당길 준비를 한다. 장이라는 말은 그 준비다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'E = F/q\nF = qE\n단위 N/C\n방향은 +시험전하 기준', story: '전기장은 ‘단위 전하가 받는 손’이다. 다음 별에서 그 손을 높이처럼 읽는다.'),
    ScienceDualPage(title: '5. 숫자: E=F/q', points: 'F = 10 N\nq = 2 C\nE = 10/2\n= 5 N/C', story: '시험전하 2 C가 10 N을 받으면 E=5. 곱해서 20을 쓰면 나누기를 잊은 것이다.'),
    ScienceDualPage(title: '6. 숫자: F=qE', points: 'E = 4 N/C\nq = 3 C\nF = 12 N\nq가 −면 반대 방향', story: '같은 장에 3 C를 넣으면 힘 12 N. −3 C면 크기는 같고 화살표만 뒤집힌다.'),
  ];

  static const List<ScienceDualPage> potential = [
    ScienceDualPage(title: '1. 전기의 높이', points: '중력에 높이가 있듯\n전기장에 전위가 있다\n높은 전위에서 낮은 쪽으로\n+전하가 흐르려 한다', story: '은설이 균일 전기장을 언덕처럼 본다. 위로 올릴수록 +를 두기 어렵다. 그 높이 차이가 전위차 V다.'),
    ScienceDualPage(title: '2. V = Ed', points: '균일 장에서\n전위차 V = Ed\nE가 세거나 d가 길면\n높이 차가 크다', story: '흑설이 平行板 사이 간격 2 m, E=10이면 V=20. 같은 E라도 더 멀리 옮기면 일이 더 든다.'),
    ScienceDualPage(title: '3. 일과 전하', points: 'W = qV\n전하를 전위 차로 옮긴 일\n운동에너지로 바뀔 수 있다\n가속 장치 장면', story: '은설이 +q를 낮은 전위로 놓아주면, 장이 일을 해 운동에너지가 는다. W=qV.'),
    ScienceDualPage(title: '4. 한눈에', points: 'V = Ed (균일)\nW = qV\n단위 V = J/C\n장은 기울기', story: '전위는 전기장의 높이다. 숫자 별에서는 곱과 단위만 깨끗이.'),
    ScienceDualPage(title: '5. 숫자: V=Ed', points: 'E = 10 N/C\nd = 2 m\nV = 20 V\n균일 장 전제', story: '10×2=20. 더해서 12를 쓰면 틀린다.'),
    ScienceDualPage(title: '6. 숫자: W=qV', points: 'q = 2 C\nV = 20 V\nW = 40 J\nK로 가면 ½mv²=40', story: '2×20=40 J. 정지에서 출발하면 운동에너지 40. m=2 kg면 v²=40, v는 40의 제곱근이니 이 장에서는 W만 묻자.'),
  ];

  static const List<ScienceDualPage> gauss = [
    ScienceDualPage(title: '1. 면으로 세는 흐름', points: '전기장 화살표가\n면을 얼마나 뚫나\n그걸 선속 Φ\nΦ = EA (수직, 균일)', story: '은설이 창문으로 바람이 들어오는 양을 센다. 전기장도 면을 뚫는 이야기로 셀 수 있다.'),
    ScienceDualPage(title: '2. 가우스 법칙', points: '닫힌 면의 총 선속\nΦ = Q_속/ε0\n속 전하만 센다\n밖 전하는 들락이 상쇄', story: '흑설이 구면으로 +Q를 감싼다. 밖으로 나가는 화살표 합은 Q/ε0. 구를 키워도 합은 같다. 퍼져서 E만 약해진다.'),
    ScienceDualPage(title: '3. 왜 면인가', points: '대칭이면 E가 일정\nΦ = E×넓이로 풀림\n점전하, 무한 평면\n장난감 대칭', story: '은설이 구 대칭을 고르면 계산이 한 줄이 된다. 가우스는 똑똑한 상자이지, 아무 모양의 마법이 아니다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'Φ = EA\nΦ = Q/ε0\n속 전하가 선속을 정함\nE는 면적에 나눠 짐', story: '선속의 합은 속 이야기다. 넓은 면으로 나누면 장이 약해 보인다.'),
    ScienceDualPage(title: '5. 숫자: Φ=EA', points: 'E = 5 N/C\nA = 4 m²\n수직이면\nΦ = 20 N·m²/C', story: '5×4=20. 기울면 cos가 붙지만, 이 장은 수직만 센다.'),
    ScienceDualPage(title: '6. 숫자: E=Φ/A', points: '장난감 ε0=1\nQ=12, Φ=12\nA=4면\nE=3', story: 'ε0=1로 두면 Φ=Q=12. 넓이 4로 나누면 E=3. 곱해서 48을 쓰면 나눗셈을 잊은 것이다.'),
  ];

  static const List<ScienceDualPage> induction = [
    ScienceDualPage(title: '1. 변하는 자속', points: '자석 선이 고리를 뚫는 양\n자속 Φ\n이 Φ가 변하면\n고리에 전기가 생긴다', story: '은설이 자석을 코일에 넣었다 뺀다. 가만히 두면 전류가 없고, 움직일 때만 검류계가 뛴다. 변화가 손이다.'),
    ScienceDualPage(title: '2. 패러데이', points: 'ε = ΔΦ/Δt\n빠르고 크게 변하면\n기전력이 크다\n감은 수 N이면 N배', story: '흑설이 같은 자석을 더 빨리 빼면 바늘이 더 크게 돈다. 시간으로 나눈 자속 변화가 유도 기전력이다.'),
    ScienceDualPage(title: '3. 렌츠', points: '유도 전류는\n변화를 막는 쪽\n넣는 자석을 밀어내고\n빼는 자석을 붙잡음', story: '은설이 N극을 넣으면 코일 입구가 N처럼 군다. 변화를 싫어하는 손이 렌츠의 법칙이다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'ε = ΔΦ/Δt\n변화해야 한다\n방향은 변화를 막음\n교류 별의 입구', story: '유도는 ‘가만히 있는 자석’이 아니라 ‘움직이는 이야기’다.'),
    ScienceDualPage(title: '5. 숫자: ε=ΔΦ/Δt', points: 'ΔΦ = 10\nΔt = 2 s\nε = 5 V\nN=1', story: '자속이 2초 동안 10 변하면 ε=5. 더해서 12를 쓰면 틀린다.'),
    ScienceDualPage(title: '6. 숫자: 감은 수', points: '같은 ΔΦ/Δt = 5\nN = 4\nε = 20 V\n감으면 배가 됨', story: '4번 감으면 4×5=20. 감은 수를 잊으면 5만 남는다.'),
  ];

  static const List<ScienceDualPage> ac = [
    ScienceDualPage(title: '1. 왕복하는 밀기', points: '직류는 한 방향\n교류는 밀고 당김이 박자\n콘센트 전압이 흔들림\n주기 T, 진동수 f', story: '은설이 건전지는 한쪽으로만 민다. 집 콘센트는 밀고 당기기를 반복한다. 그게 교류다.'),
    ScienceDualPage(title: '2. 실효값', points: '최고값 V0\n실효값 V = V0 ÷ (2의 제곱근)\n같은 일로 비교하는 높이\nI = V/R', story: '흑설이 최고 20 V인 교류를 직류처럼 비교하면 실효값이 쓰인다. 저항에서는 I=V/R로 센다.'),
    ScienceDualPage(title: '3. 왜 교류인가', points: '변압이 쉽다\n멀리 보내기 좋다\n유도의 이웃\n박자가 핵심', story: '코일과 변하는 자속이 변압기를 만든다. 직류는 그 장면이 약하다. 유도 별과 이어진다.'),
    ScienceDualPage(title: '4. 한눈에', points: '왕복 전압\nI = V/R\n실효값으로 비교\nf = 1/T', story: '교류는 박자 있는 전압이다. 숫자 장에서는 옴의 법칙을 깨끗이.'),
    ScienceDualPage(title: '5. 숫자: I=V/R', points: 'V = 10 V\nR = 2 Ω\nI = 5 A\n실효값으로 셈', story: '10/2=5. 곱해서 20을 쓰면 틀린다.'),
    ScienceDualPage(title: '6. 숫자: 주기', points: 'f = 50 Hz\nT = 1/50 s\n한 왕복이 0.02 s\nω = 2πf', story: '50번 왕복이면 T=1/50. ω=100π. f와 T를 같은 수라 두면 역수를 잊은 것이다.'),
  ];

  static const List<ScienceDualPage> internal = [
    ScienceDualPage(title: '1. 분자 속의 일', points: '온도가 높으면\n분자 흔들림이 크다\n그 칸에 모인 일\n내부에너지 U', story: '은설이 컵의 물을 데운다. 겉모습은 가만히여도, 안쪽 알갱이 이야기가 두꺼워진다. 그게 내부에너지다.'),
    ScienceDualPage(title: '2. 열량', points: 'Q = mcΔT\n같은 물질, 같은 ΔT\nm이 크면 Q가 크다\nc는 물질의 성미', story: '흑설이 같은 온도만큼 올리려면, 물이 많은 냄비가 더 많은 열을 먹는다. c는 얼마나 먹기 싫어하는가다.'),
    ScienceDualPage(title: '3. 온도와 U', points: '이상기체 장난감에서\nU는 T만 따라감\n단원자 U = (3/2)nRT\n일은 다음 별', story: '부피를 바꿔도 온도가 같으면 U 칸이 같다. 들어온 열과 한 일을 가르는 건 제1법칙 별이다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'U는 숨은 일\nQ = mcΔT\n온도가 오르면 U가 늘기 쉽다\n열 이동 별의 연장', story: '내부에너지는 온도 이야기의 깊은 칸이다. 숫자는 m, c, ΔT만.'),
    ScienceDualPage(title: '5. 숫자: Q=mcΔT', points: 'm = 2 kg\nc = 1\nΔT = 10\nQ = 20', story: '2×1×10=20. 더해서 13을 쓰면 틀린다. c=1은 장난감 비열이다.'),
    ScienceDualPage(title: '6. 숫자: 두 배 질량', points: '같은 c, 같은 ΔT\nm이 4면 Q=40\n열을 두 배로\n온도는 그대로 10', story: '질량만 두 배면 같은 온도를 올리기 위해 열이 두 배다. ΔT를 20으로 올리면 또 다른 장면이다.'),
  ];

  static const List<ScienceDualPage> firstLaw = [
    ScienceDualPage(title: '1. 세 칸의 회계', points: '들어온 열 Q\n계가 한 일 W\n남은 칸 ΔU\nΔU = Q − W', story: '은설이 피스톤 속 공기에 열을 넣는다. 일부는 밀어 일을 하고, 일부는 내부에너지로 남는다. 세 숫자가 한 식이다.'),
    ScienceDualPage(title: '2. 부호 장면', points: 'Q>0 들어온 열\nW>0 계가 밖으로 한 일\n팽창하면 W>0\n압축하면 W<0', story: '흑설이 피스톤을 누르면 일이 계로 들어와 W가 음. ΔU = Q − (음수)라 U가 늘기 쉽다.'),
    ScienceDualPage(title: '3. 특별한 길', points: '단열 Q=0 → ΔU=−W\n등온 ΔU=0 → Q=W\n정적 W=0 → ΔU=Q\n길을 먼저 말한다', story: '은설이 단열 팽창을 고르면 열이 안 들어오니, 한 일만큼 U가 줄어 온도가 떨어진다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'ΔU = Q − W\n회계가 먼저\n경로마다 다른 Q, W\nU는 상태량', story: '제1법칙은 에너지 보존의 열 버전이다. 숫자를 넣기 전에 누가 일을 했는지 말해.'),
    ScienceDualPage(title: '5. 숫자: ΔU=Q−W', points: 'Q = 30\nW = 10\nΔU = 20\n들어온 열의 일부가 일', story: '30−10=20. 더해서 40을 쓰면 부호를 잊은 것이다.'),
    ScienceDualPage(title: '6. 숫자: 단열', points: 'Q = 0\nW = 8\nΔU = −8\n한 일만큼 식음', story: '단열에서 8만큼 팽창 일을 하면 U가 8 준다. Q를 8로 두면 단열 전제를 깬다.'),
  ];

  static const List<ScienceDualPage> heatEngine = [
    ScienceDualPage(title: '1. 뜨거운 칸에서 일을 빼냄', points: '열기관\n고온에서 Qh를 받고\n일부 W를 일로\n나머지는 Qc로 버림', story: '은설이 보일러에서 받은 열로 피스톤을 민다. 전부 일이 되지 않고, 식히는 칸으로 열이 나간다.'),
    ScienceDualPage(title: '2. 효율', points: 'e = W/Qh\nW = Qh − Qc\n1보다 작다\n제2법칙의 이웃', story: '흑설이 받은 100 중 20만 일이면 e=0.20. 나머지를 안 버리면 순환이 닫히지 않는다.'),
    ScienceDualPage(title: '3. 왜 100%가 아닌가', points: '되돌아가려면\n식히는 칸이 필요하다\n온도 차가 엔진이다\n카르노는 이상 상한', story: '은설이 같은 온도만 있으면 순환이 일을 남기지 못한다. 뜨거운 곳과 차가운 곳이 같이 있어야 한다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'e = W/Qh\nW = Qh − Qc\n버리는 열이 있다\n퍼센트는 ×100', story: '열기관은 ‘받은 열 분의 일’이다. 숫자 장에서 분수만 깨끗이.'),
    ScienceDualPage(title: '5. 숫자: e=W/Qh', points: 'W = 20\nQh = 100\ne = 0.20\n= 20%', story: '20/100=0.20. 20/80으로 Qc를 나누면 효율 정의가 아니다.'),
    ScienceDualPage(title: '6. 숫자: Qc', points: 'Qh = 50\nQc = 30\nW = 20\ne = 20/50 = 0.40', story: '50−30=20이 일. 효율은 20/50. 20/30으로 버림을 나누면 틀린다.'),
  ];

  static const List<ScienceDualPage> interference = [
    ScienceDualPage(title: '1. 두 물결이 만남', points: '같은 자리에서\n마루와 마루가 겹치면 커짐\n마루와 골이 겹치면 꺼짐\n간섭', story: '은설이 두 손으로 수면에 같은 박자의 원을 만든다. 어떤 줄은 높이 출렁이고, 어떤 줄은 잔잔하다.'),
    ScienceDualPage(title: '2. 경로차', points: '경로차 = mλ 보강\n경로차 = (m+½)λ 상쇄\n파장이 자를 정함\n이중슬릿 장면', story: '흑설이 두 틈에서 나온 빛이 스크린에 무늬를 만든다. 한 틈만 열면 그 줄무늬가 사라진다. 만남의 이야기다.'),
    ScienceDualPage(title: '3. 왜 기본서인가', points: '빛도 물결처럼 겹친다\n입자만으로는 무늬가 안 나온다\n파동 다리의 심화\n회절의 이웃', story: '은설이 직진만 알던 빛을, 이제 겹치는 물결로 본다. 중등 파동 별에서 이어진 물리1 장면이다.'),
    ScienceDualPage(title: '4. 한눈에', points: '보강 mλ\n상쇄 (m+½)λ\n같은 진동수끼리\n스크린 밝기 무늬', story: '간섭은 더하기와 빼기의 물결이다. 숫자는 경로차와 λ만.'),
    ScienceDualPage(title: '5. 숫자: 보강', points: 'λ = 4\n경로차 = 8\n8 = 2×4\n보강 (m=2)', story: '8이 4의 정수 배이므로 마루와 마루. 6이면 1.5λ라 상쇄다.'),
    ScienceDualPage(title: '6. 숫자: 상쇄', points: 'λ = 6\n경로차 = 3\n3 = ½λ\n상쇄 (m=0)', story: '반 파장 어긋나면 꺼진다. 6을 보강으로 보면 정수 배를 잊은 것이다.'),
  ];

  static const List<ScienceDualPage> diffraction = [
    ScienceDualPage(title: '1. 틈을 지나 그늘로', points: '곧은 빛도\n좁은 틈을 지나면 굽는다\n그림자가 흐려짐\n회절', story: '은설이 문을 조금 열고 복도에서 말을 한다. 소리는 모퉁이를 돈다. 빛도 틈이 파장에 가까우면 그렇게 굽는다.'),
    ScienceDualPage(title: '2. 단일슬릿', points: '첫 최소 a sinθ = λ\n틈 a가 좁을수록\n퍼짐이 크다\nλ가 길수록 더 퍼짐', story: '흑설이 틈을 좁히면 스크린 중앙 밝은 띠가 넓어진다. 빨간 빛(긴 λ)이 파란 빛보다 더 바깥으로 번진다.'),
    ScienceDualPage(title: '3. 간섭과 가름', points: '간섭은 두 근원의 만남\n회절은 한 틈의 굽음\n같이 나타나기도 한다\n파동의 두 얼굴', story: '은설이 이중슬릿을 보면 각 틈의 회절 언덕 위에 간섭 줄이 올라탄다. 이름을 섞지 말자.'),
    ScienceDualPage(title: '4. 한눈에', points: '좁을수록 퍼짐\na sinθ = λ (첫 최소)\nλ/a가 클수록 θ가 크다\n직진 별의 심화', story: '회절은 ‘그늘로 새는 물결’이다. 숫자는 a와 λ만.'),
    ScienceDualPage(title: '5. 숫자: a sinθ=λ', points: 'a = 4\nλ = 2\nsinθ = 2/4 = ½\n첫 최소', story: '2/4=1/2. a=λ면 sinθ=1로 크게 퍼진다. 곱해서 8을 쓰면 나눗셈을 잊은 것이다.'),
    ScienceDualPage(title: '6. 숫자: 틈을 반으로', points: '같은 λ=2\na가 4→2\nsinθ ½→1\n더 넓게 퍼짐', story: '틈을 반으로 줄이면 첫 최소가 더 바깥이다. a를 키우면 직진에 가까워진다.'),
  ];

  static const List<ScienceDualPage> photoelectric = [
    ScienceDualPage(title: '1. 빛이 전자를 밀어냄', points: '금속에 빛을 주면\n전자가 튀어나올 수 있다\n광전효과\n파동의 세기만으로는 안 된다', story: '은설이 빨간 빛을 세게 비춰도 전자가 안 나오고, 파란 빛을 약하게 비추면 나온다. 색깔(진동수)이 문턱이다.'),
    ScienceDualPage(title: '2. 광자', points: '빛 알갱이 에너지 hf\n일함수 W는 탈출 비용\nK = hf − W\n남은 것이 운동에너지', story: '흑설이 hf를 입장권으로 본다. W보다 작으면 문이 안 열린다. 남으면 그 숫자가 K다.'),
    ScienceDualPage(title: '3. 세기는 개수', points: '밝은 빛은 광자가 많다\n문턱을 넘은 뒤\n전자 수가 늘어남\nK의 최댓값은 f가 정함', story: '은설이 같은 파란 빛을 더 밝게 하면 튀어나오는 전자가 많아진다. 한 알의 K는 그대로다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'K = hf − W\n문턱 f0 = W/h\n세기는 개수\n현대물리의 입구', story: '광전효과는 빛이 알갱이임을 보여 주는 별이다. 숫자는 빼기만 깨끗이.'),
    ScienceDualPage(title: '5. 숫자: K=hf−W', points: 'hf = 8\nW = 3\nK = 5\n문턱을 넘음', story: '8−3=5. 더해서 11을 쓰면 틀린다. hf=2면 K가 음이라 전자가 안 나온다.'),
    ScienceDualPage(title: '6. 숫자: 문턱', points: 'W = 6\nhf = 6이면 K=0\n겨우 탈출\nhf=9면 K=3', story: '딱 일함수와 같으면 문 앞에 선다. 3을 더 주면 K=3. W를 무시하고 9를 K로 쓰면 틀린다.'),
  ];

  static const List<ScienceDualPage> deBroglie = [
    ScienceDualPage(title: '1. 움직이는 것도 물결', points: '전자도 파장처럼\nλ = h/p\n운동량이 크면 파장 짧음\n물질파', story: '은설이 전자를 결정에 통과시키면 간섭 무늬가 생긴다. 공처럼만 보면 그 무늬가 설명이 안 된다.'),
    ScienceDualPage(title: '2. p와 λ', points: 'p = mv\nλ = h/p = h/(mv)\n무겁거나 빠르면 λ↓\n일상 물체는 너무 짧다', story: '흑설이 야구공의 λ를 셈하면 상상도 못 하게 짧다. 전자처럼 가벼운 알갱이에서 물결이 눈에 띈다.'),
    ScienceDualPage(title: '3. 왜 현대물리인가', points: '빛은 알갱이이기도\n입자는 물결이기도\n두 얼굴이 만남\n광전효과의 형제', story: '은설이 광전에서 빛의 알갱이를 보고, 여기서 전자의 물결을 본다. 같은 다리의 양쪽이다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'λ = h/p\np가 크면 λ 작다\n간섭으로 확인\nh는 작은 상수', story: '드브로이는 ‘운동량의 역수가 파장’이다. 숫자는 나누기만.'),
    ScienceDualPage(title: '5. 숫자: λ=h/p', points: '장난감 h = 12\np = 4\nλ = 3\n단위는 장난감', story: '12/4=3. 곱해서 48을 쓰면 틀린다.'),
    ScienceDualPage(title: '6. 숫자: p가 두 배', points: '같은 h=12\np=8이면 λ=1.5\n운동량 2배, 파장 ½\n반비례', story: 'p를 두 배로 올리면 물결이 촘촘해진다. 더해서 20을 p로 쓰면 곱이 아니다. p=mv로 올린다.'),
  ];

  static const List<ScienceDualPage> nucleus = [
    ScienceDualPage(title: '1. 원자의 알맹이', points: '원자 한가운데 핵\n양성자 Z개\n중성자 N개\n질량수 A = Z+N', story: '은설이 원자를 운동장으로 보면, 핵은 가운데 작은 공이다. 양성자가 원소 이름을 정하고, 중성자가 질량을 보탠다.'),
    ScienceDualPage(title: '2. 동위원소', points: 'Z는 같고 N이 다름\n화학은 비슷\n질량과 안정이 다름\n핵의 이웃들', story: '흑설이 탄소-12와 탄소-14를 본다. 양성자 6은 같고 중성자만 다르다. 시계처럼 쓰이는 쪽이 있다.'),
    ScienceDualPage(title: '3. 붕괴', points: '불안정한 핵이 바뀜\nα는 헬륨 핵\nβ는 전자를 뱉음\nγ는 고에너지 빛', story: '은설이 알파를 보면 A가 4, Z가 2 줄어든다. 베타는 Z가 1 늘고 A는 그대로다. 감마는 알맹이 수가 아니라 에너지다.'),
    ScienceDualPage(title: '4. 한눈에', points: 'A = Z + N\nZ가 원소\n붕괴는 종류마다 규칙\n현대물리의 핵 별', story: '핵은 개수를 세는 별이다. 숫자 장에서 더하기만 깨끗이.'),
    ScienceDualPage(title: '5. 숫자: A=Z+N', points: 'Z = 8\nN = 8\nA = 16\n산소-16', story: '8+8=16. 곱해서 64를 쓰면 틀린다.'),
    ScienceDualPage(title: '6. 숫자: 알파 붕괴', points: '부모 A=238, Z=92\nα는 A−4, Z−2\n자식 A=234\nZ=90', story: '238−4=234, 92−2=90. A만 2 줄이면 알파가 아니다.'),
  ];
}