/// 중등 사회①·② 단원 문항을 입학진단평가·대결실에 내보내는 공용 풀.
///
/// - 원본: 단원마다 ①~⑤ 5지선다 16문항(O/X는 대결·진단에 쓰지 않는다).
/// - 4지선다로 줄인다: 오답 하나를 문항 id로 정한 고정 씨앗으로 뺀 뒤, 같은 씨앗으로 보기를 섞는다.
///   그래서 앱을 다시 켜도 같은 문항은 늘 같은 보기·같은 순서다(대결실은 방 씨앗으로 한 번 더 섞는다).
/// - 빈 보기·중복 보기·정답 범위 밖 문항은 내보내지 않는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';

class MidSocQuizItem {
  const MidSocQuizItem({
    required this.id,
    required this.unit,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explain,
  });

  final String id;
  final MidSocialUnit unit;
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String explain;

  String get unitId => unit.id;
}

abstract final class MidSocQuizPool {
  /// 진단·대결에 내보내는 보기 수.
  static const int choiceCount = 4;

  static final Map<String, List<MidSocQuizItem>> _cache = {};

  /// 단원 id(`ms1-01` … `ms2-10`)인지.
  static bool isUnitId(String id) => MidSocialCourses.unitById(id) != null;

  /// 플랫폼과 상관없이 같은 값을 주는 문자열 해시(FNV-1a 32비트).
  static int stableSeed(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h;
  }

  static List<MidSocQuizItem> itemsOfUnit(MidSocialUnit unit) => _cache.putIfAbsent(
        unit.id,
        () => [
          for (final p in unit.choice) ?toFourChoice(unit, p),
        ],
      );

  static List<MidSocQuizItem> itemsOfUnitId(String unitId) {
    final unit = MidSocialCourses.unitById(unitId);
    return unit == null ? const [] : itemsOfUnit(unit);
  }

  /// 5지선다 → 4지선다. 쓸 수 없는 문항이면 null.
  static MidSocQuizItem? toFourChoice(MidSocialUnit unit, MidSocialProblem p) {
    if (p.kind != MidSocKind.choice) return null;
    final raw = [for (final c in p.choices) c.trim()];
    if (p.answer < 0 || p.answer >= raw.length) return null;
    if (raw.any((c) => c.isEmpty) || raw.toSet().length != raw.length) return null;
    if (p.prompt.trim().isEmpty || raw.length < choiceCount) return null;
    final correct = raw[p.answer];
    final wrong = [for (var i = 0; i < raw.length; i++) if (i != p.answer) raw[i]];
    final rng = Random(stableSeed(p.id));
    while (wrong.length > choiceCount - 1) {
      wrong.removeAt(rng.nextInt(wrong.length));
    }
    final choices = [correct, ...wrong]..shuffle(rng);
    return MidSocQuizItem(
      id: p.id,
      unit: unit,
      question: p.prompt.trim(),
      choices: List.unmodifiable(choices),
      correctIndex: choices.indexOf(correct),
      explain: p.explain,
    );
  }
}
