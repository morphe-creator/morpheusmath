/// 초2 기초 과학 단원별 미니게임 데이터.
///
/// 모두 초1과 같은 시간 도전(좌우 2단 · 제한시간 · 연속 라운드 · S/A/B 등급) 틀에서 돈다.
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

/// 올챙이처럼 알맞은 이모지가 없는 아기 동물은 무대에서 직접 그린다.
const kElemSciTadpole = 'tadpole';

// ------------------------------------------------------------------
// 1단원: 자석 낚시 놀이 (6판 · 35초 · 붙어요/안 붙어요)
// ------------------------------------------------------------------

const g2MagnetGame = ElemScienceMiniGame(
  id: 'g2-game-magnet',
  kind: ElemSciGameKind.magnet,
  title: '자석 낚시 놀이',
  intro: '자석 낚싯대로 장난감 상자를 낚아 볼까요? 35초 안에 여섯 번, 철컥 붙을지 맞혀요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🧲', '철컥 붙어요'),
    ElemSciGameOption('🚫', '안 붙어요'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g2m-1', emoji: '📎', label: '클립', prompt: '클립은 자석에 붙을까요?', answer: 0, why: '클립은 철로 만들어서 철컥 붙어요.'),
    ElemSciGameRound(id: 'g2m-2', emoji: '🔩', label: '쇠 나사', prompt: '쇠 나사는 자석에 붙을까요?', answer: 0, why: '쇠 나사는 철이라서 자석에 붙어요.'),
    ElemSciGameRound(id: 'g2m-3', emoji: '📌', label: '압정', prompt: '압정은 자석에 붙을까요?', answer: 0, why: '압정의 뾰족한 침은 철이라서 붙어요.'),
    ElemSciGameRound(id: 'g2m-4', emoji: '🧷', label: '옷핀', prompt: '옷핀은 자석에 붙을까요?', answer: 0, why: '옷핀은 철로 만들어서 철컥 붙어요.'),
    ElemSciGameRound(id: 'g2m-5', emoji: '⛓️', label: '쇠사슬', prompt: '쇠사슬은 자석에 붙을까요?', answer: 0, why: '쇠사슬은 철이라서 줄줄이 붙어요.'),
    ElemSciGameRound(id: 'g2m-6', emoji: '🔧', label: '쇠 스패너', prompt: '쇠 스패너는 자석에 붙을까요?', answer: 0, why: '쇠로 된 공구는 자석에 붙어요.'),
    ElemSciGameRound(id: 'g2m-7', emoji: '✏️', label: '나무 연필', prompt: '나무 연필은 자석에 붙을까요?', answer: 1, why: '나무는 자석에 붙지 않아요.'),
    ElemSciGameRound(id: 'g2m-8', emoji: '🧽', label: '스펀지', prompt: '스펀지는 자석에 붙을까요?', answer: 1, why: '스펀지는 철이 아니라서 붙지 않아요.'),
    ElemSciGameRound(id: 'g2m-9', emoji: '🎈', label: '풍선', prompt: '풍선은 자석에 붙을까요?', answer: 1, why: '고무 풍선은 자석에 붙지 않아요.'),
    ElemSciGameRound(id: 'g2m-10', emoji: '🧸', label: '곰 인형', prompt: '곰 인형은 자석에 붙을까요?', answer: 1, why: '천과 솜은 자석에 붙지 않아요.'),
    ElemSciGameRound(id: 'g2m-11', emoji: '📄', label: '종이', prompt: '종이는 자석에 붙을까요?', answer: 1, why: '종이는 자석에 붙지 않아요.'),
    ElemSciGameRound(id: 'g2m-12', emoji: '🥢', label: '나무젓가락', prompt: '나무젓가락은 자석에 붙을까요?', answer: 1, why: '나무젓가락은 나무라서 붙지 않아요.'),
  ],
);

// ------------------------------------------------------------------
// 2단원: 놀이터 밀기·당기기 대장 (6판 · 35초 · 밀어요/당겨요)
// ------------------------------------------------------------------

