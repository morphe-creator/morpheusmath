import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/duel/domain/duel_answer_mode.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

class DuelCreateScreen extends ConsumerStatefulWidget {
  const DuelCreateScreen({super.key});

  @override
  ConsumerState<DuelCreateScreen> createState() => _DuelCreateScreenState();
}

class _DuelCreateScreenState extends ConsumerState<DuelCreateScreen> {
  HomeworkSubject _subject = HomeworkSubject.math;
  DuelMathScope _mathScope = DuelMathScope.basic;
  Set<String> _stageIds = {};
  Map<String, String> _titles = {};
  List<HomeworkTreeNode> _roots = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  int _maxPlayers = 4;
  int _questionCount = 20;
  int? _subjectCapacity;

  int? get _selectedQuestionCount {
    final available = _subjectCapacity;
    if (available == null || _questionCount <= available) return _questionCount;
    final usable = DuelRepository.questionCountOptions.where(
      (count) => count <= available,
    );
    return usable.isEmpty ? null : usable.last;
  }

  void _updateStages(Set<String> ids) {
    final hasFixedBank =
        _subject == HomeworkSubject.science ||
        _subject == HomeworkSubject.social;
    final capacity = hasFixedBank && ids.isNotEmpty
        ? DuelQuestionFactory.build(
            subject: _subject,
            stageIds: ids.toList(),
            count: DuelRepository.maxQuestionCount,
          ).length
        : null;
    setState(() {
      _stageIds = ids;
      _subjectCapacity = capacity;
    });
  }

  int _timeLimitMinutes = 5;
  DuelAnswerMode _answerMode = DuelAnswerMode.choice;

  static const _allowed = DuelStageTrees.createSubjects;

  static int _defaultCountFor(HomeworkSubject s) =>
      s == HomeworkSubject.grammar ||
          s == HomeworkSubject.word ||
          s == HomeworkSubject.koreanVocab
      ? 10
      : 20;

  @override
  void initState() {
    super.initState();
    _loadTree();
  }

  int _treeLoadRequest = 0;

  Future<void> _loadTree() async {
    final request = ++_treeLoadRequest;
    setState(() {
      _loading = true;
      _stageIds = {};
      _subjectCapacity = null;
      _error = null;
    });
    try {
      final roots = await DuelStageTrees.forSubject(
        _subject,
        mathScope: _mathScope,
      );
      if (!mounted || request != _treeLoadRequest) return;
      setState(() {
        _roots = roots;
        _titles = HomeworkCurriculumTrees.leafTitles(roots);
        _loading = false;
      });
    } catch (_) {
      if (mounted && request == _treeLoadRequest) {
        setState(() {
          _loading = false;
          _error = '단원을 불러오지 못했습니다.';
        });
      }
    }
  }

