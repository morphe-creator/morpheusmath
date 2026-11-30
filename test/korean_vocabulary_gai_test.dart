import "dart:convert";

import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart";
import "package:morpheusmath/features/korean/data/korean_vocabulary_training.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("가이 remains in the official source but is held out of study", () async {
    final raw = await rootBundle.loadString(
      "assets/words/korean_basic_vocabulary_grade4_5.json",
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final official = (decoded["entries"] as List<dynamic>)
        .whereType<Map<String, dynamic>>();
    expect(
      official.any(
        (entry) =>
            entry["id"] == "official-4-00079" && entry["word"] == "가이",
      ),
      isTrue,
    );

    final entries = await KoreanVocabularyTrainingRepository.load();
    expect(
      entries.any(
        (entry) => entry.id == "official-4-00079" || entry.word == "가이",
      ),
      isFalse,
    );
    expect(
      KoreanVocabularyTrainingRepository.isExcludedFromStudy(
        "official-4-00079",
      ),
      isTrue,
    );

    final elementary = entries.where(
      (entry) => entry.band == KoreanVocabularyTrainingBand.elementary5to6,
    );
    final units = KoreanVocabularyTrainingRepository.treeUnits(elementary);
    expect(
      units.any((unit) => unit.entries.any((entry) => entry.word == "가이")),
      isFalse,
    );

    final first = units.firstWhere(
      (unit) => unit.initial == "ㄱ" && unit.index == 1,
    );
    expect(first.entries.first.word, "가동");
    expect(first.entries.last.word, "가열");
    expect(first.span, "가동 · 가열");
    expect(first.entries, hasLength(9));
    expect(
      KoreanVocabularyHomework.leafTitle(
        KoreanVocabularyTrainingBand.elementary5to6,
        first,
      ),
      "초등 고학년 · 가동 · 가열",
    );
    expect(
      KoreanVocabularyHomework.stageId(
        KoreanVocabularyTrainingBand.elementary5to6,
        first,
      ),
      "kv:elementary5to6:ㄱ:1",
    );

    final second = units.firstWhere(
      (unit) => unit.initial == "ㄱ" && unit.index == 2,
    );
    expect(second.entries, hasLength(10));
    expect(
      second.entries.first.word.compareTo("가열"),
      greaterThan(0),
    );

    final assessments = KoreanVocabularyTrainingRepository.treeAssessments(
      elementary,
    );
    final giyeok = assessments.firstWhere((item) => item.initial == "ㄱ");
    expect(giyeok.entries.any((entry) => entry.word == "가이"), isFalse);
  });
}