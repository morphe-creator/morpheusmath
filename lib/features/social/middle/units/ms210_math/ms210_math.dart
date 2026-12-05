/// 중사2-10 현대 사회의 변동과 국제 사회 — 수학학습소 흐름
/// (1차시: 정보화와 사회 변동 · 저출산 고령화와 사회 보장 제도 / 2차시: 국제 사회의 행위 주체 · 국제 연합과 국제 갈등의 평화적 해결 + 최종정리).
///
/// 원고: ms210_sources.g.dart (batch/content/ms210/*.md 에서 생성). 그림: ms210_figures.dart. 인과 장치: ms210_devices.dart.
/// 사회 변동과 정보화(정보 격차 · 정보 윤리), 저출산 · 고령화와 사회 보장 제도(사회 보험 · 공공 부조 · 사회 서비스),
/// 국제 사회의 특징과 행위 주체, 국제 연합의 기관과 국제 갈등의 평화적 해결(독도 · 동북공정)을 다룬다.
/// 교과서 밖은 「심화과정」 쪽에 둔다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../math_style/mid_soc_source.dart';
import '../../math_style/mid_soc_branch.dart';
import '../../math_style/mid_soc_math_style.dart';
import 'ms210_figures.dart';
import 'ms210_quiz.g.dart';
import 'ms210_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};

/// 원고 하나를 읽어 개념 계획으로(그림 등록 뒤에 읽는다).
ElemLessonPlan ms210Plan(String raw) => _cache.putIfAbsent(raw, () {
  registerMidSocMs210Figures();
  registerMidSocUnitBranches(kMs210Branches, ms210Plan);
  return ElemConceptMarkdown.parseDocument(midSocPrepare(raw)).single.plan!;
});

ElemLessonPlan _l1() => ms210Plan(kMs210Lesson1);
ElemLessonPlan _l2() => ms210Plan(kMs210Lesson2);
ElemLessonPlan _l3() => ms210Plan(kMs210Lesson3);
ElemLessonPlan _l4() => ms210Plan(kMs210Lesson4);
ElemLessonPlan _s1() => ms210Plan(kMs210Solve1);
ElemLessonPlan _s2() => ms210Plan(kMs210Solve2);
ElemLessonPlan _wrap() => ms210Plan(kMs210Wrap);

/// 어려운 문제 ① 월급에서 나가는 건강 보험료(무슨 일 → 비용을 누가 내나 → 제도 이름 + 「반대 제도」 다른 방법).
final _tpIns = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '한 시민이 월급에서 건강 보험료를 내고 회사와 국가도 함께 보험료를 내요. 이 시민이 아플 때 병원비 부담을 줄여 주는 이 제도는 무엇일까요?',
    answer: '사회 보험',
    explanation: '국민, 기업, 국가가 보험료를 나누어 내고 위험이 생기면 혜택을 받는 제도는 사회 보험이에요.',
    figure: ElemExternalFigure('gl_ins', caption: '사회 보장 제도의 세 갈래'),
  ),
  guide: ElemTwoPass(
    kind: '사회 보장 제도 · 일어난 일 → 비용을 누가 내나 → 제도 이름',
    asked: '이 제도가 사회 보험인지 공공 부조인지 사회 서비스인지 물어요.',
    data: '「월급에서 보험료를 내고」와 「회사와 국가도 함께」가 열쇠예요. 병원비를 줄여 준다는 말에 끌려 국가가 모두 내는 공공 부조라고 고르지 않게 조심해요.',
    firstMove: '먼저 무슨 일이 일어났는지 찾아요. 다음에 비용을 누가 내는지 보고, 마지막에 제도 이름을 말해요.',
    figure: ElemExternalFigure('gl_ins', caption: '먼저 세 갈래부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 이 시민에게 어떤 일이 일어났나요?',
        explain: '먼저 일어난 일을 읽어요. 시민이 월급에서 건강 보험료를 내고, 회사와 국가도 함께 보험료를 내요. 그리고 아플 때 병원비 부담이 줄어요.',
        choices: ['보험료를 함께 내고 아플 때 병원비 부담이 줄어든다', '국가가 병원비를 전부 대신 낸다', '노인이 집에서 돌봄을 받는다'],
        answer: 0,
        ifRight: '맞아요. 보험료를 함께 내고 아플 때 혜택을 받아요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 누가 보험료를 낸다고 했나요?',
        board: '일어난 일: 보험료를 함께 내고 아플 때 병원비 부담이 줄어듦',
      ),
      ElemTwoPassStep(
        ask: '둘째, 비용은 누가 내나요?',
        explain: '다음은 비용을 누가 내는지 봐요. 시민, 회사, 국가가 보험료를 나누어 내요. 국가가 혼자 모두 내는 것이 아니에요.',
        choices: ['국민 · 기업 · 국가가 나누어 낸다', '국가가 모두 낸다', '돌봄을 받는 사람이 모두 낸다'],
        answer: 0,
        ifRight: '맞아요. 시민, 회사, 국가가 나누어 내요.',
        ifWrong: '시민과 회사와 국가가 모두 보험료를 낸다고 했어요. 한 곳이 모두 내는 걸까요?',
        board: '비용: 국민 · 기업 · 국가가 나누어 냄',
        figure: ElemExternalFigure('gl_ins', caption: '비용을 누가 내나 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 제도의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 보험료를 나누어 내고 위험이 생기면 혜택을 받는 제도는 사회 보험이에요. 그래서 답은 사회 보험이에요.',
        choices: ['사회 보험', '공공 부조', '사회 서비스'],
        answer: 0,
        ifRight: '맞아요. 보험료를 나누어 내는 제도는 사회 보험이에요. 그래서 답은 「사회 보험」이에요.',
        ifWrong: '앞에서 찾은 비용 방식을 이름으로 바꿔 봐요. 나누어 내고 혜택을 받는 제도의 이름이에요.',
        board: '제도 이름: 사회 보험',
      ),
    ],
    handoff: '다른 방법으로 반대로 생각해 봐도 돼요. 만약 보험료를 내지 않고 국가가 비용을 모두 부담해 생활이 어려운 사람을 도왔다면 공공 부조였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s1,
);

