import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/installed_app_version.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/counsel/data/developer_message_repository.dart';
import 'package:morpheusmath/templates/math_script/math_script.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/core/layout/app_portrait_lock.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/social/presentation/progress_friends_tabs.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_nameplate.dart';

/// 3층 교무실. 책상·생활기록부를 누르면 생활기록부(숙제 관리)로 들어간다.
class TeachersOfficeScreen extends ConsumerWidget {
  const TeachersOfficeScreen({super.key});

  static const bgAsset = 'assets/image/intro/teachers_office_interior.webp';
  static const imageSize = Size(1536, 1024);

  /// 책상 상판(넓게).
  static const deskHit = Rect.fromLTRB(0.22, 0.52, 0.78, 0.88);

  /// 책상 위 펼쳐진 생활기록부.
  static const ledgerHit = Rect.fromLTRB(0.36, 0.56, 0.62, 0.74);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = contentSizeOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF2A2118),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            left: 0,
            top: 0,
            child: LobbyStarClaim(roomId: LobbyStarRooms.teachersOffice),
          ),
          const Positioned.fill(
            child: Image(
              image: AssetImage(bgAsset),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painted = coverDestinationRect(
                viewport: constraints.biggest,
                imageSize: imageSize,
              );
              return Stack(
                children: [
                  Positioned.fromRect(
                    rect: _map(painted, deskHit),
                    child: HubTapObject(
                      haptic: HubHapticKind.selection,
                      onTap: () => _openRecords(context, ref, from: 'desk'),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Positioned.fromRect(
                    rect: _map(painted, ledgerHit),
                    child: HubTapObject(
                      haptic: HubHapticKind.selection,
                      onTap: () => _openRecords(context, ref, from: 'ledger'),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  _BackChip(
                    viewport: constraints.biggest,
                    onBack: () => context.go(AppRoutes.lobbyFloor3),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: content.width * 0.012,
                  top: content.height * 0.012,
                ),
                child: SchoolNameplate(
                  label: '교무실',
                  onTap: () => context.go(AppRoutes.lobbyFloor3),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: content.width * 0.018,
                  bottom: content.height * 0.03,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (AdminConfig.isAdminEmail(
                      ref.watch(googleAccountProvider)?.email,
                    )) ...[
                      FilledButton.icon(
                        onPressed: () =>
                            context.push(AppRoutes.adminDeveloperInbox),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xCC3A2A18),
                          foregroundColor: const Color(0xFFFFE7B3),
                          side: const BorderSide(color: Color(0xFFD4A574)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.inbox_rounded, size: 20),
                        label: const Text(
                          '받은 쪽지함',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        key: const ValueKey('math-script-lab-entry'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const MathScriptLabScreen(),
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xCC3A2A18),
                          foregroundColor: const Color(0xFFFFE7B3),
                          side: const BorderSide(color: Color(0xFFD4A574)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.science_rounded, size: 20),
                        label: const Text(
                          '실험소',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    FilledButton.icon(
                      onPressed: () => _openDeveloperMessage(context, ref),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xCC3A2A18),
                        foregroundColor: const Color(0xFFFFE7B3),
                        side: const BorderSide(color: Color(0xFFD4A574)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      icon: const Icon(Icons.edit_note_rounded, size: 20),
                      label: const Text(
                        principalNoteTitle,
                        style: TextStyle(fontWeight: FontWeight.w800),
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
                padding: EdgeInsets.only(bottom: content.height * 0.03),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xCC3A2A18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD4A574)),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Text(
                      '책상·생활기록부를 눌러 보세요',
                      style: TextStyle(
                        color: Color(0xFFF6EED4),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openRecords(
    BuildContext context,
    WidgetRef ref, {
    required String from,
  }) async {
    HapticFeedback.selectionClick();
    // 생활기록부는 구독 없이 입장할 수 있다.
    // 숙제는 학생 1명당 노란별 1개. 선생님 구독이나 관리자는 빼지 않는다.

    if (from == 'desk') {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => const _DeskRecordDialog(),
      );
      if (go != true || !context.mounted) return;
    }
    final canManage = ref.read(teacherToolsUnlockedProvider);
    context.push(
      ProgressFriendsTabs.path(
        canManage ? ProgressFriendsTabs.students : ProgressFriendsTabs.status,
      ),
    );
  }
}

const principalNoteTitle = '교장선생님에게 쪽지';
const principalNoteLead = '불편한 점이나 개발해 주었으면 하는 내용을 적어 주세요.';
const principalNotePromise = '교장선생님(개발자)가 업데이트에 최대한 빠르게 반영하도록 노력하겠습니다.';

/// 핸드폰은 세로 화면에서 적는다. 태블릿은 가로 창을 유지한다.
Future<String?> openPrincipalNote(BuildContext context) {
  if (deviceLayoutOf(context) == DeviceLayout.phone) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const AppPortraitLock(child: PrincipalNotePage()),
      ),
    );
  }
  return showDialog<String>(
    context: context,
    builder: (_) => const _PrincipalNoteDialog(),
  );
}

Future<void> _openDeveloperMessage(BuildContext context, WidgetRef ref) async {
  final message = await openPrincipalNote(context);
  if (message == null || message.trim().isEmpty || !context.mounted) return;

  final body = message.trim();
  final prefs = ref.read(sharedPreferencesProvider);
  final nickname = resolveDisplayName(prefs);
  final grade = LearnerGradeRepository(prefs).load()?.labelKo ?? '학년 미선택';
  final version = await readInstalledVersionLabel();
  if (!context.mounted) return;
  final email = ref.read(googleAccountProvider)?.email;

  var sentToServer = false;
  try {
    await ref
        .read(developerMessageRepositoryProvider)
        .send(
          body: body,
          nickname: nickname,
          grade: grade,
          appVersion: version,
          senderEmail: email,
        );
    sentToServer = true;
  } catch (_) {
    sentToServer = false;
  }

  if (sentToServer) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('쪽지를 보냈어요. 교장선생님이 앱에서 확인할 수 있어요.')),
    );
    return;
  }

  final uri = Uri(
    scheme: 'mailto',
    path: AppLaunchConfig.supportEmail,
    queryParameters: {'subject': '[모르페스쿨] 교장선생님께 쪽지', 'body': body},
  );
  if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('앱으로 보내지 못해 메일 앱을 열었어요. 보내기만 눌러 주세요.')),
    );
    return;
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('쪽지를 보내지 못했어요. 구글 로그인과 인터넷 연결을 확인해 주세요.')),
  );
}

const _noteHint = '어느 화면에서 무엇이 불편했는지, 어떤 점을 만들어 주면 좋은지';

InputDecoration _noteDecoration() {
  return InputDecoration(
    hintText: _noteHint,
    filled: true,
    fillColor: const Color(0xFFFFFBF2),
    alignLabelWithHint: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFC4A77B)),
    ),
  );
}

