/// 초3 사회 1단원 「우리 고장의 모습」 — 호롱이 대화형 개념 학습 원고 (UX v2 시범 단원).
///
/// 11스텝: 말 걸기 7 · 개념 확인 3 · 마무리 1. 그림은 실제 WebP 6장(`assets/images/elem_social/g3/unit01/`).
/// 개념 확인 그림은 정답 단서가 없는 그림으로 골랐다.
library;

import 'package:morpheusmath/features/social/elementary/domain/elem_social_dialog_models.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';

const kG3U1AssetDir = 'assets/images/elem_social/g3/unit01';

const kG3U1Town = '$kG3U1AssetDir/g3u1_01_town.webp';
const kG3U1PictureMap = '$kG3U1AssetDir/g3u1_02_picture_map.webp';
const kG3U1Sunrise = '$kG3U1AssetDir/g3u1_03_sunrise.webp';
const kG3U1BlankMap = '$kG3U1AssetDir/g3u1_04_blank_map.webp';
const kG3U1DigitalMap = '$kG3U1AssetDir/g3u1_05_digital_map.webp';
const kG3U1Landmarks = '$kG3U1AssetDir/g3u1_06_landmarks.webp';

/// 이 단원이 쓰는 WebP 6장(pubspec 등록·테스트용).
const kG3U1Assets = [kG3U1Town, kG3U1PictureMap, kG3U1Sunrise, kG3U1BlankMap, kG3U1DigitalMap, kG3U1Landmarks];

