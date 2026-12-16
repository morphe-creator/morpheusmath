/// 초4 과학 단원별 미니게임 데이터.
///
/// 여섯 게임 모두 초1·초2와 같은 시간 도전(좌우 2단 45:55 · 제한시간 · 연속 라운드 · S/A/B 등급) 틀에서 돈다.
/// 이모지가 없는 사물(막대자석·고리 자석·지층·짚신벌레·해캄 등)은 `@소품` 코드로 적고
/// 무대와 보기 단추에서 직접 그린다(elem_sci_boards_g4.dart).
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

// ------------------------------------------------------------------
// 1단원: 자석 밀당 실험실 (6판 · 35초 · 끌어당겨요/밀어내요)
// ------------------------------------------------------------------

const g4MagnetGame = ElemScienceMiniGame(
  id: 'g4-game-magnet',
  kind: ElemSciGameKind.magnetPole,
  title: '자석 밀당 실험실',
  intro: '두 자석을 가까이 가져가 볼까요? 35초 안에 여섯 번, 끌어당길지 밀어낼지 맞혀요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🤝', '끌어당겨요'),
    ElemSciGameOption('↔️', '밀어내요'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g4a-1', emoji: '@barmagnet', label: 'N극과 S극', prompt: '막대자석 N극에 다른 자석 S극을 대면?', answer: 0, why: '다른 극끼리는 끌어당겨요.'),
    ElemSciGameRound(id: 'g4a-2', emoji: '@barmagnet', label: 'N극과 N극', prompt: '막대자석 N극끼리 마주 대면?', answer: 1, why: '같은 극끼리는 밀어내요.'),
    ElemSciGameRound(id: 'g4a-3', emoji: '@barmagnet', label: 'S극과 S극', prompt: '막대자석 S극끼리 마주 대면?', answer: 1, why: '같은 극끼리는 밀어내요.'),
    ElemSciGameRound(id: 'g4a-4', emoji: '@roundmagnet', label: '둥근 자석 S극과 N극', prompt: '둥근 자석 S극에 다른 자석 N극을 대면?', answer: 0, why: '다른 극끼리는 끌어당겨요.'),
    ElemSciGameRound(id: 'g4a-5', emoji: '🚂', label: '기차 칸 S극과 N극', prompt: '자석 기차 앞 칸 S극에 뒤 칸 N극을 대면?', answer: 0, why: '다른 극이라 착 연결돼요.'),
    ElemSciGameRound(id: 'g4a-6', emoji: '🚃', label: '기차 칸 N극과 N극', prompt: '자석 기차 두 칸을 N극끼리 마주 대면?', answer: 1, why: '같은 극이라 서로 밀어내요.'),
    ElemSciGameRound(id: 'g4a-7', emoji: '@ringmagnet', label: '고리 자석 같은 극', prompt: '고리 자석을 같은 극끼리 겹쳐 끼우면?', answer: 1, why: '밀어내서 위 자석이 둥 떠요.'),
    ElemSciGameRound(id: 'g4a-8', emoji: '@ringmagnet', label: '고리 자석 다른 극', prompt: '고리 자석을 다른 극끼리 겹쳐 끼우면?', answer: 0, why: '끌어당겨서 착 붙어요.'),
    ElemSciGameRound(id: 'g4a-9', emoji: '🧭', label: '바늘 N극과 자석 S극', prompt: '나침반 바늘 N극에 막대자석 S극을 대면?', answer: 0, why: '바늘 N극이 자석 쪽으로 끌려와요.'),
    ElemSciGameRound(id: 'g4a-10', emoji: '🧭', label: '바늘 N극과 자석 N극', prompt: '나침반 바늘 N극에 막대자석 N극을 대면?', answer: 1, why: '바늘 N극이 반대쪽으로 돌아가요.'),
    ElemSciGameRound(id: 'g4a-11', emoji: '🧲', label: '말굽자석 N극과 S극', prompt: '말굽자석 N극에 막대자석 S극을 대면?', answer: 0, why: '다른 극끼리는 끌어당겨요.'),
    ElemSciGameRound(id: 'g4a-12', emoji: '🧲', label: '말굽자석 S극과 S극', prompt: '말굽자석 S극에 막대자석 S극을 대면?', answer: 1, why: '같은 극끼리는 밀어내요.'),
  ],
);

