/// 초6 과학 단원별 미니게임 데이터.
///
/// 여섯 게임 모두 초1·초2와 같은 시간 도전(좌우 2단 45:55 · 제한시간 · 연속 라운드 · S/A/B 등급) 틀에서 돈다.
/// 이모지가 없는 사물(볼록 렌즈·프리즘·전자석·집기병 등)은 `@소품` 코드로 적고
/// 무대와 보기 단추에서 직접 그린다(elem_sci_boards_g6.dart).
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

// ------------------------------------------------------------------
// 1단원: 달 모양 순서 퀴즈 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const g6MoonGame = ElemScienceMiniGame(
  id: 'g6-game-moon',
  kind: ElemSciGameKind.moonCycle,
  title: '달 모양 순서 퀴즈',
  intro: '초승달 → 상현달 → 보름달 → 하현달 → 그믐달, 그리고 다시 초승달! 30초 안에 다섯 번, 이웃한 달 모양을 찾아요.',
  roundsPerPlay: 5,
  balanceAnswers: true,
  rounds: [
    ElemSciGameRound(id: 'g6o-1', emoji: '🌒', label: '초승달 다음', prompt: '초승달이 보이고 며칠 지나 그다음에 보이는 달 모양은?', answer: 0, why: '초승달이 차올라 오른쪽 반이 밝은 상현달이 돼요.', options: [
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌘', '그믐달'),
      ElemSciGameOption('🌗', '하현달'),
    ]),
    ElemSciGameRound(id: 'g6o-2', emoji: '🌓', label: '상현달 다음', prompt: '상현달이 보이고 며칠 지나 그다음에 보이는 달 모양은?', answer: 0, why: '상현달이 더 차올라 둥근 보름달이 돼요.', options: [
      ElemSciGameOption('🌕', '보름달'),
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌘', '그믐달'),
    ]),
    ElemSciGameRound(id: 'g6o-3', emoji: '🌕', label: '보름달 다음', prompt: '보름달이 보이고 며칠 지나 그다음에 보이는 달 모양은?', answer: 0, why: '보름달이 줄어 왼쪽 반이 밝은 하현달이 돼요.', options: [
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌒', '초승달'),
    ]),
    ElemSciGameRound(id: 'g6o-4', emoji: '🌗', label: '하현달 다음', prompt: '하현달이 보이고 며칠 지나 그다음에 보이는 달 모양은?', answer: 0, why: '하현달이 더 줄어 가는 그믐달이 돼요.', options: [
      ElemSciGameOption('🌘', '그믐달'),
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌕', '보름달'),
    ]),
    ElemSciGameRound(id: 'g6o-5', emoji: '🌘', label: '그믐달 다음', prompt: '그믐달이 보이고 며칠 지나 그다음에 보이는 달 모양은?', answer: 0, why: '그믐달 뒤 며칠 안 보이다 다시 초승달이 떠요.', options: [
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌕', '보름달'),
    ]),
    ElemSciGameRound(id: 'g6o-6', emoji: '🌓', label: '상현달 이전', prompt: '상현달이 보이기 며칠 전, 바로 앞서 보이던 달 모양은?', answer: 0, why: '상현달 바로 앞에는 초승달이 보였어요.', options: [
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌕', '보름달'),
    ]),
    ElemSciGameRound(id: 'g6o-7', emoji: '🌕', label: '보름달 이전', prompt: '보름달이 보이기 며칠 전, 바로 앞서 보이던 달 모양은?', answer: 0, why: '보름달 바로 앞에는 상현달이 보였어요.', options: [
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌘', '그믐달'),
    ]),
    ElemSciGameRound(id: 'g6o-8', emoji: '🌗', label: '하현달 이전', prompt: '하현달이 보이기 며칠 전, 바로 앞서 보이던 달 모양은?', answer: 0, why: '하현달 바로 앞에는 보름달이 보였어요.', options: [
      ElemSciGameOption('🌕', '보름달'),
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌒', '초승달'),
    ]),
    ElemSciGameRound(id: 'g6o-9', emoji: '🌘', label: '그믐달 이전', prompt: '그믐달이 보이기 며칠 전, 바로 앞서 보이던 달 모양은?', answer: 0, why: '그믐달 바로 앞에는 하현달이 보였어요.', options: [
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌕', '보름달'),
    ]),
    ElemSciGameRound(id: 'g6o-10', emoji: '🌒', label: '초승달 이전', prompt: '초승달이 보이기 며칠 전, 바로 앞서 보이던 달 모양은?', answer: 0, why: '초승달 바로 앞에는 지난달의 그믐달이 보였어요.', options: [
      ElemSciGameOption('🌘', '그믐달'),
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌕', '보름달'),
    ]),
  ],
);