const g3SocUnit1Dialog = ElemSocDialogScript(
  unitId: 'g3-soc-1',
  handcrafted: true,
  steps: [
    ElemSocDialogStep(
      id: 'g3u1-d1',
      visual: ElemSocDialogVisual(caption: '하늘에서 본 우리 동네', asset: kG3U1Town, scene: ElemSocScene.town),
      mood: ElemSocHorongMood.hello,
      lines: ['안녕하세요, 저는 호롱이에요!', '오늘은 하늘에서 우리 동네를 내려다봐요. 학교랑 집, 공원이 보이나요?'],
      replies: [
        ElemSocDialogReply('보여요! 우리 동네 같아요', '맞아요! 이렇게 우리가 살면서 생활하는 곳을 「고장」이라고 불러요.'),
        ElemSocDialogReply('고장이 뭐예요?', '좋은 질문이에요! 집, 학교, 시장처럼 우리가 생활하는 곳이 모인 곳을 「고장」이라고 해요.',
            mood: ElemSocHorongMood.think),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d2',
      kind: ElemSocDialogKind.check,
      visual: ElemSocDialogVisual(caption: '고장 속 장소 찾기', asset: kG3U1Town, scene: ElemSocScene.town),
      mood: ElemSocHorongMood.think,
      lines: ['그럼 퀴즈! 지우가 주말마다 가는 도서관도 우리 고장의 장소일까요?'],
      replies: [
        ElemSocDialogReply('네, 고장의 장소예요', '딩동댕! 놀이터, 도서관, 시장 모두 우리 고장의 장소예요.', mood: ElemSocHorongMood.cheer, correct: true),
        ElemSocDialogReply('아니요, 학교만이에요', '음, 다시 생각해 봐요. 학교 말고도 우리가 생활하는 곳은 아주 많아요.',
            mood: ElemSocHorongMood.oops, correct: false),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d3',
      visual: ElemSocDialogVisual(caption: '민호가 그린 길', asset: kG3U1PictureMap, scene: ElemSocScene.townMap),
      mood: ElemSocHorongMood.wow,
      lines: ['민호가 집에서 학교까지 가는 길을 그렸어요.', '장소와 길을 그림으로 나타낸 지도를 「그림지도」라고 해요.'],
      replies: [
        ElemSocDialogReply('나도 그려 보고 싶어요!', '좋아요! 자주 가는 곳, 좋아하는 곳을 크게 그리면 나만의 그림지도가 돼요.'),
        ElemSocDialogReply('다리랑 나무도 보여요', '눈이 밝네요! 길을 찾을 때 도움이 되는 다리나 큰 나무도 그림지도에 그려요.',
            mood: ElemSocHorongMood.wow),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d4',
      visual: ElemSocDialogVisual(caption: '그림지도는 모두 같을까?', asset: kG3U1PictureMap, scene: ElemSocScene.townMap),
      mood: ElemSocHorongMood.think,
      lines: ['궁금한 게 있어요.', '친구들이 같은 동네를 그리면 그림지도가 모두 똑같을까요?'],
      replies: [
        ElemSocDialogReply('똑같을 것 같아요', '그럴 것 같죠? 그런데 사람마다 중요하게 여기는 곳이 달라서 모습이 조금씩 달라요.',
            mood: ElemSocHorongMood.think),
        ElemSocDialogReply('조금씩 다를 것 같아요', '맞아요! 그리는 사람마다 중요하게 여기는 곳이 달라서 그림지도도 달라져요.'),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d5',
      visual: ElemSocDialogVisual(caption: '아침 해가 떠오르는 쪽 (동쪽)', asset: kG3U1Sunrise, scene: ElemSocScene.compass),
      mood: ElemSocHorongMood.wow,
      lines: ['지금 그림은 아침 해가 떠오르는 장면이에요.', '소녀가 바라보는 해 뜨는 쪽이 동쪽, 반대로 저녁에 해가 지는 쪽이 서쪽이에요.'],
      replies: [
        ElemSocDialogReply('동쪽, 서쪽 기억했어요!', '멋져요! 이렇게 동서남북으로 나타내는 방향을 「방위」라고 해요.', mood: ElemSocHorongMood.cheer),
        ElemSocDialogReply('남쪽, 북쪽은요?', '좋은 질문이에요! 동쪽을 보고 서면 왼쪽이 북쪽, 오른쪽이 남쪽이에요.',
            mood: ElemSocHorongMood.think),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d6',
      kind: ElemSocDialogKind.check,
      visual: ElemSocDialogVisual(caption: '아침 해(동쪽)를 바라본 모습', asset: kG3U1Sunrise, scene: ElemSocScene.compass),
      mood: ElemSocHorongMood.think,
      lines: ['해가 뜨는 동쪽을 바라보고 섰어요.', '그럼 내 왼쪽은 어느 방위일까요?'],
      replies: [
        ElemSocDialogReply('남쪽', '아깝네요! 남쪽은 오른쪽이에요. 다시 골라 볼까요?', mood: ElemSocHorongMood.oops, correct: false),
        ElemSocDialogReply('북쪽', '정답이에요! 동쪽을 보고 서면 왼쪽은 북쪽, 오른쪽은 남쪽이에요.', mood: ElemSocHorongMood.cheer, correct: true),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d7',
      visual: ElemSocDialogVisual(caption: '바탕만 그려진 지도', asset: kG3U1BlankMap, scene: ElemSocScene.townMap),
      mood: ElemSocHorongMood.hello,
      lines: ['이 지도에는 산과 강, 길만 그려져 있어요.', '이렇게 바탕만 그린 지도를 「백지도」라고 해요.'],
      replies: [
        ElemSocDialogReply('여기에 뭘 써요?', '학교, 시장처럼 필요한 장소를 우리가 직접 써넣으면 돼요!', mood: ElemSocHorongMood.think),
        ElemSocDialogReply('텅 비어 있네요', '맞아요, 비어 있어서 좋아요! 필요한 것만 골라 직접 표시할 수 있거든요.'),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d8',
      visual: ElemSocDialogVisual(caption: '하늘에서 찍은 지도', asset: kG3U1DigitalMap, scene: ElemSocScene.digital),
      mood: ElemSocHorongMood.wow,
      lines: ['하늘에서 찍은 사진으로 만든 「디지털 영상 지도」예요.', '손가락 두 개를 벌리면 어떻게 될까요?'],
      replies: [
        ElemSocDialogReply('크게 보여요!', '맞아요! 크게 하거나 작게 하며 우리 학교 운동장까지 찾아볼 수 있어요.', mood: ElemSocHorongMood.cheer),
        ElemSocDialogReply('작아질 것 같아요', '아쉽지만 반대예요. 벌리면 크게, 모으면 작게 보여요. 둘 다 해 볼 수 있어요!',
            mood: ElemSocHorongMood.think),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d9',
      kind: ElemSocDialogKind.check,
      visual: ElemSocDialogVisual(caption: '지도 퀴즈', asset: kG3U1Town, scene: ElemSocScene.town),
      mood: ElemSocHorongMood.think,
      lines: ['퀴즈! 산, 강, 길 같은 바탕만 그려진 지도는 무엇일까요?'],
      replies: [
        ElemSocDialogReply('디지털 영상 지도', '디지털 영상 지도는 하늘에서 찍은 사진으로 만들어요. 다시 골라 볼까요?',
            mood: ElemSocHorongMood.oops, correct: false),
        ElemSocDialogReply('백지도', '딩동댕! 백지도에는 필요한 장소를 직접 써넣을 수 있어요.', mood: ElemSocHorongMood.cheer, correct: true),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d10',
      visual: ElemSocDialogVisual(caption: '고장의 주요 장소', asset: kG3U1Landmarks, scene: ElemSocScene.transport),
      mood: ElemSocHorongMood.hello,
      lines: ['기차역처럼 많은 사람이 찾는 곳을 「주요 장소」라고 해요.', '기차역을 소개할 때 무엇을 알려 줄까요?'],
      replies: [
        ElemSocDialogReply('어디에 있는지요!', '좋아요! 하는 일도 함께 알려 줘요. 「북쪽에 있고, 다른 고장에 갈 때 타요」처럼요.'),
        ElemSocDialogReply('무슨 일을 하는지요!', '좋아요! 위치도 함께 알려 줘요. 방위를 쓰면 더 정확하게 말할 수 있어요.'),
      ],
    ),
    ElemSocDialogStep(
      id: 'g3u1-d11',
      kind: ElemSocDialogKind.finale,
      visual: ElemSocDialogVisual(caption: '오늘 함께 둘러본 고장', asset: kG3U1Town, scene: ElemSocScene.town),
      mood: ElemSocHorongMood.cheer,
      lines: ['고장, 그림지도, 방위, 백지도, 디지털 영상 지도까지 다 알아봤어요. 정말 잘했어요!', '이제 무엇을 해 볼까요?'],
    ),
  ],
);