// ------------------------------------------------------------------
// 2단원: 물의 변신 탐정 (6판 · 35초 · 얼음/물/수증기)
// ------------------------------------------------------------------

const g4WaterGame = ElemScienceMiniGame(
  id: 'g4-game-water',
  kind: ElemSciGameKind.waterState,
  title: '물의 변신 탐정',
  intro: '물이 어떻게 변할까요? 35초 안에 여섯 번, 얼음·물·수증기 중 알맞은 곳으로 보내요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🧊', '얼음'),
    ElemSciGameOption('💧', '물'),
    ElemSciGameOption('♨️', '수증기'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g4w-1', emoji: '🥛', label: '냉동실 속 물', prompt: '냉동실에 오래 둔 물은 무엇이 될까요?', answer: 0, why: '차가워지면 물이 얼어 얼음이 돼요.'),
    ElemSciGameRound(id: 'g4w-2', emoji: '🧃', label: '얼음틀 속 주스', prompt: '주스를 얼음틀에 넣어 얼리면 무엇이 될까요?', answer: 0, why: '주스 속 물이 얼어 단단해져요.'),
    ElemSciGameRound(id: 'g4w-3', emoji: '❄️', label: '겨울밤 웅덩이', prompt: '추운 겨울밤 길가 웅덩이 물은 무엇이 될까요?', answer: 0, why: '기온이 내려가면 웅덩이가 얼어요.'),
    ElemSciGameRound(id: 'g4w-4', emoji: '🏠', label: '처마 끝 물방울', prompt: '한겨울 처마 끝에서 떨어지던 물방울은 무엇이 될까요?', answer: 0, why: '얼어서 고드름이 돼요.'),
    ElemSciGameRound(id: 'g4w-5', emoji: '🧊', label: '햇볕 아래 얼음', prompt: '햇볕 아래 둔 얼음은 무엇이 될까요?', answer: 1, why: '얼음이 녹아 물이 돼요.'),
    ElemSciGameRound(id: 'g4w-6', emoji: '⛄', label: '봄날 눈사람', prompt: '봄볕을 받은 눈사람은 무엇이 될까요?', answer: 1, why: '눈이 녹아 물이 돼요.'),
    ElemSciGameRound(id: 'g4w-7', emoji: '@glass', label: '차가운 컵 겉면', prompt: '차가운 컵 겉에 맺힌 것은 무엇일까요?', answer: 1, why: '수증기가 응결해 물방울이 됐어요.'),
    ElemSciGameRound(id: 'g4w-8', emoji: '🌿', label: '새벽 풀잎', prompt: '새벽 풀잎에 맺힌 이슬은 무엇일까요?', answer: 1, why: '수증기가 식어 물방울이 됐어요.'),
    ElemSciGameRound(id: 'g4w-9', emoji: '👕', label: '젖은 빨래', prompt: '젖은 빨래 속 물은 마르면서 무엇이 될까요?', answer: 2, why: '물이 증발해 수증기가 돼요.'),
    ElemSciGameRound(id: 'g4w-10', emoji: '🍲', label: '끓는 냄비', prompt: '보글보글 끓는 냄비 속 거품은 무엇일까요?', answer: 2, why: '끓을 때 물속에서 수증기가 생겨요.'),
    ElemSciGameRound(id: 'g4w-11', emoji: '☔', label: '운동장 물웅덩이', prompt: '비 그친 뒤 사라진 물웅덩이 물은 무엇이 됐을까요?', answer: 2, why: '증발해 공기 속 수증기가 됐어요.'),
    ElemSciGameRound(id: 'g4w-12', emoji: '🐠', label: '줄어든 어항 물', prompt: '며칠 뒤 줄어든 어항 물은 무엇이 됐을까요?', answer: 2, why: '물 표면에서 증발했어요.'),
  ],
);

// ------------------------------------------------------------------
// 3단원: 땅의 변화 조사대 (6판 · 35초 · 화산/지진/지층과 화석)
// ------------------------------------------------------------------

