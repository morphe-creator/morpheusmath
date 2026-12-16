/// 초1 기초 과학 단원별 미니게임 데이터.
library;

import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';

const g1SensesGame = ElemScienceMiniGame(
  id: 'g1-game-senses',
  kind: ElemSciGameKind.senses,
  title: '오감 탐정 짝꿍 찾기',
  intro: '오감 탐정이 되어 볼까요? 30초 안에 단서 다섯 개에 알맞은 감각 단추를 눌러요.',
  roundsPerPlay: 5,
  options: [
    ElemSciGameOption('👀', '눈'),
    ElemSciGameOption('👂', '귀'),
    ElemSciGameOption('👃', '코'),
    ElemSciGameOption('👅', '혀'),
    ElemSciGameOption('✋', '손'),
  ],
  rounds: [
    ElemSciGameRound(id: 'gs-1', emoji: '🌸', label: '꽃 향기', prompt: '꽃 향기는 무엇으로 맡을까요?', answer: 2, why: '향기는 코로 킁킁 맡아요.'),
    ElemSciGameRound(id: 'gs-2', emoji: '🔔', label: '딸랑 종소리', prompt: '딸랑딸랑 종소리는 무엇으로 들을까요?', answer: 1, why: '소리는 귀로 들어요.'),
    ElemSciGameRound(id: 'gs-3', emoji: '🌈', label: '무지개 색깔', prompt: '무지개 색깔은 무엇으로 볼까요?', answer: 0, why: '색깔은 눈으로 봐요.'),
    ElemSciGameRound(id: 'gs-4', emoji: '🍋', label: '새콤한 레몬 맛', prompt: '레몬의 새콤한 맛은 무엇으로 알까요?', answer: 3, why: '맛은 혀로 알아요.'),
    ElemSciGameRound(id: 'gs-5', emoji: '🧸', label: '보들보들 곰 인형', prompt: '보들보들한 느낌은 무엇으로 알까요?', answer: 4, why: '느낌은 손으로 만져서 알아요.'),
    ElemSciGameRound(id: 'gs-6', emoji: '🍦', label: '달콤한 아이스크림 맛', prompt: '아이스크림의 달콤한 맛은 무엇으로 알까요?', answer: 3, why: '달콤한 맛은 혀가 알아요.'),
    ElemSciGameRound(id: 'gs-7', emoji: '🥁', label: '둥둥 북소리', prompt: '둥둥 북소리는 무엇으로 들을까요?', answer: 1, why: '북소리는 귀로 들어요.'),
    ElemSciGameRound(id: 'gs-8', emoji: '🌵', label: '따끔한 선인장', prompt: '선인장이 따끔한 것은 무엇으로 알까요?', answer: 4, why: '따끔한 느낌은 피부로 알아요. 살살 조심해요!'),
    ElemSciGameRound(id: 'gs-9', emoji: '🍞', label: '고소한 빵 냄새', prompt: '고소한 빵 냄새는 무엇으로 맡을까요?', answer: 2, why: '냄새는 코로 맡아요.'),
    ElemSciGameRound(id: 'gs-10', emoji: '⭐', label: '반짝이는 별', prompt: '반짝이는 별은 무엇으로 볼까요?', answer: 0, why: '반짝이는 빛은 눈으로 봐요.'),
  ],
);

const _winterGear = [
  ElemSciGameOption('🧤', '털장갑'),
  ElemSciGameOption('🩳', '반바지'),
  ElemSciGameOption('🩴', '슬리퍼'),
];

