import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/auth_session.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/google_sign_in_flow.dart';
import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

/// 로비 위 가운데 안내 칩.
///
/// - 게스트(로그인 안 함): "로그인하면 별을 받을 수 있어요"
/// - 로그인했지만 오프라인: "인터넷이 끊겼어요"
///
/// 로비가 보이는 동안 [pollInterval] 마다 연결을 확인하고, 다시 연결되면
/// 칩을 숨기고 곧바로 대기 중인 별 사용·지급을 서버에 보낸다.
class LobbyConnectionBanner extends ConsumerStatefulWidget {
  const LobbyConnectionBanner({super.key});

  static const pollInterval = Duration(seconds: 12);

  @override
  ConsumerState<LobbyConnectionBanner> createState() =>
      _LobbyConnectionBannerState();
}

enum LobbyBannerState { none, guest, offline }

/// 칩·팝업 색. 어두운 바탕 + 밝은 글자로 대비를 확보한다.
abstract final class LobbyBannerColors {
  static const chipBg = Color(0xF0141B34); // 짙은 남색(불투명 94%)
  static const chipText = Color(0xFFF8FAFC); // 거의 흰색
  static const guestAccent = Color(0xFFFBBF24); // 노랑 별 색
  static const offlineAccent = Color(0xFFFB923C); // 주황(경고)
  static const allowed = Color(0xFF4ADE80); // 가능: 초록
  static const deferred = Color(0xFF38BDF8); // 연결 후 반영: 하늘
  static const blocked = Color(0xFFFB7185); // 불가: 장미색
  static const rowText = Color(0xFFE2E8F0); // 본문
  static const subText = Color(0xFFCBD5E1); // 보조 글
}