const g4EarthGame = ElemScienceMiniGame(
  id: 'g4-game-earth',
  kind: ElemSciGameKind.landChange,
  title: '땅의 변화 조사대',
  intro: '땅이 보내는 단서를 모아요. 35초 안에 여섯 번, 화산·지진·지층과 화석 중 골라요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🌋', '화산'),
    ElemSciGameOption('🏚️', '지진'),
    ElemSciGameOption('🪨', '지층과 화석'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g4e-1', emoji: '🔥', label: '흘러내리는 용암', prompt: '뜨거운 용암이 산비탈을 흘러요. 무슨 일일까요?', answer: 0, why: '화산이 분출하며 용암이 나와요.'),
    ElemSciGameRound(id: 'g4e-2', emoji: '🌫️', label: '하늘을 덮은 재', prompt: '하늘에서 회색 재가 내려요. 무슨 일일까요?', answer: 0, why: '화산재가 날려 퍼졌어요.'),
    ElemSciGameRound(id: 'g4e-3', emoji: '@basalt', label: '구멍 뚫린 검은 돌', prompt: '구멍이 숭숭 뚫린 검은 돌은 무엇과 관련 있을까요?', answer: 0, why: '용암이 빨리 식은 현무암이에요.'),
    ElemSciGameRound(id: 'g4e-4', emoji: '♨️', label: '따뜻한 온천', prompt: '땅에서 따뜻한 물이 솟는 온천은 무엇과 관련 있을까요?', answer: 0, why: '땅속 마그마가 물을 데워요.'),
    ElemSciGameRound(id: 'g4e-5', emoji: '🏢', label: '흔들리는 건물', prompt: '건물이 흔들리고 벽에 금이 갔어요. 무슨 일일까요?', answer: 1, why: '땅이 흔들리는 지진이에요.'),
    ElemSciGameRound(id: 'g4e-6', emoji: '🛣️', label: '갈라진 도로', prompt: '도로가 쩍 갈라졌어요. 무슨 일일까요?', answer: 1, why: '지진으로 땅이 끊어졌어요.'),
    ElemSciGameRound(id: 'g4e-7', emoji: '🪑', label: '책상 아래 대피', prompt: '책상 아래로 들어가 머리를 지키는 훈련은 무엇에 대비할까요?', answer: 1, why: '지진 대피 훈련이에요.'),
    ElemSciGameRound(id: 'g4e-8', emoji: '🌊', label: '해일 경보', prompt: '바닷가에 큰 해일 경보가 울려요. 무엇 때문일까요?', answer: 1, why: '바다 밑 지진이 해일을 일으켜요.'),
    ElemSciGameRound(id: 'g4e-9', emoji: '@strata', label: '줄무늬 절벽', prompt: '층층이 줄무늬가 보이는 절벽은 무엇일까요?', answer: 2, why: '오랜 시간 쌓인 지층이에요.'),
    ElemSciGameRound(id: 'g4e-10', emoji: '🐚', label: '돌 속 조개 무늬', prompt: '돌 속에 찍힌 조개 모양은 무엇일까요?', answer: 2, why: '옛 생물이 남긴 화석이에요.'),
    ElemSciGameRound(id: 'g4e-11', emoji: '👣', label: '바위 위 공룡 발자국', prompt: '바위에 찍힌 커다란 공룡 발자국은 무엇일까요?', answer: 2, why: '공룡이 남긴 발자국 화석이에요.'),
    ElemSciGameRound(id: 'g4e-12', emoji: '🍁', label: '돌 속 나뭇잎 자국', prompt: '돌 속에 찍힌 나뭇잎 자국은 무엇일까요?', answer: 2, why: '옛 식물이 남긴 화석이에요.'),
  ],
);

// ------------------------------------------------------------------
// 4단원: 작은 생물 분류 연구소 (6판 · 35초 · 균류/원생생물/세균)
// ------------------------------------------------------------------