// ------------------------------------------------------------------
// 2단원: 산소·이산화 탄소 분류 실험실 (6판 · 35초 · 산소/이산화 탄소)
// ------------------------------------------------------------------

const g6GasGame = ElemScienceMiniGame(
  id: 'g6-game-gas',
  kind: ElemSciGameKind.gasType,
  title: '산소·이산화 탄소 분류 실험실',
  intro: '타는 것을 돕는 기체일까요, 불을 끄고 석회수를 흐리는 기체일까요? 35초 안에 여섯 번 골라요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🟦', '산소'),
    ElemSciGameOption('🟩', '이산화 탄소'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g6x-1', emoji: '🥢', label: '불씨만 남은 향', prompt: '불씨만 남은 향을 넣었더니 다시 환하게 타올랐어요. 병 속 기체는?', answer: 0, why: '타는 것을 돕는 산소예요.'),
    ElemSciGameRound(id: 'g6x-2', emoji: '🤿', label: '잠수부 공기통', prompt: '잠수부가 물속에서 숨 쉬려고 챙기는 기체는?', answer: 0, why: '숨 쉬는 데 꼭 필요한 산소예요.'),
    ElemSciGameRound(id: 'g6x-3', emoji: '🚑', label: '응급 호흡기', prompt: '숨쉬기 힘든 환자에게 마스크로 넣어 주는 기체는?', answer: 0, why: '응급 치료에 산소를 써요.'),
    ElemSciGameRound(id: 'g6x-4', emoji: '@flask', label: '과산화 수소수 실험', prompt: '묽은 과산화 수소수에 이산화 망가니즈를 넣으면 나오는 기체는?', answer: 0, why: '이 방법으로 산소를 만들어요.'),
    ElemSciGameRound(id: 'g6x-5', emoji: '🌿', label: '햇빛 받은 물풀', prompt: '햇빛 받은 물풀 잎에서 뽀글뽀글 나오는 기체는?', answer: 0, why: '광합성으로 산소가 나와요.'),
    ElemSciGameRound(id: 'g6x-6', emoji: '🔩', label: '녹슨 쇠못', prompt: '비 맞은 쇠못이 녹스는 데 관여하는 기체는?', answer: 0, why: '산소가 철을 녹슬게 해요.'),
    ElemSciGameRound(id: 'g6x-7', emoji: '@limewater', label: '뿌예진 석회수', prompt: '석회수에 넣었더니 석회수가 뿌옇게 흐려졌어요. 어떤 기체일까요?', answer: 1, why: '석회수를 흐리는 것은 이산화 탄소예요.'),
    ElemSciGameRound(id: 'g6x-8', emoji: '🥤', label: '탄산음료 기포', prompt: '탄산음료 뚜껑을 열면 솟아오르는 기포 속 기체는?', answer: 1, why: '음료에 녹아 있던 이산화 탄소예요.'),
    ElemSciGameRound(id: 'g6x-9', emoji: '🍦', label: '하얀 드라이아이스', prompt: '아이스크림 상자 속 드라이아이스가 고체로 굳힌 기체는?', answer: 1, why: '드라이아이스는 고체 이산화 탄소예요.'),
    ElemSciGameRound(id: 'g6x-10', emoji: '🧯', label: '기체 소화기', prompt: '불을 덮어 끄려고 소화기에 담는 기체는?', answer: 1, why: '이산화 탄소는 타는 것을 막아요.'),
    ElemSciGameRound(id: 'g6x-11', emoji: '@beaker', label: '식초와 베이킹 소다', prompt: '진한 식초에 탄산수소 나트륨을 넣으면 나오는 기체는?', answer: 1, why: '이 방법으로 이산화 탄소를 만들어요.'),
    ElemSciGameRound(id: 'g6x-12', emoji: '🍞', label: '부푸는 빵 반죽', prompt: '빵 반죽 속에서 생겨 반죽을 부풀리는 기체는?', answer: 1, why: '효모가 만든 이산화 탄소가 반죽을 부풀려요.'),
  ],
);

