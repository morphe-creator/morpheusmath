/// 「매일 화분 키우기」 규칙(순수 함수). 화면·저장과 떨어져 있어 단위 테스트가 쉬워요.
///
/// 흙 촉촉함(0~6) 규칙
/// - 하루가 지나면 2씩 말라요(뿌리가 마시고, 잎으로 날아가요).
/// - 물 주기 한 번에 2씩 촉촉해져요. 그래서 하루 한 번이면 알맞게(3) 유지돼요.
/// - 같은 날 또 주거나 촉촉한 흙에 주면 5 이상(질척) → 받침 물 버리기로 바로 4로 돌려요.
/// - 아무리 오래 쉬어도 식물은 죽지 않아요. 바싹 말라도 물 한 번이면 다시 살아나요.
library;

import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_content.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';

enum PlantFeedbackKind {
  newDay,
  welcomeBack,
  watered,
  revived,
  overwatered,
  rested,
  restedDry,
  alreadyWatered,
  drained,
  drainNotNeeded,
  sunWindow,
  sunShade,
  careNoGrowth,
  grew,
  stageUp,
  finished,
  journalSaved,
  quizRight,
  quizRetry,
  discovered,
  locked,
}

class PlantFeedback {
  const PlantFeedback(this.kind, this.message, {this.tip, this.stage, this.badges = const []});

  final PlantFeedbackKind kind;
  final String message;

  /// 다시 살리는 방법 같은 따뜻한 안내.
  final String? tip;

  /// [PlantFeedbackKind.stageUp]일 때 새 단계.
  final PlantStage? stage;

  /// 새로 받은 배지 id.
  final List<String> badges;

  /// 아이를 다독여야 하는 상황(빨강 대신 따뜻한 주황 말풍선).
  bool get gentle => switch (kind) {
        PlantFeedbackKind.overwatered ||
        PlantFeedbackKind.restedDry ||
        PlantFeedbackKind.sunShade ||
        PlantFeedbackKind.careNoGrowth ||
        PlantFeedbackKind.quizRetry ||
        PlantFeedbackKind.alreadyWatered ||
        PlantFeedbackKind.welcomeBack =>
          true,
        _ => false,
      };
}

abstract final class ElemSciPlantRules {
  static const dailyDry = 2;
  static const waterAmount = 2;

  // ───────── 날짜 넘김 ─────────

  /// 오늘 날짜로 화분을 맞춰요. 날이 바뀌지 않았으면 아무것도 하지 않아요.
  static List<PlantFeedback> rollover(PlantPot pot, String today) {
    final diff = plantDaysBetween(pot.lastDate, today);
    if (diff <= 0) return const []; // 같은 날이거나 시계가 거꾸로 가면 그대로 둬요.
    // 어제 하루 마무리
    if (pot.sunToday == PlantSunSpot.shade) {
      pot.shadeStreak++;
    } else if (pot.sunToday == PlantSunSpot.window) {
      pot.shadeStreak = 0;
    }
    if (diff > 1 || !pot.careDone) pot.streak = 0;
    if (!pot.finished) {
      pot.moisture = (pot.moisture - dailyDry * diff).clamp(0, PlantPot.moistureMax);
    }
    pot
      ..wateredToday = 0
      ..restedToday = false
      ..drainedToday = false
      ..sunToday = null
      ..grewToday = false
      ..cardId = null
      ..cardSolved = false
      ..cardTries = 0
      ..lastDate = today;
    _fillHeights(pot);
    if (pot.finished) return const [];
    if (diff > 1) {
      return [
        PlantFeedback(
          PlantFeedbackKind.welcomeBack,
          '$diff일 만이에요! ${pot.species.name}가 기다렸어요.',
          tip: pot.health == PlantHealth.dry ? '흙이 바싹 말랐어요. 물 한 번이면 다시 기운을 차려요.' : '흙을 먼저 만져 보고 돌봐 줘요.',
        ),
      ];
    }
    return [PlantFeedback(PlantFeedbackKind.newDay, '새 아침이에요! 흙은 ${pot.soilLabel}.')];
  }

  // ───────── 물 ─────────

  static List<PlantFeedback> water(PlantPot pot) {
    if (pot.finished) return [_locked(pot)];
    final before = pot.health;
    final second = pot.wateredToday > 0;
    final wasMoist = pot.moisture >= 3;
    pot.wateredToday++;
    pot.restedToday = false;
    pot.moisture = (pot.moisture + waterAmount).clamp(0, PlantPot.moistureMax);
    final out = <PlantFeedback>[];
    if (pot.moisture >= 5) {
      out.add(PlantFeedback(
        PlantFeedbackKind.overwatered,
        second ? '오늘은 벌써 물을 줬어요! 흙이 질척해요.' : '흙이 이미 촉촉했어요. 물이 넘쳐요.',
        tip: '괜찮아요! 받침에 고인 물을 버리면 뿌리가 다시 숨을 쉬어요.',
      ));
    } else if (before == PlantHealth.dry) {
      out.add(PlantFeedback(
        PlantFeedbackKind.revived,
        '꿀꺽꿀꺽! 뿌리가 물을 마시고 다시 일어났어요.',
        badges: const ['rescue'],
      ));
    } else {
      out.add(PlantFeedback(
        PlantFeedbackKind.watered,
        wasMoist ? '물을 줬어요. 흙이 촉촉해요.' : '뿌리가 물을 쭉 빨아들여요.',
      ));
    }
    out.addAll(_check(pot));
    return out;
  }

