import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 힘역학 뒷부분 심화 1. 연습 1보다 함정·두 단계·그래프 읽기를 섞는다.
class PhysicsMechanicsAdvanced {
  PhysicsMechanicsAdvanced._();

  static List<SciencePredictItem> forLevelId(String levelId) {
    return forTopic(PhysicsForest.topicIdOf(levelId));
  }

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'P-ME-C1-06' => netForce,
        'P-ME-C1-07' => compose,
        'P-ME-C2-01' => position,
        'P-ME-C2-02' => uniform,
        'P-ME-C2-03' => accel,
        'P-ME-C2-04' => fall,
        'P-ME-C2-05' => xtRead,
        'P-ME-C2-06' => vtRead,
        'P-ME-EN-01' => work,
        'P-ME-EN-02' => kinetic,
        'P-ME-EN-03' => potential,
        'P-ME-EN-04' => mechanical,
        'P-FL-01' => density,
        'P-FL-02' => pressure,
        'P-FL-03' => buoyancy,
        'P-FL-04' => gas,
        'P-FL-05' => charles,
        'P-ME-P1-01' => momentum,
        'P-ME-P1-02' => impulse,
        'P-ME-P1-03' => collision,
        'P-ME-P1-04' => circular,
        'P-ME-P2-01' => shm,
        'P-ME-P2-02' => gravity,
        'P-ME-P2-03' => angular,
        _ => const [],
      };

  static const netForce = [
    SciencePredictItem(
      id: 'P-ME-C1-06-A-1',
      question: '상자를 앞으로 12 N, 뒤로 12 N 밀면 남는 힘(알짜힘)은?',
      choices: ['0 N, 평형', '24 N 앞', '12 N 앞', '12 N 뒤'],
      correctIndex: 0,
      why: '반대이고 세기가 같으면 남는 힘이 없다. 더하면 24로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-A-2',
      question: '책상 위 지우개가 가만히 있다. 옳은 것은?',
      choices: [
        '중력과 받힘이 같아서 평형이다',
        '힘이 하나도 없다',
        '질량이 0 이다',
        '알짜힘이 아래로 남아 있다',
      ],
      correctIndex: 0,
      why: '멈춰 있어도 힘은 있다. 아래와 위가 같아서 평형이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-A-3',
      question: '앞 8 N, 뒤 3 N, 앞 2 N이 한 줄에 있다. 알짜힘과 방향은?',
      choices: ['앞 7 N', '앞 13 N', '뒤 3 N', '0 N'],
      correctIndex: 0,
      why: '같은 쪽 8+2=10, 반대 3을 빼면 7 N 앞. 전부 더하면 13이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-A-4',
      question: '알짜힘이 남는데 상자가 등속(박자 고름)으로 간다면?',
      choices: [
        '그 장면은 어색하다. 남으면 박자가 바뀐다',
        '항상 정상이다',
        '질량이 무한대라서다',
        '마찰이 0 이면 정상이다',
      ],
      correctIndex: 0,
      why: '남는 힘이 있으면 출발하거나 빨라지거나 느려진다. 고른 박자는 남는 힘이 없을 때다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-A-5',
      question: '은설이 상자를 밀지 않는데도 상자가 미끄러운 복도를 고르게 미끄러진다. 알짜힘은?',
      choices: ['거의 0 (평형·등속)', '앞으로 크다', '뒤로 크다', '질량과 같다'],
      correctIndex: 0,
      why: '이미 가던 이야기가 남는 장면이다. 고르게 가면 남는 힘이 없는 쪽에 가깝다.',
      sceneAsset: 'assets/science/concept/eun_coast.png',
    ),
  ];

  static const compose = [
    SciencePredictItem(
      id: 'P-ME-C1-07-A-1',
      question: '같은 줄에서 앞으로 9 N, 뒤로 4 N, 앞으로 1 N. 합성힘은?',
      choices: ['앞 6 N', '앞 14 N', '뒤 4 N', '앞 5 N'],
      correctIndex: 0,
      why: '앞 10 − 뒤 4 = 앞 6. 전부 더하면 14다.',
      sceneAsset: 'assets/science/concept/sd_box_oppose.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-A-2',
      question: '줄다리기에서 은설 쪽 합이 18 N, 흑설 쪽 합이 18 N이면?',
      choices: ['남는 힘 0, 줄이 안 움직인다', '36 N으로 한쪽으로 간다', '은설이 이긴다', '질량이 사라진다'],
      correctIndex: 0,
      why: '반대이고 같으면 합성 0. 더하면 36으로 틀린다.',
      sceneAsset: 'assets/science/concept/tug_of_war.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-A-3',
      question: '12 N과 4 N이 반대다. 합성힘의 방향은?',
      choices: ['12 N 쪽, 크기 8 N', '4 N 쪽, 크기 8 N', '12 N 쪽, 크기 16 N', '방향 없음 16 N'],
      correctIndex: 0,
      why: '센 쪽에서 약한 쪽을 뺀다. 8 N, 12 N 쪽. 더하면 16이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-A-4',
      question: '같은 방향으로 5 N과 7 N. 합성힘은?',
      choices: ['12 N 같은 쪽', '2 N 같은 쪽', '35 N 같은 쪽', '0 N 평형'],
      correctIndex: 0,
      why: '같은 쪽은 더한다. 5+7=12. 빼면 2다.',
      sceneAsset: 'assets/science/concept/both_push.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-A-5',
      question: '한 줄이 아닌 옆에서 미는 손은 합성 규칙으로?',
      choices: [
        '지금은 같은 줄만 더하고 뺀다',
        '그냥 숫자만 더하면 된다',
        '제곱해서 더한다',
        '무시한다',
      ],
      correctIndex: 0,
      why: '중등 입구는 같은 줄(일직선)만. 비스듬한 합성은 뒤에서.',
    ),
  ];

  static const position = [
    SciencePredictItem(
      id: 'P-ME-C2-01-A-1',
      question: '가로수길을 왕복해 처음 자리로 돌아왔다. 위치와 옮긴 길에 대한 옳은 말은?',
      choices: [
        '위치는 처음과 같고, 걸은 길은 0이 아니다',
        '위치도 걸은 길도 0이다',
        '위치가 두 배가 되었다',
        '이동만 있고 위치는 없다',
      ],
      correctIndex: 0,
      why: '위치는 지금 자리다. 돌아왔으면 처음과 같다. 걸은 칸은 남아 있다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-01-A-2',
      question: '은설이 +6 m, 흑설이 −2 m 자리를 옮겼다. 누가 더 많이 자리를 바꿨나? (크기만)',
      choices: ['은설 6 m', '흑설 2 m', '같다', '더할 수 없다'],
      correctIndex: 0,
      why: '옮긴 크기는 절댓값. 6이 2보다 크다. 부호는 방향이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-01-A-3',
      question: '창밖 가로수가 스치는 것은 무엇의 장면인가?',
      choices: ['위치가 바뀌는 이동', '질량이 바뀜', '온도가 바뀜', '전하가 흐름'],
      correctIndex: 0,
      why: '가로수가 스치면 차의 자리가 바뀐다. 그게 이동이다.',
      sceneAsset: 'assets/science/lab_car_side.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-01-A-4',
      question: '시작 가로수 0, 끝 가로수 12, 중간에 되돌아가 끝은 4. 나중 위치와 한 방향 최대 자리는?',
      choices: ['위치 4, 가장 멀리 12', '위치 12', '위치 16', '위치 0'],
      correctIndex: 0,
      why: '나중 위치는 지금 자리 4. 가장 멀리 간 칸은 12다.',
    ),
  ];

  static const uniform = [
    SciencePredictItem(
      id: 'P-ME-C2-02-A-1',
      question: '자리-시간 그래프가 곧은 직선이다. 이 움직임은?',
      choices: ['등속', '점점 빨라짐', '정지에서 출발만', '낙하만'],
      correctIndex: 0,
      why: '고르게 가면 s-t가 직선이다. 휘면 박자가 바뀐다.',
      imageAsset: 'assets/science/practice/st_linear.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-A-2',
      question: '8 m/s로 고르게 가는 차가 3 s 동안 옮긴 자리는?',
      choices: ['24 m', '11 m', '2.7 m', '64 m'],
      correctIndex: 0,
      why: 's=vt=8×3=24. 더하면 11이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-A-3',
      question: '36 m를 4 s 동안 고르게 갔다. 빠르기는?',
      choices: ['9 m/s', '144 m/s', '40 m/s', '32 m/s'],
      correctIndex: 0,
      why: '36÷4=9. 곱하면 144다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-A-4',
      question: '원을 돌며 속력 숫자는 같은데 방향이 계속 꺾인다. 등속(곧은 길)인가?',
      choices: ['아니다. 방향이 바뀌면 이 별의 등속가 아니다', '맞다. 숫자만 같으면 된다', '낙하이다', '질량이 0 이다'],
      correctIndex: 0,
      why: '이 별의 등속은 같은 빠르기+같은 방향이다. 원은 옆 별.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-A-5',
      question: '손을 뗐는데 상자가 미끄러운 바닥에서 고르게 간다. 알짜힘은?',
      choices: ['거의 0', '미는 손과 같다', '중력만 남는다', '무한대'],
      correctIndex: 0,
      why: '고르게 가면 남는 힘이 없는 쪽에 가깝다. 손 뗀 뒤에도 이야기가 남을 수 있다.',
      sceneAsset: 'assets/science/concept/eun_coast.png',
    ),
  ];

  static const accel = [
    SciencePredictItem(
      id: 'P-ME-C2-03-A-1',
      question: '가로수 자리가 s=t² 이었다. t=3 s에서 위치는?',
      choices: ['9 m', '3 m', '6 m', '27 m'],
      correctIndex: 0,
      why: 's=t²=9 m. 시각 3을 자리로 적으면 안 된다. 곱하면 27.',
      imageAsset: 'assets/science/practice/st_quad.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-03-A-2',
      question:
          's=t² 자리-시간에서 옳은 것만을 고른 것은?\n'
          'ㄱ. t=2 s 위치는 4 m이다.\n'
          'ㄴ. 그래프는 곧은 직선이다.\n'
          'ㄷ. t=4 s 위치는 16 m이다.',
      choices: ['ㄱ, ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      correctIndex: 0,
      why: '박자가 빨라지면 s-t는 휜다. ㄱ·ㄷ만 옳다. ㄴ은 등속의 직선이다.',
      imageAsset: 'assets/science/practice/st_quad.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-03-A-3',
      question: '처음 2 m/s, 8 s 뒤 18 m/s. 가속도는?',
      choices: ['2 m/s²', '16 m/s²', '18 m/s²', '8 m/s²'],
      correctIndex: 0,
      why: '(18-2)÷8=2. 빼기만 하면 16이다.',
      imageAsset: 'assets/science/practice/vt_a2.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-03-A-4',
      question: '같은 v-t에서 0~8 s 동안 옮긴 자리는 넓이이다. 값은?',
      choices: ['80 m', '144 m', '16 m', '18 m'],
      correctIndex: 0,
      why: '(2+18)/2×8=80. 끝속력×시간은 144.',
      imageAsset: 'assets/science/practice/vt_a2.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-03-A-5',
      question: '미는 힘과 마찰이 같아지면 가로수 박자는?',
      choices: ['고르게 남는다(가속도 0)', '점점 빨라진다', '즉시 멈춘다', '질량이 0 이 된다'],
      correctIndex: 0,
      why: '남는 힘이 없으면 이미 가진 빠름만 남는다. 그게 등속이다.',
    ),
  ];

  static const fall = [
    SciencePredictItem(
      id: 'P-ME-C2-04-A-1',
      question: '가만히 놓고 3 s. g=10일 때 나중 속력과 떨어진 높이(h=5t²)는?',
      choices: ['30 m/s, 45 m', '30 m/s, 30 m', '15 m/s, 45 m', '30 m/s, 15 m'],
      correctIndex: 0,
      why: 'v=10×3=30. h=5×9=45. 속력을 거리로 읽으면 30 m가 된다.',
      imageAsset: 'assets/science/practice/vt_fall_g10.png',
      sceneAsset: 'assets/science/concept/roof_eraser_drop.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-A-2',
      question: '같은 높이에서 무거운 책과 가벼운 지우개를 같이 놓았다. 공기를 거의 무시하면?',
      choices: ['거의 같이 닿는다', '무거운 쪽이 항상 두 배 빠르다', '가벼운 쪽이 먼저다', '질량이 0 인 쪽만 떨어진다'],
      correctIndex: 0,
      why: '아래 손의 방향은 같다. 공기만 빼면 같이 내려온다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-A-3',
      question: '종이가 천천히 내려오는 까닭으로 가까운 것은?',
      choices: ['공기가 막아 장면이 섞인다', '중력이 위쪽이다', '질량이 음수다', '위치에너지가 없다'],
      correctIndex: 0,
      why: '지구는 아래로 당긴다. 넓으면 공기가 옆에서 이야기를 섞는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-A-4',
      question: '가만히 놓고 4 s. 나중 속력은? (g=10)',
      choices: ['40 m/s', '20 m/s', '16 m/s', '80 m/s'],
      correctIndex: 0,
      why: '10×4=40. 5×4면 20이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-A-5',
      question:
          '지우개 낙하 v-t에서 옳은 것만을 고른 것은? (g=10, h=5t²)\n'
          'ㄱ. t=2 s 속력은 20 m/s이다.\n'
          'ㄴ. t=2 s 거리는 20 m이다.\n'
          'ㄷ. 기울기는 10 m/s²이다.',
      choices: ['ㄱ, ㄴ, ㄷ', 'ㄱ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ'],
      correctIndex: 0,
      why: 'v=20, h=5×4=20, 기울기 10. 이 시각에서는 ㄱㄴㄷ이 모두 맞다.',
      imageAsset: 'assets/science/practice/vt_fall_g10.png',
    ),
  ];

  static const xtRead = [
    SciencePredictItem(
      id: 'P-ME-C2-05-A-1',
      question:
          '자리-시간 직선 s=8t에서 옳은 것만을 고른 것은?\n'
          'ㄱ. t=4 s 위치는 32 m이다.\n'
          'ㄴ. 기울기는 8 m/s이다.\n'
          'ㄷ. 세로 값 32가 곧 속력이다.',
      choices: ['ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      correctIndex: 0,
      why: '4×8=32 m는 자리다. 기울기 8이 빠름이다. ㄷ은 높이를 속력으로 읽은 함정.',
      imageAsset: 'assets/science/practice/st_linear.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-A-2',
      question: '자리-시간 선이 더 가파른 구간이 있다. 그 구간 창밖은?',
      choices: ['가로수 박자가 더 촘촘하다', '반드시 멈춰 있다', '질량이 0 이다', '넓이가 속력이다'],
      correctIndex: 0,
      why: '가파름=기울기=지금 빠름. 같은 시간에 자리를 더 옮긴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-A-3',
      question: '12 m 간격 가로수가 3 s마다 같은 박자로 스친다. 자리-시간 기울기는?',
      choices: ['4 m/s', '12 m/s', '3 m/s', '36 m/s'],
      correctIndex: 0,
      why: '12÷3=4 m/s. 곱하면 36, 간격만 적으면 12.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-A-4',
      question: '자리-시간 곧은 오름선과 속도-시간 평평한 선의 관계는?',
      choices: [
        '같은 등속의 두 그림이다',
        '하나는 낙하, 하나는 열이다',
        '기울기가 둘 다 가속도다',
        '둘 다 넓이가 속력이다',
      ],
      correctIndex: 0,
      why: '고른 박자면 x-t는 곧은 오름, v-t는 가로 평평. 같은 창밖의 다른 그림.',
      imageAsset: 'assets/science/practice/st_linear.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-A-5',
      question:
          '이 자리-시간 곡선에서 옳은 것만을 고른 것은?\n'
          'ㄱ. 선이 점점 가팔라진다.\n'
          'ㄴ. 가로수 박자가 점점 촘촘해진다.\n'
          'ㄷ. 곧은 등속 선이다.',
      choices: ['ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄷ'],
      correctIndex: 0,
      why: '가팔라지면 지금 빠름이 커진다. ㄷ은 휘는 선을 등속으로 읽은 함정.',
      imageAsset: 'assets/science/practice/st_accel.png',
    ),
  ];

  static const vtRead = [
    SciencePredictItem(
      id: 'P-ME-C2-06-A-1',
      question:
          '처음 2 m/s, 나중 18 m/s, 8 s인 v-t에서 옳은 것만을 고른 것은?\n'
          'ㄱ. 기울기는 2 m/s²이다.\n'
          'ㄴ. 아래 넓이는 80 m이다.\n'
          'ㄷ. 옮긴 자리는 18 m이다.',
      choices: ['ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      correctIndex: 0,
      why: '(18-2)÷8=2. 넓이 (2+18)/2×8=80. ㄷ은 끝속력을 거리로 읽었다.',
      imageAsset: 'assets/science/practice/vt_a2.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-A-2',
      question: '고르게 8 m/s로 4 s. v-t 아래 넓이는?',
      choices: ['32 m', '8 m', '4 m', '12 m'],
      correctIndex: 0,
      why: '8×4=32. 더하면 12, 끝점 8을 거리로 읽으면 안 된다.',
      imageAsset: 'assets/science/practice/vt_uniform.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-A-3',
      question:
          '이 v-t(앞 4 s 빨라짐, 뒤 4 s 고른 박자)에서 옳은 것만을 고른 것은?\n'
          'ㄱ. 0~8 s 이동은 24+48=72 m이다.\n'
          'ㄴ. 끝점 12가 곧 거리 12 m이다.\n'
          'ㄷ. 뒤 칸은 직사각형이다.',
      choices: ['ㄱ, ㄷ', 'ㄱ, ㄴ, ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ'],
      correctIndex: 0,
      why: '앞 칸 삼각형 ½×4×12=24, 뒤 칸 직사각형 12×4=48, 합 72 m. ㄴ은 끝속력을 거리로 읽었다.',
      imageAsset: 'assets/science/practice/vt_then_coast.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-A-4',
      question: 'v-t 기울기와 x-t 기울기를 한 말로 부르면?',
      choices: [
        '어색하다. 하나는 불어남, 하나는 지금 빠름',
        '둘 다 이동이다',
        '둘 다 질량이다',
        '둘 다 아래 넓이다',
      ],
      correctIndex: 0,
      why: 'x-t 기울기=속력, v-t 기울기=가속도. 그림을 바꿔 부르지 마.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-A-5',
      question: '처음 4 m/s, 6 s 뒤 16 m/s. 아래 넓이(이동)는?',
      choices: ['60 m', '96 m', '16 m', '12 m'],
      correctIndex: 0,
      why: '(4+16)/2×6=60. 16×6=96은 끝속력×시간 함정.',
    ),
  ];

  static const work = [
    SciencePredictItem(
      id: 'P-ME-EN-01-A-1',
      question: '30 N으로 힘의 방향으로 4 m 밀었다. 한 일은?',
      choices: ['120 J', '34 J', '7.5 J', '0 J'],
      correctIndex: 0,
      why: 'W=Fs=30×4=120. 더하면 34다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-A-2',
      question: '벽을 50 N으로 10 s 동안 밀었지만 벽은 0 m다. 한 일은?',
      choices: ['0 J', '50 J', '500 J', '5 J'],
      correctIndex: 0,
      why: '안 움직이면 일 0. 시간과 힘을 곱하면 충격량 쪽 함정이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-A-3',
      question: '힘의 방향과 수직으로만 옮겼다. 그 힘이 한 일은?',
      choices: ['0 J', 'F×s', '½mv²', 'mgh'],
      correctIndex: 0,
      why: '일이 되려면 힘이 움직임을 따라 자리를 바꿔야 한다. 수직이면 이 별의 일은 0에 가깝다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-A-4',
      question: '12 N으로 5 m를 힘의 방향으로 밀었다. 한 일은?',
      choices: ['60 J', '17 J', '2.4 J', '1 J'],
      correctIndex: 0,
      why: '12×5=60.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-A-5',
      question: '같은 힘으로 두 배 거리를 밀면 일은?',
      choices: ['두 배', '그대로', '네 배', '½배'],
      correctIndex: 0,
      why: 'W=Fs라 s에 비례한다.',
    ),
  ];

  static const kinetic = [
    SciencePredictItem(
      id: 'P-ME-EN-02-A-1',
      question: '질량 2 kg, 속력 4 m/s. 운동에너지 ½mv²는?',
      choices: ['16 J', '8 J', '4 J', '32 J'],
      correctIndex: 0,
      why: '½×2×16=16. mv만 하면 8, v만 제곱하면 16이지만 ½m을 빼면 안 된다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-02-A-2',
      question: '속력만 2배가 되면 운동에너지는?',
      choices: ['4배', '2배', '그대로', '½배'],
      correctIndex: 0,
      why: 'v²이라 2²=4배. 운동량 p=mv와 섞지 마.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-02-A-3',
      question: '질량만 2배, 속력 그대로면 운동에너지는?',
      choices: ['2배', '4배', '그대로', '½배'],
      correctIndex: 0,
      why: '½mv²에서 m에 비례.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-02-A-4',
      question: '질량 4 kg, 속력 3 m/s. ½mv²는?',
      choices: ['18 J', '12 J', '36 J', '6 J'],
      correctIndex: 0,
      why: '½×4×9=18. mv=12는 운동량 함정.',
    ),
  ];

  static const potential = [
    SciencePredictItem(
      id: 'P-ME-EN-03-A-1',
      question: '질량 2 kg을 높이 5 m. g=10일 때 mgh는?',
      choices: ['100 J', '10 J', '7 J', '25 J'],
      correctIndex: 0,
      why: '2×10×5=100. 더하면 17 근처로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-03-A-2',
      question: '높이만 3배가 되면 위치에너지는?',
      choices: ['3배', '9배', '그대로', '⅓배'],
      correctIndex: 0,
      why: 'mgh에서 h에 비례. 제곱하지 마.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-03-A-3',
      question: '선반에서 책을 내려 높이 0으로 두면, 그 자리의 위치에너지는?',
      choices: ['0에 가깝다(기준 높이)', '질량이 사라진다', '운동에너지와 무조건 같다', '무한대'],
      correctIndex: 0,
      why: '높이를 어디로 두느냐가 기준이다. 바닥을 0으로 두면 바닥 책은 mgh=0.',
      sceneAsset: 'assets/science/concept/shelf_book.png',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-03-A-4',
      question: '3 kg를 2 m 높이. g=10. mgh는?',
      choices: ['60 J', '6 J', '5 J', '30 J'],
      correctIndex: 0,
      why: '3×10×2=60.',
    ),
  ];

  static const mechanical = [
    SciencePredictItem(
      id: 'P-ME-EN-04-A-1',
      question: '마찰 없이 언덕을 내려오면 높이의 일과 움직임의 일은?',
      choices: ['서로 주고받아 합이 거의 같다', '둘 다 0', '위치만 늘고 운동은 줄지 않는다', '질량이 줄어든다'],
      correctIndex: 0,
      why: 'PE가 KE로 옮긴다. 합은 남는다.',
      imageAsset: 'assets/science/practice/energy_bars.png',
      sceneAsset: 'assets/science/concept/shelf_slide_abc.png',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-A-2',
      question: '빗면 마찰이 일을 하면 도착에서 역학적 에너지 합은?',
      choices: ['출발보다 작다', '반드시 커진다', '질량이 변한다', 'g가 0 이 된다'],
      correctIndex: 0,
      why: '마찰이 한 일만큼 합이 샌다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-A-3',
      question: '높이 5 m에서 가만히 놓은 1 kg. g=10. 바닥 직전 KE는? (공기 무시, 합 보존)',
      choices: ['50 J', '5 J', '10 J', '0 J'],
      correctIndex: 0,
      why: '처음 PE=50, 바닥 PE=0이면 KE=50.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-A-4',
      question: '같은 높이에서 굴러 떨어질 때 마찰이 없으면, 질량이 달라도 바닥 속력은?',
      choices: ['같다(v²=2gh)', '무거운 쪽이 두 배', '가벼운 쪽만 0', '질량에 비례'],
      correctIndex: 0,
      why: 'mgh=½mv²에서 m이 약분된다.',
    ),
  ];

  static const density = [
    SciencePredictItem(
      id: 'P-FL-01-A-1',
      question: '같은 부피 1 L에 질량이 더 큰 물은?',
      choices: ['밀도가 더 크다', '부력이 0 이다', '질량이 부피이다', '온도만 다르다'],
      correctIndex: 0,
      why: '밀도는 같은 칸에 얼마나 있는지다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-A-2',
      question: '질량 8, 부피 2일 때 밀도는? (같은 단위)',
      choices: ['4', '16', '6', '10'],
      correctIndex: 0,
      why: '8÷2=4. 곱하면 16.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-A-3',
      question: '바닷물 밀도 1.1, 민물 1.0. 같은 배가 잠기는 높이는?',
      choices: ['바닷물에서 더 얕다', '바닷물에서 더 깊다', '같다', '질량이 바뀐다'],
      correctIndex: 0,
      why: '같은 무게를 받치려면 밀도 큰 물은 밀려난 부피가 작아도 된다.',
    ),
  ];

  static const pressure = [
    SciencePredictItem(
      id: 'P-FL-02-A-1',
      question: '같은 힘을 발바닥 전체와 발뒤꿈치만으로 누르면?',
      choices: ['뒤꿈치 쪽이 압력이 크다', '같다', '전체 쪽이 항상 크다', '힘이 사라진다'],
      correctIndex: 0,
      why: '압력은 힘을 넓이로 나눈다. 좁을수록 크다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-A-2',
      question: '물속에서 더 깊이 내려가면 압력은?',
      choices: ['커진다', '작아진다', '0 이다', '밀도만 변한다'],
      correctIndex: 0,
      why: '위 물이 더 눌러 깊을수록 크다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-A-3',
      question: '힘 20, 넓이 4일 때 압력은? (같은 단위)',
      choices: ['5', '80', '24', '16'],
      correctIndex: 0,
      why: '20÷4=5. 곱하면 80.',
    ),
  ];

  static const buoyancy = [
    SciencePredictItem(
      id: 'P-FL-03-A-1',
      question: '배가 물에 뜨려면?',
      choices: ['부력 ≥ 배의 무게', '부력 = 0', '밀도가 무한대', '질량만 보면 된다'],
      correctIndex: 0,
      why: '밀려난 물의 무게(부력)가 배의 무게 이상이면 뜬다. 무게가 누구의 무게인지를 빠뜨리면 조건이 비어 있다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-A-2',
      question: '같은 배에 짐을 더 올리면 잠기는 높이는?',
      choices: ['깊어진다', '얕아진다', '밀도 0', '부력이 줄어든다'],
      correctIndex: 0,
      why: '배의 무게가 늘면 같은 물을 더 많이 밀쳐야 한다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-A-3',
      question: '민물보다 바닷물에서 같은 짐의 배가 더 잘 뜨는 까닭은?',
      choices: ['바닷물 밀도가 커서 같은 부피의 부력이 크다', '중력이 꺼진다', '질량이 줄어든다', '부피가 0 이다'],
      correctIndex: 0,
      why: '밀도 큰 물을 밀면 부력이 크다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-A-4',
      question: '물체를 물속에 완전히 넣었더니 가라앉는다. 이 말은?',
      choices: ['부력 < 물체의 무게', '부력 > 물체의 무게', '부력만 있고 무게가 없다', '밀도 비교를 할 수 없다'],
      correctIndex: 0,
      why: '잠긴 뒤에도 물체의 무게가 부력보다 세면 가라앉는다.',
    ),
  ];

  static const gas = [
    SciencePredictItem(
      id: 'P-FL-04-A-1',
      question: '주사기를 눌러 부피를 반으로 줄였다(온도 비슷). 압력은?',
      choices: ['거의 두 배', '반', '그대로', '0'],
      correctIndex: 0,
      why: '같은 공기 덩어리를 줄이면 벽이 더 자주 맞는다. 곱 계산 전에 장면부터.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-A-2',
      question: '풍선을 높은 곳으로 가져가면 바깥 압력이 약해질 때 풍선은?',
      choices: ['부풀어 보일 수 있다', '무조건 얼어붙는다', '질량이 늘어난다', '중력이 꺼진다'],
      correctIndex: 0,
      why: '바깥이 약하면 안이 밀어 부피가 커질 수 있다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-A-3',
      question: '온도가 비슷한데 부피가 3배가 되면 압력은?',
      choices: ['⅓배 근처', '3배', '9배', '그대로'],
      correctIndex: 0,
      why: '칸이 넓어지면 충돌이 드물어진다. PV 곱을 외우지 말고 시소를 읽어라.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-A-4',
      question: '과자봉지가 산에서 부푼다. 이 장면의 전제로 더 가까운 것은?',
      choices: ['온도가 거의 같고 바깥 압력이 약해진다', '압력을 붙잡고 온도만 올린다', '질량이 0이다', '전류가 흐른다'],
      correctIndex: 0,
      why: '보일 시소. 샤를(압력 일정)과 섞지 마라.',
    ),
  ];

  static const charles = [
    SciencePredictItem(
      id: 'P-FL-05-A-1',
      question: '피스톤 통을 데웠더니 칸이 넓어졌다. 압력이 바깥과 다시 맞춰졌다면?',
      choices: ['샤를 장면. 온도↑ 부피↑', '보일 장면. 온도가 일정', '질량이 0', '부력이 빛'],
      correctIndex: 0,
      why: '뚜껑이 움직여 압력을 붙잡는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-A-2',
      question: '풍선을 따뜻하게 했더니 커졌다. 틀린 설명은?',
      choices: [
        '안의 입자 수가 늘어서 커졌다',
        '같은 공기가 더 세게 밀어 칸이 늘었다',
        '온도가 올라 움직임이 활발해졌다',
        '압력이 바깥과 비슷하게 맞춰지며 부피가 늘 수 있다',
      ],
      correctIndex: 0,
      why: '넣은 공기가 늘어난 게 아니다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-A-3',
      question: '보일 법칙의 과자봉지와 샤를 법칙의 따뜻한 풍선을 가르면?',
      choices: [
        '하나는 바깥 압력, 하나는 온도가 칸을 민다',
        '둘 다 질량이 0이다',
        '둘 다 전류다',
        '이름이 같아서 한 법칙이다',
      ],
      correctIndex: 0,
      why: '무엇을 붙잡았는지가 갈래다.',
    ),
  ];

  static const momentum = [
    SciencePredictItem(
      id: 'P-ME-P1-01-A-1',
      question: '3 kg가 6 m/s. p=mv는?',
      choices: ['18', '9', '2', '36'],
      correctIndex: 0,
      why: '3×6=18. ½mv²=54과 섞지 마.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-A-2',
      question: '운동량 +12와 −4를 더하면?',
      choices: ['8', '16', '−8', '48'],
      correctIndex: 0,
      why: '방향 부호를 붙여 12−4=8.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-A-3',
      question: 'p=24, m=6. 속력은?',
      choices: ['4 m/s', '144 m/s', '30 m/s', '18 m/s'],
      correctIndex: 0,
      why: 'v=p/m=4.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-A-4',
      question: '속력 2배, 질량 그대로. 운동량은?',
      choices: ['2배', '4배', '그대로', '½배'],
      correctIndex: 0,
      why: 'p=mv라 v에 비례. 4배는 운동에너지.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-01-A-5',
      question: '같은 운동량으로 질량이 2배면 속력은?',
      choices: ['½배', '2배', '4배', '그대로'],
      correctIndex: 0,
      why: 'v=p/m.',
    ),
  ];

  static const impulse = [
    SciencePredictItem(
      id: 'P-ME-P1-02-A-1',
      question: '8 N이 3 s. J=FΔt는?',
      choices: ['24 N·s', '11 N·s', '2.7 N·s', '5 N·s'],
      correctIndex: 0,
      why: '8×3=24.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-02-A-2',
      question: '같은 Δp를 2배 시간에 나누면 평균 힘은?',
      choices: ['½배', '2배', '그대로', '4배'],
      correctIndex: 0,
      why: 'J=FΔt=Δp. 시간을 늘리면 F가 작다. 에어백.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-02-A-3',
      question: '처음 p=5, J=+9. 나중 p는?',
      choices: ['14', '4', '45', '−4'],
      correctIndex: 0,
      why: '5+9=14.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-02-A-4',
      question: 'Δp=−12, Δt=3 s. 평균 알짜힘(부호 포함)은?',
      choices: ['−4 N', '4 N', '36 N', '9 N'],
      correctIndex: 0,
      why: 'F=Δp/Δt=−4. 느려지는 손.',
    ),
  ];

  static const collision = [
    SciencePredictItem(
      id: 'P-ME-P1-03-A-1',
      question: '4 kg, 5 m/s가 정지 6 kg에 붙어 간다. 공통 속력은?',
      choices: ['2 m/s', '5 m/s', '9 m/s', '1.2 m/s'],
      correctIndex: 0,
      why: '합 p=20, 합 m=10, v=2.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-03-A-2',
      question: '붙는 충돌에서 운동량 합은 남고 운동에너지 합은?',
      choices: ['줄어들 수 있다', '반드시 늘어난다', '질량이 줄어든다', '항상 0'],
      correctIndex: 0,
      why: '변형·열로 샌다. 먼저 합 p를 지켜라.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-03-A-3',
      question: '2 kg +6 m/s와 2 kg −2 m/s가 붙어 간다. 공통 속력은?',
      choices: ['2 m/s', '4 m/s', '8 m/s', '0'],
      correctIndex: 0,
      why: '합 p=12−4=8, 합 m=4, v=2.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-03-A-4',
      question: '충돌 전 합 p=15, 후 한쪽 p=11. 다른 쪽은? (보존)',
      choices: ['4', '26', '165', '0'],
      correctIndex: 0,
      why: '15−11=4.',
    ),
  ];

  static const circular = [
    SciencePredictItem(
      id: 'P-ME-P1-04-A-1',
      question: 'v=12 m/s, r=4 m. a=v²/r는?',
      choices: ['36 m/s²', '3 m/s²', '48 m/s²', '16 m/s²'],
      correctIndex: 0,
      why: '144/4=36. 12/4=3은 제곱을 뺀 값.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-04-A-2',
      question: 'T=4 s. ω=2π/T는?',
      choices: ['π/2 rad/s', '4 rad/s', '8π rad/s', '2π rad/s'],
      correctIndex: 0,
      why: '2π/4=π/2.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-04-A-3',
      question: '속력 같고 r만 ½. 구심가속도는?',
      choices: ['2배', '½배', '4배', '그대로'],
      correctIndex: 0,
      why: 'a=v²/r라 r가 반이면 a는 두 배.',
    ),
    SciencePredictItem(
      id: 'P-ME-P1-04-A-4',
      question: 'm=3 kg, v=4 m/s, r=2 m. F=mv²/r는?',
      choices: ['24 N', '6 N', '12 N', '8 N'],
      correctIndex: 0,
      why: '16/2=8, ×3=24.',
    ),
  ];

  static const shm = [
    SciencePredictItem(
      id: 'P-ME-P2-01-A-1',
      question: 'T=0.5 s. ω=2π/T는?',
      choices: ['4π rad/s', '0.5 rad/s', 'π rad/s', '2 rad/s'],
      correctIndex: 0,
      why: '2π/0.5=4π.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-01-A-2',
      question: 'm=1 kg, k=16 N/m. T=2π√(m/k)는?',
      choices: ['π/2 s', '2π s', '16 s', '4 s'],
      correctIndex: 0,
      why: '√(1/16)=1/4, T=2π/4=π/2.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-01-A-3',
      question: '질량만 9배. 용수철 주기는?',
      choices: ['3배', '9배', '⅓배', '그대로'],
      correctIndex: 0,
      why: 'T∝√m, √9=3.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-01-A-4',
      question: '진자 길이만 4배, g 그대로. 작은 각 주기는?',
      choices: ['2배', '4배', '½배', '그대로'],
      correctIndex: 0,
      why: 'T∝√l, √4=2.',
    ),
  ];

  static const gravity = [
    SciencePredictItem(
      id: 'P-ME-P2-02-A-1',
      question: 'GM=900, r=9. v²=GM/r, v는?',
      choices: ['10', '100', '81', '9'],
      correctIndex: 0,
      why: '900/9=100, v=10.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-02-A-2',
      question: '원궤도 r만 9배. 속력 v는?',
      choices: ['⅓배', '9배', '3배', '1/9배'],
      correctIndex: 0,
      why: 'v∝1/√r, √9=3이므로 ⅓.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-02-A-3',
      question: 'GMm=180, r=6. Ep=−GMm/r는?',
      choices: ['−30', '30', '−1080', '0'],
      correctIndex: 0,
      why: '−180/6=−30.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-02-A-4',
      question: '가까이 붙을수록 원궤도 속력은?',
      choices: ['커진다', '작아진다', '질량과 무관하게 0', 'g만 본다'],
      correctIndex: 0,
      why: 'v²=GM/r라 r가 작으면 v가 크다.',
    ),
  ];

  static const angular = [
    SciencePredictItem(
      id: 'P-ME-P2-03-A-1',
      question: 'I=5, ω=4. L=Iω는?',
      choices: ['20', '9', '1.25', '16'],
      correctIndex: 0,
      why: '5×4=20.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-03-A-2',
      question: 'L=30 보존. I가 6에서 3으로 줄면 ω는?',
      choices: ['10', '5', '90', '2'],
      correctIndex: 0,
      why: '처음 ω=5, 나중 30/3=10. 두 배.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-03-A-3',
      question: 'τ=6이 5 s. ΔL=τΔt는?',
      choices: ['30', '1.2', '11', '0'],
      correctIndex: 0,
      why: '6×5=30.',
    ),
    SciencePredictItem(
      id: 'P-ME-P2-03-A-4',
      question: '팔을 오므려 I가 줄어들면, L이 보존될 때 회전은?',
      choices: ['빨라진다', '반드시 멈춘다', '질량이 줄어든다', 'L이 0 이 된다'],
      correctIndex: 0,
      why: 'L=Iω. I가 줄면 ω가 커진다.',
    ),
  ];
}