const g4MicrobeGame = ElemScienceMiniGame(
  id: 'g4-game-microbe',
  kind: ElemSciGameKind.microbe,
  title: '작은 생물 분류 연구소',
  intro: '현미경 속 작은 생물을 나눠 볼까요? 35초 안에 여섯 번, 알맞은 무리를 골라요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🍄', '균류'),
    ElemSciGameOption('💧', '원생생물'),
    ElemSciGameOption('🦠', '세균'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g4b-1', emoji: '🍄', label: '통나무 표고버섯', prompt: '축축한 숲 통나무에서 자란 표고버섯은 어느 무리일까요?', answer: 0, why: '버섯은 포자로 퍼지는 균류예요.'),
    ElemSciGameRound(id: 'g4b-2', emoji: '🍞', label: '빵에 핀 곰팡이', prompt: '며칠 둔 빵에 핀 푸른 곰팡이는 어느 무리일까요?', answer: 0, why: '곰팡이는 균류예요.'),
    ElemSciGameRound(id: 'g4b-3', emoji: '🍊', label: '귤에 핀 곰팡이', prompt: '상한 귤 껍질의 하얀 솜털은 어느 무리일까요?', answer: 0, why: '귤에 핀 곰팡이도 균류예요.'),
    ElemSciGameRound(id: 'g4b-4', emoji: '🥖', label: '빵을 부풀리는 효모', prompt: '빵 반죽을 부풀리는 효모는 어느 무리일까요?', answer: 0, why: '효모는 균류예요.'),
    ElemSciGameRound(id: 'g4b-5', emoji: '@paramecium', label: '짚신벌레', prompt: '연못 물속 짚신 모양 생물은 어느 무리일까요?', answer: 1, why: '짚신벌레는 원생생물이에요.'),
    ElemSciGameRound(id: 'g4b-6', emoji: '@spirogyra', label: '해캄', prompt: '초록 실처럼 엉킨 연못 생물은 어느 무리일까요?', answer: 1, why: '해캄은 원생생물이에요.'),
    ElemSciGameRound(id: 'g4b-7', emoji: '@amoeba', label: '아메바', prompt: '모양이 자꾸 바뀌는 물속 생물은 어느 무리일까요?', answer: 1, why: '아메바는 원생생물이에요.'),
    ElemSciGameRound(id: 'g4b-8', emoji: '@euglena', label: '유글레나', prompt: '꼬리를 흔들며 헤엄치는 초록 생물은 어느 무리일까요?', answer: 1, why: '유글레나는 원생생물이에요.'),
    ElemSciGameRound(id: 'g4b-9', emoji: '🥛', label: '요구르트 유산균', prompt: '우유를 요구르트로 만드는 유산균은 어느 무리일까요?', answer: 2, why: '유산균은 세균이에요.'),
    ElemSciGameRound(id: 'g4b-10', emoji: '🥬', label: '김치 유산균', prompt: '김치를 새콤하게 익히는 유산균은 어느 무리일까요?', answer: 2, why: '김치 유산균도 세균이에요.'),
    ElemSciGameRound(id: 'g4b-11', emoji: '🦷', label: '충치균', prompt: '이를 썩게 하는 충치균은 어느 무리일까요?', answer: 2, why: '충치균은 세균이에요.'),
    ElemSciGameRound(id: 'g4b-12', emoji: '🍗', label: '음식 상하게 하는 균', prompt: '여름날 음식을 상하게 하는 막대 모양 균은 어느 무리일까요?', answer: 2, why: '막대 모양 균은 세균이에요.'),
  ],
);

