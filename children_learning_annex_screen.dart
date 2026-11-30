import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_child_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChildrenLearningAnnexScreen extends StatelessWidget {
  const ChildrenLearningAnnexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: const Text('별관 · 어린이 학습소'),
        leading: IconButton(
          tooltip: '메인 로비로 돌아가기',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go(AppRoutes.main),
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
              onPressed: () => context.go(AppRoutes.main),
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
              'assets/image/hangul/hangul_classroom_landscape.png',
            ),
            fit: BoxFit.cover,
            opacity: 0.9,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              final short = MediaQuery.sizeOf(context).height < 520;
              final cards = [
                _AnnexCard(
                  title: '한글 놀이',
                  description: '자음과 모음을 눌러 보고 글자를 만들어 봐요.',
                  icon: Icons.translate_rounded,
                  color: const Color(0xFF75D1F5),
                  dense: short,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const KoreanHangulLearningScreen(),
                    ),
                  ),
                ),
                _AnnexCard(
                  title: '수학 놀이',
                  description: '수 세기와 모양 놀이를 준비하고 있어요.',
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
                      '하고 싶은 놀이를 골라 천천히 시작해 봐요.',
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
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '오늘의 한글 놀이',
                            style: TextStyle(
                              color: Color(0xFF12345B),
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            '소리 듣기 → 자음·모음 구분 → 글자 만들기',
                            style: TextStyle(
                              color: Color(0xFF294966),
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(height: 14),
                          LinearProgressIndicator(
                            value: 0.33,
                            minHeight: 9,
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            backgroundColor: Color(0xFFDDF3FF),
                            color: Color(0xFF287BC1),
                          ),
                          SizedBox(height: 7),
                          Text(
                            '1단계부터 천천히 시작해요 · 전체 3단계',
                            style: TextStyle(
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
                      '오늘의 한글 놀이 · 소리 듣기 → 자음·모음 구분 → 글자 만들기',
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
                child: short
                    ? Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: body,
                        ),
                      )
                    : Center(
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

  static Future<void> _showPreparing(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => KoreanChildDialog(
        title: '수학 놀이',
        content: const Text('수학 놀이는 한글 놀이 다음 순서로 준비할게요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: KoreanChildDialog.filledButtonStyle(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  static Future<void> _openMathPlay(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (!AdminConfig.isAdminFromPrefs(prefs)) {
      if (context.mounted) await _showPreparing(context);
      return;
    }
    if (!context.mounted) return;
    context.go('${AppRoutes.mathEarlyPlay}?from=annex');
  }
}

class _AnnexCard extends StatelessWidget {
  const _AnnexCard({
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