const g2PushPullGame = ElemScienceMiniGame(
  id: 'g2-game-push',
  kind: ElemSciGameKind.pushPull,
  title: '놀이터 밀기·당기기 대장',
  intro: '놀이터와 집에서 힘을 써 볼까요? 35초 안에 여섯 번, 밀기인지 당기기인지 골라요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('✋', '밀어요'),
    ElemSciGameOption('🪢', '당겨요'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g2p-1', emoji: '🛒', label: '쇼핑 카트', prompt: '쇼핑 카트를 앞으로 보내요.', answer: 0, why: '카트는 앞으로 밀어서 움직여요.'),
    ElemSciGameRound(id: 'g2p-2', emoji: '🔘', label: '엘리베이터 단추', prompt: '엘리베이터 단추를 꾹 눌러요.', answer: 0, why: '누르는 것은 미는 힘이에요.'),
    ElemSciGameRound(id: 'g2p-3', emoji: '🎳', label: '볼링공', prompt: '볼링공을 굴려 핀을 쓰러뜨려요.', answer: 0, why: '공을 앞으로 밀어서 굴려요.'),
    ElemSciGameRound(id: 'g2p-4', emoji: '🧱', label: '블록 탑', prompt: '손가락으로 블록 탑을 톡 넘어뜨려요.', answer: 0, why: '손가락으로 밀어서 넘어뜨려요.'),
    ElemSciGameRound(id: 'g2p-5', emoji: '🛷', label: '눈썰매', prompt: '눈썰매 탄 동생을 뒤에서 보내 줘요.', answer: 0, why: '뒤에서 앞으로 밀어 주면 썰매가 나가요.'),
    ElemSciGameRound(id: 'g2p-6', emoji: '⚽', label: '축구공', prompt: '발로 축구공을 뻥 차요.', answer: 0, why: '공을 발로 밀어 내는 힘이에요.'),
    ElemSciGameRound(id: 'g2p-7', emoji: '🗄️', label: '책상 서랍', prompt: '닫힌 책상 서랍을 열어요.', answer: 1, why: '서랍은 내 쪽으로 당겨서 열어요.'),
    ElemSciGameRound(id: 'g2p-8', emoji: '🥕', label: '밭의 당근', prompt: '밭에서 당근을 쑥 뽑아요.', answer: 1, why: '당근은 위로 당겨서 뽑아요.'),
    ElemSciGameRound(id: 'g2p-9', emoji: '🧻', label: '화장지', prompt: '화장지를 한 칸 뽑아요.', answer: 1, why: '화장지는 내 쪽으로 당겨서 뽑아요.'),
    ElemSciGameRound(id: 'g2p-10', emoji: '🐕', label: '산책 줄', prompt: '멈춘 강아지를 줄로 데려와요.', answer: 1, why: '줄을 내 쪽으로 당기면 강아지가 따라와요.'),
    ElemSciGameRound(id: 'g2p-11', emoji: '🎣', label: '낚싯줄', prompt: '물고기가 문 낚싯줄을 감아올려요.', answer: 1, why: '낚싯줄을 내 쪽으로 당겨요.'),
    ElemSciGameRound(id: 'g2p-12', emoji: '🎒', label: '가방 지퍼', prompt: '가방 지퍼를 쭉 열어요.', answer: 1, why: '지퍼 손잡이를 당겨서 열어요.'),
  ],
);

// ------------------------------------------------------------------
// 3단원: 얼음·물·수증기 변신 부엌 (6판 · 35초 · 3가지 모습)
// ------------------------------------------------------------------