  Future<void> _create() async {
    if (_stageIds.isEmpty) {
      setState(() => _error = '문제 범위를 고르세요.');
      return;
    }
    if (_selectedQuestionCount == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final titles = [for (final id in _stageIds) _titles[id] ?? id];
      final profile = ref.read(profileRepositoryProvider);
      final roomId = await ref
          .read(duelRepositoryProvider)
          .createRoom(
            subject: _subject,
            stageIds: _stageIds.toList(),
            stageTitles: titles,
            maxPlayers: _maxPlayers,
            questionCount: _selectedQuestionCount!,
            timeLimitMinutes: _timeLimitMinutes,
            answerMode: DuelAnswerMode.effective(_subject, _answerMode),
            characterId: profile.effectiveCharacterId,
            backgroundId: profile.effectiveBackgroundId,
            frameId: profile.effectiveFrameId,
          );
      if (!mounted) return;
      context.go(AppRoutes.duelLobbyOf(roomId));
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('StateError: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.duelFriends);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            toolbarHeight: 48,
            title: const Text('대결 범위 설정'),
            backgroundColor: DuelTheme.bg,
            leading: IconButton(
              tooltip: '친구 매칭으로',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(AppRoutes.duelFriends),
            ),
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/image/intro/duel_room_fantasy_v1.webp',
                  fit: BoxFit.cover,
                ),
              ),
              const Positioned.fill(
                child: ColoredBox(color: Color(0xB312080C)),
              ),
              SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final pad = quizSpacing(context, 12);
                    final wide = c.maxWidth >= 640;
                    if (wide) {
                      return Padding(
                        padding: EdgeInsets.all(pad),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 9,
                              child: Container(
                                padding: EdgeInsets.all(pad),
                                decoration: DuelTheme.arenaBox(
                                  border: DuelTheme.gold.withValues(alpha: 0.8),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: SingleChildScrollView(
                                        physics: const ClampingScrollPhysics(),
                                        child: _settings(context),
                                      ),
                                    ),
                                    SizedBox(height: pad * 0.7),
                                    _createButton(),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: pad),
                            Expanded(flex: 11, child: _treeCard(context)),
                          ],
                        ),
                      );
                    }
                    final treeH = (c.maxHeight * 0.6).clamp(240.0, 480.0);
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.all(pad),
                      child: Container(
                        padding: EdgeInsets.all(pad),
                        decoration: DuelTheme.arenaBox(
                          border: DuelTheme.gold.withValues(alpha: 0.8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _settings(context),
                            SizedBox(height: pad * 0.7),
                            SizedBox(height: treeH, child: _treeCard(context)),
                            SizedBox(height: pad),
                            _createButton(),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settings(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: DuelTheme.gold),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                '칠판에 대결 범위를 정해 주세요',
                style: TextStyle(
                  color: DuelTheme.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: DuelTheme.gold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Text(
                  '선택 ${_stageIds.length}개',
                  style: const TextStyle(
                    color: DuelTheme.gold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          '과목을 고른 뒤 트리에서 문제 범위를 선택하면, 선택한 순간 문제 목록이 고정됩니다.',
          style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final s in _allowed) ...[
                ChoiceChip(
                  label: Text(s == HomeworkSubject.social ? '사회' : s.labelKo),
                  selected: _subject == s,
                  selectedColor: DuelTheme.gold,
                  backgroundColor: DuelTheme.slotEmpty,
                  labelStyle: TextStyle(
                    color: _subject == s ? DuelTheme.bg : DuelTheme.ink,
                    fontWeight: FontWeight.w800,
                  ),
                  onSelected: (_) {
                    if (_subject == s) return;
                    setState(() {
                      _subject = s;
                      _questionCount = _defaultCountFor(s);
                      _answerMode = DuelAnswerMode.effective(s, _answerMode);
                    });
                    _loadTree();
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (_subject == HomeworkSubject.math) ...[
          const SizedBox(height: 10),
          _SettingLabel('수학 범위', '기본·심화 칸의 출제 범위를 고르세요'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final scope in DuelMathScope.values)
                ChoiceChip(
                  label: Text(switch (scope) {
                    DuelMathScope.basic => '기본',
                    DuelMathScope.advanced => '심화',
                    DuelMathScope.mixed => '혼합',
                  }),
                  selected: _mathScope == scope,
                  selectedColor: DuelTheme.gold,
                  backgroundColor: DuelTheme.slotEmpty,
                  labelStyle: TextStyle(
                    color: _mathScope == scope ? DuelTheme.bg : DuelTheme.ink,
                    fontWeight: FontWeight.w800,
                  ),
                  onSelected: (_) {
                    if (_mathScope == scope) return;
                    setState(() => _mathScope = scope);
                    _loadTree();
                  },
                ),
            ],
          ),
        ],
        if (DuelAnswerMode.supports(_subject)) ...[
          const SizedBox(height: 10),
          DuelAnswerModePicker(
            value: _answerMode,
            onChanged: (mode) => setState(() => _answerMode = mode),
          ),
        ],
        _SettingLabel('인원', '대기실에 입장할 최대 인원'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final count in [2, 3, 4, 5, 6, 7, 8])
              ChoiceChip(
                label: Text('$count인'),
                selected: _maxPlayers == count,
                onSelected: (_) => setState(() => _maxPlayers = count),
                selectedColor: DuelTheme.gold,
                backgroundColor: DuelTheme.slotEmpty,
                labelStyle: TextStyle(
                  color: _maxPlayers == count ? DuelTheme.bg : DuelTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _SettingLabel('문제 수', '모든 참가자에게 같은 문항이 출제됩니다'),
        if (_subjectCapacity case final available?) ...[
          const SizedBox(height: 4),
          Text(
            available < DuelRepository.minQuestionCount
                ? '이 범위는 ${available}문항만 출제할 수 있어요. 단원을 더 선택해 주세요.'
                : _selectedQuestionCount != _questionCount
                ? '선택 범위에서 ${_selectedQuestionCount}문항으로 조정했어요. 단원을 더 고르면 문항 수를 늘릴 수 있어요.'
                : '현재 선택한 범위에서 최대 ${available}문항까지 출제할 수 있어요.',
            style: const TextStyle(color: DuelTheme.ink),
          ),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final count in DuelRepository.questionCountOptions)
              ChoiceChip(
                label: Text('$count문제'),
                selected: _selectedQuestionCount == count,
                onSelected:
                    _subjectCapacity != null && count > _subjectCapacity!
                    ? null
                    : (_) => setState(() => _questionCount = count),
                selectedColor: DuelTheme.gold,
                backgroundColor: DuelTheme.slotEmpty,
                labelStyle: TextStyle(
                  color: _selectedQuestionCount == count
                      ? DuelTheme.bg
                      : DuelTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _SettingLabel('제한 시간', '시간이 끝나면 현재 점수로 자동 제출됩니다'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final minutes in [2, 3, 4, 5, 6, 7, 8, 9, 10])
              ChoiceChip(
                label: Text('$minutes분'),
                selected: _timeLimitMinutes == minutes,
                onSelected: (_) => setState(() => _timeLimitMinutes = minutes),
                selectedColor: DuelTheme.gold,
                backgroundColor: DuelTheme.slotEmpty,
                labelStyle: TextStyle(
                  color: _timeLimitMinutes == minutes
                      ? DuelTheme.bg
                      : DuelTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_error != null)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.deepOrange.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.orangeAccent, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _treeCard(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      decoration: DuelTheme.arenaBox(
        border: DuelTheme.gold.withValues(alpha: 0.5),
      ),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Theme(
              // 어두운 대결 배경에서 트리 글자가 잘 보이도록.
              data: theme.copyWith(
                listTileTheme: theme.listTileTheme.copyWith(
                  textColor: DuelTheme.ink,
                  iconColor: DuelTheme.gold,
                ),
                dividerColor: Colors.white12,
                checkboxTheme: theme.checkboxTheme.copyWith(
                  side: const BorderSide(color: DuelTheme.ink, width: 1.4),
                ),
                textTheme: theme.textTheme.apply(
                  bodyColor: DuelTheme.ink,
                  displayColor: DuelTheme.ink,
                ),
                iconTheme: theme.iconTheme.copyWith(color: DuelTheme.ink),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: HomeworkStageTreePicker(
                  key: ValueKey('${_subject.name}:${_mathScope.name}'),
                  roots: _roots,
                  selectedIds: _stageIds,
                  accentColor: DuelTheme.gold,
                  onChanged: _updateStages,
                ),
              ),
            ),
    );
  }

  Widget _createButton() {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: DuelTheme.crimson,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: DuelTheme.gold, width: 1.2),
        ),
      ),
      onPressed: _busy || _selectedQuestionCount == null ? null : _create,
      icon: const Icon(Icons.meeting_room_outlined),
      label: Text(
        _busy ? '대기실을 여는 중…' : '이 범위로 대결방 만들기',
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
    );
  }
}

/// 국어 어휘·영어 단어 대결에서만 보이는 답하기 방식 고르기.
class DuelAnswerModePicker extends StatelessWidget {
  const DuelAnswerModePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DuelAnswerMode value;
  final ValueChanged<DuelAnswerMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('duel-answer-mode-picker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SettingLabel('답하기', '필기 입력은 정답 낱말을 직접 써서 겨뤄요'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mode in DuelAnswerMode.values)
              ChoiceChip(
                key: Key('duel-answer-mode-${mode.name}'),
                label: Text(mode.labelKo),
                selected: value == mode,
                onSelected: (_) => onChanged(mode),
                selectedColor: DuelTheme.gold,
                backgroundColor: DuelTheme.slotEmpty,
                labelStyle: TextStyle(
                  color: value == mode ? DuelTheme.bg : DuelTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel(this.title, this.hint);
  final String title;
  final String hint;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: DuelTheme.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            hint,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ),
      ],
    ),
  );
}
