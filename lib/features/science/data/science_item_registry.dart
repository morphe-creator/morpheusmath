import 'dart:math';

import 'package:morpheusmath/features/science/data/science_item_sources.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 풀·매개변수형 소스를 기존 문항 목록에 끼워 넣는 등록부.
///
/// 기존 정적 문항은 그대로 두고, 문항 id가 등록된 슬롯과 같을 때만 그 자리를
/// 출제 때 구체화한 SciencePredictItem으로 바꾼다. 등록이 없는 단원은 같은 목록
/// 인스턴스를 그대로 돌려준다.
///
/// 시드 규칙(「세션」 = 등록부의 시드 한 번):
/// - 호출에 `seed`를 주면 그 시드로만 출제한다(재현·테스트).
/// - 주지 않으면 세션 시드를 쓴다. 같은 세션에서는 같은 슬롯이 늘 같은 문항으로
///   나오고(화면을 다시 그려도, 대결 문항을 다시 만들어도 같다), 앱을 새로 켜면
///   세션 시드가 새로 정해진다.
/// - [startNewSession]은 세션을 새로 시작한다. 시드를 주면 그 시드로 고정하고,
///   안 주면 새로 뽑되 직전 세션에서 낸 조합과 같은 조합은 피한다.
class ScienceItemRegistry {
  ScienceItemRegistry(Iterable<ScienceItemSource> sources, {Random? random})
      : _random = random ?? Random(),
        _sources = _index(sources) {
    _sessionSeed = _freshSeed();
  }

  /// 앱이 쓰는 기본 등록부([ScienceItemSources.all]).
  static final ScienceItemRegistry instance =
      ScienceItemRegistry(ScienceItemSources.all);

  final Random _random;
  final Map<String, ScienceItemSource> _sources;
  late int _sessionSeed;
  bool _avoidPrevious = true;
  Map<String, String> _served = {};
  Map<String, String> _previous = {};

  static Map<String, ScienceItemSource> _index(
    Iterable<ScienceItemSource> sources,
  ) {
    final map = <String, ScienceItemSource>{};
    for (final source in sources) {
      if (map.containsKey(source.slotId)) {
        throw ArgumentError('슬롯 id가 둘 이상 등록됨: ${source.slotId}');
      }
      map[source.slotId] = source;
    }
    return Map.unmodifiable(map);
  }

  bool get isEmpty => _sources.isEmpty;

  List<ScienceItemSource> get sources => _sources.values.toList();

  Iterable<String> get slotIds => _sources.keys;

  /// 풀·매개변수형을 쓰는 단원(주제) id.
  Set<String> get topicIds => {
        for (final id in _sources.keys) ScienceItemSlots.topicOf(id),
      };

  bool usesSources(String topicId) => topicIds.contains(topicId);

  ScienceItemSource? sourceFor(String slotId) => _sources[slotId];

  /// 지금 세션의 시드.
  int get sessionSeed => _sessionSeed;

  int _freshSeed() => _random.nextInt(0x7fffffff);

  /// 세션을 새로 시작한다. [seed]를 주면 그 시드로 고정(재현), 없으면 새로 뽑고
  /// 직전 세션과 같은 조합이 나오지 않게 한다.
  void startNewSession([int? seed]) {
    _previous = _served;
    _served = {};
    _avoidPrevious = seed == null;
    _sessionSeed = seed ?? _freshSeed();
  }

  ScienceMaterializedItem _draw(
    ScienceItemSource source,
    int baseSeed, {
    required bool session,
  }) {
    final previous = session && _avoidPrevious ? _previous[source.slotId] : null;
    for (var attempt = 0;; attempt++) {
      final seed = (baseSeed + attempt * 7919) & 0x7fffffff;
      final drawn = source.materialize(
        ScienceItemSlots.randomFor(seed, source.slotId),
        seed: seed,
      );
      if (previous != null && drawn.signature == previous && attempt < 8) {
        continue;
      }
      if (session) _served[source.slotId] = drawn.signature;
      return drawn;
    }
  }

  /// 한 슬롯을 구체화한다. 등록이 없으면 null.
  ScienceMaterializedItem? materialize(String slotId, {int? seed}) {
    final source = _sources[slotId];
    if (source == null) return null;
    return _draw(source, seed ?? _sessionSeed, session: seed == null);
  }

  /// 목록에서 등록된 슬롯만 구체화한 문항으로 바꾼다. 순서·개수·나머지 문항은 그대로다.
  List<SciencePredictItem> apply(List<SciencePredictItem> items, {int? seed}) {
    if (_sources.isEmpty) return items;
    List<SciencePredictItem>? out;
    for (var i = 0; i < items.length; i++) {
      final source = _sources[items[i].id];
      if (source == null) continue;
      out ??= List.of(items);
      out[i] = _draw(source, seed ?? _sessionSeed, session: seed == null).item;
    }
    return out ?? items;
  }

  /// 암기 퀴즈에도 같은 규칙을 적용한다. 바뀐 퀴즈가 없으면 같은 팩을 돌려준다.
  ScienceMemoryPack applyToPack(ScienceMemoryPack pack, {int? seed}) {
    final quizzes = apply(pack.quizzes, seed: seed);
    if (identical(quizzes, pack.quizzes)) return pack;
    return ScienceMemoryPack(
      formulas: pack.formulas,
      examples: pack.examples,
      mustRemember: pack.mustRemember,
      quizzes: quizzes,
    );
  }
}
