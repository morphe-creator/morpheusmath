import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 범위·문항 수 선택 후 노랑별로 모의시험을 시작한다.
class CurriculumExamSetupScreen extends ConsumerStatefulWidget {
  const CurriculumExamSetupScreen({super.key, required this.args});

  final CurriculumExamSetupArgs args;

  @override
  ConsumerState<CurriculumExamSetupScreen> createState() =>
      _CurriculumExamSetupScreenState();
}

class _CurriculumExamSetupScreenState
    extends ConsumerState<CurriculumExamSetupScreen> {
  late final Set<String> _selected;
  var _count = 20;
  late final Map<String, int> _scopeCounts;

  CurriculumExamSetupArgs get _args => widget.args;

  bool get _paper => _args.theme == CurriculumExamTheme.paper;

  @override
  void initState() {
    super.initState();
    _selected = {for (final scope in _args.scopes) scope.id};
    _scopeCounts = {
      for (final scope in _args.scopes)
        scope.id: _args.poolOf({scope.id}).length,
    };
  }

  Color get _scaffold => _paper
      ? SocialStudyChrome.paper
      : _args.theme == CurriculumExamTheme.cosmic
          ? LabChrome.navyDeep
          : const Color(0xFF120C08);

  Color get _titleColor => _paper ? SocialStudyChrome.ink : Colors.white;

  Color get _bodyColor => _paper
      ? SocialStudyChrome.inkSoft
      : Colors.white.withValues(alpha: 0.78);

  void _toggleAll(bool select) {
    setState(() {
      _selected
        ..clear()
        ..addAll(select ? _args.scopes.map((scope) => scope.id) : const []);
    });
  }

  Future<void> _start() async {
    final pool = _args.poolOf(_selected);
    final items = CurriculumExam.pick(pool, _count);
    if (items.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('선택한 범위에 연습문제가 없어요.')),
      );
      return;
    }
    final cost = StarEconomy.rangeExamYellowCost(items.length);
    final ok = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: cost,
      actionLabel: _args.actionLabel,
      kind: StarKind.yellow,
      requireConfirm: true,
      category: _args.category,
      contentId: _args.contentId,
    );
    if (!ok || !mounted) return;
    await context.push(
      AppRoutes.curriculumExamSession,
      extra: CurriculumExamSessionArgs(
        titleKo: _args.titleKo,
        theme: _args.theme,
        accent: _args.accent,
        items: items,
        mapRoute: _args.mapRoute,
        backdropAsset: _args.backdropOf?.call(_selected),
        setupExtra: _args,
        onFinished: _args.onFinished,
      ),
    );
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_args.mapRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scopes = _args.scopes;
    final poolLength = [
      for (final id in _selected) _scopeCounts[id] ?? 0,
    ].fold<int>(0, (sum, n) => sum + n);
    final willUse = CurriculumExam.cappedCount(_count, poolLength);
    final cost = StarEconomy.rangeExamYellowCost(willUse);
    final allOn = scopes.isNotEmpty && _selected.length == scopes.length;
    final backdrop = _args.backdropOf?.call(_selected);

    return Scaffold(
      backgroundColor: _scaffold,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (backdrop != null && backdrop.isNotEmpty)
            Positioned.fill(
              child: Image.asset(
                backdrop,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stack) =>
                    ColoredBox(color: _scaffold),
              ),
            ),
          if (!_paper)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xDD120C08),
                      Color(0xA6120C08),
                      Color(0xE6120C08),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  title: _args.titleKo,
                  subtitle: _args.subtitleKo,
                  paper: _paper,
                  onBack: _goBack,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    '출제할 범위를 고르고, 문제 수를 정하세요. 기존 연습문제에서 중복 없이 뽑습니다.',
                    style: TextStyle(color: _bodyColor, height: 1.4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      _Chip(
                        key: const ValueKey('curriculum-exam-select-all'),
                        label: '전체 선택',
                        selected: allOn,
                        paper: _paper,
                        accent: _args.accent,
                        onTap: () => _toggleAll(true),
                      ),
                      const SizedBox(width: 8),
                      _Chip(
                        key: const ValueKey('curriculum-exam-select-none'),
                        label: '전체 해제',
                        selected: _selected.isEmpty,
                        paper: _paper,
                        accent: _args.accent,
                        onTap: () => _toggleAll(false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    key: const ValueKey('curriculum-exam-scope-list'),
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    itemCount: scopes.length,
                    itemBuilder: (context, index) {
                      final scope = scopes[index];
                      final checked = _selected.contains(scope.id);
                      final zoneCount = _scopeCounts[scope.id] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: _paper
                              ? (checked
                                    ? SocialStudyChrome.paperCard
                                    : SocialStudyChrome.paperDeep)
                              : Colors.black.withValues(
                                  alpha: checked ? 0.48 : 0.35,
                                ),
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            key: ValueKey('curriculum-exam-scope-${scope.id}'),
                            onTap: () {
                              setState(() {
                                if (checked) {
                                  _selected.remove(scope.id);
                                } else {
                                  _selected.add(scope.id);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: checked
                                      ? _args.accent
                                      : _paper
                                          ? SocialStudyChrome.line
                                          : LabChrome.cream.withValues(
                                              alpha: 0.45,
                                            ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    checked
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    color: checked
                                        ? _args.accent
                                        : _bodyColor,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          scope.titleKo,
                                          style: TextStyle(
                                            color: _titleColor,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (scope.subtitleKo.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            '${scope.subtitleKo} · 연습 $zoneCount문항',
                                            style: TextStyle(
                                              color: _bodyColor,
                                            ),
                                          ),
                                        ] else
                                          Text(
                                            '연습 $zoneCount문항',
                                            style: TextStyle(color: _bodyColor),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _paper
                          ? SocialStudyChrome.paperCard
                          : Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _paper
                            ? SocialStudyChrome.line
                            : LabChrome.cream.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '문제 수',
                            style: TextStyle(
                              color: _bodyColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (final count
                                  in CurriculumExam.questionCounts) ...[
                                if (count != CurriculumExam.questionCounts.first)
                                  const SizedBox(width: 8),
                                _Chip(
                                  key: ValueKey(
                                    'curriculum-exam-count-$count',
                                  ),
                                  label: '$count',
                                  selected: _count == count,
                                  paper: _paper,
                                  accent: _args.accent,
                                  onTap: () => setState(() => _count = count),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            poolLength == 0
                                ? '선택한 범위에 연습문제가 없어요.'
                                : willUse < _count
                                    ? '선택 범위 $poolLength문항 중 가능한 $willUse문항을 출제합니다. 노랑별 $cost개가 사용됩니다.'
                                    : '선택 범위 $poolLength문항 중 $_count문항을 출제합니다. 노랑별 $cost개가 사용됩니다.',
                            style: TextStyle(color: _bodyColor),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            key: const ValueKey('curriculum-exam-start'),
                            onPressed: willUse > 0 ? _start : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: _paper
                                  ? SocialStudyChrome.seal
                                  : const Color(0xFF6D4C41),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: _paper
                                  ? SocialStudyChrome.paperDeep
                                  : Colors.black.withValues(alpha: 0.35),
                              disabledForegroundColor: Colors.white38,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(
                                color: willUse > 0
                                    ? _args.accent
                                    : (_paper
                                          ? SocialStudyChrome.line
                                          : LabChrome.cream.withValues(
                                              alpha: 0.25,
                                            )),
                              ),
                            ),
                            child: const Text(
                              '시험 시작',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.paper,
    required this.onBack,
  });

  final String title;
  final String subtitle;
  final bool paper;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ink = paper ? SocialStudyChrome.ink : Colors.white;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: ink,
            style: IconButton.styleFrom(
              backgroundColor: paper
                  ? SocialStudyChrome.paperCard
                  : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: paper
                        ? SocialStudyChrome.inkSoft
                        : Colors.white.withValues(alpha: 0.62),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.paper,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool paper;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = selected
        ? (paper ? SocialStudyChrome.seal : const Color(0xFF6D4C41))
        : (paper
              ? SocialStudyChrome.paperDeep
              : Colors.black.withValues(alpha: 0.35));
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? accent
                  : (paper
                        ? SocialStudyChrome.line
                        : LabChrome.cream.withValues(alpha: 0.35)),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : (paper ? SocialStudyChrome.ink : LabChrome.cream),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
