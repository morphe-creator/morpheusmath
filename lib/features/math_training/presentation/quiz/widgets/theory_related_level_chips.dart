import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/proposition_related_levels.dart';

/// 명제 개념·해설에서 이차부등식·절댓값 선수 개념을 여는 진입점.
///
/// 기본은 한 줄 '계산 도움' 버튼만 보이고, 누르면 바텀시트로 단원 칩이 나온다.
/// 스킬트리 해금·이용권을 우회하지 않는다. 개념 페이지만 모달로 보여 준다.
class TheoryRelatedLevelChips extends StatelessWidget {
  const TheoryRelatedLevelChips({
    super.key,
    required this.propLevelId,
    this.compact = false,
    this.lightOnDark = true,
  });

  final String propLevelId;
  final bool compact;
  final bool lightOnDark;

  @override
  Widget build(BuildContext context) {
    final items = PropositionRelatedLevels.forPropLevel(propLevelId);
    if (items.isEmpty) return const SizedBox.shrink();

    final fg = lightOnDark ? Colors.white : Colors.black87;
    final border = lightOnDark ? Colors.white54 : Colors.black26;
    final bg = lightOnDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.05);

    return Padding(
      padding: EdgeInsets.only(
        top: scaledSpacing(context, compact ? 2 : 4),
        bottom: scaledSpacing(context, compact ? 2 : 4),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openChooser(context, items),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: scaledSpacing(context, compact ? 10 : 12),
                vertical: scaledSpacing(context, compact ? 5 : 7),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calculate_outlined,
                    size: scaledFont(context, compact ? 14 : 16),
                    color: fg,
                  ),
                  SizedBox(width: scaledSpacing(context, 6)),
                  Text(
                    '계산 도움',
                    style: TextStyle(
                      color: fg,
                      fontSize: scaledFont(context, compact ? 12 : 13),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: scaledSpacing(context, 4)),
                  Icon(
                    Icons.expand_more,
                    size: scaledFont(context, compact ? 16 : 18),
                    color: border,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _openChooser(
    BuildContext context,
    List<PropositionRelatedLevel> items,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1B2A3A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              scaledSpacing(ctx, 14),
              scaledSpacing(ctx, 12),
              scaledSpacing(ctx, 14),
              scaledSpacing(ctx, 16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '계산 도움 · 선수 개념',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: scaledFont(ctx, 15),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                Text(
                  '개념만 열어 봅니다. 연습 문제는 스킬트리에서 해당 단원으로 가세요.',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: scaledFont(ctx, 11),
                  ),
                ),
                SizedBox(height: scaledSpacing(ctx, 10)),
                Wrap(
                  spacing: scaledSpacing(ctx, 8),
                  runSpacing: scaledSpacing(ctx, 8),
                  children: [
                    for (final item in items)
                      ActionChip(
                        visualDensity: VisualDensity.compact,
                        side: const BorderSide(color: Colors.white54),
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        label: Text(
                          item.shortLabel,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: scaledFont(ctx, 12),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () async {
                          Navigator.pop(ctx);
                          if (!context.mounted) return;
                          await _openHelp(context, item);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _titleFor(String levelId) {
    final level = findSkillLevel(levelId);
    if (level != null) return level.titleKo;
    if (levelId.startsWith('H-EQ-')) {
      return HighEquationTheoryPages.headerTitle(levelId);
    }
    if (levelId.startsWith('M-EQ-') || levelId.startsWith('M-INEQ-')) {
      return MiddleEquationTheoryPages.headerTitle(levelId);
    }
    return levelId;
  }

  static Future<void> _openHelp(
    BuildContext context,
    PropositionRelatedLevel item,
  ) async {
    final pages = MathTheoryPagesCatalog.pagesFor(item.levelId);
    final title = _titleFor(item.levelId);
    if (pages.isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$title 개념 페이지를 찾지 못했어요.')),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1B2A3A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final h = MediaQuery.sizeOf(ctx).height * 0.78;
        return SafeArea(
          child: SizedBox(
            height: h,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    scaledSpacing(ctx, 14),
                    scaledSpacing(ctx, 12),
                    scaledSpacing(ctx, 8),
                    scaledSpacing(ctx, 6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: scaledFont(ctx, 15),
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: scaledSpacing(ctx, 2)),
                            Text(
                              item.hint,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: scaledFont(ctx, 12),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Colors.white24),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.all(scaledSpacing(ctx, 12)),
                    itemCount: pages.length,
                    separatorBuilder: (context, index) =>
                        SizedBox(height: scaledSpacing(ctx, 10)),
                    itemBuilder: (context, i) {
                      final raw = pages[i];
                      if (raw.trimLeft().startsWith('__DIAGRAM:')) {
                        return Text(
                          '그림: ${raw.replaceAll('__DIAGRAM:', '').replaceAll('__', '')}',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: scaledFont(ctx, 12),
                          ),
                        );
                      }
                      final dual = DualPaneText.tryParse(raw);
                      final left = dual?.left ?? raw;
                      final right = dual?.right ?? '';
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white24),
                        ),
                        padding: EdgeInsets.all(scaledSpacing(ctx, 10)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${i + 1}/${pages.length}',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: scaledFont(ctx, 11),
                              ),
                            ),
                            SizedBox(height: scaledSpacing(ctx, 6)),
                            BoxAwareMathText(
                              text: left,
                              style: TextStyle(
                                color: const Color(0xFFFFF59D),
                                fontSize: scaledFont(ctx, 13),
                                height: 1.35,
                              ),
                            ),
                            if (right.trim().isNotEmpty) ...[
                              SizedBox(height: scaledSpacing(ctx, 8)),
                              BoxAwareMathText(
                                text: right,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: scaledFont(ctx, 13),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    scaledSpacing(ctx, 12),
                    scaledSpacing(ctx, 4),
                    scaledSpacing(ctx, 12),
                    scaledSpacing(ctx, 10),
                  ),
                  child: Text(
                    '연습 문제는 스킬트리에서 해당 단원을 열어 주세요. 이 창은 개념만 보여 줍니다.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: scaledFont(ctx, 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}