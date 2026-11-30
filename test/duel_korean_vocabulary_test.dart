import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('대결실 과목 목록과 어휘 트리가 연결된다', () async {
    expect(
      DuelStageTrees.createSubjects,
      contains(HomeworkSubject.koreanVocab),
    );

    final roots = await DuelStageTrees.forSubject(HomeworkSubject.koreanVocab);
    expect(roots, isNotEmpty);
    final leaves = [for (final root in roots) ...root.leafIds];
    expect(leaves, isNotEmpty);
    expect(leaves.every((id) => id.startsWith('kv:')), isTrue);
  });

  test('국어 어휘 대결은 선택한 묶음에서 4지선다를 만든다', () async {
    final roots = await DuelStageTrees.forSubject(HomeworkSubject.koreanVocab);
    final stageId = roots.first.leafIds.first;
    final entries = await KoreanVocabularyTrainingRepository.load();
    final questions = DuelQuestionFactory.build(
      subject: HomeworkSubject.koreanVocab,
      stageIds: [stageId],
      count: 10,
      seed: 27,
      koreanVocabularyEntries: entries,
    );

    expect(questions, isNotEmpty);
    for (final question in questions) {
      expect(question.options, hasLength(4), reason: question.id);
      expect(question.options.toSet(), hasLength(4), reason: question.id);
      expect(
        question.correctIndex,
        inInclusiveRange(0, question.options.length - 1),
        reason: question.id,
      );
      expect(question.prompt, contains('다음 뜻에 알맞은 낱말은?'));
      if (question.sentence.contains('예문:')) {
        final answer = question.options[question.correctIndex];
        final start = question.sentence.indexOf('예문:') + '예문:'.length;
        final example = question.sentence.substring(start).trim();
        expect(example.contains(answer), isFalse, reason: question.id);
      }
      expect(question.gloss, isEmpty);
    }
  });

  test('국어 어휘 대결 문항은 방 씨앗에 따라 보기 순서를 바꿀 수 있다', () async {
    final roots = await DuelStageTrees.forSubject(HomeworkSubject.koreanVocab);
    final stageId = roots.first.leafIds.first;
    final entries = await KoreanVocabularyTrainingRepository.load();
    final first = DuelQuestionFactory.build(
      subject: HomeworkSubject.koreanVocab,
      stageIds: [stageId],
      count: 10,
      seed: 1,
      koreanVocabularyEntries: entries,
    );
    final sameSeed = DuelQuestionFactory.build(
      subject: HomeworkSubject.koreanVocab,
      stageIds: [stageId],
      count: 10,
      seed: 1,
      koreanVocabularyEntries: entries,
    );

    expect(first.map((q) => q.id).toList(), sameSeed.map((q) => q.id).toList());
    expect(
      first.map((q) => q.options).toList(),
      sameSeed.map((q) => q.options).toList(),
    );
    expect(
      DuelQuestionFactory.shufflesChoices(
        HomeworkSubject.koreanVocab,
        first.first,
      ),
      isTrue,
    );
  });
}
