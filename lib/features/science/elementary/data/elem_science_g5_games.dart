/// 초5 과학 단원별 미니게임 데이터.
///
/// 여섯 게임 모두 초1·초2와 같은 시간 도전(좌우 2단 45:55 · 제한시간 · 연속 라운드 · S/A/B 등급) 틀에서 돈다.
/// 이모지가 없는 사물(알코올램프·행성·백반 결정 등)은 `@소품` 코드로 적고
/// 무대와 보기 단추에서 직접 그린다(elem_sci_boards_g5.dart).
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

// ------------------------------------------------------------------
// 1단원: 열 이동 탐정 (6판 · 35초 · 전도/대류/복사)
// ------------------------------------------------------------------

const g5HeatGame = ElemScienceMiniGame(
  id: 'g5-game-heat',
  kind: ElemSciGameKind.heatMove,
  title: '열 이동 탐정',
  intro: '열은 어떻게 옮겨 갈까요? 35초 안에 여섯 번, 전도·대류·복사 중 알맞은 칸으로 보내요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🥄', '전도'),
    ElemSciGameOption('🌀', '대류'),
    ElemSciGameOption('☀️', '복사'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g5h-1', emoji: '🍳', label: '프라이팬 손잡이', prompt: '프라이팬 손잡이가 점점 뜨거워져요. 어떤 열 이동일까요?', answer: 0, why: '고체를 따라 열이 이동하는 전도예요.'),
    ElemSciGameRound(id: 'g5h-2', emoji: '🍲', label: '국 속 쇠숟가락', prompt: '국에 담가 둔 쇠숟가락 끝까지 따뜻해져요. 어떤 열 이동일까요?', answer: 0, why: '숟가락을 따라 열이 전도돼요.'),
    ElemSciGameRound(id: 'g5h-3', emoji: '🧤', label: '손난로 쥔 손', prompt: '손난로를 꼭 쥔 손바닥이 따뜻해져요. 어떤 열 이동일까요?', answer: 0, why: '맞닿은 물체로 열이 전도돼요.'),
    ElemSciGameRound(id: 'g5h-4', emoji: '@alcohollamp', label: '데운 구리판', prompt: '구리판 한쪽을 데우니 먼 쪽 촛농도 녹아요. 어떤 열 이동일까요?', answer: 0, why: '구리판을 따라 열이 전도돼요.'),
    ElemSciGameRound(id: 'g5h-5', emoji: '@beaker', label: '데우는 비커 물', prompt: '비커 바닥을 데우니 물이 위아래로 돌아요. 어떤 열 이동일까요?', answer: 1, why: '데워진 물이 올라가는 대류예요.'),
    ElemSciGameRound(id: 'g5h-6', emoji: '❄️', label: '높이 단 에어컨', prompt: '높이 단 에어컨의 찬 공기가 내려와 방이 시원해요. 어떤 열 이동일까요?', answer: 1, why: '찬 공기가 내려오는 대류예요.'),
    ElemSciGameRound(id: 'g5h-7', emoji: '🔥', label: '방바닥 난로', prompt: '난로 위 데워진 공기가 올라가 방 전체가 따뜻해요. 어떤 열 이동일까요?', answer: 1, why: '공기가 돌며 열을 옮기는 대류예요.'),
    ElemSciGameRound(id: 'g5h-8', emoji: '🍜', label: '끓는 라면 냄비', prompt: '라면 냄비 속 물이 빙글빙글 돌며 데워져요. 어떤 열 이동일까요?', answer: 1, why: '물이 돌며 열을 옮기는 대류예요.'),
    ElemSciGameRound(id: 'g5h-9', emoji: '🌞', label: '겨울 햇볕', prompt: '겨울 햇볕을 쬐니 얼굴이 따뜻해요. 어떤 열 이동일까요?', answer: 2, why: '해의 열이 바로 오는 복사예요.'),
    ElemSciGameRound(id: 'g5h-10', emoji: '🏕️', label: '모닥불 앞', prompt: '모닥불에서 떨어져 서 있어도 몸이 따뜻해요. 어떤 열 이동일까요?', answer: 2, why: '불의 열이 바로 오는 복사예요.'),
    ElemSciGameRound(id: 'g5h-11', emoji: '💡', label: '켜 둔 백열전구', prompt: '켜 둔 백열전구 가까이 손을 대면 따뜻해요. 어떤 열 이동일까요?', answer: 2, why: '전구의 열이 바로 오는 복사예요.'),
    ElemSciGameRound(id: 'g5h-12', emoji: '🛰️', label: '우주의 인공위성', prompt: '태양열이 텅 빈 우주를 건너 인공위성을 데워요. 어떤 열 이동일까요?', answer: 2, why: '물질 없이 전해지는 복사예요.'),
  ],
);

