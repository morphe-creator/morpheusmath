/// 초3 과학 단원별 미니게임 데이터.
///
/// 여섯 게임 모두 초1·초2와 같은 시간 도전(좌우 2단 45:55 · 제한시간 · 연속 라운드 · S/A/B 등급) 틀에서 돈다.
/// 이모지가 없는 사물(번데기·개구리 알·강낭콩 씨·꼬투리·실로폰·고무줄 등)은 `@소품` 코드로 적고
/// 무대와 보기 단추에서 직접 그린다(elem_sci_boards_g3.dart).
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

// ------------------------------------------------------------------
// 1단원: 용수철저울 무게 재기 (6판 · 35초 · 조금/많이)
// ------------------------------------------------------------------

const g3SpringGame = ElemScienceMiniGame(
  id: 'g3-game-spring',
  kind: ElemSciGameKind.springScale,
  title: '용수철저울 무게 재기',
  intro: '용수철저울에 물건을 매달아 볼까요? 35초 안에 여섯 번, 용수철이 얼마나 늘어날지 맞혀요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🪶', '조금 늘어나요'),
    ElemSciGameOption('🏋️', '많이 늘어나요'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g3f-1', emoji: '🍃', label: '나뭇잎 한 장', prompt: '나뭇잎 한 장을 매달면 용수철은?', answer: 0, why: '나뭇잎은 가벼워서 용수철이 조금 늘어나요.'),
    ElemSciGameRound(id: 'g3f-2', emoji: '📎', label: '클립 하나', prompt: '클립 하나를 매달면 용수철은?', answer: 0, why: '클립은 가벼워서 조금만 늘어나요.'),
    ElemSciGameRound(id: 'g3f-3', emoji: '🏓', label: '탁구공', prompt: '탁구공을 매달면 용수철은?', answer: 0, why: '속이 빈 탁구공은 아주 가벼워요.'),
    ElemSciGameRound(id: 'g3f-4', emoji: '🍬', label: '사탕 하나', prompt: '사탕 하나를 매달면 용수철은?', answer: 0, why: '사탕 하나는 가벼워서 조금 늘어나요.'),
    ElemSciGameRound(id: 'g3f-5', emoji: '🧦', label: '양말 한 짝', prompt: '양말 한 짝을 매달면 용수철은?', answer: 0, why: '양말 한 짝은 가벼워요.'),
    ElemSciGameRound(id: 'g3f-6', emoji: '🎈', label: '바람 넣은 풍선', prompt: '바람 넣은 풍선을 매달면 용수철은?', answer: 0, why: '풍선은 커 보여도 아주 가벼워요.'),
    ElemSciGameRound(id: 'g3f-7', emoji: '🍉', label: '큰 수박', prompt: '큰 수박을 매달면 용수철은?', answer: 1, why: '수박은 무거워서 용수철이 많이 늘어나요.'),
    ElemSciGameRound(id: 'g3f-8', emoji: '🧱', label: '벽돌', prompt: '벽돌을 매달면 용수철은?', answer: 1, why: '벽돌은 무거워서 많이 늘어나요.'),
    ElemSciGameRound(id: 'g3f-9', emoji: '📚', label: '두꺼운 책 묶음', prompt: '두꺼운 책 묶음을 매달면 용수철은?', answer: 1, why: '책을 여러 권 묶으면 무거워요.'),
    ElemSciGameRound(id: 'g3f-10', emoji: '🎳', label: '볼링공', prompt: '볼링공을 매달면 용수철은?', answer: 1, why: '볼링공은 작아도 아주 무거워요.'),
    ElemSciGameRound(id: 'g3f-11', emoji: '🪣', label: '물 가득한 양동이', prompt: '물이 가득한 양동이를 매달면 용수철은?', answer: 1, why: '물이 가득하면 양동이가 무거워져요.'),
    ElemSciGameRound(id: 'g3f-12', emoji: '🎃', label: '커다란 호박', prompt: '커다란 호박을 매달면 용수철은?', answer: 1, why: '커다란 호박은 무거워서 많이 늘어나요.'),
  ],
);

