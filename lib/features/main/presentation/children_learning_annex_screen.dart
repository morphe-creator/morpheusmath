import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';

class ChildrenLearningAnnexScreen extends StatefulWidget {
  const ChildrenLearningAnnexScreen({super.key});

  @override
  State<ChildrenLearningAnnexScreen> createState() =>
      _ChildrenLearningAnnexScreenState();
}

class _ChildrenLearningAnnexScreenState
    extends State<ChildrenLearningAnnexScreen> {
  static const bool _showMathCard = true;

  /// 1·2학년 한글 길의 단계가 있는 활동. 개념학습은 합계에서 빼고,
  /// 1·2학년 어휘와 문장 받아쓰기를 넣는다. 글자 놀이는 단계가 없다.
  static const _activities = [
    KoreanHangulActivity.pronounce,
    KoreanHangulActivity.dictation,
    KoreanHangulActivity.word,
    KoreanHangulActivity.speech,
    KoreanHangulActivity.annexVocab,
    KoreanHangulActivity.sentenceDictation,
  ];

  int _cleared = 0;
  final int _total = _activities.fold<int>(
    0,
    (sum, a) => sum + KoreanHangulActivity.levelCount(a),
  );

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final progress = await KoreanHangulLevelProgress.load();
      final cleared = _activities.fold<int>(
        0,
        (sum, a) => sum + progress.clearedLevel(a),
      );
      if (!mounted) return;
      setState(() => _cleared = cleared.clamp(0, _total));
    } catch (_) {
      // 진행 정보를 읽지 못하면 0단계로 보여 준다.
    }
  }

  Future<void> _openHangul() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const KoreanHangulLearningScreen(),
      ),
    );
    if (mounted) await _loadProgress();
  }

  Future<void> _openGrade34() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const KoreanVocabularyTreeScreen(initialGrade34: true),
      ),
    );
    if (mounted) await _loadProgress();
  }

  void _goMain() => context.go(AppRoutes.main);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goMain();
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('별관 · 어린이 학습소'),
        leading: IconButton(
          tooltip: '메인 로비로 돌아가기',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _goMain,
        ),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            tooltip: '설정',
            onPressed: () => showElementarySoundSettings(context),
            icon: const Icon(Icons.settings_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: _goMain,
              icon: const Icon(Icons.home_rounded, size: 19),
              label: const Text('본관으로'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF12345B),
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
        backgroundColor: const Color(0xFFEAF8FF),
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'assets/image/hangul/hangul_classroom_landscape.webp',
            ),
            fit: BoxFit.cover,
            opacity: 0.9,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = !useSideBySideLearningLayout(
                context,
                constraints.maxWidth,
              );
              final short = MediaQuery.sizeOf(context).height < 520;
              final cards = [
                _AnnexCard(
                  key: const Key('annex-card-hangul-12'),
                  title: '1·2학년 한글 길',
                  description: '소리 듣기부터 낱말·문장까지 차례로 익혀 봐요.',
                  icon: Icons.translate_rounded,
                  color: const Color(0xFF75D1F5),
                  dense: short,
                  onTap: _openHangul,
                ),
                _AnnexCard(
                  key: const Key('annex-card-korean-34'),
                  title: '3·4학년 국어 길',
                  description: '3·4학년 생활 어휘 14단계와 낱말 도감을 열어 봐요.',
                  icon: Icons.auto_stories_rounded,
                  color: const Color(0xFFB8E0C8),
                  dense: short,
                  onTap: _openGrade34,
                ),
                if (_showMathCard)
                  _AnnexCard(
                    key: const Key('annex-card-math'),
                    title: '수학 놀이',
                    description: '수 세기·비교·모양·뛰어세기·시계 놀이를 해 봐요.',
                    icon: Icons.calculate_rounded,
                    color: const Color(0xFFFFE08A),
                    dense: short,
                    onTap: () => _openMathPlay(context),
                  ),
              ];
              final playCards = compact
                  ? Column(
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) SizedBox(height: short ? 8 : 14),
                          cards[i],
                        ],
                      ],
                    )
                  : Row(
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(child: cards[i]),
                        ],
                      ],
                    );
              final body = Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '어린이 학습소에 놀러 왔어요!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF12345B),
                      fontSize: short ? 22 : 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (!short) ...[
                    const SizedBox(height: 8),
                    const Text(
                      '하고 싶은 길을 골라 천천히 시작해 봐요.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF294966), fontSize: 16),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFF9ED7F2),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            '1·2학년 한글 길',
                            style: TextStyle(
                              color: Color(0xFF12345B),
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '소리 듣기 → 글자 놀이 → 받아쓰기 → 낱말 → 문장',
                            style: TextStyle(
                              color: Color(0xFF294966),
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 14),
                          LinearProgressIndicator(
                            key: const Key('annex-hangul-progress'),
                            value: _total == 0 ? 0 : _cleared / _total,
                            minHeight: 9,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(8),
                            ),
                            backgroundColor: const Color(0xFFDDF3FF),
                            color: const Color(0xFF287BC1),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _cleared == 0
                                ? '1단계부터 천천히 시작해요 · 전체 $_total단계'
                                : '$_cleared단계 통과했어요 · 전체 $_total단계',
                            key: const Key('annex-hangul-progress-label'),
                            style: const TextStyle(
                              color: Color(0xFF52708C),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    const Text(
                      '1·2학년 한글 길 · 소리 듣기 → 글자 놀이 → 받아쓰기 → 낱말 → 문장',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF294966),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  SizedBox(height: short ? 10 : 16),
                  playCards,
                ],
              );
              return Padding(
                padding: EdgeInsets.all(short ? 12 : 22),
                child: Center(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: body,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static void _openMathPlay(BuildContext context) {
    context.go('${AppRoutes.mathEarlyPlay}?from=annex');
  }
}

class _AnnexCard extends StatelessWidget {
  const _AnnexCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
    this.dense = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: EdgeInsets.all(dense ? 12 : 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color, width: 3),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: dense ? 22 : 32,
                backgroundColor: color,
                child: Icon(
                  icon,
                  color: const Color(0xFF12345B),
                  size: dense ? 24 : 34,
                ),
              ),
              SizedBox(width: dense ? 10 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: const Color(0xFF12345B),
                        fontSize: dense ? 18 : 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Color(0xFF294966),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF287BC1),
                size: 34,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