// ------------------------------------------------------------------
// 5단원: 달 모양 순서 퀴즈 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const g4MoonGame = ElemScienceMiniGame(
  id: 'g4-game-moon',
  kind: ElemSciGameKind.moonPhase,
  title: '달 모양 순서 퀴즈',
  intro: '달 모양은 날마다 바뀌어요. 30초 안에 다섯 번, 알맞은 달 모양을 찾아요.',
  roundsPerPlay: 5,
  balanceAnswers: true,
  rounds: [
    ElemSciGameRound(id: 'g4n-1', emoji: '🌒', label: '초승달 다음', prompt: '초승달이 보인 며칠 뒤에 보이는 달은?', answer: 0, why: '초승달이 점점 차서 상현달이 돼요.', options: [
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌘', '그믐달'),
    ]),
    ElemSciGameRound(id: 'g4n-2', emoji: '🌓', label: '상현달 다음', prompt: '상현달이 보인 며칠 뒤에 보이는 달은?', answer: 0, why: '상현달이 더 차서 보름달이 돼요.', options: [
      ElemSciGameOption('🌕', '보름달'),
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌘', '그믐달'),
    ]),
    ElemSciGameRound(id: 'g4n-3', emoji: '🌕', label: '보름달 다음', prompt: '보름달이 보인 며칠 뒤에 보이는 달은?', answer: 0, why: '보름달이 이지러져 하현달이 돼요.', options: [
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌒', '초승달'),
    ]),
    ElemSciGameRound(id: 'g4n-4', emoji: '🌗', label: '하현달 다음', prompt: '하현달이 보인 며칠 뒤에 보이는 달은?', answer: 0, why: '하현달이 더 줄어 그믐달이 돼요.', options: [
      ElemSciGameOption('🌘', '그믐달'),
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌒', '초승달'),
    ]),
    ElemSciGameRound(id: 'g4n-5', emoji: '🌘', label: '그믐달 다음', prompt: '그믐달이 보인 며칠 뒤에 보이는 달은?', answer: 0, why: '그믐달이 사라진 뒤 다시 초승달이 떠요.', options: [
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌕', '보름달'),
      ElemSciGameOption('🌓', '상현달'),
    ]),
    ElemSciGameRound(id: 'g4n-6', emoji: '🌓', label: '상현달 바로 전', prompt: '상현달이 보이기 며칠 전에 보이던 달은?', answer: 0, why: '초승달이 차서 상현달이 돼요.', options: [
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌕', '보름달'),
    ]),
    ElemSciGameRound(id: 'g4n-7', emoji: '🌕', label: '보름달 바로 전', prompt: '보름달이 보이기 며칠 전에 보이던 달은?', answer: 0, why: '상현달이 차서 보름달이 돼요.', options: [
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌘', '그믐달'),
    ]),
    ElemSciGameRound(id: 'g4n-8', emoji: '🌗', label: '하현달 바로 전', prompt: '하현달이 보이기 며칠 전에 보이던 달은?', answer: 0, why: '보름달이 줄어 하현달이 돼요.', options: [
      ElemSciGameOption('🌕', '보름달'),
      ElemSciGameOption('🌒', '초승달'),
      ElemSciGameOption('🌘', '그믐달'),
    ]),
    ElemSciGameRound(id: 'g4n-9', emoji: '🌘', label: '그믐달 바로 전', prompt: '그믐달이 보이기 며칠 전에 보이던 달은?', answer: 0, why: '하현달이 줄어 그믐달이 돼요.', options: [
      ElemSciGameOption('🌗', '하현달'),
      ElemSciGameOption('🌓', '상현달'),
      ElemSciGameOption('🌕', '보름달'),
    ]),
    ElemSciGameRound(id: 'g4n-10', emoji: '🌒', label: '초승달 바로 전', prompt: '초승달이 보이기 며칠 전에 보이던 달은?', answer: 0, why: '그믐달 뒤 다시 초승달이 떠요.', options: [
      ElemSciGameOption('🌘', '그믐달'),
      ElemSciGameOption('🌕', '보름달'),
      ElemSciGameOption('🌓', '상현달'),
    ]),
  ],
);