const g2WaterGame = ElemScienceMiniGame(
  id: 'g2-game-water',
  kind: ElemSciGameKind.waterForms,
  title: '얼음·물·수증기 변신 부엌',
  intro: '부엌에서 물이 변신해요! 35초 안에 여섯 번, 물이 어떤 모습이 될지 골라요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🧊', '얼음'),
    ElemSciGameOption('💧', '물'),
    ElemSciGameOption('♨️', '수증기'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g2w-1', emoji: '❄️', label: '냉동실 얼음틀', prompt: '얼음틀의 물을 냉동실에 넣으면?', answer: 0, why: '아주 차가워지면 물이 꽁꽁 얼어 얼음이 돼요.'),
    ElemSciGameRound(id: 'g2w-2', emoji: '⛄', label: '추운 겨울 연못', prompt: '추운 겨울, 연못 물은 무엇이 될까요?', answer: 0, why: '추운 겨울에는 연못 물이 얼어요.'),
    ElemSciGameRound(id: 'g2w-3', emoji: '🧃', label: '주스 얼리기', prompt: '주스를 냉동실에 하룻밤 두면?', answer: 0, why: '물이 든 주스도 얼면 딱딱한 얼음이 돼요.'),
    ElemSciGameRound(id: 'g2w-4', emoji: '🌨️', label: '처마 끝 고드름', prompt: '겨울밤 처마 끝 물방울은 무엇이 될까요?', answer: 0, why: '추운 밤에 물이 얼어 고드름이 돼요.'),
    ElemSciGameRound(id: 'g2w-5', emoji: '🥤', label: '컵 속 얼음', prompt: '얼음을 따뜻한 방에 두면?', answer: 1, why: '얼음이 녹아 물이 돼요.'),
    ElemSciGameRound(id: 'g2w-6', emoji: '☀️', label: '햇볕 아래 눈사람', prompt: '햇볕에 눈사람이 녹으면 무엇이 될까요?', answer: 1, why: '눈과 얼음이 녹으면 물이 돼요.'),
    ElemSciGameRound(id: 'g2w-7', emoji: '🍧', label: '오래 둔 빙수', prompt: '빙수 그릇을 오래 두면 얼음은?', answer: 1, why: '빙수 얼음이 녹아 물이 돼요.'),
    ElemSciGameRound(id: 'g2w-8', emoji: '🖐️', label: '손바닥 위 얼음', prompt: '얼음을 손바닥에 올려 두면?', answer: 1, why: '손의 따뜻함에 얼음이 녹아 물이 돼요.'),
    ElemSciGameRound(id: 'g2w-9', emoji: '🍲', label: '끓는 냄비', prompt: '냄비 물이 보글보글 끓으면?', answer: 2, why: '물이 끓으면 수증기가 되어 날아가요.'),
    ElemSciGameRound(id: 'g2w-10', emoji: '👕', label: '마른 빨래', prompt: '젖은 빨래가 마르면 물은 무엇이 될까요?', answer: 2, why: '빨래 속 물이 수증기가 되어 날아갔어요.'),
    ElemSciGameRound(id: 'g2w-11', emoji: '🌤️', label: '마른 웅덩이', prompt: '웅덩이가 햇볕에 마르면 물은?', answer: 2, why: '웅덩이 물이 수증기가 되어 날아갔어요.'),
    ElemSciGameRound(id: 'g2w-12', emoji: '🫖', label: '줄어든 주전자 물', prompt: '주전자 물이 끓어 줄었어요. 물은?', answer: 2, why: '끓는 물은 수증기가 되어 날아가 줄어요.'),
  ],
);

// ------------------------------------------------------------------
// 4단원: 새싹 화분 키우기 (5판 · 30초 · 물/햇빛/큰 화분)
// ------------------------------------------------------------------

const g2PlantGame = ElemScienceMiniGame(
  id: 'g2-game-plant',
  kind: ElemSciGameKind.plantCare,
  title: '새싹 화분 키우기',
  intro: '강낭콩 화분이 도움을 기다려요. 30초 안에 다섯 번, 꼭 필요한 돌봄을 골라 꽃을 피워요.',
  roundsPerPlay: 5,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('💧', '물 주기'),
    ElemSciGameOption('☀️', '햇빛 쬐기'),
    ElemSciGameOption('🪴', '큰 화분으로'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g2c-1', emoji: '🏜️', label: '바싹 마른 흙', prompt: '흙이 바싹 말라 갈라졌어요.', answer: 0, why: '마른 흙에는 물을 줘요.'),
    ElemSciGameRound(id: 'g2c-2', emoji: '🥀', label: '축 처진 잎', prompt: '흙이 마르고 잎이 축 처졌어요.', answer: 0, why: '물이 모자라면 잎이 처져요. 물을 줘요.'),
    ElemSciGameRound(id: 'g2c-3', emoji: '🧳', label: '여행 다녀온 날', prompt: '일주일 동안 물을 못 줬어요.', answer: 0, why: '오래 목말랐으니 물을 줘요.'),
    ElemSciGameRound(id: 'g2c-4', emoji: '🌰', label: '막 심은 씨앗', prompt: '씨앗을 심었는데 흙이 말랐어요.', answer: 0, why: '씨앗이 싹 트려면 물이 필요해요.'),
    ElemSciGameRound(id: 'g2c-5', emoji: '🌑', label: '깜깜한 창고', prompt: '화분을 깜깜한 창고에 두었어요.', answer: 1, why: '식물은 햇빛을 받아야 잘 자라요.'),
    ElemSciGameRound(id: 'g2c-6', emoji: '🍂', label: '노래진 잎', prompt: '그늘에만 있어서 잎이 노래졌어요.', answer: 1, why: '햇빛을 받으면 잎이 다시 초록으로 자라요.'),
    ElemSciGameRound(id: 'g2c-7', emoji: '🪟', label: '커튼 닫힌 방', prompt: '커튼을 며칠째 닫아 두었어요.', answer: 1, why: '커튼을 열어 햇빛을 쬐어 줘요.'),
    ElemSciGameRound(id: 'g2c-8', emoji: '🌿', label: '삐져나온 뿌리', prompt: '뿌리가 화분 밑 구멍으로 나왔어요.', answer: 2, why: '뿌리가 뻗을 자리가 없어요. 큰 화분으로 옮겨요.'),
    ElemSciGameRound(id: 'g2c-9', emoji: '📏', label: '훌쩍 큰 강낭콩', prompt: '식물이 커서 화분이 비좁아요.', answer: 2, why: '큰 화분으로 옮기면 뿌리가 넓게 뻗어요.'),
    ElemSciGameRound(id: 'g2c-10', emoji: '🌳', label: '자꾸 넘어지는 화분', prompt: '식물이 커서 작은 화분이 자꾸 넘어져요.', answer: 2, why: '큰 화분이 식물을 튼튼하게 받쳐 줘요.'),
  ],
);

