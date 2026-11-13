import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/study_psych_test.dart';

void main() {
  test('서포터 2남 2녀와 초상 경로', () {
    final ids = CounselCharacter.supporters.map((c) => c.id).toList();
    expect(ids, [
      CounselCharacterId.mir,
      CounselCharacterId.sora,
      CounselCharacterId.rian,
      CounselCharacterId.haon,
    ]);
    expect(CounselCharacter.mir.roleLine, contains('격려'));
    expect(CounselCharacter.sora.roleLine, contains('계획'));
    expect(CounselCharacter.rian.roleLine, contains('해설'));
    expect(CounselCharacter.haon.roleLine, contains('동기'));
    for (final who in CounselCharacter.supporters) {
      expect(who.spriteAsset, contains('supporters/'));
      expect(who.id.isSupporter, isTrue);
    }
  });

  test('심리테스트는 문항 8개, 보기 4개', () {
    expect(StudyPsychTest.questions, hasLength(8));
    for (final q in StudyPsychTest.questions) {
      expect(q.choices, hasLength(4));
      expect(
        q.choices.map((c) => c.characterId).toSet(),
        {
          CounselCharacterId.mir,
          CounselCharacterId.sora,
          CounselCharacterId.rian,
          CounselCharacterId.haon,
        },
      );
    }
  });

  test('같은 유형만 고르면 그 서포터가 나온다', () {
    expect(StudyPsychTest.score(List.filled(8, 0)).winner, CounselCharacterId.mir);
    expect(StudyPsychTest.score(List.filled(8, 1)).winner, CounselCharacterId.sora);
    expect(StudyPsychTest.score(List.filled(8, 2)).winner, CounselCharacterId.rian);
    expect(StudyPsychTest.score(List.filled(8, 3)).winner, CounselCharacterId.haon);
  });

  test('동점이면 미르·소라·리안·하온 순으로 앞선 쪽이 이긴다', () {
    final mixed = [0, 1, 0, 1, 0, 1, 2, 3];
    final result = StudyPsychTest.score(mixed);
    expect(result.scores[CounselCharacterId.mir], 3);
    expect(result.scores[CounselCharacterId.sora], 3);
    expect(result.winner, CounselCharacterId.mir);
    expect(StudyPsychTest.readingFor(result.winner), contains('미르'));
  });
}
