import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/star_recharge_entry_button.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/social_assessment.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 단원·문제 종류·문항 수를 고르고 평가를 시작한다.
Future<void> showSocialAssessmentDialog({
  required BuildContext context,
  required SocialBook book,
  required SocialAssessmentKind kind,
  required int blueStars,
  required void Function(
    SocialProblemLayer layer,
    List<String> unitIds,
    int count,
  )
  onStart,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xFF2A241C).withValues(alpha: 0.46),
    builder: (context) => _AssessmentDialog(
      book: book,
      kind: kind,
      blueStars: blueStars,
      onStart: onStart,
    ),
  );
}

class _AssessmentDialog extends StatefulWidget {
  const _AssessmentDialog({
    required this.book,
    required this.kind,
    required this.blueStars,
    required this.onStart,
  });

  final SocialBook book;
  final SocialAssessmentKind kind;
  final int blueStars;
  final void Function(
    SocialProblemLayer layer,
    List<String> unitIds,
    int count,
  )
  onStart;

  @override
  State<_AssessmentDialog> createState() => _AssessmentDialogState();
}

class _AssessmentDialogState extends State<_AssessmentDialog> {
  late final List<SocialIntegratedUnit> _units = socialAssessmentUnits(
    widget.kind,
    widget.book,
  );
  late final Set<String> _picked = {for (final unit in _units) unit.id};
  var _layer = SocialProblemLayer.practice;
  var _count = socialAssessmentCounts.first;
  late var _rangeStart = _units.first.number;
  late var _rangeEnd = _units.last.number;
  var _short = false;

  /// 충전 · 교환 뒤 다시 읽은 하늘별(없으면 처음 받은 값).
  int? _blueNow;

  List<SocialIntegratedUnit> get _chosen {
    if (widget.kind == SocialAssessmentKind.integrated) {
      final low = min(_rangeStart, _rangeEnd);
      final high = max(_rangeStart, _rangeEnd);
      return [
        for (final unit in _units)
          if (unit.number >= low && unit.number <= high) unit,
      ];
    }
    return [
      for (final unit in _units)
        if (_picked.contains(unit.id)) unit,
    ];
  }

  int get _pool => socialAssessmentPool(_chosen, _layer).length;