// ------------------------------------------------------------------
// 3단원: 식물 기관 탐정 (6판 · 35초 · 뿌리/줄기/잎)
// ------------------------------------------------------------------

const g6PlantGame = ElemScienceMiniGame(
  id: 'g6-game-plant',
  kind: ElemSciGameKind.plantOrgan,
  title: '식물 기관 탐정',
  intro: '이 일은 뿌리·줄기·잎 가운데 누가 할까요? 35초 안에 여섯 번, 알맞은 칸으로 보내요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🥕', '뿌리'),
    ElemSciGameOption('🎋', '줄기'),
    ElemSciGameOption('🍃', '잎'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g6t-1', emoji: '🚿', label: '흙 속 물 빨아들이기', prompt: '화분 흙 속의 물을 빨아들이는 곳은 어디일까요?', answer: 0, why: '뿌리털이 많은 뿌리가 물을 흡수해요.'),
    ElemSciGameRound(id: 'g6t-2', emoji: '🍠', label: '고구마 양분 창고', prompt: '고구마는 식물의 어느 부분에 양분을 저장한 걸까요?', answer: 0, why: '고구마는 양분을 저장한 뿌리예요.'),
    ElemSciGameRound(id: 'g6t-3', emoji: '🌪️', label: '태풍에도 버티는 나무', prompt: '센 바람에도 나무가 쓰러지지 않게 땅을 붙잡는 곳은?', answer: 0, why: '뿌리가 식물을 땅에 지탱해요.'),
    ElemSciGameRound(id: 'g6t-4', emoji: '🥗', label: '무의 굵고 흰 부분', prompt: '무를 뽑았을 때 굵고 흰 부분은 어디일까요?', answer: 0, why: '무는 굵은 뿌리에 양분을 저장해요.'),
    ElemSciGameRound(id: 'g6t-5', emoji: '🥬', label: '붉게 물든 셀러리 관', prompt: '붉은 색소 물에 꽂아 둔 셀러리에서 관이 붉게 물든 곳은?', answer: 1, why: '물이 줄기 속 통로로 올라가요.'),
    ElemSciGameRound(id: 'g6t-6', emoji: '🥔', label: '감자 양분 창고', prompt: '감자는 식물의 어느 부분에 양분을 저장한 걸까요?', answer: 1, why: '감자는 양분을 저장한 땅속줄기예요.'),
    ElemSciGameRound(id: 'g6t-7', emoji: '🌺', label: '울타리 감는 나팔꽃', prompt: '나팔꽃이 울타리를 감고 올라가는 부분은?', answer: 1, why: '나팔꽃은 감는줄기를 가졌어요.'),
    ElemSciGameRound(id: 'g6t-8', emoji: '🌴', label: '곧게 선 나무 기둥', prompt: '나무를 곧게 받치고 물과 양분이 오가는 통로는?', answer: 1, why: '줄기가 식물을 받치고 통로 구실을 해요.'),
    ElemSciGameRound(id: 'g6t-9', emoji: '☀️', label: '햇빛으로 녹말 만들기', prompt: '햇빛을 받아 녹말을 만드는 곳은 어디일까요?', answer: 2, why: '잎에서 광합성이 일어나요.'),
    ElemSciGameRound(id: 'g6t-10', emoji: '🛍️', label: '비닐봉지 속 물방울', prompt: '비닐봉지를 씌우니 물방울이 맺혔어요. 물이 빠져나온 곳은?', answer: 2, why: '잎의 기공에서 증산 작용이 일어나요.'),
    ElemSciGameRound(id: 'g6t-11', emoji: '🔬', label: '현미경 속 작은 구멍', prompt: '현미경으로 보니 공기가 드나드는 작은 구멍이 많은 곳은?', answer: 2, why: '잎 뒷면에 기공이 많아요.'),
    ElemSciGameRound(id: 'g6t-12', emoji: '🍁', label: '가을에 물드는 곳', prompt: '가을이 되면 붉고 노랗게 물드는 곳은 어디일까요?', answer: 2, why: '가을에 잎의 색이 바뀌어요.'),
  ],
);

// ------------------------------------------------------------------
// 4단원: 빛의 길 탐정 (6판 · 35초 · 반사/굴절/분산)
// ------------------------------------------------------------------

