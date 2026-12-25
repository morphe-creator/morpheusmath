import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_diagnostic_history.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_track_handoff_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 한 단계를 모두 마친 뒤 다음 등급을 정하는 짧은 평가.
/// 다음 단계 통합평가 문항을 쓰되, 이미 쓴 문항은 제외한다. 새 요금은 없다.
class StagedReadingStageDiagnosticScreen extends ConsumerStatefulWidget {
  const StagedReadingStageDiagnosticScreen({
    super.key,
    required this.fieldId,
    required this.completedStage,
    this.track,
  });

  final String fieldId;
  final int completedStage;
  final StagedReadingTrack? track;

  @override
  ConsumerState<StagedReadingStageDiagnosticScreen> createState() =>
      _StagedReadingStageDiagnosticScreenState();
}

class _PreparedItem {
  _PreparedItem({
    required this.question,
    required this.choices,
    required this.answerIndex,
  });

  final StagedReadingQuestion question;
  final List<String> choices;
  final int answerIndex;
}

class _StagedReadingStageDiagnosticScreenState
    extends ConsumerState<StagedReadingStageDiagnosticScreen> {
  final _random = Random();
  final List<_PreparedItem> _items = [];
  final List<int?> _picked = [];
  var _index = 0;
  var _ready = false;
  var _showResult = false;
  var _correct = 0;
  StagedReadingPlacement? _placement;

  int? get _diagnosticStage => StagedReadingAdaptivePlanner.nextStage(
    widget.fieldId,
    widget.completedStage,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _boot();
    });
  }

  void _boot() {
    final stage = _diagnosticStage;
    if (stage == null) {
      setState(() => _ready = true);
      return;
    }
    final prefs = ref.read(sharedPreferencesProvider);
    final used = StagedReadingDiagnosticHistory.load(prefs);
    final questions = StagedReadingAdaptivePlanner.stageDiagnosticItems(
      field: widget.fieldId,
      diagnosticStage: stage,
      usedIds: used,
    );
    _items
      ..clear()
      ..addAll([for (final question in questions) _prepareItem(question)]);
    _picked
      ..clear()
      ..addAll(List<int?>.filled(_items.length, null));
    _index = 0;
    _showResult = false;
    setState(() => _ready = true);
  }

  _PreparedItem _prepareItem(StagedReadingQuestion question) {
    final order = List<int>.generate(question.choices.length, (i) => i)
      ..shuffle(_random);
    return _PreparedItem(
      question: question,
      choices: [for (final i in order) question.choices[i]],
      answerIndex: order.indexOf(question.answerIndex),
    );
  }

  void _select(int index) {
    setState(() => _picked[_index] = index);
  }

  Future<void> _next() async {
    if (_picked[_index] == null) return;
    if (_index < _items.length - 1) {
      setState(() => _index++);
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    var correct = 0;
    for (var i = 0; i < _items.length; i++) {
      if (_picked[i] != null && _picked[i] == _items[i].answerIndex) {
        correct++;
      }
    }
    final prefs = ref.read(sharedPreferencesProvider);
    await StagedReadingDiagnosticHistory.record(prefs, [
      for (final item in _items) item.question.id,
    ]);
    final placement = StagedReadingAdaptivePlanner.placementFromStageDiagnostic(
      field: widget.fieldId,
      completedStage: widget.completedStage,
      correct: correct,
      total: _items.length,
    );
    await StagedReadingPlacementStore.savePlacement(prefs, placement);
    await StagedReadingPlacementStore.savePendingCue(prefs, null);
    if (!mounted) return;
    setState(() {
      _correct = correct;
      _placement = placement;
      _showResult = true;
    });
  }

  StagedReadingTrack? _resultTrack() {
    final placement = _placement;
    if (placement != null) {
      return StagedReadingTrack.ofStage(placement.startStage);
    }
    if (widget.track != null) return widget.track;
    return StagedReadingTrack.ofStage(widget.completedStage);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const StagedReadingScaffold(
        title: '다음 단계 진단평가',
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_diagnosticStage == null) {
      return StagedReadingScaffold(
        title: '다음 단계 진단평가',
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          children: [
            const Text(
              '이 분야의 단계를 모두 마쳤어요.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(
                StagedReadingRoutes.todayOf(
                  widget.fieldId,
                  track: _resultTrack(),
                ),
              ),
              child: const Text('오늘의 이야기로'),
            ),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return StagedReadingScaffold(
        title: '다음 단계 진단평가',
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          children: [
            const Text(
              '지금은 남은 진단 문항이 없어요. 다음 단계 이야기부터 이어서 보면 돼요.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final prefs = ref.read(sharedPreferencesProvider);
                final placement =
                    StagedReadingAdaptivePlanner.placementFromStageDiagnostic(
                      field: widget.fieldId,
                      completedStage: widget.completedStage,
                      correct: 0,
                      total: 0,
                    );
                await StagedReadingPlacementStore.savePlacement(
                  prefs,
                  placement,
                );
                if (!context.mounted) return;
                context.go(
                  StagedReadingRoutes.todayOf(
                    widget.fieldId,
                    track: _resultTrack(),
                  ),
                );
              },
              child: const Text('다음 이야기로'),
            ),
          ],
        ),
      );
    }
    if (_showResult) {
      final placement = _placement;
      return StagedReadingScaffold(
        title: '진단 결과',
        body: ListView(
          key: const ValueKey('staged-reading-stage-diagnostic-result'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            StagedReadingCard(
              highlighted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${_items.length}문제 가운데 $_correct문제를 맞혔어요.',
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      height: 1.4,
                    ),
                  ),
                  if (placement != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${placement.studentStartLabel} 이어서 봐요. ${placement.studentPaceHint}',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (placement != null &&
                widget.completedStage <= 5 &&
                StagedReadingTrack.ofStage(placement.startStage) ==
                    StagedReadingTrack.middle) ...[
              const SizedBox(height: 12),
              StagedReadingTrackHandoffCard.toMiddle(
                onTap: () => context.go(
                  StagedReadingRoutes.trainingOf(
                    field: widget.fieldId,
                    track: StagedReadingTrack.middle,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('staged-reading-stage-diagnostic-continue'),
              style: FilledButton.styleFrom(
                backgroundColor: SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => context.go(
                StagedReadingRoutes.todayOf(
                  widget.fieldId,
                  track: _resultTrack(),
                ),
              ),
              child: const Text('오늘의 이야기로'),
            ),
          ],
        ),
      );
    }

    final item = _items[_index];
    final unit = StagedReadingCatalog.unitOfQuestion(item.question.id);
    final passage = unit == null
        ? (item.question.hasAttachedPassage
              ? item.question.passageParagraphs
              : const <String>[])
        : unit.passageFor(item.question);
    final picked = _picked[_index];
    return StagedReadingScaffold(
      title: '다음 단계 진단평가  ·  ${_index + 1}/${_items.length}',
      body: ListView(
        key: ValueKey('staged-reading-stage-diagnostic-$_index'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              '이 평가는 다음 등급을 정하기 위한 짧은 확인이에요.',
              style: TextStyle(
                color: SocialStudyChrome.inkSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (passage.isNotEmpty) ...[
            StagedReadingCard(
              child: StagedReadingParagraphs(
                title: item.question.passageTitle.trim().isEmpty
                    ? null
                    : item.question.passageTitle,
                paragraphs: passage,
              ),
            ),
            const SizedBox(height: 12),
          ],
          StagedReadingCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.question.prompt,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < item.choices.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ChoiceChip(
                      key: ValueKey(
                        'staged-reading-stage-diagnostic-choice-$_index-$i',
                      ),
                      selected: picked == i,
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          '${i < 5 ? const ['①', '②', '③', '④', '⑤'][i] : '${i + 1}.'}  ${item.choices[i]}',
                          style: const TextStyle(
                            color: SocialStudyChrome.ink,
                            height: 1.4,
                          ),
                        ),
                      ),
                      selectedColor: SocialStudyChrome.paperDeep,
                      backgroundColor: SocialStudyChrome.paper,
                      side: const BorderSide(color: SocialStudyChrome.line),
                      onSelected: (_) => _select(i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: ValueKey('staged-reading-stage-diagnostic-next-$_index'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: picked == null ? null : () => unawaited(_next()),
            child: Text(_index < _items.length - 1 ? '다음' : '결과 보기'),
          ),
        ],
      ),
    );
  }
}