  @override
  Widget build(BuildContext context) {
    final cost = widget.kind.blueCost;
    final rangeLabel =
        '${_units.first.number}단원부터 ${_units.last.number}단원까지';
    // Dark app theme + light paper dialog: force onSurface/ink so chips,
    // dropdowns, and unlabeled Text stay readable on paperCard.
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.light(
          primary: SocialStudyChrome.seal,
          onPrimary: Colors.white,
          surface: SocialStudyChrome.paperCard,
          onSurface: SocialStudyChrome.ink,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: SocialStudyChrome.ink,
          displayColor: SocialStudyChrome.ink,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: SocialStudyChrome.paper,
          selectedColor: SocialStudyChrome.paperDeep,
          disabledColor: SocialStudyChrome.paperDeep.withValues(alpha: 0.5),
          labelStyle: const TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w700,
          ),
          secondaryLabelStyle: const TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w700,
          ),
          side: const BorderSide(color: SocialStudyChrome.line),
          checkmarkColor: SocialStudyChrome.ink,
        ),
      ),
      child: Dialog(
      backgroundColor: SocialStudyChrome.paperCard,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: SocialStudyChrome.line),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.kind.labelKo,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                rangeLabel,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                cost == 0
                    ? '고른 범위의 문제가 무작위로 나옵니다.'
                    : '고른 단원의 문제가 무작위로 나옵니다. 시작할 때마다 하늘별 $cost개가 차감됩니다.',
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  height: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.kind == SocialAssessmentKind.integrated)
                        _rangeRow()
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final unit in _units)
                              FilterChip(
                                key: ValueKey('social-assess-unit-${unit.id}'),
                                label: Text(
                                  '${unit.number} ${unit.title}',
                                  style: const TextStyle(
                                    color: SocialStudyChrome.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                selected: _picked.contains(unit.id),
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      _picked.add(unit.id);
                                    } else {
                                      _picked.remove(unit.id);
                                    }
                                    _short = false;
                                  });
                                },
                              ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      const Text(
                        '문제 종류',
                        style: TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final layer in const [
                            SocialProblemLayer.practice,
                            SocialProblemLayer.exam,
                          ])
                            ChoiceChip(
                              key: ValueKey('social-assess-layer-${layer.name}'),
                              label: Text(
                                layer.labelKo,
                                style: const TextStyle(
                                  color: SocialStudyChrome.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              selected: _layer == layer,
                              onSelected: (_) {
                                setState(() {
                                  _layer = layer;
                                  _short = false;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '고를 수 있는 문제 $_pool문항',
                        style: const TextStyle(
                          color: SocialStudyChrome.inkSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final count in socialAssessmentCounts)
                            ChoiceChip(
                              key: ValueKey('social-assess-count-$count'),
                              label: Text(
                                '$count문항',
                                style: const TextStyle(
                                  color: SocialStudyChrome.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              selected: _count == count,
                              onSelected: _pool >= count
                                  ? (_) => setState(() => _count = count)
                                  : null,
                            ),
                        ],
                      ),
                      if (_short) ...[
                        const SizedBox(height: 10),
                        Text(
                          '하늘별 $cost개가 필요해요. 충전한 뒤 다시 시작해 주세요.',
                          style: const TextStyle(
                            color: SocialStudyChrome.justice,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: StarRechargeEntryButton(
                            kind: StarKind.blue,
                            needed: cost,
                            color: SocialStudyChrome.seal,
                            onResolved: () async {
                              if (!mounted) return;
                              int? now;
                              try {
                                now = ProviderScope.containerOf(context, listen: false)
                                    .read(gamificationRepositoryProvider)
                                    .blueStars;
                              } catch (_) {}
                              setState(() {
                                _blueNow = now;
                                _short = false;
                              });
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: SocialStudyChrome.ink,
                      ),
                      child: const Text('닫기'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('social-assess-start'),
                      onPressed: _pool >= _count && _chosen.isNotEmpty
                          ? _start
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: SocialStudyChrome.seal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('시작'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _rangeRow() {
    return Row(
      children: [
        const Text(
          '범위',
          style: TextStyle(
            color: SocialStudyChrome.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: _numberMenu(start: true)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            '부터',
            style: TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(child: _numberMenu(start: false)),
        const Padding(
          padding: EdgeInsets.only(left: 6),
          child: Text(
            '까지',
            style: TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _numberMenu({required bool start}) {
    final value = start ? _rangeStart : _rangeEnd;
    return DropdownButton<int>(
      key: ValueKey(start ? 'social-assess-from' : 'social-assess-to'),
      isExpanded: true,
      value: value,
      dropdownColor: SocialStudyChrome.paperCard,
      iconEnabledColor: SocialStudyChrome.ink,
      style: const TextStyle(
        color: SocialStudyChrome.ink,
        fontWeight: FontWeight.w700,
      ),
      items: [
        for (final unit in _units)
          DropdownMenuItem(
            value: unit.number,
            child: Text(
              '${unit.number} ${unit.title}',
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
      onChanged: (number) {
        if (number == null) return;
        setState(() {
          if (start) {
            _rangeStart = number;
          } else {
            _rangeEnd = number;
          }
        });
      },
    );
  }

  void _start() {
    final cost = widget.kind.blueCost;
    if (cost > 0 && (_blueNow ?? widget.blueStars) < cost) {
      setState(() => _short = true);
      return;
    }
    final layer = _layer;
    final ids = [for (final unit in _chosen) unit.id];
    final count = _count;
    Navigator.pop(context);
    widget.onStart(layer, ids, count);
  }
}