// ------------------------------------------------------------------
// 2단원: 동물 적응 탐험대 (6판 · 35초 · 물속/사막/극지방)
// ------------------------------------------------------------------

const g3AdaptGame = ElemScienceMiniGame(
  id: 'g3-game-adapt',
  kind: ElemSciGameKind.animalAdapt,
  title: '동물 적응 탐험대',
  intro: '동물들이 고향을 찾아요. 35초 안에 여섯 번, 생김새를 보고 알맞은 곳으로 보내 줘요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🌊', '물속'),
    ElemSciGameOption('🏜️', '사막'),
    ElemSciGameOption('❄️', '극지방'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g3a-1', emoji: '🐟', label: '붕어', prompt: '지느러미와 아가미가 있는 붕어는?', answer: 0, why: '붕어는 아가미로 숨 쉬며 물속에 살아요.'),
    ElemSciGameRound(id: 'g3a-2', emoji: '🐙', label: '문어', prompt: '빨판 달린 다리로 바위에 붙는 문어는?', answer: 0, why: '문어는 바닷속 바위틈에 살아요.'),
    ElemSciGameRound(id: 'g3a-3', emoji: '🦈', label: '상어', prompt: '매끈한 몸으로 빠르게 헤엄치는 상어는?', answer: 0, why: '매끈한 몸은 물속에서 빠르게 나아가요.'),
    ElemSciGameRound(id: 'g3a-4', emoji: '🐠', label: '열대어', prompt: '지느러미를 살랑이는 열대어는?', answer: 0, why: '열대어는 따뜻한 바닷속에 살아요.'),
    ElemSciGameRound(id: 'g3a-5', emoji: '🐪', label: '낙타', prompt: '혹이 있고 속눈썹이 긴 낙타는?', answer: 1, why: '낙타는 모래바람과 더위를 잘 견뎌요.'),
    ElemSciGameRound(id: 'g3a-6', emoji: '🦎', label: '사막 도마뱀', prompt: '뜨거운 모래 위를 재빨리 달리는 도마뱀은?', answer: 1, why: '사막 도마뱀은 더위를 피해 모래 속에 숨어요.'),
    ElemSciGameRound(id: 'g3a-7', emoji: '🦂', label: '전갈', prompt: '낮에는 숨고 밤에 나오는 전갈은?', answer: 1, why: '전갈은 더운 낮을 피해 밤에 움직여요.'),
    ElemSciGameRound(id: 'g3a-8', emoji: '🐍', label: '사막 뱀', prompt: '모래 위를 옆으로 미끄러지는 뱀은?', answer: 1, why: '옆으로 미끄러지면 뜨거운 모래에 덜 닿아요.'),
    ElemSciGameRound(id: 'g3a-9', emoji: '🐻‍❄️', label: '북극곰', prompt: '털과 지방이 두꺼운 북극곰은?', answer: 2, why: '두꺼운 털과 지방이 추위를 막아 줘요.'),
    ElemSciGameRound(id: 'g3a-10', emoji: '🐧', label: '황제펭귄', prompt: '빽빽한 깃털로 추위를 견디는 펭귄은?', answer: 2, why: '펭귄은 얼음이 많은 남극에 살아요.'),
    ElemSciGameRound(id: 'g3a-11', emoji: '🦌', label: '순록', prompt: '털이 빽빽하고 넓은 발굽이 있는 순록은?', answer: 2, why: '넓은 발굽은 눈 위를 걷기 좋아요.'),
    ElemSciGameRound(id: 'g3a-12', emoji: '🦊', label: '북극여우', prompt: '겨울에 털이 하얗게 바뀌는 여우는?', answer: 2, why: '하얀 털은 눈밭에서 몸을 숨기기 좋아요.'),
  ],
);

