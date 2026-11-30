import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_access.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_bank.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_store.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';
import 'package:morpheusmath/features/english_combo_writing/presentation/combo_writing_play_screen.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_study_theme.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

/// 본관 영어 「실전영작훈련」 단계 목록. 학습지 테마.
class ComboWritingMapScreen extends ConsumerStatefulWidget {
  const ComboWritingMapScreen({super.key, this.levels = comboWritingLevels});

  final List<ComboWritingLevel> levels;

  @override
  ConsumerState<ComboWritingMapScreen> createState() =>
      _ComboWritingMapScreenState();
}

class _ComboWritingMapScreenState extends ConsumerState<ComboWritingMapScreen> {
  var _opening = false;

  ComboEntryPlan _planFor(ComboWritingLevel level) => comboEntryPlan(
    level: level,
    store: ref.read(comboWritingStoreProvider),
    mastery: ref.read(lessonMasteryStoreProvider),
    scores: ref.read(grammarScoreRepositoryProvider),
  );

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.classroomEnglish);
    }
  }

  Future<void> _open(ComboWritingLevel level) async {
    if (_opening) return;
    final plan = _planFor(level);
    if (!plan.unlocked) {
      await _showLocked(level, plan);
      return;
    }
    if (plan.cost > 0) {
      if (!await WalletStarGate.ensureEnough(
        context: context,
        ref: ref,
        kind: StarKind.blue,
        needed: plan.cost,
      )) {
        return;
      }
      if (!mounted) return;
      final wallet = ref.read(gamificationRepositoryProvider);
      _opening = true;
      final ok = await wallet.spendStars(
        StarKind.blue,
        plan.cost,
        category: StarLedgerCategory.enGrammar,
        labelKo: '실전영작훈련 ${level.number}단계',
        contentId: level.id,
      );
      _opening = false;
      ref.invalidate(gamificationRepositoryProvider);
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('하늘별이 부족해요.')));
        }
        return;
      }
    }
    if (!mounted) return;
    final again = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ComboWritingPlayScreen(level: level),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (again == true) await _open(level);
  }

  Future<void> _showLocked(ComboWritingLevel level, ComboEntryPlan plan) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => KoreanChildDialog(
        title: '먼저 이 단원 연습을 한 판 해 보자',
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('「${level.titleKo}」은 아래 연습에서 별을 1개 이상 받으면 열려요.'),
            const SizedBox(height: 8),
            for (final p in plan.prereqs)
              Text(
                '${p.met ? '✓' : '·'} 영문법훈련소 「${p.titleKo}」 연습  '
                '(지금 별 ${p.stars}개)',
                style: TextStyle(
                  fontWeight: p.met ? FontWeight.w500 : FontWeight.w800,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            style: KoreanChildDialog.textButtonStyle(),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('닫기'),
          ),
          FilledButton(
            style: KoreanChildDialog.filledButtonStyle(),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(AppRoutes.grammarTraining);
            },
            child: const Text('영문법훈련소로 가기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(gamificationRepositoryProvider);
    ref.watch(comboWritingStoreProvider);
    return Theme(
      data: elementaryLightStudyTheme(),
      child: PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.classroomEnglish);
        },
        child: Scaffold(
          backgroundColor: SocialStudyChrome.paper,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            foregroundColor: SocialStudyChrome.ink,
            leading: IconButton(
              tooltip: '뒤로',
              onPressed: _leave,
              icon: const Icon(Icons.arrow_back),
            ),
            title: const Text(
              '실전영작훈련',
              style: TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Text(
                    '하늘별 ${wallet.blueStars} · 노랑별 ${wallet.yellowStars}',
                    key: const Key('combo-wallet'),
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: KoreanVocabularyPaper(
            child: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      const Text(
                        '이미 배운 문법을 한 문장 안에서 함께 써 봐요.\n'
                        '한글 뜻을 덩어리로 나누고, 덩어리마다 어떤 문법이 필요한지 떠올린 뒤 카드로 문장을 세워요.',
                        style: TextStyle(
                          color: SocialStudyChrome.ink,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '한 판 6문장 · 5개 맞히면 1별·통과 · 다 맞히면 3별 · '
                        '1·2단계 무료, 3단계부터 하늘별 ${StarEconomy.bluePracticeEntryCost}개',
                        style: const TextStyle(
                          color: SocialStudyChrome.inkSoft,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final level in widget.levels) ...[
                        _LevelCard(
                          level: level,
                          plan: _planFor(level),
                          onTap: () => _open(level),
                        ),
                        const SizedBox(height: 10),
                      ],
                      const Text(
                        '다음 조합(현재완료, 수동태, 관계사 …)은 차례로 열려요.',
                        style: TextStyle(
                          color: SocialStudyChrome.inkSoft,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.plan,
    required this.onTap,
  });

  final ComboWritingLevel level;
  final ComboEntryPlan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = !plan.unlocked;
    final stars = plan.bestStars ?? 0;
    final costLabel = plan.cost > 0 ? '하늘별 ${plan.cost}' : '무료';
    return Material(
      color: locked ? SocialStudyChrome.paperDeep : SocialStudyChrome.paperCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey('combo-level-${level.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: SocialStudyChrome.line),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: locked
                    ? SocialStudyChrome.inkSoft
                    : SocialStudyChrome.seal,
                foregroundColor: Colors.white,
                child: locked
                    ? const Icon(Icons.lock_outline, size: 20)
                    : Text(
                        '${level.number}',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${level.number}단계 · ${level.titleKo}',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.subtitleKo,
                      style: const TextStyle(color: SocialStudyChrome.inkSoft),
                    ),
                    if (locked) ...[
                      const SizedBox(height: 4),
                      Text(
                        '먼저 연습: ${plan.missing.map((p) => p.titleKo).join(', ')}',
                        style: const TextStyle(
                          color: SocialStudyChrome.justice,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFE0A106),
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    costLabel,
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