class _LobbyConnectionBannerState extends ConsumerState<LobbyConnectionBanner> {
  Timer? _timer;
  LobbyBannerState _state = LobbyBannerState.none;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    _timer = Timer.periodic(LobbyConnectionBanner.pollInterval, (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _startGoogleLogin() async {
    final result = await startAppGoogleSignIn(ref: ref, context: context);
    if (!mounted) return;
    await _check();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    if (result.success) {
      final name = result.account?.displayName ?? result.account?.email ?? '';
      messenger.showSnackBar(
        SnackBar(content: Text(name.isEmpty ? '로그인했어요.' : '$name 님, 로그인했어요.')),
      );
    } else if (!result.canceled) {
      messenger.showSnackBar(
        SnackBar(content: Text(result.errorMessage ?? '구글 로그인에 실패했어요.')),
      );
    }
  }

  Future<void> _check() async {
    if (!mounted || _checking) return;
    // 다른 화면이 위에 있으면 확인하지 않는다(로비가 보일 때만).
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (!FirebaseBootstrap.isReady) {
      _set(LobbyBannerState.none);
      return;
    }
    final restoreFinished = ref.read(authRestoreFinishedProvider);
    final signedIn = ref.read(googleAuthServiceProvider).isSignedIn;
    final early = resolveLobbyAuthNotice(
      authRestoreFinished: restoreFinished,
      signedIn: signedIn,
    );
    if (!restoreFinished || !signedIn) {
      _set(
        early == LobbyAuthNotice.guest
            ? LobbyBannerState.guest
            : LobbyBannerState.none,
      );
      return;
    }
    _checking = true;
    try {
      final online = await NetworkCheck.isOnline();
      if (!mounted) return;
      final notice = resolveLobbyAuthNotice(
        authRestoreFinished: ref.read(authRestoreFinishedProvider),
        signedIn: ref.read(googleAuthServiceProvider).isSignedIn,
        online: online,
      );
      final wasOffline = _state == LobbyBannerState.offline;
      _set(
        notice == LobbyAuthNotice.offline
            ? LobbyBannerState.offline
            : notice == LobbyAuthNotice.guest
            ? LobbyBannerState.guest
            : LobbyBannerState.none,
      );
      if (online && wasOffline && notice == LobbyAuthNotice.hidden) {
        // 다시 연결됨: 쌓인 별 사용·지급을 곧바로 서버에 보낸다.
        unawaited(
          ref.read(cloudSyncServiceProvider).flushPushNow(reason: 'manual'),
        );
      }
    } finally {
      _checking = false;
    }
  }

  void _set(LobbyBannerState s) {
    if (!mounted || s == _state) return;
    setState(() => _state = s);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(authRestoreFinishedProvider, (_, _) {
      unawaited(_check());
    });
    ref.listen(googleAccountProvider, (_, _) {
      unawaited(_check());
    });
    if (_state == LobbyBannerState.none) return const SizedBox.shrink();
    final guest = _state == LobbyBannerState.guest;
    final accent =
        guest ? LobbyBannerColors.guestAccent : LobbyBannerColors.offlineAccent;
    final size = MediaQuery.sizeOf(context);
    // 왼쪽 위 프로필·오른쪽 위 별 배지와 겹치지 않게 가운데 폭을 제한한다.
    final maxW = (size.width * 0.42).clamp(150.0, 360.0);
    final fontSize = (size.shortestSide * 0.032).clamp(12.0, 15.0);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW),
      child: Semantics(
        button: true,
        label: guest ? '로그인 안내' : '인터넷 연결 끊김 안내',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey(guest ? 'lobby-banner-guest' : 'lobby-banner-offline'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => guest
                ? showLobbyGuestDialog(context, onLogin: _startGoogleLogin)
                : showLobbyOfflineDialog(context),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: LobbyBannerColors.chipBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accent.withValues(alpha: 0.85)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    guest ? Icons.star_border_rounded : Icons.wifi_off_rounded,
                    color: accent,
                    size: fontSize + 4,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      guest ? '로그인하면 별을 받을 수 있어요' : '인터넷이 끊겼어요',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LobbyBannerColors.chipText,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.info_outline_rounded,
                    color: LobbyBannerColors.subText,
                    size: fontSize + 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 게스트 제한 안내 팝업.
Future<void> showLobbyGuestDialog(
  BuildContext context, {
  Future<void> Function()? onLogin,
}) {
  const accent = LobbyBannerColors.guestAccent;
  return showDialog<void>(
    context: context,
    builder: (ctx) => CosmicDialogShell(
      title: '로그인하면 별을 받을 수 있어요',
      accentColor: accent,
      maxWidth: 460,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          style: CosmicDialogShell.cancelButtonStyle,
          child: const Text('닫기'),
        ),
        FilledButton(
          key: const ValueKey('lobby-guest-login'),
          onPressed: () {
            Navigator.pop(ctx);
            // 상점(매점)이 아니라 앱의 구글 로그인 흐름을 바로 실행한다.
            if (onLogin != null) {
              unawaited(onLogin());
            }
          },
          style: CosmicDialogShell.primaryButtonStyle(accent),
          child: const Text('로그인하기'),
        ),
      ],
      child: const _LimitList(
        icon: Icons.person_outline_rounded,
        accent: accent,
        intro: '지금은 로그인하지 않은 상태예요. 별은 서버가 확인해서 주기 때문에 '
            '로그인해야 받을 수 있어요.',
        groups: [
          _LimitGroup(
            label: '지금도 할 수 있어요',
            icon: Icons.check_circle_rounded,
            color: LobbyBannerColors.allowed,
            items: [
              '지금 가진 별로 단원 열기·다시 공부',
              '로그인하면 지금 가진 별은 계정으로 옮겨져요',
            ],
          ),
          _LimitGroup(
            label: '로그인해야 해요',
            icon: Icons.lock_rounded,
            color: LobbyBannerColors.blocked,
            items: [
              '모든 별 받기 (하늘·노랑·만능 별)',
              '교실·로비에 떨어지는 숨은 별, 오늘의 로그인 별',
              '만점·A/S 별 환급',
              '광고 보고 별 받기',
              '별 교환·별 충전(결제)',
            ],
          ),
        ],
      ),
    ),
  );
}

/// 로그인했지만 오프라인일 때 제한 안내 팝업.
Future<void> showLobbyOfflineDialog(BuildContext context) {
  const accent = LobbyBannerColors.offlineAccent;
  return showDialog<void>(
    context: context,
    builder: (ctx) => CosmicDialogShell(
      title: '인터넷이 끊겼어요',
      accentColor: accent,
      maxWidth: 460,
      actions: [
        FilledButton(
          key: const ValueKey('lobby-offline-ok'),
          onPressed: () => Navigator.pop(ctx),
          style: CosmicDialogShell.primaryButtonStyle(accent),
          child: const Text('확인'),
        ),
      ],
      child: const _LimitList(
        icon: Icons.wifi_off_rounded,
        accent: accent,
        intro: '연결이 돌아오면 이 표시는 사라지고, 쓴 별은 자동으로 서버에 반영돼요.',
        groups: [
          _LimitGroup(
            label: '지금도 할 수 있어요',
            icon: Icons.check_circle_rounded,
            color: LobbyBannerColors.allowed,
            items: ['가진 별로 단원 열기·다시 공부', '만능별 → 하늘별 교환'],
          ),
          _LimitGroup(
            label: '연결되면 반영돼요',
            icon: Icons.schedule_rounded,
            color: LobbyBannerColors.deferred,
            items: ['만점·A/S 별 환급 (노랑·만능 별은 서버 확인 뒤 늘어나요)'],
          ),
          _LimitGroup(
            label: '연결이 필요해요',
            icon: Icons.block_rounded,
            color: LobbyBannerColors.blocked,
            items: [
              '광고 보고 별 받기',
              '로비·교실 숨은 별, 오늘의 로그인 별',
              '별 충전(결제)',
              '노랑별 교환',
              '숙제 보내기',
            ],
          ),
        ],
      ),
    ),
  );
}

class _LimitGroup {
  const _LimitGroup({
    required this.label,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String label;
  final IconData icon;
  final Color color;
  final List<String> items;
}

class _LimitList extends StatelessWidget {
  const _LimitList({
    required this.icon,
    required this.accent,
    required this.intro,
    required this.groups,
  });

  final IconData icon;
  final Color accent;
  final String intro;
  final List<_LimitGroup> groups;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  intro,
                  style: const TextStyle(
                    color: LobbyBannerColors.subText,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          for (final g in groups) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: g.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: g.color.withValues(alpha: 0.38)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(g.icon, color: g.color, size: 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          g.label,
                          style: TextStyle(
                            color: g.color,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final item in g.items)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, top: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: g.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(
                                color: LobbyBannerColors.rowText,
                                fontSize: 14.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