// ------------------------------------------------------------------
// 3단원: 식물 고향 찾기 (6판 · 35초 · 들과 산/물가와 물속/사막)
// ------------------------------------------------------------------

const g3PlantPlaceGame = ElemScienceMiniGame(
  id: 'g3-game-plantplace',
  kind: ElemSciGameKind.plantPlace,
  title: '식물 고향 찾기',
  intro: '식물 화분이 고향을 찾아요. 35초 안에 여섯 번, 식물이 사는 곳을 골라 심어 줘요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🌳', '들과 산'),
    ElemSciGameOption('💧', '물가와 물속'),
    ElemSciGameOption('🏜️', '사막'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g3p-1', emoji: '🌼', label: '민들레', prompt: '길가에 노랗게 피는 민들레의 고향은?', answer: 0, why: '민들레는 들과 길가에서 자라요.'),
    ElemSciGameRound(id: 'g3p-2', emoji: '🍀', label: '토끼풀', prompt: '잎이 세 장씩 모여 나는 토끼풀의 고향은?', answer: 0, why: '토끼풀은 들판 풀밭에서 자라요.'),
    ElemSciGameRound(id: 'g3p-3', emoji: '🌲', label: '소나무', prompt: '바늘잎을 가진 소나무의 고향은?', answer: 0, why: '소나무는 산에서 많이 자라요.'),
    ElemSciGameRound(id: 'g3p-4', emoji: '🍁', label: '단풍나무', prompt: '가을에 잎이 붉게 물드는 단풍나무의 고향은?', answer: 0, why: '단풍나무는 산에서 자라요.'),
    ElemSciGameRound(id: 'g3p-5', emoji: '🌿', label: '부레옥잠', prompt: '잎자루가 볼록한 부레옥잠의 고향은?', answer: 1, why: '부레옥잠은 물 위에 떠서 살아요.'),
    ElemSciGameRound(id: 'g3p-6', emoji: '🌺', label: '연꽃', prompt: '넓은 잎이 물 위에 뜨는 연꽃의 고향은?', answer: 1, why: '연꽃은 연못 바닥 흙에 뿌리를 내려요.'),
    ElemSciGameRound(id: 'g3p-7', emoji: '🌾', label: '갈대', prompt: '키가 크고 줄기가 단단한 갈대의 고향은?', answer: 1, why: '갈대는 물가 진흙에서 자라요.'),
    ElemSciGameRound(id: 'g3p-8', emoji: '🍃', label: '개구리밥', prompt: '작은 잎이 물 위에 동동 뜨는 개구리밥의 고향은?', answer: 1, why: '개구리밥은 연못 물 위에 떠서 살아요.'),
    ElemSciGameRound(id: 'g3p-9', emoji: '🌵', label: '선인장', prompt: '굵은 줄기에 물을 모으는 선인장의 고향은?', answer: 2, why: '선인장은 비가 적은 사막에서 살아요.'),
    ElemSciGameRound(id: 'g3p-10', emoji: '🪴', label: '알로에', prompt: '두꺼운 잎에 물을 저장하는 알로에의 고향은?', answer: 2, why: '알로에는 덥고 마른 곳에서 잘 자라요.'),
    ElemSciGameRound(id: 'g3p-11', emoji: '🌴', label: '대추야자', prompt: '사막의 샘 곁에서 자라는 대추야자의 고향은?', answer: 2, why: '대추야자는 사막의 오아시스 곁에 자라요.'),
    ElemSciGameRound(id: 'g3p-12', emoji: '🌱', label: '용설란', prompt: '잎이 두껍고 끝이 뾰족한 용설란의 고향은?', answer: 2, why: '용설란은 두꺼운 잎으로 가뭄을 견뎌요.'),
  ],
);