const g1WardrobeGame = ElemScienceMiniGame(
  id: 'g1-game-wardrobe',
  kind: ElemSciGameKind.wardrobe,
  title: '계절 옷장 꾸미기',
  intro: '친구가 밖에 나가려고 해요. 30초 안에 계절과 날씨에 꼭 맞는 것을 옷장에서 다섯 번 골라 줘요.',
  roundsPerPlay: 5,
  rounds: [
    ElemSciGameRound(id: 'gw-1', emoji: '❄️', label: '눈 오는 겨울', prompt: '눈이 펑펑 오는 겨울이에요. 무엇을 챙길까요?', answer: 0, why: '추운 겨울엔 털장갑으로 손을 따뜻하게 해요.', options: _winterGear),
    ElemSciGameRound(id: 'gw-2', emoji: '☀️', label: '더운 여름', prompt: '해가 쨍쨍 더운 여름이에요. 무엇을 입을까요?', answer: 1, why: '더운 여름엔 시원한 반팔 옷을 입어요.', options: [
      ElemSciGameOption('🧥', '두꺼운 외투'), ElemSciGameOption('👕', '반팔 옷'), ElemSciGameOption('🧣', '목도리'),
    ]),
    ElemSciGameRound(id: 'gw-3', emoji: '🌧️', label: '비 오는 날', prompt: '비가 주룩주룩 와요. 무엇을 챙길까요?', answer: 0, why: '우산을 쓰면 비에 젖지 않아요.', options: [
      ElemSciGameOption('☂️', '우산'), ElemSciGameOption('🕶️', '선글라스'), ElemSciGameOption('🧤', '털장갑'),
    ]),
    ElemSciGameRound(id: 'gw-4', emoji: '🍂', label: '선선한 가을', prompt: '바람이 선선한 가을이에요. 무엇을 입을까요?', answer: 0, why: '선선한 가을엔 얇은 겉옷이 딱 좋아요.', options: [
      ElemSciGameOption('🧥', '얇은 겉옷'), ElemSciGameOption('🩱', '수영복'), ElemSciGameOption('🩴', '슬리퍼'),
    ]),
    ElemSciGameRound(id: 'gw-5', emoji: '🌸', label: '따뜻한 봄', prompt: '꽃이 피는 봄이에요. 봄에 볼 수 있는 것은?', answer: 0, why: '봄에는 벚꽃이 활짝 피어요.', options: [
      ElemSciGameOption('🌸', '벚꽃'), ElemSciGameOption('⛄', '눈사람'), ElemSciGameOption('🍁', '단풍잎'),
    ]),
    ElemSciGameRound(id: 'gw-6', emoji: '🍁', label: '알록달록 가을', prompt: '가을 숲이에요. 가을에 볼 수 있는 것은?', answer: 2, why: '가을에는 잎이 빨갛게 물들어요.', options: [
      ElemSciGameOption('🌸', '벚꽃'), ElemSciGameOption('⛄', '눈사람'), ElemSciGameOption('🍁', '단풍잎'),
    ]),
    ElemSciGameRound(id: 'gw-7', emoji: '⛄', label: '꽁꽁 겨울', prompt: '꽁꽁 추운 겨울이에요. 겨울에 볼 수 있는 것은?', answer: 1, why: '겨울에는 눈으로 눈사람을 만들어요.', options: [
      ElemSciGameOption('🌻', '해바라기'), ElemSciGameOption('⛄', '눈사람'), ElemSciGameOption('🦋', '나비'),
    ]),
    ElemSciGameRound(id: 'gw-8', emoji: '🏖️', label: '물놀이 여름', prompt: '여름 바닷가에 가요. 무엇을 챙길까요?', answer: 2, why: '여름 물놀이엔 수영복을 입어요.', options: [
      ElemSciGameOption('🧣', '목도리'), ElemSciGameOption('🧤', '털장갑'), ElemSciGameOption('🩱', '수영복'),
    ]),
  ],
);