// ------------------------------------------------------------------
// 5단원: 동물 집 찾아 주기 (6판 · 35초 · 땅 위/땅속/물속)
// ------------------------------------------------------------------

const g2HabitatGame = ElemScienceMiniGame(
  id: 'g2-game-habitat',
  kind: ElemSciGameKind.habitat,
  title: '동물 집 찾아 주기',
  intro: '길 잃은 동물들이 집을 찾아요. 35초 안에 여섯 마리를 땅 위, 땅속, 물속 집으로 보내 줘요.',
  roundsPerPlay: 6,
  balanceAnswers: true,
  options: [
    ElemSciGameOption('🌳', '땅 위'),
    ElemSciGameOption('🕳️', '땅속'),
    ElemSciGameOption('🌊', '물속'),
  ],
  rounds: [
    ElemSciGameRound(id: 'g2h-1', emoji: '🐇', label: '토끼', prompt: '토끼는 어디에 살까요?', answer: 0, why: '토끼는 땅 위를 깡충깡충 뛰어다녀요.'),
    ElemSciGameRound(id: 'g2h-2', emoji: '🐿️', label: '다람쥐', prompt: '다람쥐는 어디에 살까요?', answer: 0, why: '다람쥐는 땅 위에서 나무를 타며 살아요.'),
    ElemSciGameRound(id: 'g2h-3', emoji: '🐄', label: '소', prompt: '소는 어디에 살까요?', answer: 0, why: '소는 네 다리로 땅 위를 걸어 다녀요.'),
    ElemSciGameRound(id: 'g2h-4', emoji: '🦌', label: '사슴', prompt: '사슴은 어디에 살까요?', answer: 0, why: '사슴은 숲속 땅 위를 뛰어다녀요.'),
    ElemSciGameRound(id: 'g2h-5', emoji: '🪱', label: '지렁이', prompt: '지렁이는 어디에 살까요?', answer: 1, why: '지렁이는 촉촉한 땅속에서 살아요.'),
    ElemSciGameRound(id: 'g2h-6', emoji: '🐜', label: '개미', prompt: '개미는 어디에 집을 지을까요?', answer: 1, why: '개미는 땅속에 굴을 파고 집을 지어요.'),
    ElemSciGameRound(id: 'g2h-7', emoji: '🦡', label: '오소리', prompt: '오소리는 어디에 살까요?', answer: 1, why: '오소리는 땅속에 굴을 파고 살아요.'),
    ElemSciGameRound(id: 'g2h-8', emoji: '🦗', label: '땅강아지', prompt: '땅강아지는 어디에 살까요?', answer: 1, why: '땅강아지는 앞발로 땅속에 굴을 파요.'),
    ElemSciGameRound(id: 'g2h-9', emoji: '🐟', label: '붕어', prompt: '붕어는 어디에 살까요?', answer: 2, why: '붕어는 지느러미로 물속을 헤엄쳐요.'),
    ElemSciGameRound(id: 'g2h-10', emoji: '🐙', label: '문어', prompt: '문어는 어디에 살까요?', answer: 2, why: '문어는 바닷속에서 살아요.'),
    ElemSciGameRound(id: 'g2h-11', emoji: '🐋', label: '고래', prompt: '고래는 어디에 살까요?', answer: 2, why: '고래는 넓은 바닷속을 헤엄쳐요.'),
    ElemSciGameRound(id: 'g2h-12', emoji: '🐡', label: '복어', prompt: '복어는 어디에 살까요?', answer: 2, why: '복어는 바닷속에서 헤엄쳐요.'),
  ],
);

