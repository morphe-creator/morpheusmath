/// 「매일 화분 키우기」 화면 상태(규칙 + 저장 + 시계).
library;

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_content.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_store.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_rules.dart';

class ElemSciPlantMission extends ChangeNotifier {
  ElemSciPlantMission({required this.store, this.clock = const ElemSciPlantSystemClock()});

  final ElemSciPlantStore store;
  final ElemSciPlantClock clock;

  PlantPot? pot;
  List<PlantPot> archive = [];
  Set<String> badges = {};

  /// 마지막 행동의 피드백(말풍선에 보여 줘요).
  List<PlantFeedback> feedback = const [];

  /// 방금 받은 배지(축하 띠).
  List<String> freshBadges = const [];

  /// 반짝임 트리거(성장·정답 때 올라가요).
  int sparkle = 0;

  bool loaded = false;

  String get today => plantDayKey(clock.now());

  /// 저장된 화분을 불러오고 오늘 날짜로 맞춰요.
  Future<void> load() async {
    pot = store.loadActive();
    archive = store.loadArchive();
    badges = store.loadBadges();
    loaded = true;
    await refreshDay();
  }

  /// 날짜가 바뀌었으면 화분을 오늘로 넘겨요(앱을 켠 채 자정이 지나도 맞아요).
  Future<void> refreshDay({bool notify = true}) async {
    final p = pot;
    if (p == null) {
      if (notify) notifyListeners();
      return;
    }
    final changed = p.lastDate != today;
    final fb = ElemSciPlantRules.rollover(p, today);
    if (changed) {
      if (fb.isNotEmpty) {
        feedback = fb;
        freshBadges = const [];
      }
      await store.saveActive(p);
    }
    if (notify) notifyListeners();
  }

  /// 새 화분 시작. 지금 화분은 보관함으로 옮겨요(기록은 그대로 남아요).
  Future<void> start(PlantSpecies species) async {
    final old = pot;
    if (old != null) {
      archive = [...archive, old];
      await store.saveArchive(archive);
    }
    final p = PlantPot.start(species, today, id: '${species.id}-$today-${archive.length}');
    pot = p;
    feedback = [PlantFeedback(PlantFeedbackKind.newDay, '${species.name} 씨를 심었어요! 먼저 흙에 물을 줘요.', badges: const ['stage-seed'])];
    _grant(['stage-seed']);
    await _save();
  }

  Future<void> water() => _act((p) => ElemSciPlantRules.water(p));
  Future<void> rest() => _act((p) => ElemSciPlantRules.rest(p));
  Future<void> drain() => _act((p) => ElemSciPlantRules.drain(p));
  Future<void> sun(PlantSunSpot spot) => _act((p) => ElemSciPlantRules.sun(p, spot));
  Future<void> answer(int choice) => _act((p) => ElemSciPlantRules.answer(p, choice));
  Future<void> discover() => _act((p) => ElemSciPlantRules.discover(p));
  Future<void> writeJournal({required String emoji, required String chip, String memo = ''}) =>
      _act((p) => ElemSciPlantRules.journal(p, emoji: emoji, chip: chip, memo: memo));

  PlantCard? get todayCard => pot == null ? null : ElemSciPlantRules.todayCard(pot!);

  /// 회고에 쓸 화분(초3 때 다 키운 첫 화분 → 없으면 지금 화분).
  PlantPot? get retroPot => pickRetroPot(archive, pot);

  /// 성장 비교에 쓸 화분들(보관함 + 지금, 최근 3개).
  List<PlantPot> get comparePots {
    final all = [...archive, ?pot];
    return all.length > 3 ? all.sublist(all.length - 3) : all;
  }

  Future<void> _act(List<PlantFeedback> Function(PlantPot p) run) async {
    final p = pot;
    if (p == null) return;
    await refreshDay(notify: false);
    final fb = run(p);
    if (fb.isEmpty) {
      notifyListeners();
      return;
    }
    feedback = fb;
    final got = <String>[for (final f in fb) ...f.badges];
    _grant(got);
    if (fb.any((f) =>
        f.kind == PlantFeedbackKind.grew ||
        f.kind == PlantFeedbackKind.stageUp ||
        f.kind == PlantFeedbackKind.finished ||
        f.kind == PlantFeedbackKind.quizRight ||
        f.kind == PlantFeedbackKind.revived)) {
      sparkle++;
    }
    await _save();
  }

  void _grant(List<String> ids) {
    final fresh = [for (final id in ids.toSet()) if (!badges.contains(id)) id];
    badges = {...badges, ...fresh};
    freshBadges = fresh;
  }

  Future<void> _save() async {
    await store.saveActive(pot);
    await store.saveBadges(badges);
    notifyListeners();
  }
}
