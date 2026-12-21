import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_referral_dialog.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_message_badge.dart';
import 'package:morpheusmath/features/social/presentation/progress_friends_tabs.dart';

enum LobbyDockFlyout { none, social, record }

/// 1층 로비 오른쪽 세로 도크.
///
/// 소셜(우편함·연결·명부) / 기록(나의 업적·학생 기록부) / 대결 / 설정.
class LobbyRightDock extends StatefulWidget {
  const LobbyRightDock({
    super.key,
    required this.onOpenSocialTab,
    required this.onOpenDuel,
    required this.onOpenSettings,
    this.inboxCount = 0,
    this.connectCount = 0,
    this.isTeacher = false,
    this.initialFlyout = LobbyDockFlyout.none,
  });

  final ValueChanged<String> onOpenSocialTab;
  final VoidCallback onOpenDuel;
  final VoidCallback onOpenSettings;
  final int inboxCount;
  final int connectCount;
  final bool isTeacher;
  final LobbyDockFlyout initialFlyout;

  /// 펼침·닫힘 전체 길이. 버튼마다 [flyoutStagger]씩 어긋난다.
  static const Duration flyoutDuration = Duration(milliseconds: 240);
  static const Duration flyoutStagger = Duration(milliseconds: 40);

  int get socialCount {
    final n = inboxCount + connectCount;
    return n < 0 ? 0 : n;
  }

  @override
  State<LobbyRightDock> createState() => _LobbyRightDockState();
}

