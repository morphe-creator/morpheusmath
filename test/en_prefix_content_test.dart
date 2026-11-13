import "dart:convert";
import "dart:io";
import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/word_training/domain/word_models.dart";

void main() {
  test("en-prefix has enforcement not emergency + affix intro parse", () {
    final raw = File("assets/words/middle_en_prefix.json").readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final intro = WordAffixIntro.fromJson((json["prefix_intro"] as Map).cast<String, dynamic>());
    expect(intro.form, contains("en"));
    expect(intro.meaningKo, isNotEmpty);
    expect(RegExp(r"[\uAC00-\uD7A3]").hasMatch(intro.noteKo ?? ""), isTrue);
    final theme = (json["themes"] as List).first as Map;
    final ens = (theme["words"] as List).map((w) => (w as Map)["en"]).toSet();
    expect(ens.contains("emergency"), isFalse);
    expect(ens.contains("enforcement"), isTrue);
    final groups = theme["groups"] as List;
    for (final g in groups) {
      final m = g as Map;
      final en = (m["essential"] as Map)["en"] as String;
      final structure = (m["morpheme"] as Map)["structure_ko"] as String;
      expect(RegExp(r"[\uAC00-\uD7A3]").hasMatch(structure), isTrue, reason: en);
      final cloze = m["cloze"] as Map;
      expect((cloze["sentence"] as String).contains("_____"), isTrue, reason: en);
    }
  });
}
