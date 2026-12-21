/// 영문법 호롱이 수업 데이터([GrammarLessonSpec]) → 공용 템플릿 재료로 바꾸는 어댑터.
///
/// - 개념 대화: 공용 스텝 개념 틀(`ElemStepConceptView`)의 [ElemLessonPlan].
///   인트로는 공용 `intro` 형식, 장면은 영문법 전용 등록 형식 [kGrammarBoardPage]
///   (왼쪽 기억할 개념 보드 + 오른쪽 공용 호롱 대화)로 그린다.
/// - 개념 퀴즈: 과학 · 사회 · 정보 공용 O/X · 실전 화면(`AssessmentScreen`)의 [AssessmentItem].
library;

import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

/// 영문법 「왼쪽 핵심 개념 보드 + 오른쪽 호롱 대화」 페이지 형식 이름(코드에서만 쓰는 등록 형식).
const String kGrammarBoardPage = 'eg.conceptBoard';

ElemLessonPlan grammarLessonPlan(GrammarLessonSpec spec) => ElemLessonPlan(
      unitId: spec.levelId,
      treeId: spec.levelId,
      title: spec.title,
      steps: [
        ElemConceptStep(
          title: '왜 배울까?',
          type: ElemPageTypes.intro,
          fields: {'question': spec.why, 'unitTitle': spec.title},
          beats: [ElemStepBeat(speech: spec.why)],
        ),
        for (final (index, scene) in spec.scenes.indexed)
          ElemConceptStep(
            title: scene.title,
            type: kGrammarBoardPage,
            fields: {'lesson': spec.levelId, 'scene': '$index'},
            beats: [for (final beat in scene.beats) _beat(beat)],
          ),
      ],
    );

ElemStepBeat _beat(GrammarLessonBeat beat) => ElemStepBeat(
      speech: beat.speech,
      student: beat.student,
      prompt: beat.asks
          ? ElemStepPrompt(
              question: beat.question,
              answer: beat.answer,
              choices: beat.choices,
              hint: beat.hint,
              reveal: beat.reveal.isNotEmpty ? beat.reveal : '정답은 「${beat.answer}」예요.',
              reactions: beat.reactions,
            )
          : null,
    );

/// 개념 O/X → 공용 O/X 문항(문장 전체 판정).
List<AssessmentItem> grammarOxItems(GrammarLessonSpec spec) => [
      for (final q in spec.oxQuiz)
        AssessmentItem(
          id: q.id,
          prompt: q.prompt,
          explanation: q.explanation,
          wholeStatementOx: true,
          falseClause: q.truth ? null : 0,
          correction: q.truth ? null : q.correction,
        ),
    ];

/// 개념 객관식 → 공용 객관식 문항.
List<AssessmentItem> grammarChoiceItems(GrammarLessonSpec spec) => [
      for (final q in spec.choiceQuiz)
        AssessmentItem(
          id: q.id,
          prompt: q.prompt,
          options: q.options,
          correctOption: q.correctIndex,
          explanation: q.explanation,
        ),
    ];