class _LobbyRightDockState extends State<LobbyRightDock>
    with TickerProviderStateMixin {
  late LobbyDockFlyout _open = widget.initialFlyout;
  late final AnimationController _socialCtrl;
  late final AnimationController _recordCtrl;

  @override
  void initState() {
    super.initState();
    _socialCtrl = AnimationController(
      vsync: this,
      duration: LobbyRightDock.flyoutDuration,
    );
    _recordCtrl = AnimationController(
      vsync: this,
      duration: LobbyRightDock.flyoutDuration,
    );
    if (widget.initialFlyout == LobbyDockFlyout.social) {
      _socialCtrl.value = 1;
    } else if (widget.initialFlyout == LobbyDockFlyout.record) {
      _recordCtrl.value = 1;
    }
  }

  @override
  void dispose() {
    _socialCtrl.dispose();
    _recordCtrl.dispose();
    super.dispose();
  }

  AnimationController _ctrl(LobbyDockFlyout flyout) {
    return flyout == LobbyDockFlyout.social ? _socialCtrl : _recordCtrl;
  }

  void _setController(AnimationController ctrl, {required bool forward}) {
    final instant = MediaQuery.disableAnimationsOf(context);
    if (instant) {
      ctrl.value = forward ? 1 : 0;
      return;
    }
    if (forward) {
      ctrl.forward();
    } else {
      ctrl.reverse();
    }
  }

  void _toggle(LobbyDockFlyout target) {
    setState(() {
      if (_open == target) {
        _open = LobbyDockFlyout.none;
        _setController(_ctrl(target), forward: false);
        return;
      }
      if (_open != LobbyDockFlyout.none) {
        _setController(_ctrl(_open), forward: false);
      }
      _open = target;
      _setController(_ctrl(target), forward: true);
    });
  }

  void _openTab(String tab) {
    widget.onOpenSocialTab(tab);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final maxH = box.maxHeight.isFinite ? box.maxHeight : 280.0;
        // 버튼 4개 사이 간격 6×3=18을 빼고 나눠, 높이가 제한된 낮은 화면에서도 넘치지 않게 한다.
        final btnH = ((maxH - 18) / 4).clamp(36.0, 56.0);
        final btnW = btnH.clamp(56.0, 72.0);
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: Column(
              key: const ValueKey('lobby-right-dock'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _row(
                  controller: _socialCtrl,
                  flyout: _SocialFlyout(
                    animation: _socialCtrl,
                    inboxCount: widget.inboxCount,
                    connectCount: widget.connectCount,
                    onInbox: () => _openTab(ProgressFriendsTabs.inbox),
                    onConnect: () => _openTab(ProgressFriendsTabs.connect),
                    onRoster: () => _openTab(ProgressFriendsTabs.roster),
                    onReferral: () => LobbyReferralDialog.show(context),
                  ),
                  button: _DockButton(
                    buttonKey: const ValueKey('lobby-dock-social'),
                    icon: Icons.forum_rounded,
                    label: '소셜',
                    width: btnW,
                    height: btnH,
                    selected: _open == LobbyDockFlyout.social,
                    badgeCount: widget.socialCount,
                    onTap: () => _toggle(LobbyDockFlyout.social),
                  ),
                ),
                const SizedBox(height: 6),
                _row(
                  controller: _recordCtrl,
                  flyout: _RecordFlyout(
                    animation: _recordCtrl,
                    isTeacher: widget.isTeacher,
                    onStatus: () => _openTab(ProgressFriendsTabs.status),
                    onAchievements: () =>
                        _openTab(ProgressFriendsTabs.achievements),
                    onStudents: () => _openTab(ProgressFriendsTabs.students),
                  ),
                  button: _DockButton(
                    buttonKey: const ValueKey('lobby-dock-record'),
                    icon: Icons.menu_book_rounded,
                    label: '기록',
                    width: btnW,
                    height: btnH,
                    selected: _open == LobbyDockFlyout.record,
                    onTap: () => _toggle(LobbyDockFlyout.record),
                  ),
                ),
                const SizedBox(height: 6),
                _DockButton(
                  buttonKey: const ValueKey('lobby-dock-duel'),
                  icon: Icons.sports_kabaddi_rounded,
                  label: '대결',
                  width: btnW,
                  height: btnH,
                  onTap: widget.onOpenDuel,
                ),
                const SizedBox(height: 6),
                _DockButton(
                  buttonKey: const ValueKey('lobby-dock-settings'),
                  icon: Icons.settings_rounded,
                  label: '설정',
                  width: btnW,
                  height: btnH,
                  onTap: widget.onOpenSettings,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _row({
    required AnimationController controller,
    required Widget flyout,
    required Widget button,
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final show = !controller.isDismissed;
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (show) ...[flyout, const SizedBox(width: 6)],
            button,
          ],
        );
      },
    );
  }
}

class _SocialFlyout extends StatelessWidget {
  const _SocialFlyout({
    required this.animation,
    required this.inboxCount,
    required this.connectCount,
    required this.onInbox,
    required this.onConnect,
    required this.onRoster,
    required this.onReferral,
  });

  final Animation<double> animation;
  final int inboxCount;
  final int connectCount;
  final VoidCallback onInbox;
  final VoidCallback onConnect;
  final VoidCallback onRoster;
  final VoidCallback onReferral;

  @override
  Widget build(BuildContext context) {
    return _FlyoutRow(
      animation: animation,
      children: [
        _FlyoutChip(
          chipKey: const ValueKey('lobby-dock-inbox'),
          icon: Icons.mail_rounded,
          label: '우편함',
          badgeCount: inboxCount,
          onTap: onInbox,
        ),
        _FlyoutChip(
          chipKey: const ValueKey('lobby-dock-connect'),
          icon: Icons.person_add_alt_1_rounded,
          label: '연결',
          badgeCount: connectCount,
          onTap: onConnect,
        ),
        _FlyoutChip(
          chipKey: const ValueKey('lobby-dock-roster'),
          icon: Icons.groups_rounded,
          label: '명부',
          onTap: onRoster,
        ),
        _FlyoutChip(
          chipKey: const ValueKey('lobby-dock-referral'),
          icon: Icons.redeem_rounded,
          label: '추천인 코드',
          onTap: onReferral,
        ),
      ],
    );
  }
}

class _RecordFlyout extends StatelessWidget {
  const _RecordFlyout({
    required this.animation,
    required this.isTeacher,
    required this.onStatus,
    required this.onAchievements,
    required this.onStudents,
  });

  final Animation<double> animation;
  final bool isTeacher;
  final VoidCallback onStatus;
  final VoidCallback onAchievements;
  final VoidCallback onStudents;

  @override
  Widget build(BuildContext context) {
    return _FlyoutRow(
      animation: animation,
      children: [
        _FlyoutChip(
          chipKey: const ValueKey('lobby-dock-status'),
          icon: Icons.assessment_rounded,
          label: '생활기록부',
          onTap: onStatus,
        ),
        _FlyoutChip(
          chipKey: const ValueKey('lobby-dock-achievements'),
          icon: Icons.emoji_events_rounded,
          label: '나의 업적',
          onTap: onAchievements,
        ),
        if (isTeacher)
          _FlyoutChip(
            chipKey: const ValueKey('lobby-dock-students'),
            icon: Icons.assignment_ind_rounded,
            label: '학생관리',
            onTap: onStudents,
          ),
      ],
    );
  }
}

class _FlyoutRow extends StatelessWidget {
  const _FlyoutRow({required this.animation, required this.children});

  final Animation<double> animation;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final n = children.length;
    final totalMs = LobbyRightDock.flyoutDuration.inMilliseconds.toDouble();
    final staggerMs = LobbyRightDock.flyoutStagger.inMilliseconds.toDouble();
    final itemMs = totalMs - staggerMs * (n - 1);
    return Row(
      key: const ValueKey('lobby-dock-flyout'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < n; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          _FlyoutAppear(
            animation: animation,
            start: ((n - 1 - i) * staggerMs) / totalMs,
            end: ((n - 1 - i) * staggerMs + itemMs) / totalMs,
            child: children[i],
          ),
        ],
      ],
    );
  }
}

class _FlyoutAppear extends StatelessWidget {
  const _FlyoutAppear({
    required this.animation,
    required this.start,
    required this.end,
    required this.child,
  });

  final Animation<double> animation;
  final double start;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = CurvedAnimation(
      parent: animation,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: t,
      builder: (context, child) {
        return FadeTransition(
          opacity: t,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(t),
            child: IgnorePointer(ignoring: t.value <= 0, child: child),
          ),
        );
      },
      child: child,
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.width,
    required this.height,
    this.selected = false,
    this.badgeCount = 0,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double width;
  final double height;
  final bool selected;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return LobbyChromeButton(
      key: buttonKey,
      icon: icon,
      label: label,
      width: width,
      height: height,
      selected: selected,
      expandColumn: true,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      badge: badgeCount > 0 ? LobbyMessageBadge(count: badgeCount) : null,
      onTap: onTap,
    );
  }
}

class _FlyoutChip extends StatelessWidget {
  const _FlyoutChip({
    required this.chipKey,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final Key chipKey;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return LobbyChromeButton(
      key: chipKey,
      icon: icon,
      label: label,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      badge: badgeCount > 0 ? LobbyMessageBadge(count: badgeCount) : null,
      onTap: onTap,
    );
  }
}