// ------------------------------------------------------------------
// 2단원: 행성 순서 퀴즈 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const g5PlanetGame = ElemScienceMiniGame(
  id: 'g5-game-planet',
  kind: ElemSciGameKind.planetOrder,
  title: '행성 순서 퀴즈',
  intro: '태양에서 가까운 순서는 수·금·지·화·목·토·천·해! 30초 안에 다섯 번, 이웃 행성을 찾아요.',
  roundsPerPlay: 5,
  balanceAnswers: true,
  rounds: [
    ElemSciGameRound(id: 'g5p-1', emoji: '@mercury', label: '수성 바로 바깥', prompt: '태양에서 볼 때 수성 바로 바깥을 도는 행성은?', answer: 0, why: '수성 바로 바깥은 금성이에요.', options: [
      ElemSciGameOption('@venus', '금성'),
      ElemSciGameOption('@mars', '화성'),
      ElemSciGameOption('@jupiter', '목성'),
    ]),
    ElemSciGameRound(id: 'g5p-2', emoji: '🌍', label: '지구 바로 바깥', prompt: '태양에서 볼 때 지구 바로 바깥을 도는 행성은?', answer: 0, why: '지구 바로 바깥은 화성이에요.', options: [
      ElemSciGameOption('@mars', '화성'),
      ElemSciGameOption('@venus', '금성'),
      ElemSciGameOption('@saturn', '토성'),
    ]),
    ElemSciGameRound(id: 'g5p-3', emoji: '@mars', label: '화성 바로 바깥', prompt: '태양에서 볼 때 화성 바로 바깥을 도는 행성은?', answer: 0, why: '화성 바로 바깥은 목성이에요.', options: [
      ElemSciGameOption('@jupiter', '목성'),
      ElemSciGameOption('🌍', '지구'),
      ElemSciGameOption('@uranus', '천왕성'),
    ]),
    ElemSciGameRound(id: 'g5p-4', emoji: '@saturn', label: '토성 바로 바깥', prompt: '태양에서 볼 때 토성 바로 바깥을 도는 행성은?', answer: 0, why: '토성 바로 바깥은 천왕성이에요.', options: [
      ElemSciGameOption('@uranus', '천왕성'),
      ElemSciGameOption('@jupiter', '목성'),
      ElemSciGameOption('@mercury', '수성'),
    ]),
    ElemSciGameRound(id: 'g5p-5', emoji: '@uranus', label: '천왕성 바로 바깥', prompt: '태양에서 볼 때 천왕성 바로 바깥을 도는 행성은?', answer: 0, why: '천왕성 바로 바깥은 해왕성이에요.', options: [
      ElemSciGameOption('@neptune', '해왕성'),
      ElemSciGameOption('@saturn', '토성'),
      ElemSciGameOption('@venus', '금성'),
    ]),
    ElemSciGameRound(id: 'g5p-6', emoji: '@venus', label: '금성 바로 안쪽', prompt: '태양에서 볼 때 금성 바로 안쪽을 도는 행성은?', answer: 0, why: '금성 바로 안쪽은 수성이에요.', options: [
      ElemSciGameOption('@mercury', '수성'),
      ElemSciGameOption('🌍', '지구'),
      ElemSciGameOption('@mars', '화성'),
    ]),
    ElemSciGameRound(id: 'g5p-7', emoji: '@mars', label: '화성 바로 안쪽', prompt: '태양에서 볼 때 화성 바로 안쪽을 도는 행성은?', answer: 0, why: '화성 바로 안쪽은 지구예요.', options: [
      ElemSciGameOption('🌍', '지구'),
      ElemSciGameOption('@jupiter', '목성'),
      ElemSciGameOption('@mercury', '수성'),
    ]),
    ElemSciGameRound(id: 'g5p-8', emoji: '@jupiter', label: '목성 바로 안쪽', prompt: '태양에서 볼 때 목성 바로 안쪽을 도는 행성은?', answer: 0, why: '목성 바로 안쪽은 화성이에요.', options: [
      ElemSciGameOption('@mars', '화성'),
      ElemSciGameOption('@saturn', '토성'),
      ElemSciGameOption('@venus', '금성'),
    ]),
    ElemSciGameRound(id: 'g5p-9', emoji: '@saturn', label: '토성 바로 안쪽', prompt: '태양에서 볼 때 토성 바로 안쪽을 도는 행성은?', answer: 0, why: '토성 바로 안쪽은 목성이에요.', options: [
      ElemSciGameOption('@jupiter', '목성'),
      ElemSciGameOption('@uranus', '천왕성'),
      ElemSciGameOption('🌍', '지구'),
    ]),
    ElemSciGameRound(id: 'g5p-10', emoji: '@neptune', label: '해왕성 바로 안쪽', prompt: '태양에서 볼 때 해왕성 바로 안쪽을 도는 행성은?', answer: 0, why: '해왕성 바로 안쪽은 천왕성이에요.', options: [
      ElemSciGameOption('@uranus', '천왕성'),
      ElemSciGameOption('@saturn', '토성'),
      ElemSciGameOption('@mars', '화성'),
    ]),
  ],
);