// ------------------------------------------------------------------
// 4단원: 한살이 다음 모습 찾기 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const g3LifeOrderGame = ElemScienceMiniGame(
  id: 'g3-game-lifeorder',
  kind: ElemSciGameKind.lifeOrder,
  title: '한살이 다음 모습 찾기',
  intro: '생물이 쑥쑥 자라요! 30초 안에 다섯 번, 지금 모습 다음에 올 모습을 찾아요.',
  roundsPerPlay: 5,
  balanceAnswers: true,
  rounds: [
    ElemSciGameRound(id: 'g3l-1', emoji: '@cabbageegg', label: '배추흰나비 알', prompt: '배추흰나비 알 다음 모습은?', answer: 0, why: '알에서 작은 애벌레가 나와요.', options: [
      ElemSciGameOption('🐛', '애벌레'),
      ElemSciGameOption('🦋', '어른 나비'),
      ElemSciGameOption('@pupa', '번데기'),
    ]),
    ElemSciGameRound(id: 'g3l-2', emoji: '🐛', label: '다 자란 애벌레', prompt: '다 자란 애벌레 다음 모습은?', answer: 0, why: '다 자란 애벌레는 번데기가 돼요.', options: [
      ElemSciGameOption('@pupa', '번데기'),
      ElemSciGameOption('@cabbageegg', '알'),
      ElemSciGameOption('🐸', '개구리'),
    ]),
    ElemSciGameRound(id: 'g3l-3', emoji: '@pupa', label: '배추흰나비 번데기', prompt: '배추흰나비 번데기 다음 모습은?', answer: 0, why: '번데기에서 배추흰나비가 나와요.', options: [
      ElemSciGameOption('🦋', '배추흰나비'),
      ElemSciGameOption('🐛', '애벌레'),
      ElemSciGameOption('🐝', '꿀벌'),
    ]),
    ElemSciGameRound(id: 'g3l-4', emoji: '@frogeggs', label: '개구리 알 덩어리', prompt: '개구리 알 덩어리 다음 모습은?', answer: 0, why: '개구리 알에서 올챙이가 나와요.', options: [
      ElemSciGameOption('@tadpole', '올챙이'),
      ElemSciGameOption('🐸', '개구리'),
      ElemSciGameOption('🐟', '송사리'),
    ]),
    ElemSciGameRound(id: 'g3l-5', emoji: '@tadpole', label: '앞다리까지 나온 올챙이', prompt: '앞다리까지 나온 올챙이 다음 모습은?', answer: 0, why: '꼬리가 없어지면 개구리가 돼요.', options: [
      ElemSciGameOption('🐸', '꼬리 없는 개구리'),
      ElemSciGameOption('@frogeggs', '개구리 알'),
      ElemSciGameOption('🐟', '물고기'),
    ]),
    ElemSciGameRound(id: 'g3l-6', emoji: '@bean', label: '강낭콩 씨', prompt: '흙에 심은 강낭콩 씨 다음 모습은?', answer: 0, why: '씨에서 뿌리가 나오고 싹이 터요.', options: [
      ElemSciGameOption('🌱', '떡잎 싹'),
      ElemSciGameOption('@beanpod', '꼬투리'),
      ElemSciGameOption('🌸', '꽃'),
    ]),
    ElemSciGameRound(id: 'g3l-7', emoji: '🌱', label: '강낭콩 떡잎', prompt: '떡잎이 나온 강낭콩 다음 모습은?', answer: 0, why: '떡잎 사이로 본잎이 나와요.', options: [
      ElemSciGameOption('🌿', '본잎 난 줄기'),
      ElemSciGameOption('@bean', '씨'),
      ElemSciGameOption('@beanpod', '꼬투리'),
    ]),
    ElemSciGameRound(id: 'g3l-8', emoji: '🌸', label: '강낭콩 꽃', prompt: '강낭콩 꽃이 진 다음 모습은?', answer: 0, why: '꽃이 지면 꼬투리가 생겨요.', options: [
      ElemSciGameOption('@beanpod', '꼬투리'),
      ElemSciGameOption('🌱', '떡잎'),
      ElemSciGameOption('🍂', '낙엽'),
    ]),
    ElemSciGameRound(id: 'g3l-9', emoji: '🥚', label: '닭이 품은 알', prompt: '닭이 품은 알 다음 모습은?', answer: 0, why: '따뜻하게 품은 알에서 병아리가 나와요.', options: [
      ElemSciGameOption('🐣', '병아리'),
      ElemSciGameOption('🐔', '어른 닭'),
      ElemSciGameOption('🐛', '애벌레'),
    ]),
    ElemSciGameRound(id: 'g3l-10', emoji: '🐥', label: '병아리', prompt: '먹이를 먹고 자라는 병아리 다음 모습은?', answer: 0, why: '병아리는 자라서 어른 닭이 돼요.', options: [
      ElemSciGameOption('🐔', '어른 닭'),
      ElemSciGameOption('🥚', '알'),
      ElemSciGameOption('🦆', '오리'),
    ]),
  ],
);