  /// 흙을 만져 보고 "오늘은 물 쉬기".
  static List<PlantFeedback> rest(PlantPot pot) {
    if (pot.finished) return [_locked(pot)];
    if (pot.wateredToday > 0) {
      return [const PlantFeedback(PlantFeedbackKind.alreadyWatered, '오늘은 이미 물을 줬어요. 내일 또 만나요!')];
    }
    if (pot.moisture < 2) {
      pot.restedToday = false;
      return [
        PlantFeedback(
          PlantFeedbackKind.restedDry,
          '흙을 만져 보니 ${pot.soilLabel}.',
          tip: '말랐을 때는 물을 주는 게 좋아요. 물 주기를 눌러 볼까요?',
        ),
      ];
    }
    pot.restedToday = true;
    final out = <PlantFeedback>[
      PlantFeedback(PlantFeedbackKind.rested, '흙이 ${pot.soilLabel}. 오늘은 물을 쉬어요. 잘 살폈어요!'),
    ];
    out.addAll(_check(pot));
    return out;
  }

  /// 받침에 고인 물 버리기(과습 회복).
  static List<PlantFeedback> drain(PlantPot pot) {
    if (pot.finished) return [_locked(pot)];
    if (pot.moisture < 5) {
      return [const PlantFeedback(PlantFeedbackKind.drainNotNeeded, '받침에 고인 물이 없어요. 흙이 알맞아요.')];
    }
    pot.moisture = 4;
    pot.drainedToday = true;
    final out = <PlantFeedback>[
      PlantFeedback(PlantFeedbackKind.drained, '고인 물을 버렸어요. 뿌리가 후~ 숨을 쉬어요.', badges: const ['rescue']),
    ];
    out.addAll(_check(pot));
    return out;
  }

  // ───────── 햇빛 ─────────

  static List<PlantFeedback> sun(PlantPot pot, PlantSunSpot spot) {
    if (pot.finished) return [_locked(pot)];
    final wasPale = pot.health == PlantHealth.pale;
    pot.sunToday = spot;
    final out = <PlantFeedback>[];
    if (spot == PlantSunSpot.window) {
      out.add(PlantFeedback(
        PlantFeedbackKind.sunWindow,
        wasPale ? '햇빛을 다시 만났어요! 잎이 초록빛을 되찾아요.' : '창가 햇빛을 듬뿍! 잎이 양분을 만들어요.',
        badges: wasPale ? const ['rescue'] : const [],
      ));
    } else {
      out.add(const PlantFeedback(
        PlantFeedbackKind.sunShade,
        '그늘은 시원하지만 빛이 모자라요.',
        tip: '빛이 없으면 잎이 양분을 만들기 어려워요. 창가로 옮겨 볼까요?',
      ));
    }
    out.addAll(_check(pot));
    return out;
  }

  // ───────── 관찰 일지 ─────────

  /// 하루 한 줄. 같은 날 다시 쓰면 고쳐 써요.
  static List<PlantFeedback> journal(PlantPot pot, {required String emoji, required String chip, String memo = ''}) {
    var m = memo.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (m.length > plantMemoMaxLength) m = m.substring(0, plantMemoMaxLength);
    pot.journal.removeWhere((e) => e.date == pot.lastDate);
    pot.journal.add(PlantJournalEntry(
      day: pot.dayIndex,
      date: pot.lastDate,
      stage: pot.stage,
      emoji: emoji,
      chip: chip,
      memo: m,
      height: pot.height,
      leaves: pot.leaves,
    ));
    return [PlantFeedback(PlantFeedbackKind.journalSaved, '관찰 일지에 $emoji 한 줄을 적었어요.')];
  }

  // ───────── 오늘의 한 컷 ─────────

  static PlantCard? todayCard(PlantPot pot) => plantCardById(pot.cardId);