// ------------------------------------------------------------------
// 3단원: 용액 분류 연구소 (6판 · 35초 · 용질/용매/용액)
// ------------------------------------------------------------------

const g5SolutionGame = ElemScienceMiniGame(
  id: 'g5-game-solution',
  kind: ElemSciGameKind.solutionPart,
  title: '용액 분류 연구소',
  intro: '녹는 것, 녹이는 것, 섞인 것! 35초 안에 여섯 번, 용질·용매·용액 중 골라요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🍬', '용질'),
    ElemSciGameOption('💧', '용매'),
    ElemSciGameOption('🥤', '용액'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g5d-1', emoji: '🍬', label: '설탕물 속 설탕', prompt: '설탕물에서 물에 녹는 설탕은 무엇일까요?', answer: 0, why: '녹는 물질은 용질이에요.'),
    ElemSciGameRound(id: 'g5d-2', emoji: '🧂', label: '소금물 속 소금', prompt: '소금물에서 물에 녹은 소금은 무엇일까요?', answer: 0, why: '녹은 소금이 용질이에요.'),
    ElemSciGameRound(id: 'g5d-3', emoji: '🍫', label: '코코아 가루', prompt: '우유에 녹이는 코코아 가루는 무엇일까요?', answer: 0, why: '녹는 코코아 가루가 용질이에요.'),
    ElemSciGameRound(id: 'g5d-4', emoji: '@crystal', label: '백반 알갱이', prompt: '따뜻한 물에 녹이는 백반은 무엇일까요?', answer: 0, why: '녹는 백반이 용질이에요.'),
    ElemSciGameRound(id: 'g5d-5', emoji: '🚰', label: '설탕을 녹이는 물', prompt: '설탕을 녹이는 물은 무엇일까요?', answer: 1, why: '녹이는 물질은 용매예요.'),
    ElemSciGameRound(id: 'g5d-6', emoji: '🥛', label: '코코아를 녹이는 우유', prompt: '코코아 가루를 녹이는 따뜻한 우유는 무엇일까요?', answer: 1, why: '녹이는 우유가 용매예요.'),
    ElemSciGameRound(id: 'g5d-7', emoji: '🪣', label: '소금을 녹이는 물', prompt: '소금을 녹여 소금물을 만드는 물은 무엇일까요?', answer: 1, why: '녹이는 물이 용매예요.'),
    ElemSciGameRound(id: 'g5d-8', emoji: '🍵', label: '녹차 가루를 녹이는 물', prompt: '녹차 가루를 녹이는 뜨거운 물은 무엇일까요?', answer: 1, why: '녹이는 물이 용매예요.'),
    ElemSciGameRound(id: 'g5d-9', emoji: '🥤', label: '투명한 설탕물', prompt: '설탕이 다 녹아 투명해진 설탕물은 무엇일까요?', answer: 2, why: '골고루 섞인 것이 용액이에요.'),
    ElemSciGameRound(id: 'g5d-10', emoji: '🌊', label: '바닷물', prompt: '소금이 녹아 골고루 섞인 바닷물은 무엇일까요?', answer: 2, why: '바닷물은 소금이 녹은 용액이에요.'),
    ElemSciGameRound(id: 'g5d-11', emoji: '🍯', label: '꿀물', prompt: '꿀이 다 녹아 고르게 섞인 꿀물은 무엇일까요?', answer: 2, why: '꿀물은 용액이에요.'),
    ElemSciGameRound(id: 'g5d-12', emoji: '🧃', label: '가루 음료', prompt: '가루를 다 녹여 만든 이온 음료는 무엇일까요?', answer: 2, why: '고르게 섞인 음료는 용액이에요.'),
  ],
);

