import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/data/classroom_teachers.dart';

/// 교실 팻말 아래에 붙는 과목별 자동학습추천 패널.
///
/// 기능은 각 교실의 기존 추천·계획 화면을 그대로 사용하고, 표면만 배경과
/// 어울리는 색으로 통일한다.
class ClassroomRecommendationCard extends StatelessWidget {
  const ClassroomRecommendationCard({
    super.key,
    required this.subject,
    required this.width,
    required this.onRecommendationTap,
    required this.onPlanTap,
    this.onSettingsTap,
  });

  final ClassroomSubject subject;
  final double width;
  final VoidCallback onRecommendationTap;
  final VoidCallback onPlanTap;
  final VoidCallback? onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final theme = _RecommendationTheme.forSubject(subject);
    final radius = BorderRadius.circular((width * 0.075).clamp(10.0, 14.0));

    return Material(
      key: ValueKey('classroom-auto-recommendation-${subject.name}'),
      color: Colors.transparent,
      child: SizedBox(
        width: width,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: theme.background,
            ),
            borderRadius: radius,
            border: Border.all(color: theme.border, width: 1.25),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 9,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                Positioned(
                  right: -width * 0.04,
                  top: -width * 0.06,
                  child: Icon(
                    theme.watermark,
                    size: width * 0.42,
                    color: theme.foreground.withValues(alpha: 0.075),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: onRecommendationTap,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          width * 0.075,
                          width * 0.065,
                          width * 0.065,
                          width * 0.045,
                        ),
                        child: Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: theme.accent.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: theme.accent.withValues(alpha: 0.72),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(width * 0.04),
                                child: Icon(
                                  theme.icon,
                                  size: (width * 0.13).clamp(17.0, 22.0),
                                  color: theme.accent,
                                ),
                              ),
                            ),
                            SizedBox(width: width * 0.055),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '자동학습추천',
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: theme.foreground,
                                        fontSize: (width * 0.09).clamp(12.5, 15.5),
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    theme.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: theme.foreground.withValues(alpha: 0.72),
                                      fontSize: (width * 0.06).clamp(9.0, 10.5),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: (width * 0.075).clamp(11.0, 14.0),
                              color: theme.accent,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(height: 1, color: theme.divider),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.035),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: onPlanTap,
                              style: TextButton.styleFrom(
                                foregroundColor: theme.foreground.withValues(alpha: 0.88),
                                minimumSize: const Size(0, 30),
                                padding: EdgeInsets.symmetric(horizontal: width * 0.025),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: Icon(
                                Icons.event_note_outlined,
                                size: (width * 0.085).clamp(12.0, 15.0),
                              ),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '학습 계획',
                                  maxLines: 1,
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ),
                          if (onSettingsTap != null) ...[
                            Container(width: 1, height: 16, color: theme.divider),
                            IconButton(
                              tooltip: '학년 설정',
                              onPressed: onSettingsTap,
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints.tightFor(
                                width: (width * 0.23).clamp(30.0, 36.0),
                                height: 30,
                              ),
                              icon: Icon(
                                Icons.school_outlined,
                                size: (width * 0.09).clamp(13.0, 16.0),
                                color: theme.foreground.withValues(alpha: 0.82),
                              ),
                            ),
                          ],
                        ],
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
}

class _RecommendationTheme {
  const _RecommendationTheme({
    required this.background,
    required this.border,
    required this.foreground,
    required this.accent,
    required this.divider,
    required this.icon,
    required this.watermark,
    required this.subtitle,
  });

  final List<Color> background;
  final Color border;
  final Color foreground;
  final Color accent;
  final Color divider;
  final IconData icon;
  final IconData watermark;
  final String subtitle;

  static _RecommendationTheme forSubject(ClassroomSubject subject) => switch (subject) {
    ClassroomSubject.math => const _RecommendationTheme(
      background: [Color(0xF2183148), Color(0xF21F5260)],
      border: Color(0xFFCFB260),
      foreground: Color(0xFFFFF3C8),
      accent: Color(0xFFFFD66B),
      divider: Color(0x55FFF3C8),
      icon: Icons.auto_graph_rounded,
      watermark: Icons.functions_rounded,
      subtitle: '내 수학 진도에 맞춰 추천',
    ),
    ClassroomSubject.history => const _RecommendationTheme(
      background: [Color(0xF24B2A1B), Color(0xF2784B2A)],
      border: Color(0xFFD9B56D),
      foreground: Color(0xFFFFF0CE),
      accent: Color(0xFFF2C86B),
      divider: Color(0x55FFF0CE),
      icon: Icons.history_edu_rounded,
      watermark: Icons.account_balance_rounded,
      subtitle: '학습 기록에 맞춘 역사 진도',
    ),
    ClassroomSubject.social => const _RecommendationTheme(
      background: [Color(0xF21F493F), Color(0xF23F6E55)],
      border: Color(0xFFD3BE73),
      foreground: Color(0xFFFFF2CC),
      accent: Color(0xFFF3D373),
      divider: Color(0x55FFF2CC),
      icon: Icons.public_rounded,
      watermark: Icons.language_rounded,
      subtitle: '통합사회 진도에 맞춰 추천',
    ),
    ClassroomSubject.english => const _RecommendationTheme(
      background: [Color(0xF2253655), Color(0xF2465C7A)],
      border: Color(0xFFD3B66E),
      foreground: Color(0xFFFFF2D2),
      accent: Color(0xFFFFD477),
      divider: Color(0x55FFF2D2),
      icon: Icons.translate_rounded,
      watermark: Icons.menu_book_rounded,
      subtitle: '영어 학습 기록에 맞춰 추천',
    ),
    ClassroomSubject.science => const _RecommendationTheme(
      background: [Color(0xF223454A), Color(0xF2476E65)],
      border: Color(0xFFD7C98C),
      foreground: Color(0xFFFFF4D0),
      accent: Color(0xFFF5D775),
      divider: Color(0x55FFF4D0),
      icon: Icons.science_rounded,
      watermark: Icons.biotech_rounded,
      subtitle: '과학 학습 기록에 맞춰 추천',
    ),
    ClassroomSubject.korean => const _RecommendationTheme(
      background: [Color(0xF24F3025), Color(0xF27C5140)],
      border: Color(0xFFD8BA7C),
      foreground: Color(0xFFFFF0D0),
      accent: Color(0xFFF0CA78),
      divider: Color(0x55FFF0D0),
      icon: Icons.auto_stories_rounded,
      watermark: Icons.edit_note_rounded,
      subtitle: '국어 학습 기록에 맞춰 추천',
    ),
  };
}