/// 어려운 문제 ② 시민의 기부로 움직이는 단체(어떤 단체 → 누가 만들었나 → 행위 주체 이름 + 「다른 주체」 다른 방법).
final _tpActor = MidSocTwoPassSpec(
  problem: ElemProblem(
    prompt: '한 단체가 여러 나라의 환경 파괴를 감시하고 시민들의 기부로 활동해요. 정부가 만든 기구는 아니에요. 이 단체는 국제 사회의 어떤 행위 주체일까요?',
    answer: '국제 비정부 기구',
    explanation: '정부가 아닌 시민이 만들고 기부로 움직이는 단체는 국제 비정부 기구예요.',
    figure: ElemExternalFigure('gl_actors', caption: '국제 사회의 행위 주체'),
  ),
  guide: ElemTwoPass(
    kind: '국제 사회의 행위 주체 · 어떤 단체 → 누가 만들었나 → 행위 주체 이름',
    asked: '이 단체가 국가인지, 정부 간 국제기구인지, 국제 비정부 기구인지, 다국적 기업인지 물어요.',
    data: '「시민들의 기부」와 「정부가 만든 기구는 아니에요」가 열쇠예요. 여러 나라에서 활동한다는 말에 끌려 정부 간 국제기구라고 고르지 않게 조심해요.',
    firstMove: '먼저 어떤 단체인지 찾아요. 다음에 누가 만들었는지 보고, 마지막에 행위 주체 이름을 말해요.',
    figure: ElemExternalFigure('gl_actors', caption: '먼저 네 가지 주체부터'),
    steps: [
      ElemTwoPassStep(
        ask: '첫째, 이 단체는 어떤 단체인가요?',
        explain: '먼저 어떤 단체인지 읽어요. 여러 나라의 환경 파괴를 감시하고, 시민들의 기부로 활동하는 단체예요.',
        choices: ['시민의 기부로 환경을 감시하는 단체', '여러 나라 정부가 모여 만든 기구', '물건을 만들어 파는 회사'],
        answer: 0,
        ifRight: '맞아요. 시민의 기부로 활동하며 환경을 감시해요.',
        ifWrong: '문제 첫 문장을 다시 읽어 봐요. 무슨 일을 하고 어떻게 활동한다고 했나요?',
        board: '어떤 단체: 시민의 기부로 환경을 감시',
      ),
      ElemTwoPassStep(
        ask: '둘째, 이 단체는 누가 만들었나요?',
        explain: '다음은 누가 만들었는지 봐요. 정부가 만든 기구는 아니라고 했어요. 시민이 만든 민간 단체예요.',
        choices: ['정부가 아닌 민간(시민)', '여러 나라의 정부', '한 나라의 회사'],
        answer: 0,
        ifRight: '맞아요. 정부가 아닌 민간이 만들었어요.',
        ifWrong: '문제에서 「정부가 만든 기구는 아니에요」라고 했어요. 그럼 누가 만들었을까요?',
        board: '누가 만들었나: 민간(시민)',
        figure: ElemExternalFigure('gl_actors', caption: '누가 만들었나 견주기'),
      ),
      ElemTwoPassStep(
        ask: '셋째, 그 행위 주체의 이름은 무엇인가요?',
        explain: '마지막으로 이름을 붙여요. 정부가 아닌 민간이 만들고 여러 나라에서 활동하는 단체는 국제 비정부 기구예요. 그래서 답은 국제 비정부 기구예요.',
        choices: ['국제 비정부 기구', '정부 간 국제기구', '다국적 기업'],
        answer: 0,
        ifRight: '맞아요. 민간이 만든 국제 단체는 국제 비정부 기구예요. 그래서 답은 「국제 비정부 기구」예요.',
        ifWrong: '앞에서 찾은 만든 주체를 이름으로 바꿔 봐요. 정부가 아닌 민간 국제 단체의 이름이에요.',
        board: '행위 주체 이름: 국제 비정부 기구',
      ),
    ],
    handoff: '다른 방법으로 반대로 생각해 봐도 돼요. 만약 여러 나라 정부가 모여 만든 기구였다면 정부 간 국제기구였을 거예요. 두 방법이 같은 답을 가리키는지 직접 확인해 봐요.',
  ),
  solve: _s2,
);