// ------------------------------------------------------------------
// 4단원: 물방울 날씨 탐정 (6판 · 35초 · 이슬/안개/구름)
// ------------------------------------------------------------------

const g5WeatherGame = ElemScienceMiniGame(
  id: 'g5-game-weather',
  kind: ElemSciGameKind.condensation,
  title: '물방울 날씨 탐정',
  intro: '수증기가 응결하면 무엇이 될까요? 35초 안에 여섯 번, 이슬·안개·구름 중 골라요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🌿', '이슬'),
    ElemSciGameOption('🌫️', '안개'),
    ElemSciGameOption('☁️', '구름'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g5w-1', emoji: '🍃', label: '새벽 풀잎 물방울', prompt: '맑은 날 새벽 풀잎 끝에 맺힌 물방울은?', answer: 0, why: '수증기가 풀잎 표면에 응결한 이슬이에요.'),
    ElemSciGameRound(id: 'g5w-2', emoji: '🚗', label: '아침 자동차 유리', prompt: '밤새 밖에 둔 자동차 유리에 맺힌 물방울은?', answer: 0, why: '차가워진 유리에 수증기가 응결했어요.'),
    ElemSciGameRound(id: 'g5w-3', emoji: '🥬', label: '텃밭 배춧잎', prompt: '새벽 텃밭 배춧잎 위에 맺힌 물방울은?', answer: 0, why: '차가운 잎 표면에 생긴 이슬이에요.'),
    ElemSciGameRound(id: 'g5w-4', emoji: '🕸️', label: '아침 거미줄', prompt: '해 뜨기 전 거미줄에 구슬처럼 맺힌 물방울은?', answer: 0, why: '거미줄에 응결한 이슬이에요.'),
    ElemSciGameRound(id: 'g5w-5', emoji: '🏞️', label: '강가의 뿌연 아침', prompt: '아침 강가 땅 가까이 뿌옇게 퍼진 것은?', answer: 1, why: '지표 근처 수증기가 응결한 안개예요.'),
    ElemSciGameRound(id: 'g5w-6', emoji: '🛣️', label: '새벽 도로', prompt: '새벽 도로 위가 뿌예서 앞이 잘 안 보여요. 무엇일까요?', answer: 1, why: '땅 가까이 생긴 안개예요.'),
    ElemSciGameRound(id: 'g5w-7', emoji: '🌉', label: '다리 아래 강물 위', prompt: '다리 아래 강물 위를 하얗게 덮은 것은?', answer: 1, why: '물 위 낮은 곳에 생긴 안개예요.'),
    ElemSciGameRound(id: 'g5w-8', emoji: '🏘️', label: '골목길 뿌연 공기', prompt: '새벽 골목길 땅 가까이 하얗게 낀 것은?', answer: 1, why: '지표 가까이 응결한 안개예요.'),
    ElemSciGameRound(id: 'g5w-9', emoji: '✈️', label: '비행기 창밖', prompt: '비행기 창밖 높은 하늘에 하얗게 떠 있는 것은?', answer: 2, why: '높은 하늘에서 응결한 구름이에요.'),
    ElemSciGameRound(id: 'g5w-10', emoji: '🌧️', label: '비를 뿌리는 하늘', prompt: '하늘 높이 떠서 비를 뿌리는 것은?', answer: 2, why: '물방울이 모인 구름이에요.'),
    ElemSciGameRound(id: 'g5w-11', emoji: '🎈', label: '하늘 높이 오른 공기', prompt: '하늘 높이 올라가 식은 공기 속 수증기가 만든 것은?', answer: 2, why: '높이 올라 식으면 구름이 돼요.'),
    ElemSciGameRound(id: 'g5w-12', emoji: '🏔️', label: '높은 산 위 하늘', prompt: '높은 산꼭대기 위 하늘에 둥실 떠 있는 하얀 것은?', answer: 2, why: '하늘 높이 떠 있는 구름이에요.'),
  ],
);

