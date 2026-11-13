import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 232 암기.
class HistoryMemoryH1232 {
  HistoryMemoryH1232._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-232-01' => _t01,
    'HST1-232-02' => _t02,
    'HST1-232-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '청일 전쟁 → 시모노세키(랴오둥·타이완)',
      '교정청 폐지 → 군국기무처 = 1차 갑오',
      '1차=궁내부·개국 기년·8아문·과거 폐지·신분제 폐지',
    ],
    examples: [
      '홍콩 ≠ 시모노세키, 6조→8아문',
      '집강소=농민, 교정청=조정, 군국기무처=1차',
    ],
    mustRemember: [
      '[조심하기] 1차 갑오의 회의는 군국기무처입니다. 교정청이 아닙니다.',
      '[조심하기] 6조를 8아문으로 바꿉니다. 그 반대가 아닙니다.',
      '[조심하기] 시모노세키의 할양은 랴오둥과 타이완입니다. 홍콩이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-232-01-M-1',
        question: '청일 전쟁이 일어난 구실로 알맞은 것은?',
        choices: [
          '톈진 조약에 따른 청·일 파병과 일본의 경복궁 점령',
          '거문도 사건',
          '강화도 조약',
          '을미사변',
        ],
        correctIndex: 0,
        whyPoints:
            '톈진=파병 통보.\n'
            '일본 경복궁.',
        why:
            '조선 정부의 청군 요청에 따라 청군이 파병하자 일본도 톈진 조약을 근거로 파병했고, 경복궁 점령 뒤 청일전쟁이 시작되었습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '2차=김홍집·박영효, 군국기무처 폐지, 홍범 14조',
      '의정부→내각, 8아문→7부, 8도→23부',
      '교육입국 조서 = 2차 ≠ 을미',
    ],
    examples: [
      '홍범=청 의존 청산, 일본 의존 청산이 아님',
      '육의전·상리국 폐지',
    ],
    mustRemember: [
      '[조심하기] 홍범 14조는 2차 갑오입니다. 을미가 아닙니다.',
      '[조심하기] 교육입국 조서는 2차 갑오입니다. 을미가 아닙니다.',
      '[조심하기] 홍범은 청 의존을 끊자는 글입니다. 일본이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-232-02-M-1',
        question: '제2차 갑오개혁을 추진한 내각으로 옳은 것은?',
        choices: [
          '김홍집·박영효 연립 내각',
          '군국기무처',
          '교정청',
          '제4차 친일 내각',
        ],
        correctIndex: 0,
        whyPoints:
            '대원군 축출.\n'
            '군국기무처 폐지.',
        why:
            '일본의 영향력이 강해진 뒤 김홍집·박영효 연립 내각이 구성되어 제2차 갑오개혁을 추진했습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '삼국 간섭=러·독·프 → 랴오둥 반환',
      '친러 → 을미사변 → 을미개혁(건양·단발) → 아관파천',
      '친위대=한성, 진위대=지방',
    ],
    examples: [
      '시해 배경=친러 ≠ 친청',
      '교육입국 조서≠을미, 홍범≠을미',
    ],
    mustRemember: [
      '삼국 간섭의 세 나라는 러시아·독일·프랑스입니다.',
      '[조심하기] 명성황후 시해의 배경은 친러입니다. 청이 아닙니다.',
      '[조심하기] 갑오·을미의 간섭은 일본입니다. 청이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-232-03-M-1',
        question: '삼국 간섭에 참여한 나라로 옳은 것은?',
        choices: [
          '러시아·독일·프랑스',
          '영국·미국·독일',
          '청·일본·러시아',
          '영국·이탈리아·프랑스',
        ],
        correctIndex: 0,
        whyPoints:
            '러·독·프.\n'
            '랴오둥 반환.',
        why:
            '삼국 간섭은 러시아·프랑스·독일이 일본에 랴오둥 반환을 요구한 사건입니다. 영국은 참여하지 않았습니다.',
      ),
    ],
  );
}
