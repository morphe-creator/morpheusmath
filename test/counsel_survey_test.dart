import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/counsel/data/counsel_form_inventory.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_letter.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_survey.dart';
import 'package:morpheusmath/features/counsel/services/counsel_letter_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('설문은 친구·가족·학교·기타로 시작하고 2~3단계 잎이 있다', () {
    expect(CounselSurvey.topics.map((t) => t.label).toList(), [
      '친구',
      '가족',
      '학교',
      '기타',
    ]);
    for (final topic in CounselSurvey.topics) {
      expect(topic.children, isNotEmpty, reason: topic.id);
      for (final mid in topic.children) {
        expect(mid.children, isNotEmpty, reason: mid.id);
        for (final leaf in mid.children) {
          expect(leaf.isLeaf, isTrue, reason: leaf.id);
        }
      }
    }
  });

  test('상담 세 사람은 친구·분석가·선생님 역할이다', () {
    expect(CounselCharacter.counselors.map((c) => c.id).toList(), [
      CounselCharacterId.eunseol,
      CounselCharacterId.heukseol,
      CounselCharacterId.dad,
    ]);
    expect(CounselCharacter.eunseol.roleLine, contains('친구'));
    expect(CounselCharacter.heukseol.roleLine, contains('분석가'));
    expect(CounselCharacter.dad.displayName, '선생님');
    expect(CounselCharacter.eunseol.spriteAsset, contains('counsel'));
    expect(CounselCharacter.heukseol.spriteAsset, contains('counsel'));
  });

  test('편지 JSON에서 본문을 읽고 500자를 넘기면 자른다', () {
    expect(
      CounselLetterService.parseLetter('{"letter":"안녕, 잘 들어 줘서 고마워."}'),
      '안녕, 잘 들어 줘서 고마워.',
    );
    final long = '가' * 620;
    final cut = CounselLetterService.parseLetter('{"letter":"$long"}');
    expect(cut.length, CounselLetterBounds.maxChars);
  });

  test('상담신청서는 기본 3장이고 한 장씩 쓰고 돌려준다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final bag = CounselFormInventory(prefs);
    expect(bag.count, CounselFormInventory.initialCount);
    expect(StarEconomy.counselFormOmniCost, 1);
    expect(await bag.spendOne(), isTrue);
    expect(bag.count, 2);
    await bag.refundOne();
    expect(bag.count, 3);
    expect(prefs.getBool(StorageKeys.counselFormsGranted), isTrue);
  });
}
