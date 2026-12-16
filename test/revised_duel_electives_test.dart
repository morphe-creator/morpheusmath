import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/duel/data/revised_duel_electives.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

Iterable<String> ids(List<HomeworkTreeNode> tree) =>
    tree.expand((r) => r.children.map((c) => c.id));

void main() {
  test(
    'ESYS22, WCG and other ready electives are selectable only in custom duels',
    () {
      final science = DuelStageTrees.scienceTree();
      final social = DuelStageTrees.socialTree();
      final geoscience = science.singleWhere((r) => r.titleKo == '지구시스템과학');
      final geography = social.singleWhere((r) => r.titleKo == '세계시민과 지리');
      expect(geoscience.children, hasLength(15));
      expect(geography.children, hasLength(13));
      final fixture = [
        (
          HomeworkSubject.science,
          science,
          [
            '역학과 에너지',
            '전자기와 양자',
            '물질과 에너지',
            '화학 반응의 세계',
            '세포와 물질대사',
            '생물의 유전',
            '지구시스템과학',
          ],
        ),
        (
          HomeworkSubject.social,
          social,
          ['세계시민과 지리', '한국지리 탐구', '도시의 미래 탐구', '정치', '법과 사회', '윤리와 사상'],
        ),
      ];
      for (final (subject, tree, courses) in fixture) {
        final newZones = tree
            .where((r) => r.id.startsWith('duel-elective:'))
            .toList();
        expect(newZones.map((r) => r.titleKo), unorderedEquals(courses));
        final leaves = ids(newZones).toList();
        expect(leaves.toSet().length, leaves.length);
        for (final zone in newZones) {
          expect(
            zone.children.map((n) => n.titleKo).toSet().length,
            zone.children.length,
            reason: zone.titleKo,
          );
        }
        for (final stage in leaves) {
          final opposite = subject == HomeworkSubject.science
              ? HomeworkSubject.social
              : HomeworkSubject.science;
          expect(RevisedDuelElectives.itemsFor(opposite, stage), isEmpty);
          final bank = RevisedDuelElectives.itemsFor(subject, stage)!;
          final paper = DuelQuestionFactory.build(
            subject: subject,
            stageIds: [stage],
            count: 10,
            seed: 31,
          );
          expect(paper, hasLength(10), reason: stage);
          expect(paper.map((q) => q.id).toSet().length, paper.length);
          for (final question in paper) {
            expect(
              question.answerLabel,
              bank.singleWhere((q) => q.id == question.id).answerLabel,
              reason: question.id,
            );
          }
        }
      }
      expect(
        ids(HomeworkCurriculumTrees.scienceTree()),
        isNot(contains(geoscience.children.first.id)),
      );
      expect(
        ids(HomeworkCurriculumTrees.socialTree()),
        isNot(contains(geography.children.first.id)),
      );
      expect(
        DuelOnlineBand.values.expand(DuelOnlineBands.stageIds),
        isNot(contains(geoscience.children.first.id)),
      );
    },
  );
  test(
    'room paper is seeded, keeps sources and round-trips identical grading',
    () {
      final cases = [
        (
          HomeworkSubject.science,
          ['revised-science:ESYS22-01', 'revised-science:ESYS22-09'],
        ),
        (HomeworkSubject.social, ['rev-social:WCG-01', 'rev-social:WCG-12']),
      ];
      for (final (subject, stages) in cases) {
        List<DuelQuestion> generate() => DuelQuestionFactory.build(
          subject: subject,
          stageIds: stages,
          count: 20,
          seed: 92,
        );
        final a = generate(), b = generate();
        expect(a, hasLength(20));
        expect(
          a.map((q) => q.toMap()).toList(),
          b.map((q) => q.toMap()).toList(),
        );
        expect(
          a.any((q) => q.sentence.contains(' | ')),
          isTrue,
          reason: subject.name,
        );
        final savedRoom = {
          'hostUid': 'local-host',
          'status': 'playing',
          'subject': subject.wire,
          'stageIds': stages,
          'settingsLocked': true,
          'questionCount': a.length,
          'questions': [for (final q in a) q.toMap()],
          'members': {
            'local-host': {'uid': 'local-host', 'status': 'playing'},
            'local-guest': {'uid': 'local-guest', 'status': 'playing'},
          },
        };
        // Host and guest independently decode the same immutable paper.
        final host = DuelRoom.fromDoc('local-fixture', savedRoom);
        final guest = DuelRoom.fromDoc('local-fixture', savedRoom);
        expect(host.members['local-host'], isNotNull);
        expect(guest.members['local-guest'], isNotNull);
        expect(host.stageIds, guest.stageIds);
        expect(
          host.questions.map((q) => q.toMap()),
          guest.questions.map((q) => q.toMap()),
        );
        expect(
          host.questions.map((q) => q.answerLabel),
          a.map((q) => q.answerLabel),
        );
      }
    },
  );
}