const _route = '1차시 정보화 · 저출산 고령화와 사회 보장 → 2차시 국제 사회의 행위 주체 · 국제 연합과 국제 갈등 해결 → 최종정리, 한 칸씩 내 속도로';

/// 단원 흐름. 처음 읽힐 때 그림을 등록한다 — 지도에서 문제 칸(두 번 풀이)을 바로 열어도 `ext:gl_*` 그림이 비지 않게.
final MidSocMathStyle ms210MathStyle = _style();

MidSocMathStyle _style() {
  registerMidSocMs210Figures();
  return MidSocMathStyle(
    prereq: kMs210Prereq == null ? null : () => ms210Plan(kMs210Prereq!),
    unitId: 'ms2-10',
    course: 2,
    route: _route,
    nodes: midSocWithQuiz([
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ①', title: '정보화와 사회 변동', sub: '사회 변동 · 정보화 · 정보 격차', icon: Icons.wifi_rounded, lesson: _l1),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '1차시', label: '개념 ②', title: '저출산 · 고령화와 사회 보장', sub: '사회 보험 · 공공 부조 · 사회 서비스', icon: Icons.elderly_rounded, lesson: _l2),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '1차시', label: '문제 ①', title: '월급에서 나가는 건강 보험료', sub: '두 번 풀이 → 직접 풀기', icon: Icons.health_and_safety_rounded, twoPass: _tpIns),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ③', title: '국제 사회와 행위 주체', sub: '자국 이익 · 협력 · 국제기구 · 비정부 기구', icon: Icons.public_rounded, lesson: _l3),
      MidSocMathNode(kind: MidSocMathKind.concept, session: '2차시', label: '개념 ④', title: '국제 연합과 갈등 해결', sub: '국제 연합 기관 · 평화적 해결 · 독도', icon: Icons.handshake_rounded, lesson: _l4),
      MidSocMathNode(kind: MidSocMathKind.problem, session: '2차시', label: '문제 ②', title: '시민의 기부로 움직이는 단체', sub: '두 번 풀이 → 직접 풀기', icon: Icons.volunteer_activism_rounded, twoPass: _tpActor),
      MidSocMathNode(kind: MidSocMathKind.wrap, session: '정리', label: '최종정리', title: '변하는 사회 속의 세계 시민', sub: '연관관계 · 나의 실천', icon: Icons.hub_rounded, lesson: _wrap),
    ], () => kMs210QuizBank, practiceAfter: const {'개념 ②': 'l2', '개념 ④': 'l4'}),
  );
}

/// 원고 전체(시험 · Word 용).
const ms210Sources = {'lesson1': kMs210Lesson1, 'lesson2': kMs210Lesson2, 'solve1': kMs210Solve1, 'lesson3': kMs210Lesson3, 'lesson4': kMs210Lesson4, 'solve2': kMs210Solve2, 'wrap': kMs210Wrap};