  /// 퀴즈 답 고르기([choice]는 원래 보기 번호).
  static List<PlantFeedback> answer(PlantPot pot, int choice) {
    final card = todayCard(pot);
    if (card == null || pot.cardSolved) return const [];
    if (!card.isQuiz) return discover(pot);
    pot.cardTries++;
    if (choice == card.answer) {
      pot.cardSolved = true;
      pot.quizTotal++;
      if (pot.cardTries == 1) pot.quizRight++;
      if (!pot.seenCards.contains(card.id)) pot.seenCards.add(card.id);
      return [
        PlantFeedback(
          PlantFeedbackKind.quizRight,
          card.explain,
          badges: pot.quizRight >= 5 ? const ['quiz-5'] : const [],
        ),
      ];
    }
    return [const PlantFeedback(PlantFeedbackKind.quizRetry, '아깝다! 화분을 떠올리며 다시 골라 볼까요?')];
  }

  /// 발견 카드 「알았어요」.
  static List<PlantFeedback> discover(PlantPot pot) {
    final card = todayCard(pot);
    if (card == null || pot.cardSolved) return const [];
    pot.cardSolved = true;
    if (!pot.seenCards.contains(card.id)) pot.seenCards.add(card.id);
    return [PlantFeedback(PlantFeedbackKind.discovered, card.explain)];
  }

  // ───────── 내부 ─────────

  static PlantFeedback _locked(PlantPot pot) => PlantFeedback(
        PlantFeedbackKind.locked,
        '${pot.species.name} 한살이를 다 마쳤어요! 새 화분을 시작해 볼까요?',
      );

  static void _fillHeights(PlantPot pot) {
    final n = pot.dayIndex;
    final last = pot.heights.isEmpty ? 0 : pot.heights.last;
    while (pot.heights.length < n) {
      pot.heights.add(last);
    }
    if (pot.heights.length > n && n > 0) pot.heights.removeRange(n, pot.heights.length);
  }

  /// 오늘 돌봄(물 결정 + 햇빛)이 끝났는지 보고, 끝났으면 성장·배지·한 컷을 정해요.
  static List<PlantFeedback> _check(PlantPot pot) {
    if (!pot.careDone) return const [];
    final out = <PlantFeedback>[];
    final badges = <String>[];
    if (pot.lastCareDate != pot.lastDate) {
      pot.lastCareDate = pot.lastDate;
      pot.careDays++;
      pot.streak++;
      if (pot.streak > pot.bestStreak) pot.bestStreak = pot.streak;
      if (pot.streak >= 3) badges.add('streak-3');
      if (pot.streak >= 7) badges.add('streak-7');
    }
    final before = pot.stage;
    if (!pot.grewToday && pot.health == PlantHealth.happy && pot.sunToday == PlantSunSpot.window) {
      pot.grewToday = true;
      pot.growth++;
      _fillHeights(pot);
      pot.heights[pot.dayIndex - 1] = pot.height;
      final after = pot.stage;
      if (after.index > before.index) {
        for (var i = before.index + 1; i <= after.index; i++) {
          final s = PlantStage.at(i);
          pot.records.add(PlantStageRecord(stage: s, day: pot.dayIndex, date: pot.lastDate, height: pot.height));
          badges.add(plantStageBadgeId(s));
        }
        if (after == PlantStage.fruit) {
          pot.finishedDate = pot.lastDate;
          out.add(PlantFeedback(
            PlantFeedbackKind.finished,
            '${pot.species.fruitName} 속에 새 씨가 생겼어요! 한살이 완성!',
            stage: after,
            badges: badges,
          ));
        } else {
          out.add(PlantFeedback(
            PlantFeedbackKind.stageUp,
            '와! 「${after.label}」 단계가 되었어요. ${after.line}',
            stage: after,
            badges: badges,
          ));
        }
      } else {
        out.add(PlantFeedback(
          PlantFeedbackKind.grew,
          '오늘 돌봄 끝! 쑥 자랐어요. 다음 단계까지 ${pot.growthToNext}번 남았어요.',
          badges: badges,
        ));
      }
    } else if (!pot.grewToday) {
      final h = pot.health;
      final why = pot.sunToday == PlantSunSpot.shade
          ? '오늘은 빛이 모자라 쉬어 가요.'
          : '${pot.species.name}가 ${h.label}. 오늘은 쉬어 가요.';
      final tip = switch (h) {
        PlantHealth.soggy => '받침에 고인 물을 버려 주면 다시 자랄 수 있어요.',
        PlantHealth.thirsty || PlantHealth.dry => '물을 주면 다시 기운을 차려요.',
        PlantHealth.pale => '창가로 옮기면 잎이 다시 초록빛이 돼요.',
        PlantHealth.happy => '창가로 옮기면 오늘도 자랄 수 있어요.',
      };
      out.add(PlantFeedback(PlantFeedbackKind.careNoGrowth, why, tip: tip, badges: badges));
    }
    // 오늘의 한 컷 정하기(하루 한 장).
    pot.cardId ??= pickPlantCard(stage: pot.stage, day: pot.dayIndex, seen: pot.seenCards, salt: pot.species.index).id;
    return out;
  }
}