// ------------------------------------------------------------------
// 6단원: 아기와 어른 짝 찾기 (5판 · 30초 · 판마다 보기 3개)
// ------------------------------------------------------------------

const g2GrowGame = ElemScienceMiniGame(
  id: 'g2-game-grow',
  kind: ElemSciGameKind.lifeCycle,
  title: '아기와 어른 짝 찾기',
  intro: '아기 동물이 자라면 어떤 모습일까요? 30초 안에 다섯 번, 자란 모습을 찾아 짝을 지어요.',
  roundsPerPlay: 5,
  balanceAnswers: true,
  rounds: [
    ElemSciGameRound(id: 'g2g-1', emoji: '🐛', label: '애벌레', prompt: '애벌레는 자라서 무엇이 될까요?', answer: 0, why: '애벌레는 번데기를 거쳐 나비가 돼요.', options: [
      ElemSciGameOption('🦋', '나비'),
      ElemSciGameOption('🐝', '꿀벌'),
      ElemSciGameOption('🐞', '무당벌레'),
    ]),
    ElemSciGameRound(id: 'g2g-2', emoji: kElemSciTadpole, label: '올챙이', prompt: '올챙이는 자라서 무엇이 될까요?', answer: 0, why: '다리가 나오고 꼬리가 없어지면 개구리가 돼요.', options: [
      ElemSciGameOption('🐸', '개구리'),
      ElemSciGameOption('🐟', '붕어'),
      ElemSciGameOption('🐢', '거북'),
    ]),
    ElemSciGameRound(id: 'g2g-3', emoji: '🥚', label: '닭이 품은 알', prompt: '닭이 품은 알에서 무엇이 나올까요?', answer: 0, why: '알을 따뜻하게 품으면 병아리가 깨어나요.', options: [
      ElemSciGameOption('🐣', '병아리'),
      ElemSciGameOption('🐛', '애벌레'),
      ElemSciGameOption('🐸', '개구리'),
    ]),
    ElemSciGameRound(id: 'g2g-4', emoji: '🐥', label: '병아리', prompt: '병아리는 자라서 무엇이 될까요?', answer: 0, why: '병아리는 자라서 닭이 돼요.', options: [
      ElemSciGameOption('🐔', '닭'),
      ElemSciGameOption('🦆', '오리'),
      ElemSciGameOption('🦅', '독수리'),
    ]),
    ElemSciGameRound(id: 'g2g-5', emoji: '🐮', label: '송아지', prompt: '송아지는 자라서 무엇이 될까요?', answer: 0, why: '송아지는 엄마 젖을 먹고 자라 소가 돼요.', options: [
      ElemSciGameOption('🐄', '소'),
      ElemSciGameOption('🐎', '말'),
      ElemSciGameOption('🐖', '돼지'),
    ]),
    ElemSciGameRound(id: 'g2g-6', emoji: '🐴', label: '망아지', prompt: '망아지는 자라서 무엇이 될까요?', answer: 0, why: '망아지는 자라서 말이 돼요.', options: [
      ElemSciGameOption('🐎', '말'),
      ElemSciGameOption('🐄', '소'),
      ElemSciGameOption('🐐', '염소'),
    ]),
    ElemSciGameRound(id: 'g2g-7', emoji: '🐶', label: '강아지', prompt: '강아지는 자라서 무엇이 될까요?', answer: 0, why: '강아지는 자라서 개가 돼요.', options: [
      ElemSciGameOption('🐕', '개'),
      ElemSciGameOption('🦊', '여우'),
      ElemSciGameOption('🐻', '곰'),
    ]),
    ElemSciGameRound(id: 'g2g-8', emoji: '🐷', label: '아기 돼지', prompt: '아기 돼지는 자라서 무엇이 될까요?', answer: 0, why: '아기 돼지는 자라서 돼지가 돼요.', options: [
      ElemSciGameOption('🐖', '돼지'),
      ElemSciGameOption('🐑', '양'),
      ElemSciGameOption('🐄', '소'),
    ]),
  ],
);