const g1LivingGame = ElemScienceMiniGame(
  id: 'g1-game-living',
  kind: ElemSciGameKind.living,
  title: '생물·무생물 분류 놀이',
  intro: '35초 안에 카드 여섯 장을 나눠요. 살아 있는 것은 초록 바구니, 살아 있지 않은 것은 회색 바구니에 쏙 넣어요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('🌱', '살아 있어요'),
    ElemSciGameOption('🪨', '살아 있지 않아요'),
  ],
  rounds: [
    ElemSciGameRound(id: 'gl-1', emoji: '🐶', label: '강아지', prompt: '강아지는 어느 바구니일까요?', answer: 0, why: '강아지는 먹고 자라요.'),
    ElemSciGameRound(id: 'gl-2', emoji: '🌳', label: '나무', prompt: '나무는 어느 바구니일까요?', answer: 0, why: '나무는 물을 먹고 자라요.'),
    ElemSciGameRound(id: 'gl-3', emoji: '🌷', label: '튤립', prompt: '튤립은 어느 바구니일까요?', answer: 0, why: '꽃도 살아 있는 식물이에요.'),
    ElemSciGameRound(id: 'gl-4', emoji: '🐟', label: '물고기', prompt: '물고기는 어느 바구니일까요?', answer: 0, why: '물고기는 물속에서 숨 쉬어요.'),
    ElemSciGameRound(id: 'gl-5', emoji: '🐜', label: '개미', prompt: '개미는 어느 바구니일까요?', answer: 0, why: '작은 개미도 먹고 자라요.'),
    ElemSciGameRound(id: 'gl-6', emoji: '🐦', label: '새', prompt: '새는 어느 바구니일까요?', answer: 0, why: '새는 먹이를 먹고 날아요.'),
    ElemSciGameRound(id: 'gl-7', emoji: '🪨', label: '돌멩이', prompt: '돌멩이는 어느 바구니일까요?', answer: 1, why: '돌멩이는 자라지 않아요.'),
    ElemSciGameRound(id: 'gl-8', emoji: '🧸', label: '곰 인형', prompt: '곰 인형은 어느 바구니일까요?', answer: 1, why: '인형은 먹지도 자라지도 않아요.'),
    ElemSciGameRound(id: 'gl-9', emoji: '🚗', label: '자동차', prompt: '자동차는 어느 바구니일까요?', answer: 1, why: '자동차는 움직여도 살아 있지 않아요.'),
    ElemSciGameRound(id: 'gl-10', emoji: '✏️', label: '연필', prompt: '연필은 어느 바구니일까요?', answer: 1, why: '연필은 자라지 않아요.'),
    ElemSciGameRound(id: 'gl-11', emoji: '⚽', label: '축구공', prompt: '축구공은 어느 바구니일까요?', answer: 1, why: '공은 숨 쉬지 않아요.'),
    ElemSciGameRound(id: 'gl-12', emoji: '🤖', label: '로봇', prompt: '로봇은 어느 바구니일까요?', answer: 1, why: '로봇은 움직여도 자라지 않아요.'),
  ],
);

const g1SinkFloatGame = ElemScienceMiniGame(
  id: 'g1-game-tank',
  kind: ElemSciGameKind.sinkFloat,
  title: '뜰까? 가라앉을까? 수조 실험실',
  intro: '물건을 수조에 넣어 볼 거예요. 30초 안에 둥둥 뜰지, 꼬르륵 가라앉을지 다섯 번 맞혀 봐요.',
  roundsPerPlay: 5,
  options: [
    ElemSciGameOption('🛟', '둥둥 뜰 거예요'),
    ElemSciGameOption('⚓', '꼬르륵 가라앉을 거예요'),
  ],
  rounds: [
    ElemSciGameRound(id: 'gt-1', emoji: '🪵', label: '나무토막', prompt: '나무토막을 넣으면 어떻게 될까요?', answer: 0, why: '나무는 가벼워서 둥둥 떠요.'),
    ElemSciGameRound(id: 'gt-2', emoji: '🪨', label: '돌멩이', prompt: '돌멩이를 넣으면 어떻게 될까요?', answer: 1, why: '돌멩이는 무거워서 가라앉아요.'),
    ElemSciGameRound(id: 'gt-3', emoji: '🦆', label: '고무 오리', prompt: '고무 오리를 넣으면 어떻게 될까요?', answer: 0, why: '고무 오리는 속이 비어 있어 떠요.'),
    ElemSciGameRound(id: 'gt-4', emoji: '🔑', label: '쇠 열쇠', prompt: '쇠 열쇠를 넣으면 어떻게 될까요?', answer: 1, why: '쇠 열쇠는 금속이라 가라앉아요.'),
    ElemSciGameRound(id: 'gt-5', emoji: '🍂', label: '나뭇잎', prompt: '나뭇잎을 넣으면 어떻게 될까요?', answer: 0, why: '가벼운 나뭇잎은 물 위에 떠요.'),
    ElemSciGameRound(id: 'gt-6', emoji: '🪙', label: '동전', prompt: '동전을 넣으면 어떻게 될까요?', answer: 1, why: '동전은 금속이라 바닥으로 가라앉아요.'),
    ElemSciGameRound(id: 'gt-7', emoji: '🏐', label: '비치볼', prompt: '비치볼을 넣으면 어떻게 될까요?', answer: 0, why: '공기가 가득 들어 있어 둥둥 떠요.'),
    ElemSciGameRound(id: 'gt-8', emoji: '🥄', label: '쇠숟가락', prompt: '쇠숟가락을 넣으면 어떻게 될까요?', answer: 1, why: '쇠숟가락은 가라앉아요.'),
    ElemSciGameRound(id: 'gt-9', emoji: '🧽', label: '스펀지', prompt: '스펀지를 넣으면 어떻게 될까요?', answer: 0, why: '스펀지는 가벼워서 떠요.'),
    ElemSciGameRound(id: 'gt-10', emoji: '🔩', label: '나사못', prompt: '나사못을 넣으면 어떻게 될까요?', answer: 1, why: '나사못은 쇠라서 가라앉아요.'),
  ],
);

