import 'package:flutter/material.dart';

/// 단어학습소 「달빛 도서관 · Word Library」 팔레트와 공용 장식.
///
/// 색 역할
/// - 금박 [gold]: 완료·별 보상·등급 도장
/// - 은설 블루 [moon]: 학습 모드·선택
/// - 흑설 퍼플 [violet]: 시험·오답 모드
abstract final class WordLibraryPalette {
  static const midnight = Color(0xFF14213D);
  static const midnightDeep = Color(0xFF0B1426);
  static const teal = Color(0xFF1F4E5A);
  static const parchment = Color(0xFFF6EED4);
  static const parchmentDim = Color(0xFFE6DAB8);
  static const ink = Color(0xFF1A2744);
  static const inkSoft = Color(0xFF4A5675);
  static const gold = Color(0xFFD9A441);
  static const goldLight = Color(0xFFF0CF7E);
  static const moon = Color(0xFF8EC5FF);
  static const moonLight = Color(0xFFCFE5FF);
  static const violet = Color(0xFF9B7BD8);
  static const violetLight = Color(0xFFD3C3F3);
  static const sage = Color(0xFF7FB77E);
  static const rose = Color(0xFFD9727A);
  static const locked = Color(0xFF8C8577);

  /// 어두운 패널(서가 안쪽 나무 그늘).
  static Color panel([double alpha = 0.78]) =>
      midnightDeep.withValues(alpha: alpha);

  /// 어두운 배경 위 본문 글자.
  static const textOnDark = parchment;
  static Color textOnDarkMuted([double alpha = 0.72]) =>
      parchment.withValues(alpha: alpha);

  /// 단계(서가 층)별 책등 색.
  static Color spineFor(String tab) => switch (tab) {
        'elementary' => sage,
        'middle' => moon,
        'high' => violet,
        'my' => gold,
        'wrong' => rose,
        _ => moon,
      };
}

enum WordLibraryBackdrop {
  /// 진입 화면: 서가·창·램프가 다 보이는 그림.
  hall,

  /// 학습·퀴즈: 흐리고 어두운 그림.
  study,
}

/// 도서관 그림 배경. 그림이 없으면 같은 색의 그라데이션으로 대신한다.
class WordLibraryBackground extends StatelessWidget {
  const WordLibraryBackground({
    super.key,
    required this.child,
    this.backdrop = WordLibraryBackdrop.study,
  });

  static const hallAsset = 'assets/image/word/word_library_landscape.webp';
  static const studyAsset = 'assets/image/word/word_library_study_bg.webp';

  final Widget child;
  final WordLibraryBackdrop backdrop;

  @override
  Widget build(BuildContext context) {
    final isHall = backdrop == WordLibraryBackdrop.hall;
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                WordLibraryPalette.midnightDeep,
                WordLibraryPalette.midnight,
                WordLibraryPalette.teal,
              ],
            ),
          ),
        ),
        Image.asset(
          isHall ? hallAsset : studyAsset,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
        // 글자가 읽히도록 위·아래를 어둡게 눌러 준다.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                WordLibraryPalette.midnightDeep
                    .withValues(alpha: isHall ? 0.55 : 0.45),
                WordLibraryPalette.midnightDeep
                    .withValues(alpha: isHall ? 0.25 : 0.35),
                WordLibraryPalette.midnightDeep
                    .withValues(alpha: isHall ? 0.6 : 0.55),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// 책갈피 모양 탭. SegmentedButton 대신 쓴다.
class WordBookmarkTabs<T> extends StatelessWidget {
  const WordBookmarkTabs({
    super.key,
    required this.values,
    required this.selected,
    required this.labelFor,
    required this.onSelected,
    this.accent = WordLibraryPalette.gold,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onSelected;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final value in values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _BookmarkTab(
                label: labelFor(value),
                selected: value == selected,
                accent: accent,
                onTap: () => onSelected(value),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookmarkTab extends StatelessWidget {
  const _BookmarkTab({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.vertical(top: Radius.circular(10));
    return Material(
      color: selected
          ? WordLibraryPalette.parchment
          : WordLibraryPalette.panel(0.6),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.fromLTRB(14, selected ? 9 : 7, 14, 7),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border(
              top: BorderSide(
                color: selected ? accent : accent.withValues(alpha: 0.35),
                width: selected ? 3 : 1.5,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
              color: selected
                  ? WordLibraryPalette.ink
                  : WordLibraryPalette.textOnDarkMuted(),
            ),
          ),
        ),
      ),
    );
  }
}

/// 어두운 배경 위 안내 띠(종합테스트 선택·편집 모드 등).
class WordLibraryNotice extends StatelessWidget {
  const WordLibraryNotice({
    super.key,
    required this.icon,
    required this.text,
    this.accent = WordLibraryPalette.moon,
  });

  final IconData icon;
  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: WordLibraryPalette.textOnDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