// ------------------------------------------------------------------
// 5단원: 고체·액체·기체 분류 상자 (6판 · 35초 · 고체/액체/기체)
// ------------------------------------------------------------------

const g3MatterGame = ElemScienceMiniGame(
  id: 'g3-game-matter',
  kind: ElemSciGameKind.matterState,
  title: '고체·액체·기체 분류 상자',
  intro: '물질 상자를 정리해요. 35초 안에 여섯 번, 고체·액체·기체 상자에 나눠 담아요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🧱', '고체'),
    ElemSciGameOption('💧', '액체'),
    ElemSciGameOption('💨', '기체'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g3m-1', emoji: '🪨', label: '돌멩이', prompt: '단단한 돌멩이는 어느 상자일까요?', answer: 0, why: '돌멩이는 모양이 일정한 고체예요.'),
    ElemSciGameRound(id: 'g3m-2', emoji: '✏️', label: '연필', prompt: '필통 속 연필은 어느 상자일까요?', answer: 0, why: '연필은 모양과 크기가 그대로인 고체예요.'),
    ElemSciGameRound(id: 'g3m-3', emoji: '🧊', label: '얼음 조각', prompt: '꽁꽁 언 얼음 조각은 어느 상자일까요?', answer: 0, why: '얼음은 모양이 일정한 고체예요.'),
    ElemSciGameRound(id: 'g3m-4', emoji: '🪙', label: '동전', prompt: '반짝이는 동전은 어느 상자일까요?', answer: 0, why: '동전은 단단한 고체예요.'),
    ElemSciGameRound(id: 'g3m-5', emoji: '🥛', label: '우유', prompt: '컵에 따른 우유는 어느 상자일까요?', answer: 1, why: '우유는 그릇 모양을 따라 바뀌는 액체예요.'),
    ElemSciGameRound(id: 'g3m-6', emoji: '🧃', label: '주스', prompt: '병에 든 주스는 어느 상자일까요?', answer: 1, why: '주스는 흐르는 액체예요.'),
    ElemSciGameRound(id: 'g3m-7', emoji: '🍯', label: '꿀', prompt: '천천히 흐르는 꿀은 어느 상자일까요?', answer: 1, why: '꿀은 천천히 흐르는 액체예요.'),
    ElemSciGameRound(id: 'g3m-8', emoji: '🫖', label: '보리차', prompt: '주전자 속 보리차는 어느 상자일까요?', answer: 1, why: '보리차는 주전자 모양을 따라 담긴 액체예요.'),
    ElemSciGameRound(id: 'g3m-9', emoji: '🎈', label: '풍선 속 공기', prompt: '풍선을 부풀린 공기는 어느 상자일까요?', answer: 2, why: '공기는 눈에 안 보이는 기체예요.'),
    ElemSciGameRound(id: 'g3m-10', emoji: '🛟', label: '튜브 속 공기', prompt: '튜브를 빵빵하게 채운 공기는 어느 상자일까요?', answer: 2, why: '튜브 속 공기는 기체예요.'),
    ElemSciGameRound(id: 'g3m-11', emoji: '⚽', label: '축구공 속 공기', prompt: '축구공 속을 채운 공기는 어느 상자일까요?', answer: 2, why: '공 속 공기도 기체예요.'),
    ElemSciGameRound(id: 'g3m-12', emoji: '♨️', label: '수증기', prompt: '끓는 물에서 나온 수증기는 어느 상자일까요?', answer: 2, why: '수증기는 눈에 안 보이는 기체예요.'),
  ],
);