const g6LightGame = ElemScienceMiniGame(
  id: 'g6-game-light',
  kind: ElemSciGameKind.lightPath,
  title: '빛의 길 탐정',
  intro: '빛이 튕겨 나왔을까요, 꺾였을까요, 여러 색으로 나뉘었을까요? 35초 안에 여섯 번 골라요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🪞', '반사'),
    ElemSciGameOption('🥢', '굴절'),
    ElemSciGameOption('🌈', '분산'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g6r-1', emoji: '👧', label: '거울 속 내 얼굴', prompt: '거울 앞에 서면 내 얼굴이 보여요. 빛이 어떻게 된 걸까요?', answer: 0, why: '빛이 거울에 부딪혀 튕겨 나오는 반사예요.'),
    ElemSciGameRound(id: 'g6r-2', emoji: '🏔️', label: '호수에 비친 산', prompt: '잔잔한 호수 물에 산이 거꾸로 비쳐 보여요. 빛이 어떻게 된 걸까요?', answer: 0, why: '물 표면에서 빛이 반사돼요.'),
    ElemSciGameRound(id: 'g6r-3', emoji: '🚗', label: '자동차 뒷거울', prompt: '운전하며 뒤차를 보는 자동차 거울은 빛의 무엇을 이용할까요?', answer: 0, why: '거울에서 빛이 반사돼요.'),
    ElemSciGameRound(id: 'g6r-4', emoji: '🚢', label: '잠수함 잠망경', prompt: '잠수함이 물속에서 물 위를 살피는 잠망경은 빛의 무엇을 이용할까요?', answer: 0, why: '거울 두 개로 빛을 반사시켜요.'),
    ElemSciGameRound(id: 'g6r-5', emoji: '🏞️', label: '얕아 보이는 계곡', prompt: '계곡물 바닥이 실제보다 얕아 보여요. 빛이 어떻게 된 걸까요?', answer: 1, why: '물에서 나온 빛이 꺾이는 굴절이에요.'),
    ElemSciGameRound(id: 'g6r-6', emoji: '🏊', label: '짧아 보이는 다리', prompt: '수영장 물속 다리가 짧아 보여요. 빛이 어떻게 된 걸까요?', answer: 1, why: '물과 공기의 경계에서 빛이 굴절해요.'),
    ElemSciGameRound(id: 'g6r-7', emoji: '@convexlens', label: '빛을 모으는 돋보기', prompt: '돋보기로 햇빛을 한곳에 모았어요. 빛이 어떻게 된 걸까요?', answer: 1, why: '볼록 렌즈가 빛을 굴절시켜 모아요.'),
    ElemSciGameRound(id: 'g6r-8', emoji: '🐠', label: '커 보이는 어항 물고기', prompt: '둥근 어항 속 물고기가 크게 보여요. 빛이 어떻게 된 걸까요?', answer: 1, why: '볼록한 물이 빛을 굴절시켜요.'),
    ElemSciGameRound(id: 'g6r-9', emoji: '@prism', label: '프리즘 실험', prompt: '프리즘을 지난 햇빛이 여러 색 띠로 보여요. 빛이 어떻게 된 걸까요?', answer: 2, why: '햇빛이 여러 색으로 나뉘는 분산이에요.'),
    ElemSciGameRound(id: 'g6r-10', emoji: '🌦️', label: '비 갠 뒤 하늘', prompt: '비가 그치고 해를 등지니 일곱 빛깔 띠가 보여요. 빛이 어떻게 된 걸까요?', answer: 2, why: '물방울이 햇빛을 여러 색으로 나눠요.'),
    ElemSciGameRound(id: 'g6r-11', emoji: '💦', label: '분무기 물안개', prompt: '해를 등지고 분무기를 뿌리니 색 띠가 생겼어요. 빛이 어떻게 된 걸까요?', answer: 2, why: '작은 물방울이 빛을 분산시켜요.'),
    ElemSciGameRound(id: 'g6r-12', emoji: '💎', label: '창가 유리 장식', prompt: '창가 유리 장식을 지난 햇빛이 벽에 여러 색으로 비쳐요. 빛이 어떻게 된 걸까요?', answer: 2, why: '유리 모서리가 프리즘처럼 빛을 나눠요.'),
  ],
);