class _NotePromise extends StatelessWidget {
  const _NotePromise();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFE4D4B7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC4A77B)),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          principalNotePromise,
          style: TextStyle(
            color: Color(0xFF332116),
            fontSize: 15,
            height: 1.45,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// 핸드폰 전용. 교무실 가로 화면 위에서 열고, 나가면 가로로 돌아간다.
class PrincipalNotePage extends StatefulWidget {
  const PrincipalNotePage({super.key});

  @override
  State<PrincipalNotePage> createState() => _PrincipalNotePageState();
}

class _PrincipalNotePageState extends State<PrincipalNotePage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  var _askedFocus = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_askedFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _askedFocus) return;
      final size = MediaQuery.sizeOf(context);
      if (size.height <= size.width) return;
      _askedFocus = true;
      _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = _controller.text.trim().isNotEmpty;
    const wood = Color(0xFF3A2A16);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF2E8D2),
      appBar: AppBar(
        backgroundColor: wood,
        foregroundColor: const Color(0xFFF6EED4),
        elevation: 0,
        title: const Text(
          principalNoteTitle,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                principalNoteLead,
                style: TextStyle(
                  color: Color(0xFF24170F),
                  fontSize: 16,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const _NotePromise(),
              const SizedBox(height: 14),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  maxLength: 1000,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  onChanged: (_) => setState(() {}),
                  decoration: _noteDecoration(),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: canSend
                    ? () => Navigator.pop(context, _controller.text.trim())
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF734728),
                  foregroundColor: const Color(0xFFFFF3D6),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text(
                  '쪽지 남기기',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrincipalNoteDialog extends StatefulWidget {
  const _PrincipalNoteDialog();

  @override
  State<_PrincipalNoteDialog> createState() => _PrincipalNoteDialogState();
}

class _PrincipalNoteDialogState extends State<_PrincipalNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = _controller.text.trim().isNotEmpty;
    return AlertDialog(
      backgroundColor: const Color(0xFFF2E8D2),
      title: const Text(
        principalNoteTitle,
        style: TextStyle(color: Color(0xFF24170F), fontWeight: FontWeight.w900),
      ),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                principalNoteLead,
                style: TextStyle(
                  color: Color(0xFF24170F),
                  fontSize: 15,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const _NotePromise(),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLines: 7,
                maxLength: 1000,
                onChanged: (_) => setState(() {}),
                decoration: _noteDecoration(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('닫기'),
        ),
        FilledButton.icon(
          onPressed: canSend
              ? () => Navigator.pop(context, _controller.text.trim())
              : null,
          icon: const Icon(Icons.send_rounded, size: 18),
          label: const Text('쪽지 남기기'),
        ),
      ],
    );
  }
}

class _DeskRecordDialog extends StatelessWidget {
  const _DeskRecordDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF211711),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFD6A75E), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x99000000),
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF2E8D2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF8C633C)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFF3D281B),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: Color(0xFFFFD477),
                              size: 25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '교무실 책상',
                                style: TextStyle(
                                  color: Color(0xFF5A351D),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                '생활기록부 열기',
                                style: TextStyle(
                                  color: Color(0xFF24170F),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4D4B7),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: const Color(0xFFC4A77B)),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text(
                          '책상 위의 생활기록부를 열어 학생의 학습 현황과 숙제 기록을 확인할까요?',
                          style: TextStyle(
                            color: Color(0xFF332116),
                            fontSize: 15,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF67482D),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                          child: const Text(
                            '닫기',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () => Navigator.pop(context, true),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF734728),
                            foregroundColor: const Color(0xFFFFF3D6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: const Text(
                            '생활기록부 열기',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackChip extends StatelessWidget {
  const _BackChip({required this.viewport, required this.onBack});

  final Size viewport;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final side = math.min(viewport.width, viewport.height);
    final w = side * 0.16;
    final h = side * 0.13;
    final left = viewport.width - viewport.width * 0.02 - w;
    final top = viewport.height - viewport.height * 0.04 - h;
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: HubTapObject(
        haptic: HubHapticKind.selection,
        borderRadius: BorderRadius.circular(8),
        onTap: onBack,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xCC3A2A18),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD4A574), width: 1.4),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.08,
              vertical: h * 0.08,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: FittedBox(
                    child: Icon(
                      Icons.arrow_back,
                      color: const Color(0xFFFFE082),
                    ),
                  ),
                ),
                const FittedBox(
                  child: Text(
                    '3층',
                    maxLines: 1,
                    style: TextStyle(
                      color: Color(0xFFF6EED4),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      height: 1,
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

Rect _map(Rect painted, Rect n) => Rect.fromLTRB(
  painted.left + painted.width * n.left,
  painted.top + painted.height * n.top,
  painted.left + painted.width * n.right,
  painted.top + painted.height * n.bottom,
);