// ------------------------------------------------------------------
// 5단원: 속력 비교 레이스 (6판 · 35초 · 더 빨라요/더 느려요)
// ------------------------------------------------------------------

const g5SpeedGame = ElemScienceMiniGame(
  id: 'g5-game-speed',
  kind: ElemSciGameKind.speedRace,
  title: '속력 비교 레이스',
  intro: '1초에 5m 달리는 친구와 겨뤄요! 35초 안에 여섯 번, 더 빠른지 느린지 맞혀요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🐇', '더 빨라요'),
    ElemSciGameOption('🐢', '더 느려요'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g5v-1', emoji: '🚲', label: '자전거 · 10초에 100m', prompt: '자전거가 10초에 100m 가요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 0, why: '자전거는 10m/s라 5m/s보다 빨라요.'),
    ElemSciGameRound(id: 'g5v-2', emoji: '🚗', label: '자동차 · 2초에 40m', prompt: '자동차가 2초에 40m 가요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 0, why: '자동차는 20m/s예요.'),
    ElemSciGameRound(id: 'g5v-3', emoji: '🐆', label: '치타 · 1초에 30m', prompt: '치타가 1초에 30m 달려요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 0, why: '치타는 30m/s예요.'),
    ElemSciGameRound(id: 'g5v-4', emoji: '🛴', label: '킥보드 · 4초에 24m', prompt: '킥보드가 4초에 24m 가요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 0, why: '킥보드는 6m/s라 조금 더 빨라요.'),
    ElemSciGameRound(id: 'g5v-5', emoji: '🐎', label: '말 · 3초에 45m', prompt: '말이 3초에 45m 달려요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 0, why: '말은 15m/s예요.'),
    ElemSciGameRound(id: 'g5v-6', emoji: '🚆', label: '기차 · 1초에 50m', prompt: '기차가 1초에 50m 달려요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 0, why: '기차는 50m/s예요.'),
    ElemSciGameRound(id: 'g5v-7', emoji: '🐌', label: '달팽이 · 10초에 1cm', prompt: '달팽이가 10초에 1cm 기어가요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 1, why: '달팽이는 아주 느려요.'),
    ElemSciGameRound(id: 'g5v-8', emoji: '🚶', label: '걷는 사람 · 10초에 10m', prompt: '걷는 사람이 10초에 10m 가요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 1, why: '걷는 사람은 1m/s예요.'),
    ElemSciGameRound(id: 'g5v-9', emoji: '🦆', label: '오리 · 4초에 8m', prompt: '오리가 4초에 8m 헤엄쳐요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 1, why: '오리는 2m/s예요.'),
    ElemSciGameRound(id: 'g5v-10', emoji: '👶', label: '아기 · 5초에 5m', prompt: '아기가 5초에 5m 기어가요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 1, why: '아기는 1m/s예요.'),
    ElemSciGameRound(id: 'g5v-11', emoji: '🐝', label: '꿀벌 · 2초에 8m', prompt: '꿀벌이 2초에 8m 날아요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 1, why: '꿀벌은 4m/s라 조금 느려요.'),
    ElemSciGameRound(id: 'g5v-12', emoji: '🏊', label: '수영 · 10초에 15m', prompt: '수영하는 친구가 10초에 15m 가요. 1초에 5m 달리는 친구보다 빠를까요?', answer: 1, why: '수영은 1.5m/s예요.'),
  ],
);

// ------------------------------------------------------------------
// 6단원: 산성·염기성 분류 실험실 (6판 · 35초 · 산성/염기성)
// ------------------------------------------------------------------

const g5AcidGame = ElemScienceMiniGame(
  id: 'g5-game-acid',
  kind: ElemSciGameKind.acidBase,
  title: '산성·염기성 분류 실험실',
  intro: '붉은 양배추 지시약으로 알아봐요! 35초 안에 여섯 번, 산성인지 염기성인지 맞혀요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🟥', '산성'),
    ElemSciGameOption('🟦', '염기성'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g5x-1', emoji: '🥗', label: '식초', prompt: '샐러드에 뿌리는 식초는 산성일까요, 염기성일까요?', answer: 0, why: '식초는 산성이라 지시약이 붉은색 계열이 돼요.'),
    ElemSciGameRound(id: 'g5x-2', emoji: '🍋', label: '레몬즙', prompt: '새콤한 레몬즙은 산성일까요, 염기성일까요?', answer: 0, why: '레몬즙은 산성이에요.'),
    ElemSciGameRound(id: 'g5x-3', emoji: '🥤', label: '탄산수', prompt: '톡 쏘는 탄산수는 산성일까요, 염기성일까요?', answer: 0, why: '탄산수는 산성이에요.'),
    ElemSciGameRound(id: 'g5x-4', emoji: '🍊', label: '오렌지 주스', prompt: '오렌지 주스는 산성일까요, 염기성일까요?', answer: 0, why: '오렌지 주스는 산성이에요.'),
    ElemSciGameRound(id: 'g5x-5', emoji: '🧪', label: '묽은 염산', prompt: '실험실의 묽은 염산은 산성일까요, 염기성일까요?', answer: 0, why: '묽은 염산은 산성이에요.'),
    ElemSciGameRound(id: 'g5x-6', emoji: '🍎', label: '사과즙', prompt: '새콤한 사과즙은 산성일까요, 염기성일까요?', answer: 0, why: '사과즙은 산성이에요.'),
    ElemSciGameRound(id: 'g5x-7', emoji: '🧼', label: '비눗물', prompt: '손 씻는 비눗물은 산성일까요, 염기성일까요?', answer: 1, why: '비눗물은 염기성이라 지시약이 푸른색 계열이 돼요.'),
    ElemSciGameRound(id: 'g5x-8', emoji: '@beaker', label: '석회수', prompt: '실험실의 맑은 석회수는 산성일까요, 염기성일까요?', answer: 1, why: '석회수는 염기성이에요.'),
    ElemSciGameRound(id: 'g5x-9', emoji: '🧽', label: '유리 세정제', prompt: '창문 닦는 유리 세정제는 산성일까요, 염기성일까요?', answer: 1, why: '유리 세정제는 염기성이에요.'),
    ElemSciGameRound(id: 'g5x-10', emoji: '🧁', label: '베이킹 소다 물', prompt: '베이킹 소다를 녹인 물은 산성일까요, 염기성일까요?', answer: 1, why: '베이킹 소다 물은 염기성이에요.'),
    ElemSciGameRound(id: 'g5x-11', emoji: '🪥', label: '치약 녹인 물', prompt: '치약을 녹인 물은 산성일까요, 염기성일까요?', answer: 1, why: '치약 녹인 물은 염기성이에요.'),
    ElemSciGameRound(id: 'g5x-12', emoji: '⚗️', label: '묽은 수산화 나트륨 용액', prompt: '실험실의 묽은 수산화 나트륨 용액은 산성일까요, 염기성일까요?', answer: 1, why: '수산화 나트륨 용액은 염기성이에요.'),
  ],
);