// ------------------------------------------------------------------
// 5단원: 직렬·병렬 회로 판정소 (6판 · 35초 · 직렬/병렬)
// ------------------------------------------------------------------

const g6CircuitGame = ElemScienceMiniGame(
  id: 'g6-game-circuit',
  kind: ElemSciGameKind.circuitType,
  title: '직렬·병렬 회로 판정소',
  intro: '한 줄로 이었을까요, 여러 갈래로 이었을까요? 35초 안에 여섯 번 판정해요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🟨', '직렬'),
    ElemSciGameOption('🟪', '병렬'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g6k-1', emoji: '🎄', label: '하나 빠지면 다 꺼지는 장식', prompt: '꼬마전구 하나가 빠지자 줄 전체가 꺼졌어요. 어떤 연결일까요?', answer: 0, why: '한 줄로 이은 직렬연결이라 회로가 끊겨요.'),
    ElemSciGameRound(id: 'g6k-2', emoji: '@battery', label: '한 줄로 이은 전지', prompt: '전지 두 개를 한 줄로 이었더니 전구가 더 밝아졌어요. 어떤 연결일까요?', answer: 0, why: '전지를 직렬로 이으면 전구가 밝아져요.'),
    ElemSciGameRound(id: 'g6k-3', emoji: '🔦', label: '손전등 속 전지', prompt: '손전등 속에 전지 두 개가 앞뒤로 이어져 들어 있어요. 어떤 연결일까요?', answer: 0, why: '앞뒤로 한 줄로 이은 직렬연결이에요.'),
    ElemSciGameRound(id: 'g6k-4', emoji: '💡', label: '한 줄 전구 두 개', prompt: '전구 두 개를 한 줄로 이었더니 전구 하나일 때보다 어두워요. 어떤 연결일까요?', answer: 0, why: '전구를 직렬로 이으면 어두워져요.'),
    ElemSciGameRound(id: 'g6k-5', emoji: '🚙', label: '더 빨리 도는 모터', prompt: '전지 두 개를 한 줄로 이으니 장난감 자동차 모터가 더 빨리 돌아요. 어떤 연결일까요?', answer: 0, why: '전지를 직렬로 이으면 더 세게 돌아요.'),
    ElemSciGameRound(id: 'g6k-6', emoji: '🕹️', label: '리모컨 속 전지', prompt: '리모컨 속 전지 두 개가 끝과 끝이 맞닿게 이어져 있어요. 어떤 연결일까요?', answer: 0, why: '끝과 끝을 한 줄로 이은 직렬연결이에요.'),
    ElemSciGameRound(id: 'g6k-7', emoji: '🏠', label: '집 안 전등', prompt: '거실 전등을 꺼도 방 전등은 그대로 켜져 있어요. 어떤 연결일까요?', answer: 1, why: '갈래마다 따로 흐르는 병렬연결이에요.'),
    ElemSciGameRound(id: 'g6k-8', emoji: '🔌', label: '멀티탭 전기 기구', prompt: '멀티탭에 꽂은 기구를 하나씩 따로 켜고 끌 수 있어요. 어떤 연결일까요?', answer: 1, why: '멀티탭은 병렬연결이에요.'),
    ElemSciGameRound(id: 'g6k-9', emoji: '🚦', label: '신호등 불빛', prompt: '신호등 전구 하나가 고장 나도 다른 불은 켜져요. 어떤 연결일까요?', answer: 1, why: '병렬연결이라 다른 길로 전기가 흘러요.'),
    ElemSciGameRound(id: 'g6k-10', emoji: '⏳', label: '오래가는 전지', prompt: '전지 두 개를 나란히 이었더니 밝기는 비슷하고 더 오래 켜졌어요. 어떤 연결일까요?', answer: 1, why: '전지를 병렬로 이으면 오래가요.'),
    ElemSciGameRound(id: 'g6k-11', emoji: '🚗', label: '자동차 전조등', prompt: '자동차 전조등 한쪽이 나가도 다른 쪽은 켜져 있어요. 어떤 연결일까요?', answer: 1, why: '양쪽 전조등은 병렬연결이에요.'),
    ElemSciGameRound(id: 'g6k-12', emoji: '🏫', label: '교실 형광등', prompt: '교실 앞줄 형광등만 따로 끌 수 있어요. 어떤 연결일까요?', answer: 1, why: '줄마다 따로 흐르는 병렬연결이에요.'),
  ],
);

