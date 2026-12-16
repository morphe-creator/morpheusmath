/// 「매일 화분 키우기」 장기 미션 화면.
///
/// 가로 고정 · 좌우 2단: 왼쪽 화분 무대(그림·소품 단추) / 오른쪽 오늘의 돌봄·관찰 일지·한 컷·성장 타임라인.
/// 안내 캐릭터는 호롱이만 써요(은설·흑설 말풍선 없음).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_content.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_store.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_sci_plant_webp_slots.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_models.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_sci_plant_rules.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_controller.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_retro_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_sci_plant_widgets.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';

class ElemSciPlantMissionScreen extends StatefulWidget {
  const ElemSciPlantMissionScreen({
    super.key,
    this.mission,
    this.store,
    this.clock = const ElemSciPlantSystemClock(),
    this.lockLandscape = true,
  });

  /// 테스트·상위 화면에서 상태를 넘길 때. 넘기면 이 화면이 dispose하지 않아요.
  final ElemSciPlantMission? mission;
  final ElemSciPlantStore? store;
  final ElemSciPlantClock clock;

  /// 화면에 들어오면 가로로 고정해요(앱 전체가 가로 고정이면 아무 변화 없음).
  final bool lockLandscape;

  @override
  State<ElemSciPlantMissionScreen> createState() => _ElemSciPlantMissionScreenState();
}

class _ElemSciPlantMissionScreenState extends State<ElemSciPlantMissionScreen> with WidgetsBindingObserver {
  ElemSciPlantMission? _mission;
  bool _ownsMission = false;

