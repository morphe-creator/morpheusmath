// 초2 「놀이터 밀기·당기기 대장」 WebP 이미지 슬롯.
//
// 판(라운드)마다 실제 장면 그림 한 장과 무대 배경 한 장을 써요.
// pubspec.yaml에 `- assets/images/science/elementary/g2/push/` 폴더가 등록되어 있어야 해요.
// 파일이 없거나 깨지면 무대는 차분한 하늘·풀밭 바탕과 기존 이모지 카드로 돌아가요.

/// 무대 배경(사람·글자 없는 조용한 놀이터).
const kElemSciG2PushBackdrop = 'assets/images/science/elementary/g2/push/g2-push-backdrop.webp';

const kElemSciG2WebpSlots = <String, String>{
  'g2-push-backdrop': kElemSciG2PushBackdrop,
  'g2p-1': 'assets/images/science/elementary/g2/push/g2p-1.webp',
  'g2p-2': 'assets/images/science/elementary/g2/push/g2p-2.webp',
  'g2p-3': 'assets/images/science/elementary/g2/push/g2p-3.webp',
  'g2p-4': 'assets/images/science/elementary/g2/push/g2p-4.webp',
  'g2p-5': 'assets/images/science/elementary/g2/push/g2p-5.webp',
  'g2p-6': 'assets/images/science/elementary/g2/push/g2p-6.webp',
  'g2p-7': 'assets/images/science/elementary/g2/push/g2p-7.webp',
  'g2p-8': 'assets/images/science/elementary/g2/push/g2p-8.webp',
  'g2p-9': 'assets/images/science/elementary/g2/push/g2p-9.webp',
  'g2p-10': 'assets/images/science/elementary/g2/push/g2p-10.webp',
  'g2p-11': 'assets/images/science/elementary/g2/push/g2p-11.webp',
  'g2p-12': 'assets/images/science/elementary/g2/push/g2p-12.webp',
};

/// 실제로 파일을 넣은 슬롯 id.
const kElemSciG2WebpReady = <String>{
  'g2-push-backdrop',
  'g2p-1',
  'g2p-2',
  'g2p-3',
  'g2p-4',
  'g2p-5',
  'g2p-6',
  'g2p-7',
  'g2p-8',
  'g2p-9',
  'g2p-10',
  'g2p-11',
  'g2p-12',
};

/// 준비된 WebP 경로, 없으면 null(→ 기존 그림으로 폴백).
String? elemSciG2WebpFor(String id, {Set<String> ready = kElemSciG2WebpReady}) =>
    ready.contains(id) ? kElemSciG2WebpSlots[id] : null;