// ------------------------------------------------------------------
// 6단원: 불 끄기 작전 (6판 · 35초 · 탈 물질 없애기/산소 막기/온도 낮추기)
// ------------------------------------------------------------------

const g6FireGame = ElemScienceMiniGame(
  id: 'g6-game-fire',
  kind: ElemSciGameKind.fireOut,
  title: '불 끄기 작전',
  intro: '탈 물질을 없앨까요, 산소를 막을까요, 온도를 낮출까요? 35초 안에 여섯 번, 알맞은 작전을 골라요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🪵', '탈 물질 없애기'),
    ElemSciGameOption('🧱', '산소 막기'),
    ElemSciGameOption('💧', '온도 낮추기'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g6z-1', emoji: '🔩', label: '가스 밸브 잠그기', prompt: '가스레인지 불을 끄려고 밸브를 잠갔어요. 어떤 작전일까요?', answer: 0, why: '가스가 끊겨 탈 물질이 없어져요.'),
    ElemSciGameRound(id: 'g6z-2', emoji: '🌲', label: '산불 길목 나무 베기', prompt: '산불이 번지지 않게 길목의 나무를 미리 베었어요. 어떤 작전일까요?', answer: 0, why: '탈 물질을 없애 불이 번지지 못해요.'),
    ElemSciGameRound(id: 'g6z-3', emoji: '🕯️', label: '심지 집기', prompt: '촛불 심지를 핀셋으로 꼭 집었어요. 어떤 작전일까요?', answer: 0, why: '녹은 초가 올라오지 못해 탈 물질이 끊겨요.'),
    ElemSciGameRound(id: 'g6z-4', emoji: '📚', label: '난로 옆 종이 치우기', prompt: '난로 옆에 쌓인 신문지를 멀리 치웠어요. 어떤 작전일까요?', answer: 0, why: '탈 물질을 없애 불을 막아요.'),
    ElemSciGameRound(id: 'g6z-5', emoji: '@alcohollamp', label: '알코올램프 뚜껑', prompt: '알코올램프 불을 뚜껑으로 덮었어요. 어떤 작전일까요?', answer: 1, why: '뚜껑이 산소를 막아요.'),
    ElemSciGameRound(id: 'g6z-6', emoji: '🏖️', label: '모래 덮기', prompt: '캠핑장 작은 불에 모래를 덮었어요. 어떤 작전일까요?', answer: 1, why: '모래가 산소를 막아요.'),
    ElemSciGameRound(id: 'g6z-7', emoji: '🍳', label: '프라이팬 뚜껑', prompt: '프라이팬 기름에 붙은 불을 뚜껑으로 덮었어요. 어떤 작전일까요?', answer: 1, why: '뚜껑이 산소를 막아 불이 꺼져요.'),
    ElemSciGameRound(id: 'g6z-8', emoji: '🧯', label: '기체 소화기', prompt: '이산화 탄소 소화기로 불을 덮었어요. 어떤 작전일까요?', answer: 1, why: '이산화 탄소가 산소를 막아요.'),
    ElemSciGameRound(id: 'g6z-9', emoji: '🚒', label: '소방차 물줄기', prompt: '소방관이 불난 건물에 물을 뿌렸어요. 어떤 작전일까요?', answer: 2, why: '물이 온도를 발화점 아래로 낮춰요.'),
    ElemSciGameRound(id: 'g6z-10', emoji: '🚿', label: '천장 스프링클러', prompt: '천장 스프링클러에서 물이 쏟아졌어요. 어떤 작전일까요?', answer: 2, why: '물이 온도를 낮춰요.'),
    ElemSciGameRound(id: 'g6z-11', emoji: '⛺', label: '모닥불 정리', prompt: '캠핑을 마치고 모닥불에 물을 충분히 부었어요. 어떤 작전일까요?', answer: 2, why: '물을 부어 온도를 낮춰요.'),
    ElemSciGameRound(id: 'g6z-12', emoji: '🍖', label: '숯불 식히기', prompt: '고기를 다 구운 뒤 숯불에 물을 뿌렸어요. 어떤 작전일까요?', answer: 2, why: '물이 숯의 온도를 낮춰요.'),
  ],
);
