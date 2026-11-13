import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/dorm/data/dorm_repository.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_journal_widgets.dart';

/// User's personal dorm — diary / planner. No roommate sprites.
class DormMineScreen extends ConsumerStatefulWidget {
  const DormMineScreen({super.key});

  static const roomBg = 'assets/image/intro/dorm_room.webp';

  @override
  ConsumerState<DormMineScreen> createState() => _DormMineScreenState();
}

class _DormMineScreenState extends ConsumerState<DormMineScreen> {
  Future<void> _showNameDialog({required bool firstTime}) async {
    final saved = ref.read(dormRepositoryProvider).ownerName ?? '';
    await showDialog<void>(
      context: context,
      barrierDismissible: !firstTime,
      builder: (ctx) => DormOwnerNameDialog(
        initial: saved,
        firstTime: firstTime,
        onSubmit: (name) async {
          final ok = await ref.read(dormRepositoryProvider).setOwnerName(name);
          if (!ok) return false;
          ref.invalidate(dormRepositoryProvider);
          if (ctx.mounted) Navigator.pop(ctx);
          return true;
        },
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final content = contentSizeOf(context);
    final dorm = ref.watch(dormRepositoryProvider);
    final title = dorm.hasOwnerName ? dorm.ownerDormTitle : '내 기숙사';
    final titleSize = responsiveScaled(context, phone: 18, tablet: 24);

    return Scaffold(
      backgroundColor: DormPalette.wood,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: Image(
              image: AssetImage(DormMineScreen.roomBg),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 220,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0x99000000)],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: content.width * 0.012,
                  top: content.height * 0.012,
                ),
                child: DormNavChip(
                  label: '복도',
                  icon: Icons.meeting_room_outlined,
                  onTap: () => context.go(AppRoutes.lobbyDorm),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: DormPalette.cream,
                        fontWeight: FontWeight.w800,
                        fontSize: titleSize,
                        shadows: const [
                          Shadow(color: Color(0x99000000), blurRadius: 6),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '이름 바꾸기',
                      onPressed: () => _showNameDialog(
                        firstTime: !dorm.hasOwnerName,
                      ),
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: DormPalette.goldBright,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  responsiveScaled(context, phone: 16, tablet: 28),
                  0,
                  responsiveScaled(context, phone: 16, tablet: 28),
                  responsiveScaled(context, phone: 16, tablet: 24),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _DeskBookCard(
                        title: '일기장',
                        subtitle: '오늘 있었던 일을 남겨 둬.',
                        spine: const Color(0xFFC4895A),
                        paper: DormPalette.diaryPaper,
                        ink: DormPalette.diaryInk,
                        icon: Icons.menu_book_rounded,
                        onTap: () => context.push(AppRoutes.dormDiary),
                      ),
                    ),
                    SizedBox(
                      width: responsiveScaled(context, phone: 12, tablet: 18),
                    ),
                    Expanded(
                      child: _DeskBookCard(
                        title: '학습일지',
                        subtitle: '오늘 · 내일 · 스스로 점검',
                        spine: const Color(0xFF6B8F71),
                        paper: DormPalette.plannerPaper,
                        ink: DormPalette.plannerInk,
                        icon: Icons.edit_note_rounded,
                        onTap: () => context.push(AppRoutes.dormPlanner),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeskBookCard extends StatelessWidget {
  const _DeskBookCard({
    required this.title,
    required this.subtitle,
    required this.spine,
    required this.paper,
    required this.ink,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color spine;
  final Color paper;
  final Color ink;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: DormPalette.gold, width: 1.3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 10,
                  decoration: BoxDecoration(
                    color: spine,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(11),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: ink.withValues(alpha: 0.85), size: 26),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w800,
                            fontSize: responsiveScaled(
                              context,
                              phone: 16,
                              tablet: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: ink.withValues(alpha: 0.72),
                            fontSize: responsiveScaled(
                              context,
                              phone: 11,
                              tablet: 13,
                            ),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