// ------------------------------------------------------------------
// 6단원: 먹이 사슬 잇기 (6판 · 35초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const g4FoodGame = ElemScienceMiniGame(
  id: 'g4-game-food',
  kind: ElemSciGameKind.foodChain,
  title: '먹이 사슬 잇기',
  intro: '누가 누구를 먹을까요? 35초 안에 여섯 번, 먹이를 먹는 생물을 찾아 사슬을 이어요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  rounds: [
    ElemSciGameRound(id: 'g4c-1', emoji: '🌾', label: '벼', prompt: '벼를 먹는 곤충은?', answer: 0, why: '메뚜기는 벼 잎을 갉아 먹어요.', options: [
      ElemSciGameOption('🦗', '메뚜기'),
      ElemSciGameOption('🐍', '뱀'),
      ElemSciGameOption('🦅', '매'),
    ]),
    ElemSciGameRound(id: 'g4c-2', emoji: '🦗', label: '메뚜기', prompt: '메뚜기를 잡아먹는 동물은?', answer: 0, why: '개구리가 메뚜기를 잡아먹어요.', options: [
      ElemSciGameOption('🐸', '개구리'),
      ElemSciGameOption('🐇', '토끼'),
      ElemSciGameOption('🦌', '사슴'),
    ]),
    ElemSciGameRound(id: 'g4c-3', emoji: '🐸', label: '개구리', prompt: '개구리를 잡아먹는 동물은?', answer: 0, why: '뱀이 개구리를 잡아먹어요.', options: [
      ElemSciGameOption('🐍', '뱀'),
      ElemSciGameOption('🦗', '메뚜기'),
      ElemSciGameOption('🐇', '토끼'),
    ]),
    ElemSciGameRound(id: 'g4c-4', emoji: '🐍', label: '뱀', prompt: '뱀을 잡아먹는 새는?', answer: 0, why: '매는 뱀을 사냥해요.', options: [
      ElemSciGameOption('🦅', '매'),
      ElemSciGameOption('🐦', '참새'),
      ElemSciGameOption('🦗', '메뚜기'),
    ]),
    ElemSciGameRound(id: 'g4c-5', emoji: '🌰', label: '도토리', prompt: '도토리를 먹는 동물은?', answer: 0, why: '다람쥐는 도토리를 좋아해요.', options: [
      ElemSciGameOption('🐿️', '다람쥐'),
      ElemSciGameOption('🐍', '뱀'),
      ElemSciGameOption('🦅', '매'),
    ]),
    ElemSciGameRound(id: 'g4c-6', emoji: '🌿', label: '풀', prompt: '풀을 뜯어 먹는 동물은?', answer: 0, why: '토끼는 풀을 먹어요.', options: [
      ElemSciGameOption('🐇', '토끼'),
      ElemSciGameOption('🦊', '여우'),
      ElemSciGameOption('🦅', '매'),
    ]),
    ElemSciGameRound(id: 'g4c-7', emoji: '🐇', label: '토끼', prompt: '토끼를 잡아먹는 동물은?', answer: 0, why: '여우가 토끼를 사냥해요.', options: [
      ElemSciGameOption('🦊', '여우'),
      ElemSciGameOption('🦌', '사슴'),
      ElemSciGameOption('🦗', '메뚜기'),
    ]),
    ElemSciGameRound(id: 'g4c-8', emoji: '🐟', label: '물고기', prompt: '냇물의 물고기를 잡아먹는 동물은?', answer: 0, why: '수달은 물고기를 잡아먹어요.', options: [
      ElemSciGameOption('🦦', '수달'),
      ElemSciGameOption('🐇', '토끼'),
      ElemSciGameOption('🦌', '사슴'),
    ]),
    ElemSciGameRound(id: 'g4c-9', emoji: '🌸', label: '꽃', prompt: '꽃의 꿀을 먹는 곤충은?', answer: 0, why: '나비는 꽃꿀을 빨아 먹어요.', options: [
      ElemSciGameOption('🦋', '나비'),
      ElemSciGameOption('🐍', '뱀'),
      ElemSciGameOption('🦊', '여우'),
    ]),
    ElemSciGameRound(id: 'g4c-10', emoji: '🍃', label: '나뭇잎', prompt: '나뭇잎을 갉아 먹는 동물은?', answer: 0, why: '애벌레는 잎을 먹고 자라요.', options: [
      ElemSciGameOption('🐛', '애벌레'),
      ElemSciGameOption('🦅', '매'),
      ElemSciGameOption('🦊', '여우'),
    ]),
    ElemSciGameRound(id: 'g4c-11', emoji: '🐭', label: '들쥐', prompt: '밤에 들쥐를 잡아먹는 새는?', answer: 0, why: '올빼미는 밤에 쥐를 사냥해요.', options: [
      ElemSciGameOption('🦉', '올빼미'),
      ElemSciGameOption('🦋', '나비'),
      ElemSciGameOption('🐿️', '다람쥐'),
    ]),
    ElemSciGameRound(id: 'g4c-12', emoji: '🐛', label: '애벌레', prompt: '애벌레를 잡아먹는 새는?', answer: 0, why: '참새는 애벌레를 잡아먹어요.', options: [
      ElemSciGameOption('🐦', '참새'),
      ElemSciGameOption('🐇', '토끼'),
      ElemSciGameOption('🦌', '사슴'),
    ]),
  ],
);
