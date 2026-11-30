import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 등가속 · 가로수 예측 객관식 (연습 노드).
class CartPracticeItems {
  CartPracticeItems._();

  static const List<SciencePredictItem> all = [
    SciencePredictItem(
      id: 'CART-G1',
      question: '창밖으로 가로수가 스치는 박자를 v-t로 그렸다. 처음 2 m/s에서 8 s 뒤 18 m/s가 된다. 이 그래프에서 가속도는?',
      choices: [
        '2 m/s²',
        '8 m/s²',
        '16 m/s²',
        '1 m/s²',
      ],
      correctIndex: 0,
      why: '가로수가 점점 빨리 스치면, 속도가 불어나는 빠르기가 가속도다. '
          '끝점 18만 보면 안 된다.\n'
          '(18-2)÷8=2. 단위는 m/s². 16은 18-2만 뺀 함정이다.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
    SciencePredictItem(
      id: 'CART-G2',
      question: '같은 가로수 v-t에서, 0~8 s 동안 차가 실제로 옮긴 자리는 그래프의 넓이로 읽는다. 이동 거리는?',
      choices: [
        '80 m',
        '64 m',
        '16 m',
        '144 m',
      ],
      correctIndex: 0,
      why: '창밖 가로수가 스친 만큼이 이동이다. 속력×시간이 아니라, 변하는 속력은 사다리꼴 넓이다.\n'
          '(2+18)/2×8=80 m. 144는 끝속력 18×8, 16은 18-2만 본 함정이다.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
    SciencePredictItem(
      id: 'CART-G5',
      question: '창밖으로 가로수가 스치는 박자를 v-t로 그렸다. 옳은 것만을 고른 것은?\n'
          'ㄱ. 가속도는 2 m/s²이다.\n'
          'ㄴ. 처음 속력은 18 m/s이다.\n'
          'ㄷ. 0~8 s 이동 거리는 80 m이다.',
      choices: [
        'ㄱ, ㄷ',
        'ㄱ, ㄴ',
        'ㄴ, ㄷ',
        'ㄱ, ㄴ, ㄷ',
      ],
      correctIndex: 0,
      why: '처음 속력은 출발점 2 m/s다. 18은 8 s의 끝점이다.\n'
          'ㄱ은 기울기 (18-2)÷8=2라 옳고, ㄷ은 사다리꼴 넓이 80 m라 옳다. ㄴ만 틀리다.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
    SciencePredictItem(
      id: 'CART-G3',
      question: '버스 창으로 가로수가 스친다. 처음 4 s는 박자가 점점 빨라지고, 그다음 4 s는 같은 박자다. 0~4 s 가속도는?',
      choices: [
        '3 m/s²',
        '12 m/s²',
        '4 m/s²',
        '0 m/s²',
      ],
      correctIndex: 0,
      why: '처음 4 s는 가로수가 점점 빨리 스친다. 속력이 0에서 12로 불어난 빠르기가 가속도다.\n'
          '12÷4=3 m/s². 12는 나중 속력이고, 4는 시간만 본 함정이다.',
      imageAsset: 'assets/science/practice/vt_then_coast.webp',
    ),
    SciencePredictItem(
      id: 'CART-G4',
      question: '같은 버스 창 그래프에서, 0~8 s 동안 가로수 옆을 스쳐 간 거리는?',
      choices: [
        '72 m',
        '96 m',
        '48 m',
        '24 m',
      ],
      correctIndex: 0,
      why: '빨라지는 구간은 삼각형 넓이, 같은 박자 구간은 직사각형 넓이다.\n'
          '½×4×12=24, 12×4=48, 합 72 m. 96은 12×8, 48과 24는 한쪽만 센 함정이다.',
      imageAsset: 'assets/science/practice/vt_then_coast.webp',
    ),
    SciencePredictItem(
      id: 'CART-G6',
      question: '버스 창으로 가로수가 스치는 박자를 v-t로 그렸다. 옳은 것만을 고른 것은?\n'
          'ㄱ. 0~4 s 가속도는 3 m/s²이다.\n'
          'ㄴ. 4~8 s 가속도는 12 m/s²이다.\n'
          'ㄷ. 0~8 s 이동 거리는 72 m이다.',
      choices: [
        'ㄱ, ㄷ',
        'ㄱ, ㄴ',
        'ㄴ, ㄷ',
        'ㄱ, ㄴ, ㄷ',
      ],
      correctIndex: 0,
      why: '4 s 뒤 가로수는 같은 박자라 속력이 12로 고정이다. 가속도는 0이지 12가 아니다.\n'
          'ㄱ은 12÷4=3이라 옳고, ㄷ은 24+48=72라 옳다. ㄴ만 틀리다.',
      imageAsset: 'assets/science/practice/vt_then_coast.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-03-P-1',
      question: '질량만 두 배로 늘리고, 힘 F 와 마찰 f 는 그대로 두면 가속도 a 는 어떻게 될까?',
      choices: [
        '절반이 된다',
        '두 배가 된다',
        '그대로다',
      ],
      correctIndex: 0,
      why: '알짜힘(F − f)은 같은데 질량만 두 배다. '
          '같은 힘으로 더 무거운 차를 밀면 속도가 불어나는 속도가 절반이 된다. '
          '그래서 a = (F − f) / m 에서 m 만 두 배면 a 는 절반이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-03-P-2',
      question: '마찰 f 가 미는 힘 F 와 같으면 자동차는 어떻게 될까? (처음에는 멈춰 있다)',
      choices: [
        '점점 빨라진다',
        '일정한 속도로 간다',
        '움직이지 않는다',
      ],
      correctIndex: 2,
      why: '앞으로 미는 힘과 반대쪽 마찰이 같으면 알짜힘이 0 이다. '
          '가속도가 0 이면 속도가 불어나지 않는다. '
          '처음에 멈춰 있었으니 가로수도 꿈쩍하지 않고, 차는 계속 멈춰 있다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-03-P-3',
      question: '가속도 a 가 0 이고 초기속도가 0보다 크면, 가로수는 어떻게 지나갈까?',
      choices: [
        '점점 빨리 스친다',
        '일정한 박자로 스친다',
        '움직이지 않는다',
      ],
      correctIndex: 1,
      why: '가속도가 0 이면 속도가 불어나지 않는다. '
          '이미 달리고 있으면 그 속도를 유지한다. '
          '가로수 간격이 같으니 스치는 박자도 한결같다. 등속이다.',
    ),
  ];
}