// ------------------------------------------------------------------
// 6단원: 높은 소리 낮은 소리 탐정 (6판 · 35초 · 높은/낮은)
// ------------------------------------------------------------------

const g3PitchGame = ElemScienceMiniGame(
  id: 'g3-game-pitch',
  kind: ElemSciGameKind.soundPitch,
  title: '높은 소리 낮은 소리 탐정',
  intro: '음악실에 소리 탐정이 떴어요! 35초 안에 여섯 번, 높은 소리인지 낮은 소리인지 맞혀요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🔼', '높은 소리'),
    ElemSciGameOption('🔽', '낮은 소리'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g3s-1', emoji: '@xylo', label: '짧은 실로폰 막대', prompt: '실로폰의 가장 짧은 막대를 쳐요.', answer: 0, why: '짧은 막대는 높은 소리가 나요.'),
    ElemSciGameRound(id: 'g3s-2', emoji: '@band', label: '팽팽한 고무줄', prompt: '팽팽하게 당긴 고무줄을 튕겨요.', answer: 0, why: '팽팽할수록 높은 소리가 나요.'),
    ElemSciGameRound(id: 'g3s-3', emoji: '🐤', label: '병아리 소리', prompt: '병아리가 삐약삐약 울어요.', answer: 0, why: '병아리 울음은 높은 소리예요.'),
    ElemSciGameRound(id: 'g3s-4', emoji: '🎻', label: '바이올린', prompt: '바이올린의 가는 줄을 켜요.', answer: 0, why: '가는 줄은 높은 소리가 나요.'),
    ElemSciGameRound(id: 'g3s-5', emoji: '🥁', label: '작은북', prompt: '작은북을 통통 쳐요.', answer: 0, why: '작은북은 큰북보다 높은 소리가 나요.'),
    ElemSciGameRound(id: 'g3s-6', emoji: '🐭', label: '생쥐 소리', prompt: '생쥐가 찍찍 울어요.', answer: 0, why: '작은 생쥐는 높은 소리를 내요.'),
    ElemSciGameRound(id: 'g3s-7', emoji: '@xylo', label: '긴 실로폰 막대', prompt: '실로폰의 가장 긴 막대를 쳐요.', answer: 1, why: '긴 막대는 낮은 소리가 나요.'),
    ElemSciGameRound(id: 'g3s-8', emoji: '@band', label: '느슨한 고무줄', prompt: '느슨하게 걸린 고무줄을 튕겨요.', answer: 1, why: '느슨할수록 낮은 소리가 나요.'),
    ElemSciGameRound(id: 'g3s-9', emoji: '🐘', label: '코끼리 소리', prompt: '커다란 코끼리가 우우 울어요.', answer: 1, why: '코끼리 울음은 낮은 소리예요.'),
    ElemSciGameRound(id: 'g3s-10', emoji: '🪘', label: '큰북', prompt: '커다란 큰북을 둥둥 쳐요.', answer: 1, why: '큰북은 작은북보다 낮은 소리가 나요.'),
    ElemSciGameRound(id: 'g3s-11', emoji: '🐄', label: '소 울음', prompt: '소가 음매 하고 울어요.', answer: 1, why: '소 울음은 굵고 낮은 소리예요.'),
    ElemSciGameRound(id: 'g3s-12', emoji: '🚢', label: '뱃고동', prompt: '항구에서 뱃고동이 부웅 울려요.', answer: 1, why: '뱃고동은 굵고 낮은 소리예요.'),
  ],
);