  // 관찰 일지 입력
  int? _mood;
  String? _chip;
  final _memo = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.lockLandscape) {
      unawaited(SystemChrome.setPreferredOrientations(const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]));
    }
    unawaited(_init());
  }

  Future<void> _init() async {
    var m = widget.mission;
    if (m == null) {
      final store = widget.store ?? await ElemSciPlantStore.open();
      m = ElemSciPlantMission(store: store, clock: widget.clock);
      _ownsMission = true;
    }
    if (!mounted) {
      if (_ownsMission) m.dispose();
      return;
    }
    m.addListener(_changed);
    setState(() => _mission = m);
    if (!m.loaded) await m.load();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 앱을 다시 켜면 날짜를 다시 맞춰요(자정이 지났을 수 있어요).
    if (state == AppLifecycleState.resumed) unawaited(_mission?.refreshDay());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mission?.removeListener(_changed);
    if (_ownsMission) _mission?.dispose();
    _memo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = _mission;
    final pot = m?.pot;
    return Scaffold(
      backgroundColor: ElemSciColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            ElemSciTopBar(
              title: '매일 화분 키우기',
              subtitle: pot == null ? '식물을 골라 씨를 심어요' : '${pot.species.name} · ${pot.dayIndex}일째 · ${pot.stage.label}',
              accent: ElemSciPlantPalette.save,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: m == null || !m.loaded
                    ? const Center(child: CircularProgressIndicator())
                    : _split(
                        left: pot == null ? const _PickerStage() : _stage(m, pot),
                        right: pot == null ? _picker(m) : _right(m, pot),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 가로면 좌(45)·우(55). 혹시 세로로 열려도 넘치지 않게 위아래로 쌓아요.
  Widget _split({required Widget left, required Widget right}) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth >= c.maxHeight * 0.9 || c.maxWidth >= 560) {
        return Row(
          key: const ValueKey('plant-split-row'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 9, child: left),
            const SizedBox(width: 12),
            Expanded(flex: 11, child: right),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 4, child: left),
          const SizedBox(height: 10),
          Expanded(flex: 6, child: right),
        ],
      );
    });
  }

  // ───────────────────────── 식물 고르기 ─────────────────────────

  Widget _picker(ElemSciPlantMission m) {
    return ElemSciScrollPane(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ElemSciBubble(
            child: Text(
              '어떤 식물을 키워 볼까요? 매일 물과 햇빛을 챙기면 씨앗이 열매가 될 때까지 자라요.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ElemSciColors.ink, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          for (final s in PlantSpecies.values) _speciesCard(m, s),
          if (m.archive.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: PlantButton(
                key: const ValueKey('plant-open-retro'),
                label: '지난 화분 돌아보기',
                emoji: '📔',
                fill: ElemSciPlantPalette.retro,
                onPressed: () => _openRetro(m),
              ),
            ),
        ],
      ),
    );
  }

  Widget _speciesCard(ElemSciPlantMission m, PlantSpecies s) {
    return PlantPanel(
      title: s == PlantSpecies.bean ? '${s.name} (초3 기본)' : s.name,
      emoji: switch (s) { PlantSpecies.bean => '🫘', PlantSpecies.balsam => '🌺', PlantSpecies.sunflower => '🌻' },
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: ElemSciWebpOr(
              key: ValueKey('plant-cover-${s.id}'),
              slotId: plantCoverSlot(s.id),
              resolver: elemSciPlantWebpFor,
              radius: 12,
              fallback: ElemSciPlantStageArt(species: s, stage: PlantStage.flower),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${s.note}\n잘 돌본 날 ${s.daysToFruit}번이면 열매가 맺혀요.',
              style: const TextStyle(color: ElemSciColors.ink, fontSize: 14, fontWeight: FontWeight.w700, height: 1.35),
            ),
          ),
          const SizedBox(width: 8),
          PlantButton(
            key: ValueKey('plant-start-${s.id}'),
            label: '심기',
            fill: ElemSciPlantPalette.save,
            dense: true,
            onPressed: () => unawaited(m.start(s)),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── 왼쪽: 화분 무대 ─────────────────────────

  Widget _stage(ElemSciPlantMission m, PlantPot pot) {
    final sunny = pot.sunToday == PlantSunSpot.window;
    final shade = pot.sunToday == PlantSunSpot.shade;
    return Container(
      key: const ValueKey('plant-stage'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sunny
              ? const [Color(0xFFFFF4C2), Color(0xFFFFFBF2)]
              : shade
                  ? const [Color(0xFFDCE3EA), Color(0xFFF3F1EC)]
                  : const [Color(0xFFE8F4FF), Color(0xFFFFFBF2)],
        ),
        border: Border.all(color: const Color(0xFFE6DFD2), width: 1.5),
      ),
      padding: const EdgeInsets.all(10),
      child: LayoutBuilder(builder: (context, c) {
        final roomy = c.maxHeight >= 300;
        return Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  _pill('${pot.dayIndex}일째', const Color(0xFF6A1B9A)),
                  _pill(pot.stage.label, const Color(0xFF2E7D32)),
                  _pill('키 ${pot.height}칸', const Color(0xFF00695C)),
                  _pill('잎 ${pot.leaves}장', const Color(0xFF33691E)),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Semantics(
                      label: '${pot.species.name} ${pot.stage.label}, ${pot.health.label}',
                      child: Center(
                        child: ElemSciPlantStageArt(
                          key: ValueKey('plant-art-${pot.stage.name}-${pot.health.name}'),
                          species: pot.species,
                          stage: pot.stage,
                          health: pot.health,
                          moisture: pot.moisture,
                        ),
                      ),
                    ),
                  ),
                  if (pot.wateredToday > 0)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: _DropRain(key: ValueKey('rain-${pot.lastDate}-${pot.wateredToday}')),
                    ),
                  Positioned.fill(child: ElemSciSparkle(trigger: m.sparkle)),
                ],
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '기분: ${pot.health.label} · 흙: ${pot.soilLabel}',
                key: const ValueKey('plant-health-line'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: pot.health.wilted ? ElemSciPlantPalette.retryInk : ElemSciPlantPalette.rightInk,
                ),
              ),
            ),
            if (roomy && !pot.finished) ...[
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    _propButton('plant-stage-water', PlantProp.wateringCan, '물 주기', () => unawaited(m.water())),
                    _propButton('plant-stage-sun', PlantProp.windowSun, '창가로', () => unawaited(m.sun(PlantSunSpot.window))),
                    _propButton('plant-stage-shade', PlantProp.shade, '그늘로', () => unawaited(m.sun(PlantSunSpot.shade))),
                    if (pot.health == PlantHealth.soggy)
                      _propButton('plant-stage-drain', PlantProp.saucerDrain, '받침 물 버리기', () => unawaited(m.drain())),
                  ],
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _pill(String text, Color color) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: ElemSciBadge(label: text, color: color),
      );

  Widget _propButton(String key, PlantProp prop, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey(key),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD8CFC0), width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElemSciPlantPropArt(prop: prop, size: 40),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(color: ElemSciColors.ink, fontSize: 15, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────── 오른쪽 ─────────────────────────

  Widget _right(ElemSciPlantMission m, PlantPot pot) {
    return ElemSciScrollPane(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bubble(m, pot),
          if (m.freshBadges.isNotEmpty) _freshBadges(m),
          const SizedBox(height: 12),
          if (pot.finished) _finishedPanel(m, pot) else _carePanel(m, pot),
          _journalPanel(m, pot),
          _cardPanel(m, pot),
          _timelinePanel(m, pot),
        ],
      ),
    );
  }

  Widget _bubble(ElemSciPlantMission m, PlantPot pot) {
    final fb = m.feedback;
    final gentle = fb.any((f) => f.gentle) || pot.health.wilted;
    final lines = <String>[];
    String? tip;
    if (fb.isNotEmpty) {
      for (final f in fb) {
        lines.add(f.message);
        tip ??= f.tip;
      }
    } else {
      lines.add(_guide(pot));
    }
    if (tip == null && pot.health.wilted && !pot.finished) tip = _rescueTip(pot.health);
    return ElemSciBubble(
      key: const ValueKey('plant-feedback'),
      color: gentle ? ElemSciColors.softFill : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in lines)
            Text(l, style: const TextStyle(color: ElemSciColors.ink, fontSize: 16, fontWeight: FontWeight.w800, height: 1.35)),
          if (tip != null) ...[
            const SizedBox(height: 4),
            Text(
              '💡 $tip',
              key: const ValueKey('plant-tip'),
              style: const TextStyle(color: ElemSciPlantPalette.retryInk, fontSize: 15, fontWeight: FontWeight.w800, height: 1.35),
            ),
          ],
        ],
      ),
    );
  }

  String _guide(PlantPot pot) {
    if (pot.finished) return '한살이를 끝까지 돌봤어요! 정말 대단해요.';
    if (!pot.waterDecided) return '먼저 흙을 만져 봐요. 흙이 ${pot.soilLabel}.';
    if (pot.sunToday == null) return '이제 햇빛 자리를 골라 줘요.';
    return '오늘 돌봄 끝! 관찰 일지와 한 컷도 해 볼까요?';
  }

  String _rescueTip(PlantHealth h) => switch (h) {
        PlantHealth.dry || PlantHealth.thirsty => '물을 주면 다시 기운을 차려요. 걱정 마요!',
        PlantHealth.soggy => '받침에 고인 물을 버리고, 내일은 흙부터 만져 봐요.',
        PlantHealth.pale => '창가로 옮겨 햇빛을 쬐어 주면 다시 초록빛이 돼요.',
        PlantHealth.happy => '',
      };

  Widget _freshBadges(ElemSciPlantMission m) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ElemSciPop(
        child: Container(
          key: const ValueKey('plant-fresh-badge'),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFD180), width: 2),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const ElemSciPlantPropArt(prop: PlantProp.badgeFrame, size: 32),
              const Text('새 배지!', style: TextStyle(color: Color(0xFF6D4C00), fontWeight: FontWeight.w900, fontSize: 16)),
              for (final id in m.freshBadges)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElemSciPlantBadgeArt(badgeId: id, size: 36),
                    const SizedBox(width: 6),
                    Text(plantBadgeById(id)?.name ?? id,
                        style: const TextStyle(color: ElemSciColors.ink, fontWeight: FontWeight.w900, fontSize: 15)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _carePanel(ElemSciPlantMission m, PlantPot pot) {
    return PlantPanel(
      key: const ValueKey('plant-care-panel'),
      title: '오늘의 돌봄',
      emoji: '🪴',
      trailing: pot.careDone
          ? const Text('끝!', style: TextStyle(color: ElemSciPlantPalette.rightInk, fontWeight: FontWeight.w900, fontSize: 16))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlantStepHead(
            number: 1,
            title: '물',
            done: pot.waterDecided,
            note: '흙이 ${pot.soilLabel}',
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PlantButton(
                key: const ValueKey('plant-water'),
                label: '물 주기',
                emoji: '💧',
                fill: ElemSciPlantPalette.water,
                onPressed: () => unawaited(m.water()),
              ),
              PlantButton(
                key: const ValueKey('plant-rest'),
                label: '오늘은 쉬기',
                emoji: '✋',
                selected: pot.restedToday,
                onPressed: () => unawaited(m.rest()),
              ),
              if (pot.health == PlantHealth.soggy)
                PlantButton(
                  key: const ValueKey('plant-drain'),
                  label: '받침 물 버리기',
                  emoji: '🪣',
                  fill: ElemSciPlantPalette.drain,
                  onPressed: () => unawaited(m.drain()),
                ),
            ],
          ),
          const SizedBox(height: 8),
          PlantStepHead(number: 2, title: '햇빛', done: pot.sunToday != null, note: '어디에 둘까요?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PlantButton(
                key: const ValueKey('plant-sun-window'),
                label: '창가 햇빛',
                emoji: '☀️',
                fill: pot.sunToday == PlantSunSpot.window ? null : ElemSciPlantPalette.sun,
                selected: pot.sunToday == PlantSunSpot.window,
                onPressed: () => unawaited(m.sun(PlantSunSpot.window)),
              ),
              PlantButton(
                key: const ValueKey('plant-sun-shade'),
                label: '그늘',
                emoji: '🌥️',
                fill: pot.sunToday == PlantSunSpot.shade ? null : ElemSciPlantPalette.shade,
                selected: pot.sunToday == PlantSunSpot.shade,
                onPressed: () => unawaited(m.sun(PlantSunSpot.shade)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _journalPanel(ElemSciPlantMission m, PlantPot pot) {
    final chips = plantSentenceChips(pot.stage, pot.health);
    final today = pot.todayJournal;
    final recent = pot.journal.reversed.take(3).toList();
    final canSave = _mood != null && _chip != null;
    return PlantPanel(
      key: const ValueKey('plant-journal-panel'),
      title: '관찰 일지 한 줄',
      leading: const ElemSciPlantPropArt(prop: PlantProp.journal, size: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (today != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '오늘: ${today.emoji} ${today.chip}${today.memo.isEmpty ? '' : ' · ${today.memo}'}',
                key: const ValueKey('plant-journal-today'),
                style: const TextStyle(color: ElemSciPlantPalette.rightInk, fontWeight: FontWeight.w900, fontSize: 15),
              ),
            ),
          const Text('오늘 기분은?', style: TextStyle(color: ElemSciColors.inkSoft, fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < kPlantMoodChips.length; i++)
                PlantButton(
                  key: ValueKey('plant-mood-$i'),
                  label: kPlantMoodChips[i].label,
                  emoji: kPlantMoodChips[i].emoji,
                  dense: true,
                  selected: _mood == i,
                  onPressed: () => setState(() => _mood = i),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('무엇을 보았나요?', style: TextStyle(color: ElemSciColors.inkSoft, fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < chips.length; i++)
                PlantButton(
                  key: ValueKey('plant-chip-$i'),
                  label: chips[i],
                  dense: true,
                  selected: _chip == chips[i],
                  onPressed: () => setState(() => _chip = chips[i]),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('plant-memo'),
            controller: _memo,
            maxLength: plantMemoMaxLength,
            maxLines: 1,
            style: const TextStyle(color: ElemSciColors.ink, fontSize: 16, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              isDense: true,
              hintText: '더 적고 싶은 말(안 써도 돼요)',
              hintStyle: const TextStyle(color: ElemSciColors.inkSoft),
              filled: true,
              fillColor: const Color(0xFFFFFDF8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: PlantButton(
              key: const ValueKey('plant-journal-save'),
              label: today == null ? '일지에 적기' : '고쳐 적기',
              emoji: '✏️',
              fill: ElemSciPlantPalette.save,
              onPressed: canSave
                  ? () {
                      final mood = kPlantMoodChips[_mood!];
                      unawaited(m.writeJournal(emoji: mood.emoji, chip: _chip!, memo: _memo.text));
                      setState(() {
                        _mood = null;
                        _chip = null;
                        _memo.clear();
                      });
                    }
                  : null,
            ),
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('지난 일지', style: TextStyle(color: ElemSciColors.inkSoft, fontWeight: FontWeight.w800, fontSize: 14)),
            for (final e in recent)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${e.day}일째 ${e.emoji} ${e.chip}${e.memo.isEmpty ? '' : ' · ${e.memo}'}',
                  key: ValueKey('plant-journal-entry-${e.day}'),
                  style: const TextStyle(color: ElemSciColors.ink, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _cardPanel(ElemSciPlantMission m, PlantPot pot) {
    final card = m.todayCard;
    if (card == null || !pot.careDone) {
      return PlantPanel(
        key: const ValueKey('plant-card-locked'),
        title: '오늘의 식물 한 컷',
        leading: const ElemSciPlantPropArt(prop: PlantProp.magnifier, size: 30),
        child: Text(
          pot.finished ? '다음 화분에서 새 한 컷이 기다려요.' : '물과 햇빛 돌봄을 마치면 열려요.',
          style: const TextStyle(color: ElemSciColors.inkSoft, fontWeight: FontWeight.w800, fontSize: 15),
        ),
      );
    }
    final solved = pot.cardSolved;
    final retry = !solved && pot.cardTries > 0;
    return PlantPanel(
      key: const ValueKey('plant-card'),
      title: card.isQuiz ? '오늘의 한 컷 퀴즈' : '오늘의 발견',
      emoji: card.isQuiz ? '❓' : '💡',
      trailing: ElemSciBadge(label: card.topic.label, color: const Color(0xFF00695C)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(builder: (context, c) {
            final w = c.maxWidth.clamp(0.0, 360.0);
            return Center(
              child: SizedBox(
                width: w,
                child: ElemSciPlantSceneArt(slotId: plantCardSlot(card.id), scene: card.scene),
              ),
            );
          }),
          const SizedBox(height: 8),
          Text(card.prompt,
              key: const ValueKey('plant-card-prompt'),
              style: const TextStyle(color: ElemSciColors.ink, fontSize: 17, fontWeight: FontWeight.w900, height: 1.35)),
          const SizedBox(height: 8),
          if (card.isQuiz) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final i in plantChoiceOrder(card, pot.dayIndex))
                  PlantButton(
                    key: ValueKey('plant-card-choice-$i'),
                    label: card.choices[i],
                    dense: true,
                    fill: solved && i == card.answer ? ElemSciPlantPalette.rightFill : null,
                    ink: solved && i == card.answer ? ElemSciPlantPalette.rightInk : null,
                    onPressed: solved ? null : () => unawaited(m.answer(i)),
                  ),
              ],
            ),
            if (retry)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('괜찮아요, 한 번 더 골라 봐요!',
                    key: ValueKey('plant-card-retry'),
                    style: TextStyle(color: ElemSciPlantPalette.retryInk, fontWeight: FontWeight.w900, fontSize: 15)),
              ),
          ] else if (!solved)
            Text(card.explain, style: const TextStyle(color: ElemSciColors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
          if (!card.isQuiz && !solved)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: PlantButton(
                  key: const ValueKey('plant-card-ok'),
                  label: '알았어요!',
                  emoji: '👍',
                  fill: ElemSciPlantPalette.record,
                  onPressed: () => unawaited(m.discover()),
                ),
              ),
            ),
          if (solved)
            Container(
              key: const ValueKey('plant-card-solved'),
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: ElemSciPlantPalette.rightFill, borderRadius: BorderRadius.circular(14)),
              child: Text('✔ ${card.explain}',
                  style: const TextStyle(color: ElemSciPlantPalette.rightInk, fontWeight: FontWeight.w900, fontSize: 15, height: 1.35)),
            ),
        ],
      ),
    );
  }

  Widget _timelinePanel(ElemSciPlantMission m, PlantPot pot) {
    final total = pot.species.daysToFruit;
    return PlantPanel(
      key: const ValueKey('plant-timeline'),
      title: '성장 타임라인',
      leading: const ElemSciPlantPropArt(prop: PlantProp.rulerBlocks, size: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in PlantStage.values) _stageNode(pot, s),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (pot.growth / total).clamp(0.0, 1.0),
              minHeight: 12,
              color: ElemSciPlantPalette.save,
              backgroundColor: const Color(0xFFE8E2D6),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pot.finished
                ? '잘 돌본 날 ${pot.careDays}일 · 연속 최고 ${pot.bestStreak}일'
                : '다음 단계까지 잘 돌본 날 ${pot.growthToNext}번 · 연속 ${pot.streak}일',
            key: const ValueKey('plant-progress-text'),
            style: const TextStyle(color: ElemSciColors.ink, fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final b in kPlantBadges)
                Tooltip(
                  message: b.name,
                  child: ElemSciPlantBadgeArt(
                    key: ValueKey('plant-badge-${b.id}'),
                    badgeId: b.id,
                    size: 38,
                    earned: m.badges.contains(b.id),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PlantButton(
                key: const ValueKey('plant-open-records'),
                label: '기록 카드 ${pot.records.length}장',
                emoji: '🗂️',
                fill: ElemSciPlantPalette.record,
                onPressed: () => _openRecords(pot),
              ),
              PlantButton(
                key: const ValueKey('plant-open-retro'),
                label: '성장 비교 · 초6 이어 보기',
                emoji: '📔',
                fill: ElemSciPlantPalette.retro,
                onPressed: () => _openRetro(m),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stageNode(PlantPot pot, PlantStage s) {
    final reached = pot.stage.index >= s.index;
    final current = pot.stage == s;
    return Container(
      key: ValueKey('plant-timeline-${s.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: reached ? ElemSciColors.goodFill : const Color(0xFFF4F1EA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: current ? ElemSciPlantPalette.save : const Color(0xFFDDD5C7), width: current ? 2.5 : 1.2),
      ),
      child: Text(
        '${reached ? '✔ ' : ''}${s.index + 1}. ${s.label}',
        style: TextStyle(
          color: reached ? ElemSciPlantPalette.rightInk : ElemSciColors.inkSoft,
          fontWeight: FontWeight.w900,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _finishedPanel(ElemSciPlantMission m, PlantPot pot) {
    return PlantPanel(
      key: const ValueKey('plant-finished'),
      title: '한살이 완성!',
      emoji: '🏅',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${pot.species.name}가 씨앗에서 ${pot.species.fruitName}까지 자랐어요. 새 씨를 다시 심으면 한살이가 또 시작돼요.',
            style: const TextStyle(color: ElemSciColors.ink, fontSize: 15, fontWeight: FontWeight.w800, height: 1.4),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in PlantSpecies.values)
                PlantButton(
                  key: ValueKey('plant-new-${s.id}'),
                  label: '${s.name} 새로 심기',
                  emoji: '🌱',
                  fill: ElemSciPlantPalette.save,
                  dense: true,
                  onPressed: () => unawaited(m.start(s)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────── 기록 카드 · 회고 ─────────────────────────

  void _openRecords(PlantPot pot) {
    unawaited(showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        key: const ValueKey('plant-records-dialog'),
        backgroundColor: ElemSciColors.paper,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${pot.species.name} 기록 카드',
                        style: const TextStyle(color: ElemSciColors.ink, fontSize: 18, fontWeight: FontWeight.w900)),
                  ),
                  IconButton(
                    key: const ValueKey('plant-records-close'),
                    tooltip: '닫기',
                    color: ElemSciColors.ink,
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [for (final r in pot.records) PlantRecordCard(species: pot.species, record: r)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  void _openRetro(ElemSciPlantMission m) {
    unawaited(Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ElemSciPlantRetroScreen(mission: m)),
    ));
  }
}

/// 보기 순서(날마다 섞여서 「늘 첫 번째가 정답」이 되지 않아요).
List<int> plantChoiceOrder(PlantCard card, int day) {
  final n = card.choices.length;
  var seed = day * 31;
  for (final u in card.id.codeUnits) {
    seed = (seed * 17 + u) & 0x7fffffff;
  }
  final order = List<int>.generate(n, (i) => i);
  for (var i = n - 1; i > 0; i--) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    final j = seed % (i + 1);
    final t = order[i];
    order[i] = order[j];
    order[j] = t;
  }
  return order;
}

/// 단계 기록 카드 한 장.
class PlantRecordCard extends StatelessWidget {
  const PlantRecordCard({super.key, required this.species, required this.record});

  final PlantSpecies species;
  final PlantStageRecord record;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('plant-record-${record.stage.name}'),
      width: 150,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6DFD2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 96, child: Center(child: ElemSciPlantStageArt(species: species, stage: record.stage))),
          const SizedBox(height: 4),
          Row(
            children: [
              ElemSciPlantBadgeArt(badgeId: plantStageBadgeId(record.stage), size: 26),
              const SizedBox(width: 6),
              Expanded(
                child: Text(record.stage.label,
                    style: const TextStyle(color: ElemSciColors.ink, fontWeight: FontWeight.w900, fontSize: 15)),
              ),
            ],
          ),
          Text('${record.day}일째 · 키 ${record.height}칸',
              style: const TextStyle(color: ElemSciColors.inkSoft, fontWeight: FontWeight.w800, fontSize: 13)),
          Text(record.stage.line, style: const TextStyle(color: ElemSciColors.ink, fontSize: 13, height: 1.3)),
        ],
      ),
    );
  }
}

/// 왼쪽 무대 빈 상태(식물 고르기 전).
class _PickerStage extends StatelessWidget {
  const _PickerStage();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('plant-stage-empty'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFFE8F4FF),
        border: Border.all(color: const Color(0xFFE6DFD2), width: 1.5),
      ),
      padding: const EdgeInsets.all(12),
      child: const Center(
        child: ElemSciPlantStageArt(species: PlantSpecies.bean, stage: PlantStage.seed, moisture: 3),
      ),
    );
  }
}

/// 물 주기 직후 떨어지는 물방울 연출.
class _DropRain extends StatelessWidget {
  const _DropRain({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        builder: (context, v, _) => Opacity(
          opacity: (1 - v).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 40 * v),
            child: const Text('💧💧', style: TextStyle(fontSize: 22)),
          ),
        ),
      ),
    );
  }
}

/// 미션 규칙을 화면 밖에서 쓸 때(예: 진입 버튼 배지) 오늘 할 일이 남았는지.
bool elemSciPlantNeedsCareToday(PlantPot? pot) => pot != null && !pot.finished && !pot.careDone;

/// 초등 과학 맵(학년 카드·초3 단원 목록 등)에 넣는 진입 단추.
/// 오늘 돌봄이 남았으면 작은 💧 점으로 알려 줘요.
class ElemSciPlantMissionEntryButton extends StatefulWidget {
  const ElemSciPlantMissionEntryButton({super.key, this.store, this.clock = const ElemSciPlantSystemClock()});

  final ElemSciPlantStore? store;
  final ElemSciPlantClock clock;

  @override
  State<ElemSciPlantMissionEntryButton> createState() => _ElemSciPlantMissionEntryButtonState();
}

class _ElemSciPlantMissionEntryButtonState extends State<ElemSciPlantMissionEntryButton> {
  ElemSciPlantStore? _store;
  bool _needsCare = false;
  String _sub = '강낭콩부터 키워 봐요';

  @override
  void initState() {
    super.initState();
    unawaited(_peek());
  }

  Future<void> _peek() async {
    final store = widget.store ?? await ElemSciPlantStore.open();
    final pot = store.loadActive();
    if (pot != null) ElemSciPlantRules.rollover(pot, plantDayKey(widget.clock.now())); // 읽기만(저장 안 함)
    if (!mounted) return;
    setState(() {
      _store = store;
      _needsCare = pot == null || elemSciPlantNeedsCareToday(pot);
      _sub = pot == null
          ? '강낭콩부터 키워 봐요'
          : pot.finished
              ? '${pot.species.name} 한살이 완성!'
              : '${pot.species.name} ${pot.dayIndex}일째 · ${pot.stage.label}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const ValueKey('elem-sci-plant-mission-entry'),
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute<void>(builder: (_) => ElemSciPlantMissionScreen(store: _store, clock: widget.clock)),
          );
          if (mounted) unawaited(_peek());
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFA5D6A7), width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 48,
                height: 48,
                child: ElemSciPlantStageArt(species: PlantSpecies.bean, stage: PlantStage.trueLeaf),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('매일 화분 키우기',
                        style: TextStyle(color: ElemSciColors.ink, fontSize: 17, fontWeight: FontWeight.w900)),
                    Text(_sub,
                        key: const ValueKey('elem-sci-plant-mission-entry-sub'),
                        style: const TextStyle(color: ElemSciColors.inkSoft, fontSize: 13, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              if (_needsCare) ...[
                const SizedBox(width: 8),
                const Text('💧', key: ValueKey('elem-sci-plant-mission-entry-dot'), style: TextStyle(fontSize: 18)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