const g1ShadowGame = ElemScienceMiniGame(
  id: 'g1-game-shadow',
  kind: ElemSciGameKind.shadow,
  title: '손전등 그림자 놀이',
  intro: '30초 안에 손전등 거리를 맞춰서 벽의 그림자를 점선 틀에 딱 들어가게 만들어요. 틀은 모두 세 개예요. 가까이 가면 커지고, 멀어지면 작아져요.',
  roundsPerPlay: 3,
  rounds: [
    ElemSciGameRound(id: 'gh-1', emoji: '🐰', label: '토끼', prompt: '토끼 그림자를 작은 틀에 딱 맞춰 봐요.', answer: 0, why: '딱 맞았어요! 손전등이 멀수록 그림자가 작아져요.', target: 1.45),
    ElemSciGameRound(id: 'gh-2', emoji: '🧸', label: '곰 인형', prompt: '곰 인형 그림자를 큰 틀에 딱 맞춰 봐요.', answer: 0, why: '딱 맞았어요! 손전등이 가까울수록 그림자가 커져요.', target: 2.35),
    ElemSciGameRound(id: 'gh-3', emoji: '⭐', label: '별', prompt: '별 그림자를 중간 틀에 딱 맞춰 봐요.', answer: 0, why: '딱 맞았어요! 손전등 거리를 바꾸면 그림자 크기가 바뀌어요.', target: 1.9),
  ],
);

const g1DaySkyGame = ElemScienceMiniGame(
  id: 'g1-game-sky',
  kind: ElemSciGameKind.daySky,
  title: '낮과 밤 하늘 채우기',
  intro: '낮 하늘과 밤 하늘이 있어요. 35초 안에 그림 여섯 개가 어느 하늘에 어울리는지 눌러 채워 줘요.',
  roundsPerPlay: 6,
  options: [
    ElemSciGameOption('☀️', '낮 하늘'),
    ElemSciGameOption('🌙', '밤 하늘'),
  ],
  rounds: [
    ElemSciGameRound(id: 'gd-1', emoji: '☀️', label: '해', prompt: '밝은 해는 어느 하늘일까요?', answer: 0, why: '해는 낮 하늘에 떠요.'),
    ElemSciGameRound(id: 'gd-2', emoji: '☁️', label: '뭉게구름', prompt: '하얀 뭉게구름은 어느 하늘일까요?', answer: 0, why: '하얀 뭉게구름은 밝은 낮에 잘 보여요.'),
    ElemSciGameRound(id: 'gd-3', emoji: '🌈', label: '무지개', prompt: '무지개는 어느 하늘일까요?', answer: 0, why: '무지개는 햇빛이 있는 낮에 떠요.'),
    ElemSciGameRound(id: 'gd-4', emoji: '🦋', label: '나비', prompt: '팔랑팔랑 나비는 어느 하늘일까요?', answer: 0, why: '나비는 밝은 낮에 날아다녀요.'),
    ElemSciGameRound(id: 'gd-5', emoji: '🪁', label: '연', prompt: '하늘 높이 나는 연은 어느 하늘일까요?', answer: 0, why: '연날리기는 밝은 낮에 해요.'),
    ElemSciGameRound(id: 'gd-6', emoji: '🌙', label: '달', prompt: '노란 초승달은 어느 하늘일까요?', answer: 1, why: '달은 깜깜한 밤에 잘 보여요.'),
    ElemSciGameRound(id: 'gd-7', emoji: '⭐', label: '별', prompt: '반짝이는 별은 어느 하늘일까요?', answer: 1, why: '별은 밤하늘에 반짝여요.'),
    ElemSciGameRound(id: 'gd-8', emoji: '🦉', label: '부엉이', prompt: '부엉이는 어느 하늘일까요?', answer: 1, why: '부엉이는 밤에 깨어 날아다녀요.'),
    ElemSciGameRound(id: 'gd-9', emoji: '🦇', label: '박쥐', prompt: '박쥐는 어느 하늘일까요?', answer: 1, why: '박쥐는 밤에 날아다녀요.'),
    ElemSciGameRound(id: 'gd-10', emoji: '🌠', label: '별똥별', prompt: '별똥별은 어느 하늘일까요?', answer: 1, why: '별똥별은 깜깜한 밤에 보여요.'),
  ],
);
