import 'dart:async';
import 'dart:convert';

import 'package:morpheusmath/core/services/network_check.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/science/integration/revised_science_homework_screen.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';
import 'package:morpheusmath/features/social/integration/revised_social_homework_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/widgets/apple_sign_in_button.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/ai_wrong_note_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:morpheusmath/features/english/data/english_exam_wrong_repository.dart';
import 'package:morpheusmath/features/english/data/english_wrong_repository.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/korean/data/korean_exam_wrong_repository.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_homework_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/data/inbox_notification_provider.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';
import 'package:morpheusmath/features/social/presentation/progress_friends_tabs.dart';
import 'package:morpheusmath/features/social/presentation/widgets/inbox_bulk_widgets.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/core/services/teacher_paywall.dart';
import 'package:morpheusmath/features/social/presentation/assign_homework_sheet.dart';
import 'package:morpheusmath/features/social/presentation/teacher_bulk_homework_screen.dart';
import 'package:morpheusmath/features/learning_status/presentation/learning_status_screen.dart';
import 'package:morpheusmath/features/social/presentation/school_record_page.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/guardian_report/presentation/wrong_check_screen.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/core/services/installed_app_version.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

/// 친구 등록 · 관계(친구/선생·학생) · 진도 메일 · 선생님 학생 창.
class ProgressFriendsScreen extends ConsumerStatefulWidget {
  const ProgressFriendsScreen({super.key});

  @override
  ConsumerState<ProgressFriendsScreen> createState() =>
      _ProgressFriendsScreenState();
}

class _ProgressFriendsScreenState extends ConsumerState<ProgressFriendsScreen>
    with TickerProviderStateMixin {
  final _codeCtrl = TextEditingController();
  late TabController _tabs;
  bool _canManageStudents = false;
  StreamSubscription<List<FriendRequest>>? _requestSubscription;
  StreamSubscription<List<FriendLink>>? _friendSubscription;
  String? _listeningUid;
  StreamSubscription<List<HomeworkAssignment>>? _homeworkSubscription;
  bool _loading = true;
  bool _busy = false;
  String? _inviteCode;
  String? _message;
  List<FriendLink> _friends = [];
  List<FriendRequest> _incoming = [];
  List<ProgressMail> _inbox = [];
  List<GiftMail> _gifts = [];
  List<FriendLink> _students = [];
  List<HomeworkAssignment> _myHomework = [];
  RelationOffer _offer = FamilyAccessPolicy.socialFriendsAllowed ? RelationOffer.friend : RelationOffer.iAmStudent;
  int? _wordThemeCount;
  Map<String, String> _studentAliases = {};
  bool _selecting = false;
  final Set<String> _selMailIds = {};
  final Set<String> _selGiftIds = {};

  @override
  void initState() {
    super.initState();
    _canManageStudents = ref.read(teacherToolsUnlockedProvider);
    _tabs = TabController(length: ProgressFriendsTabs.visibleTabs(canManageStudents: _canManageStudents).length, vsync: this);
    _loadWordThemeCount();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openInboxTabIfRequested();
      _reload();
    });
  }

  Future<void> _loadWordThemeCount() async {
    try {
      final themes = await wordRepository.loadThemes();
      if (mounted) setState(() => _wordThemeCount = themes.length);
    } catch (_) {
      // 어휘 원본을 읽지 못해도 다른 과목의 생활기록부는 표시한다.
    }
  }

  void _openInboxTabIfRequested() {
    if (!mounted) return;
    final tab = GoRouterState.of(context).uri.queryParameters['tab'];
    final index = ProgressFriendsTabs.indexOf(tab, canManageStudents: _canManageStudents);
    if (index != null) {
      _tabs.index = index;
    }
  }

  void _refreshInboxBadge() {
    ref.invalidate(inboxNotificationCountsProvider);
    ref.invalidate(inboxNotificationCountProvider);
  }

  int get _unreadInboxCount => InboxNotifications.inboxTabCount(
    unclaimedGifts: _gifts
        .where(
          (g) => InboxNotifications.isUnclaimedGift(
            g,
            locallyClaimed: _claimedLocal(),
          ),
        )
        .length,
    unreadMails: _inbox.where((m) => !m.read).length,
    assignedHomework: _myHomework
        .where((h) => h.status == HomeworkStatus.assigned)
        .length,
  );

  Future<bool> _confirmDelete({
    required String title,
    required String body,
    String action = '삭제',
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _deleteProgressMail(ProgressMail mail) async {
    if (_busy) return;
    final ok = await _confirmDelete(
      title: '우편 삭제',
      body: '이 우편을 지울까요? 지운 뒤에는 다시 볼 수 없습니다.',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final err = await ref
          .read(friendRepositoryProvider)
          .deleteProgressMail(mail.id);
      if (!mounted) return;
      if (err != null) {
        setState(() => _message = err);
        return;
      }
      setState(() {
        _inbox = _inbox.where((m) => m.id != mail.id).toList();
        _message = '우편을 지웠습니다.';
      });
      _refreshInboxBadge();
    } catch (e) {
      if (mounted) setState(() => _message = '우편을 지우지 못했습니다: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteGiftMail(GiftMail mail) async {
    if (_busy) return;
    if (!InboxNotifications.canDeleteGift(
      mail,
      locallyClaimed: _claimedLocal(),
    )) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('아직 받지 않은 선물'),
          content: const Text('아직 받지 않은 만능 별이 있어 지울 수 없습니다. 먼저 「받기」를 눌러 주세요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('확인'),
            ),
          ],
        ),
      );
      return;
    }
    final ok = await _confirmDelete(
      title: '선물 우편 삭제',
      body: '이미 받은 선물 우편을 지울까요? 지운 뒤에는 목록에서 사라집니다.',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final err = await ref
          .read(friendRepositoryProvider)
          .deleteGiftMail(mail.id, locallyClaimed: _claimedLocal());
      if (!mounted) return;
      if (err != null) {
        setState(() => _message = err);
        return;
      }
      setState(() {
        _gifts = _gifts.where((g) => g.id != mail.id).toList();
        _message = '선물 우편을 지웠습니다.';
      });
      _refreshInboxBadge();
    } catch (e) {
      if (mounted) setState(() => _message = '우편을 지우지 못했습니다: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _startSelecting() {
    setState(() {
      _selecting = true;
      _selMailIds.clear();
      _selGiftIds.clear();
    });
  }

  void _stopSelecting() {
    setState(() {
      _selecting = false;
      _selMailIds.clear();
      _selGiftIds.clear();
    });
  }

  bool get _allInboxSelected =>
      _inbox.length + _gifts.length > 0 &&
      _inbox.every((m) => _selMailIds.contains(m.id)) &&
      _gifts.every((g) => _selGiftIds.contains(g.id));

  void _toggleSelectAll() {
    setState(() {
      if (_allInboxSelected) {
        _selMailIds.clear();
        _selGiftIds.clear();
      } else {
        _selMailIds
          ..clear()
          ..addAll(_inbox.map((m) => m.id));
        _selGiftIds
          ..clear()
          ..addAll(_gifts.map((g) => g.id));
      }
    });
  }

  void _toggleMailSelected(String id) {
    setState(() {
      if (!_selMailIds.remove(id)) _selMailIds.add(id);
    });
  }

  void _toggleGiftSelected(String id) {
    setState(() {
      if (!_selGiftIds.remove(id)) _selGiftIds.add(id);
    });
  }

  Future<void> _deleteSelected() async {
    if (_busy) return;
    await _runBulkDelete(
      InboxBulkPlan.selected(
        selectedMailIds: _selMailIds,
        selectedGiftIds: _selGiftIds,
        mails: _inbox,
        gifts: _gifts,
        locallyClaimed: _claimedLocal(),
      ),
    );
  }

  Future<void> _deleteReadInbox() async {
    if (_busy) return;
    final plan = InboxBulkPlan.readOnly(
      mails: _inbox,
      gifts: _gifts,
      locallyClaimed: _claimedLocal(),
    );
    if (plan.isEmpty && plan.skippedUnclaimed == 0) {
      setState(() => _message = '지울 읽은 우편이 없습니다.');
      return;
    }
    await _runBulkDelete(plan);
  }

  Future<void> _runBulkDelete(InboxBulkPlan plan) async {
    try {
      final result = await confirmAndDeleteInbox(
        context,
        repository: ref.read(friendRepositoryProvider),
        plan: plan,
        locallyClaimed: _claimedLocal(),
        onDeleting: () {
          if (mounted) setState(() => _busy = true);
        },
      );
      if (!mounted || result == null) return;
      final gone = {...result.deletedMailIds, ...result.deletedGiftIds};
      setState(() {
        _inbox = _inbox.where((m) => !gone.contains(m.id)).toList();
        _gifts = _gifts.where((g) => !gone.contains(g.id)).toList();
        _selecting = false;
        _selMailIds.clear();
        _selGiftIds.clear();
        _message = inboxBulkDeleteMessage(result);
      });
      _refreshInboxBadge();
    } catch (e) {
      if (mounted) setState(() => _message = '우편을 지우지 못했습니다: $e');
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  String _studentAliasKey(String studentUid) {
    final teacherUid = ref.read(cloudSyncServiceProvider).currentUid ?? '';
    return '$teacherUid:$studentUid';
  }

  Future<void> _loadStudentAliases() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(StorageKeys.teacherStudentAliases);
    final teacherUid = ref.read(cloudSyncServiceProvider).currentUid ?? '';
    final prefix = '$teacherUid:';
    final aliases = <String, String>{};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          for (final item in decoded.entries) {
            final key = item.key.toString();
            final value = item.value.toString().trim();
            if (key.startsWith(prefix) && value.isNotEmpty) {
              aliases[key.substring(prefix.length)] = value;
            }
          }
        }
      } catch (_) {
        // 잘못된 별칭 데이터가 있어도 학생 목록은 원래 이름으로 표시한다.
      }
    }
    if (mounted) setState(() => _studentAliases = aliases);
  }

  String _studentName(FriendLink student) =>
      _studentAliases[student.uid] ?? student.displayName;

  FriendLink _studentForDisplay(FriendLink student) {
    return student.copyWith(displayName: _studentName(student));
  }

  Future<void> _editStudentName(FriendLink student) async {
    final controller = TextEditingController(text: _studentName(student));
    String? error;
    final alias = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('학생 이름 수정'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 20,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: '생활기록부에서 보일 이름',
              hintText: '예: 김민수 2번, 독서반 민수',
              helperText: error ?? '선생님 화면에서만 보이는 구분용 이름이야.',
              helperStyle: TextStyle(
                color: error == null ? Colors.black54 : Colors.red,
              ),
            ),
            onSubmitted: (_) {
              final value = controller.text.trim();
              if (value.isEmpty || value.runes.length > 20) {
                setDialogState(() {
                  error = value.isEmpty ? '이름을 입력해 주세요.' : '20자 이하로 입력해 주세요.';
                });
                return;
              }
              Navigator.of(dialogContext).pop(value);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(''),
              child: const Text('원래 이름'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty || value.runes.length > 20) {
                  setDialogState(() {
                    error = value.isEmpty ? '이름을 입력해 주세요.' : '20자 이하로 입력해 주세요.';
                  });
                  return;
                }
                Navigator.of(dialogContext).pop(value);
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (alias == null || !mounted) return;

    final prefs = ref.read(sharedPreferencesProvider);
    final stored = <String, dynamic>{};
    final raw = prefs.getString(StorageKeys.teacherStudentAliases);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          for (final item in decoded.entries) {
            stored[item.key.toString()] = item.value.toString();
          }
        }
      } catch (_) {
        // 새 별칭을 저장할 때 손상된 기존 값은 안전하게 교체한다.
      }
    }
    final key = _studentAliasKey(student.uid);
    if (alias.isEmpty) {
      stored.remove(key);
    } else {
      stored[key] = alias;
    }
    await prefs.setString(
      StorageKeys.teacherStudentAliases,
      jsonEncode(stored),
    );
    if (!mounted) return;
    setState(() {
      if (alias.isEmpty) {
        _studentAliases.remove(student.uid);
      } else {
        _studentAliases[student.uid] = alias;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alias.isEmpty ? '학생 이름을 원래 이름으로 되돌렸어.' : '생활기록부에서 ‘$alias’로 표시할게.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _homeworkSubscription?.cancel();
    _requestSubscription?.cancel();
    _friendSubscription?.cancel();
    _codeCtrl.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _bindSocialUpdates() {
    final uid = ref.read(cloudSyncServiceProvider).currentUid;
    _homeworkSubscription?.cancel();
    _requestSubscription?.cancel();
    _friendSubscription?.cancel();
    _listeningUid = uid;
    _incoming = [];
    _friends = [];
    _students = [];
    _myHomework = [];
    if (uid == null) return;
    final repository = ref.read(friendRepositoryProvider);
    void onError(Object error) {
      if (mounted && _listeningUid == uid) {
        setState(() => _message = '연결 소식을 불러오지 못했습니다. 새로고침해 주세요.');
      }
    }

    _homeworkSubscription = ref
        .read(assignmentRepositoryProvider)
        .watchMyHomework()
        .listen((tasks) {
          if (mounted && _listeningUid == uid) {
            setState(() => _myHomework = tasks);
          }
        }, onError: onError);
    _requestSubscription = repository.watchIncomingRequests().listen((
      requests,
    ) {
      if (!mounted || _listeningUid != uid) return;
      setState(() => _incoming = requests);
    }, onError: onError);
    _friendSubscription = repository.watchFriends().listen((friends) {
      if (!mounted || _listeningUid != uid) return;
      setState(() {
        _friends = friends;
        _students = friends.where((f) => f.isMyStudent(uid)).toList();
      });
    }, onError: onError);
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    final sync = ref.read(cloudSyncServiceProvider);
    final friends = ref.read(friendRepositoryProvider);
    _bindSocialUpdates();
    await _loadStudentAliases();

    if (!FirebaseBootstrap.isReady) {
      setState(() {
        _loading = false;
        _message =
            'Firebase가 아직 연결되지 않았습니다.\ngoogle-services.json 과 firebase_options.dart 를 확인하세요.';
      });
      return;
    }
    if (!sync.isCloudAvailable) {
      setState(() {
        _loading = false;
        _message = 'Google 로그인 후 아이디코드·친구·진도 공유를 사용할 수 있습니다.';
        _inviteCode = sync.cachedInviteCode;
      });
      return;
    }

    final failures = <String>[];
    Future<T> load<T>(
      String label,
      Future<T> Function() fetch,
      T fallback,
    ) async {
      try {
        return await fetch();
      } catch (_) {
        failures.add(label);
        return fallback;
      }
    }

    final code = await load(
      '아이디코드',
      sync.ensureUserProfile,
      sync.cachedInviteCode,
    );
    // 실시간 구독과 독립적으로 새로고침도 지원한다.
    final requests = await load('받은 신청', friends.incomingRequests, _incoming);
    if (!mounted) return;
    setState(() => _incoming = requests);
    final links = await load('연결 목록', friends.listFriends, _friends);
    if (!mounted) return;
    setState(() {
      _friends = links;
      _students = links
          .where((f) => f.isMyStudent(sync.currentUid ?? ''))
          .toList();
    });
    final mails = await load('진도 메일', friends.listInbox, _inbox);
    final gifts = await load('선물', friends.listGiftInbox, _gifts);
    if (!mounted) return;
    final homework = await load(
      '과제',
      ref.read(assignmentRepositoryProvider).listMyHomework,
      _myHomework,
    );
    if (!mounted) return;
    setState(() {
      _inviteCode = code;
      _inbox = mails;
      _gifts = gifts;
      _myHomework = homework;
      _loading = false;
      if (failures.isNotEmpty) {
        _message = '${failures.join(', ')} 불러오기 실패. 새로고침해 주세요.';
      }
    });
  }

  Future<void> _sendRequest() async {
    if (_busy) return;
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _message = '아이디코드 또는 이메일을 입력하세요');
      return;
    }
    _codeCtrl.clear();
    setState(() => _busy = true);
    try {
      if (_offer == RelationOffer.friend && !FamilyAccessPolicy.socialFriendsAllowed) {
        if (mounted) {
          setState(() => _message = '현재 연령 설정에서는 친구 연결을 신청할 수 없어요. 선생님 연결만 이용할 수 있습니다.');
        }
        return;
      }
      if (_offer == RelationOffer.iAmTeacher) {
        final ok = await TeacherPaywall.ensureCanAddStudent(
          context: context,
          ref: ref,
          currentStudentCount: _students.length,
        );
        if (!ok || !mounted) return;
      }
      final err = await ref
          .read(friendRepositoryProvider)
          .sendRequestByInviteCode(code, relation: _offer);
      if (!mounted) return;
      setState(() => _message = err ?? '신청을 보냈습니다. 상대의 친구 → 우편함에서 수락할 수 있습니다.');
    } catch (_) {
      if (mounted) {
        setState(() => _message = '신청을 보내지 못했습니다. 연결 상태를 확인하고 다시 시도해 주세요.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveProgress() async {
    setState(() => _busy = true);
    final msg = await ref
        .read(cloudSyncServiceProvider)
        .saveProgressEverywhere();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = msg;
    });
  }

  Future<void> _signIn() =>
      _signInWith(() => ref.read(googleAuthServiceProvider).signIn());

  Future<void> _signInApple() =>
      _signInWith(() => ref.read(googleAuthServiceProvider).signInWithApple());

  Future<void> _signInWith(Future<GoogleSignInResult> Function() run) async {
    setState(() => _busy = true);
    final result = await run();
    if (result.success) {
      await ref.read(cloudSyncServiceProvider).onSignedIn(claimDevice: true);
      if (mounted) {
        await resolveProgressOwnerConflictIfNeeded(context, ref);
      }
      ref.invalidate(googleAccountProvider);
      final code = await ref.read(friendRepositoryProvider).myInviteCode();
      if (mounted) {
        setState(() {
          _inviteCode = code;
          _message =
              '로그인 성공: ${result.account?.displayName ?? result.account?.email}\n'
              '전용 아이디코드: ${code ?? '생성 중…'}';
        });
      }
      await _reload();
    } else if (result.canceled && mounted) {
      setState(() => _message = '로그인이 취소되었습니다.');
    } else if (mounted) {
      setState(() {
        _message = result.errorMessage ?? '로그인 실패';
      });
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _sendMailTo(FriendLink friend) async {
    final noteCtrl = TextEditingController(
      text: '${friend.displayName} 님에게 보내는 진도 상황',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('진도 상황 전송'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '받는 사람: ${friend.displayName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: '제목 (메일처럼)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '수학 · 영단어 · 영문법 진도와 점수가 스냅샷으로 전달됩니다.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('보내기'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    final err = await ref
        .read(friendRepositoryProvider)
        .sendProgressMail(toUid: friend.uid, note: noteCtrl.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = err ?? '${friend.displayName} 님에게 진도 상황을 보냈습니다.';
    });
  }

  void _openMail(ProgressMail mail) {
    ref.read(friendRepositoryProvider).markMailRead(mail.id);
    if (!mail.read) {
      setState(() {
        _inbox = [
          for (final m in _inbox)
            if (m.id == mail.id) m.copyWith(read: true) else m,
        ];
      });
      _refreshInboxBadge();
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF4F0E6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          maxChildSize: 0.95,
          minChildSize: 0.4,
          builder: (_, scroll) {
            return ListView(
              controller: scroll,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  mail.subject,
                  style: const TextStyle(
                    color: Color(0xFF92712E),
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '보낸 사람: ${mail.fromName}',
                  style: const TextStyle(color: Color(0xFF475B50)),
                ),
                if (mail.isAssignmentComplete)
                  Text(
                    mail.completedScore != null
                        ? '숙제 완료 알림 · 점수 ${mail.completedScore}'
                        : '숙제 완료 알림',
                    style: const TextStyle(
                      color: Color(0xFF3D793F),
                      fontSize: 13,
                    ),
                  ),
                if (mail.createdAt != null)
                  Text(
                    _formatTime(mail.createdAt!),
                    style: const TextStyle(
                      color: Color(0xFF748278),
                      fontSize: 12,
                    ),
                  ),
                const Divider(color: Color(0xFFD6D0C2), height: 24),
                _ProgressDetailBody(progress: mail.progress),
              ],
            );
          },
        );
      },
    ).whenComplete(_reload);
  }

  void _openStudentProgress(FriendLink student) {
    final displayStudent = _studentForDisplay(student);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SchoolRecordPage(
          friend: displayStudent,
          onAssign: _openAssignHomeworkSheet,
          onChangeRelation: _changeRelation,
          displayNameOverride: displayStudent.displayName,
          analysisStudents: [
            for (final s in (_students.isEmpty ? <FriendLink>[student] : _students))
              _studentForDisplay(s),
          ],
        ),
      ),
    );
  }

  /// 선생님: 담당 학생의 오답을 학년별로 모아 보는 「학생 오답 체크하기」.
  void _openStudentWrongCheck() {
    final students = [
      for (final s in _students)
        TeacherReportStudent.fromFriend(s, name: _studentName(s)),
    ];
    String? me;
    try {
      me = ref.read(cloudSyncServiceProvider).currentUid;
    } catch (_) {
      me = null;
    }
    final learners = teacherWrongCheckLearners(
      students: students,
      prefs: ref.read(sharedPreferencesProvider),
      currentUid: me,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WrongCheckScreen(
          teacherMode: true,
          learners: learners,
        ),
      ),
    );
  }
  /// 선생님: 보호자 리포트와 같은 학생 진도·상태분석 리포트를 연다.
  void _openStudentAnalysis(FriendLink student) {
    final roster = _students.isEmpty ? <FriendLink>[student] : _students;
    final students = [
      for (final s in roster)
        TeacherReportStudent.fromFriend(s, name: _studentName(s)),
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuardianReportScreen.teacher(
          students: students,
          initialStudentUid: student.uid,
        ),
      ),
    );
  }

  Future<void> _changeRelation(FriendLink friend) async {
    if (_busy) return;
    final choice = await showDialog<RelationOffer>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('${friend.displayName} · 관계 변경'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              '원하는 관계를 선택하면 상대에게 변경 신청이 전송됩니다.\n'
              '상대가 우편함에서 수락하기 전까지 현재 관계가 유지됩니다.',
            ),
          ),
          for (final offer in RelationOffer.values.where((o) => o != RelationOffer.friend || FamilyAccessPolicy.socialFriendsAllowed))
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, offer),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _relationTitle(offer),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _relationDescription(offer),
                    style: const TextStyle(fontSize: 12, height: 1.35),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final uid = ref.read(cloudSyncServiceProvider).currentUid ?? '';
      if (choice == RelationOffer.iAmTeacher && !friend.isMyStudent(uid)) {
        final ok = await TeacherPaywall.ensureCanAddStudent(
          context: context,
          ref: ref,
          currentStudentCount: _students.length,
        );
        if (!ok || !mounted) return;
      }
      final error = await ref
          .read(friendRepositoryProvider)
          .sendRelationChange(friend.uid, choice);
      if (!mounted) return;
      final message = error ?? '관계 변경을 신청했습니다. 상대가 우편함에서 수락하면 반영됩니다.';
      setState(() => _message = message);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('관계 변경 신청을 보내지 못했습니다. 다시 시도해 주세요.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _relationTitle(RelationOffer offer) => switch (offer) {
    RelationOffer.friend => '친구',
    RelationOffer.iAmTeacher => '내가 선생님',
    RelationOffer.iAmStudent => '내가 학생',
  };

  String _relationDescription(RelationOffer offer) => switch (offer) {
    RelationOffer.friend => '서로 기본 학습 진도와 기록을 볼 수 있습니다. 숙제 배정 권한은 없습니다.',
    RelationOffer.iAmTeacher => '상대 학생의 진도를 확인하고 숙제를 낼 수 있습니다. 상대의 수락이 필요합니다.',
    RelationOffer.iAmStudent =>
      '상대 선생님에게 진도를 공유하고 숙제를 받을 수 있습니다. 상대의 수락이 필요합니다.',
  };

  Future<bool> _confirmRelationOffer(RelationOffer offer) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${_relationTitle(offer)} 연결'),
        content: Text(_relationDescription(offer)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('이 관계로 선택'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _openAssignHomeworkSheet(FriendLink student) async {
    if (!mounted) return;
    final displayStudent = _studentForDisplay(student);
    final candidates = _students.isNotEmpty
        ? _students.map(_studentForDisplay).toList()
        : [displayStudent];
    await showAssignHomeworkSheet(
      context: context,
      candidates: candidates,
      initiallySelected: displayStudent,
      onAssigned: (count) async {
        if (!mounted) return;
        setState(
          () => _message = count <= 1
              ? '${displayStudent.displayName}에게 숙제를 냈습니다.'
              : '숙제 $count건을 보냈습니다.',
        );
        await _reload();
      },
    );
  }

  Future<void> _sendStarsToStudent(FriendLink student) async {
    if (!mounted || _busy) return;
    final displayStudent = _studentForDisplay(student);
    final amountController = TextEditingController(text: '10');
    final noteController = TextEditingController();
    try {
      final request = await showDialog<({int amount, String note})>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('${displayStudent.displayName}에게 별 보내기'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '보낼 별 개수',
                  hintText: '1~9999개',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteController,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: '쪽지 (선택)',
                  hintText: '응원 메시지를 남겨 보세요',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                final amount = int.tryParse(amountController.text.trim()) ?? 0;
                if (amount < 1 || amount > 9999) return;
                Navigator.of(
                  dialogContext,
                ).pop((amount: amount, note: noteController.text.trim()));
              },
              child: const Text('보내기'),
            ),
          ],
        ),
      );
      if (request == null || !mounted) return;

      setState(() => _busy = true);
      final error = await ref
          .read(friendRepositoryProvider)
          .sendOmniGift(
            inviteCode: displayStudent.inviteCode,
            redStars: request.amount,
            message: request.note,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error ??
                '${displayStudent.displayName}에게 별 ${request.amount}개를 보냈습니다.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('별을 보내지 못했습니다. 다시 시도해 주세요.')),
        );
      }
    } finally {
      amountController.dispose();
      noteController.dispose();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openHomeworkStage(HomeworkAssignment a) async {
    if (a.status != HomeworkStatus.assigned) return;
    if (a.isCustom) {
      final done = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('${a.subject.labelKo} · ${a.titleKo}'),
          content: const Text('숙제를 마쳤다면 완료 표시를 보내세요. 선생님에게 완료 소식이 전달됩니다.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('닫기'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('완료 표시'),
            ),
          ],
        ),
      );
      if (done != true || !mounted || _busy) return;
      setState(() => _busy = true);
      try {
        final error = await ref
            .read(assignmentRepositoryProvider)
            .markComplete(a.id);
        if (mounted) setState(() => _message = error ?? '숙제 완료를 선생님에게 보냈습니다.');
      } catch (_) {
        if (mounted) setState(() => _message = '숙제 완료를 보내지 못했습니다. 다시 시도해 주세요.');
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }
    if (a.subject == HomeworkSubject.math && ElemHomework.isElemStage(a.stageId)) {
          final installedVersion = await readInstalledVersionLabel();
          if (!mounted) return;
          final tree = ElemHomework.playableTree(
            a.stageId,
            installedVersion: installedVersion,
            assignmentMinVersion: a.minAppVersion,
          );
          if (tree == null) {
            if (!mounted) return;
            await showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                content: const Text(ElemHomework.updateMessage),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('확인'),
                  ),
                ],
              ),
            );
            return;
          }
          if (!mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ElemPracticeScreen(tree: tree, stageIndex: 0),
            ),
          );
          return;
    }
    final hwQ = '&homework=1&assignmentId=${Uri.encodeComponent(a.id)}';
    HomeworkPlaySession.begin(
      assignmentId: a.id,
      stageId: a.stageId,
      subjectWire: a.subject.wire,
    );
    switch (a.subject) {
      case HomeworkSubject.math:
        context.push(
          '${AppRoutes.mathQuiz}?levelId=${Uri.encodeComponent(a.stageId)}$hwQ',
        );
      case HomeworkSubject.word:
        context.push(
          '${AppRoutes.wordQuiz}?theme=${Uri.encodeComponent(a.stageId)}$hwQ',
        );
      case HomeworkSubject.grammar:
        final practice =
            a.stageId.endsWith('-P') ||
            grammarBasicUnit1Levels.any(
              (l) => l.id == a.stageId && l.isPractice,
            );
        final path = practice ? 'practice' : 'theory';
        context.push(
          '${AppRoutes.grammarTraining}/$path?levelId=${Uri.encodeComponent(a.stageId)}$hwQ',
        );
      case HomeworkSubject.science:
        if (RevisedScience3F.owns(a.stageId)) {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => RevisedScienceHomeworkScreen(
                stageId: a.stageId,
                assignmentId: a.id,
              ),
            ),
          );
          return;
        }
        context.push(
          '${AppRoutes.scienceTopic}?levelId=${Uri.encodeComponent(a.stageId)}$hwQ',
        );
      case HomeworkSubject.korean:
        context.push(
          '${AppRoutes.koreanGrammarTopic}?levelId=${Uri.encodeComponent(a.stageId)}$hwQ',
        );
      case HomeworkSubject.koreanVocab:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => KoreanVocabularyHomeworkScreen(stageId: a.stageId),
          ),
        );
      case HomeworkSubject.history:
        context.push(
          '${AppRoutes.historyTopic}?levelId=${Uri.encodeComponent(a.stageId)}$hwQ',
        );
      case HomeworkSubject.social:
        if (RevisedSocial3F.owns(a.stageId)) {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => RevisedSocialHomeworkScreen(
                stageId: a.stageId,
                assignmentId: a.id,
              ),
            ),
          );
          return;
        }
        context.push(
          '${AppRoutes.socialIntegrated}/quiz?unit=${Uri.encodeComponent(a.stageId)}&layer=practice$hwQ',
        );
      case HomeworkSubject.nonfiction:
        context.push(
          '${AppRoutes.nonfictionTraining}/quiz/${Uri.encodeComponent(a.stageId)}?layer=check$hwQ',
        );
    }
  }

  String _formatTime(DateTime t) =>
      '${t.year}.${t.month.toString().padLeft(2, '0')}.${t.day.toString().padLeft(2, '0')} '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Widget _buildLoginPrompt(EdgeInsets pad) {
    return ListView(
      padding: pad,
      children: [
        if (_message != null) ...[
          _InfoBanner(text: _message!),
          const SizedBox(height: 12),
        ],
        _SectionCard(
          title: 'Google 로그인',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '로그인하면 전용 아이디코드가 만들어지고,\n'
                '친구·선생님/학생 연결과 진도 공유를 할 수 있습니다.',
                style: TextStyle(color: Color(0xFF475B50)),
              ),
              const SizedBox(height: 12),
              StarBurstButton(
                onPressed: _busy ? null : _signIn,
                child: Text(_busy ? '로그인 중…' : 'Google 로그인'),
              ),
              if (GoogleAuthService.isAppleSignInAvailable) ...[
                const SizedBox(height: 10),
                AppleSignInButton(
                  onPressed: _busy ? null : _signInApple,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(googleAccountProvider);
    final canManage = ref.watch(teacherToolsUnlockedProvider);
    if (canManage != _canManageStudents) {
      final prevIndex = _tabs.index;
      _tabs.dispose();
      _canManageStudents = canManage;
      final nextTabs = ProgressFriendsTabs.visibleTabs(
        canManageStudents: _canManageStudents,
      );
      _tabs = TabController(
        length: nextTabs.length,
        initialIndex: prevIndex.clamp(0, nextTabs.length - 1),
        vsync: this,
      );
    }
    final visibleTabs = ProgressFriendsTabs.visibleTabs(
      canManageStudents: _canManageStudents,
    );
    final pad = responsivePadding(context);
    final myUid = ref.read(cloudSyncServiceProvider).currentUid ?? '';

    Tab tabWidgetFor(String id) => switch (id) {
      ProgressFriendsTabs.status => const Tab(text: '생활기록부'),
      ProgressFriendsTabs.connect => const Tab(text: '연결'),
      ProgressFriendsTabs.inbox => Tab(
        text: _unreadInboxCount > 0 ? '우편함 ($_unreadInboxCount)' : '우편함',
      ),
      ProgressFriendsTabs.roster => const Tab(text: '관계 명부'),
      ProgressFriendsTabs.students => Tab(
        text: _students.isEmpty ? '학생관리' : '학생관리 (${_students.length})',
      ),
      ProgressFriendsTabs.achievements => const Tab(text: '나의 업적'),
      _ => Tab(text: id),
    };

    Widget tabBodyFor(String id) {
      if (id == ProgressFriendsTabs.status) {
        return const LearningStatusView();
      }
      if (id == ProgressFriendsTabs.achievements) {
        return _buildAchievementsTab(pad);
      }
      if (_loading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (account == null) {
        return _buildLoginPrompt(pad);
      }
      return switch (id) {
        ProgressFriendsTabs.connect => _buildConnectTab(pad, account),
        ProgressFriendsTabs.inbox => _buildInboxTab(pad),
        ProgressFriendsTabs.roster => _buildFriendsTab(pad, myUid),
        ProgressFriendsTabs.students => _buildStudentsTab(pad),
        _ => const LearningStatusView(),
      };
    }

    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF214D46)),
        scaffoldBackgroundColor: const Color(0xFFF4F0E6),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F0E6),
        appBar: AppBar(
          title: const Text('생활기록부'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            IconButton(
              tooltip: '학습대전',
              onPressed: () => context.push(AppRoutes.duel),
              icon: const Icon(Icons.sports_kabaddi_outlined),
            ),
            IconButton(
              tooltip: '새로고침',
              onPressed: _loading || _busy ? null : _reload,
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            controller: _tabs,
            isScrollable: true,
            tabs: [for (final id in visibleTabs) tabWidgetFor(id)],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (_message != null)
                Padding(
                  padding: pad.copyWith(bottom: 0, top: 8),
                  child: _InfoBanner(text: _message!),
                ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [for (final id in visibleTabs) tabBodyFor(id)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildConnectTab(EdgeInsets pad, GoogleAccountSnapshot account) {
    return ListView(
      padding: pad,
      children: [
        _SectionCard(
          title: '내 계정 · 전용 아이디코드',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                resolveDisplayName(ref.watch(sharedPreferencesProvider)),
                style: const TextStyle(
                  color: Color(0xFF243B30),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                account.email,
                style: const TextStyle(color: Color(0xFF627168)),
              ),
              const SizedBox(height: 10),
              const Text(
                '내 아이디코드 (친구 추가용)',
                style: TextStyle(color: Color(0xFF475B50), fontSize: 12),
              ),
              Row(
                children: [
                  SelectableText(
                    _inviteCode ?? '—',
                    style: const TextStyle(
                      color: Color(0xFF92712E),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontSize: 22,
                    ),
                  ),
                  IconButton(
                    tooltip: '복사',
                    onPressed: _inviteCode == null
                        ? null
                        : () {
                            Clipboard.setData(
                              ClipboardData(text: _inviteCode!),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('아이디코드를 복사했습니다')),
                            );
                          },
                    icon: const Icon(
                      Icons.copy,
                      size: 18,
                      color: Color(0xFF475B50),
                    ),
                  ),
                ],
              ),
              if (_inviteCode == null || _inviteCode!.isEmpty) ...[
                const SizedBox(height: 6),
                const Text(
                  '아직 없음 — 새로고침하거나 Google 재로그인',
                  style: TextStyle(color: Color(0xFF9A6330), fontSize: 12),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StarBurstButton(
                    onPressed: _busy ? null : _saveProgress,
                    scale: ButtonScale.small,
                    child: const Text('진도 상황 저장'),
                  ),
                  StarBurstButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            setState(() => _busy = true);
                            await ref.read(cloudSyncServiceProvider).pushAll();
                            if (mounted) {
                              setState(() {
                                _busy = false;
                                _message = '클라우드에 최신 진도를 올렸습니다.';
                              });
                            }
                          },
                    scale: ButtonScale.small,
                    child: const Text('클라우드 동기화'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '연결 추가 (아이디코드)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '관계 선택',
                style: TextStyle(color: Color(0xFF475B50), fontSize: 12),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (final o in RelationOffer.values.where((o) => o != RelationOffer.friend || FamilyAccessPolicy.socialFriendsAllowed))
                    ChoiceChip(
                      label: Text(
                        o == RelationOffer.friend
                            ? '친구'
                            : o == RelationOffer.iAmTeacher
                            ? '지도 요청 · 내가 선생님'
                            : '지도 요청 · 내가 학생',
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: _offer == o,
                      onSelected: _busy
                          ? null
                          : (_) async {
                              if (await _confirmRelationOffer(o) && mounted) {
                                setState(() => _offer = o);
                              }
                            },
                      selectedColor: Colors.teal.withValues(alpha: 0.5),
                      labelStyle: TextStyle(
                        color: _offer == o
                            ? const Color(0xFF243B30)
                            : const Color(0xFF475B50),
                      ),
                      backgroundColor: const Color(0xFFEDE8DC),
                    ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    child: Text(
                      '이메일 연결은 Google Gmail(@gmail.com)을 사용해 주세요.',
                      style: TextStyle(
                        color: Color(0xFF475B50),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codeCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textCapitalization: TextCapitalization.none,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: '상대 아이디코드 / 이메일',
                        hintText: '예: AB12CD 또는 name@gmail.com',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StarBurstButton(
                    onPressed: _busy ? null : _sendRequest,
                    scale: ButtonScale.small,
                    child: const Text('요청'),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),
        _SectionCard(
          title:
              _myHomework
                  .where((h) => h.status == HomeworkStatus.assigned)
                  .isEmpty
              ? '내 숙제'
              : '내 숙제 (${_myHomework.where((h) => h.status == HomeworkStatus.assigned).length})',
          child: _myHomework.isEmpty
              ? const Text(
                  '받은 숙제가 없습니다.\n선생님이 숙제를 내면 여기에 표시됩니다.',
                  style: TextStyle(color: Color(0xFF627168), height: 1.4),
                )
              : Column(
                  children: [
                    for (final h in _myHomework) ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          h.titleKo,
                          style: const TextStyle(
                            color: Color(0xFF243B30),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${h.subject.labelKo} · ${h.status.labelKo}'
                          '${h.minScore != null ? ' · 목표 ${h.minScore}점' : ''}'
                          '${h.completedScore != null ? ' · 기록 ${h.completedScore}점' : ''}',
                          style: const TextStyle(
                            color: Color(0xFF627168),
                            fontSize: 12,
                          ),
                        ),
                        trailing: h.status == HomeworkStatus.assigned
                            ? TextButton(
                                onPressed: () => _openHomeworkStage(h),
                                child: const Text('열기'),
                              )
                            : Text(
                                h.status.labelKo,
                                style: TextStyle(
                                  color: h.status == HomeworkStatus.completed
                                      ? const Color(0xFF3D793F)
                                      : const Color(0xFF748278),
                                  fontSize: 12,
                                ),
                              ),
                        onTap: h.status == HomeworkStatus.assigned
                            ? () => _openHomeworkStage(h)
                            : null,
                      ),
                      const Divider(color: Color(0xFFE4DED2), height: 8),
                    ],
                  ],
                ),
        ),

        const SizedBox(height: 14),
        _SectionCard(
          title: '받은 연결 신청',
          child: TextButton.icon(
            onPressed: () => _tabs.animateTo(1),
            icon: const Icon(Icons.mail_outline),
            label: Text('우편함에서 친구·선생님 신청 확인 (${_incoming.length}건)'),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Set<String> _claimedLocal() {
    final prefs = ref.read(sharedPreferencesProvider);
    return (prefs.getStringList(StorageKeys.claimedGiftMailIds) ?? const [])
        .toSet();
  }

  Future<void> _rememberClaimed(String id) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final next = {..._claimedLocal(), id}.toList();
    await prefs.setStringList(StorageKeys.claimedGiftMailIds, next);
  }

  Future<void> _claimGift(GiftMail mail) async {
    if (mail.claimed || _claimedLocal().contains(mail.id)) {
      setState(() => _message = '이미 받은 선물입니다.');
      return;
    }
    if (!await NetworkCheck.ensureOnlineOrNotify(context)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final amount = await ref
          .read(friendRepositoryProvider)
          .markGiftClaimed(mail.id);
      if (amount > 0) {
        await ref
            .read(gamificationRepositoryProvider)
            .addStars(
              StarKind.red,
              amount,
              category: StarLedgerCategory.gift,
              labelKo: '선물 수령',
              contentId: mail.id,
              serverReason: 'gift',
            );
        await _rememberClaimed(mail.id);
        ref.read(cloudSyncServiceProvider).schedulePush();
        if (mounted) {
          setState(() => _message = '만능 별 $amount개를 우편함에서 받았습니다.');
        }
        _refreshInboxBadge();
      } else if (mounted) {
        setState(() => _message = '이미 받은 선물이거나 수령에 실패했습니다.');
      }
    } catch (e) {
      if (mounted) setState(() => _message = '수령 실패: $e');
    }
    if (mounted) {
      setState(() => _busy = false);
      await _reload();
    }
  }

  Future<void> _respondToRequest(
    FriendRequest request, {
    required bool accept,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (accept && request.relationOffer == RelationOffer.friend && !FamilyAccessPolicy.socialFriendsAllowed) {
        if (mounted) {
          setState(() {
            _message = '현재 연령 설정에서는 친구 연결을 수락할 수 없어요. 선생님 연결만 이용할 수 있습니다.';
          });
        }
        return;
      }
      if (accept && request.relationOffer == RelationOffer.iAmStudent) {
        final ok = await TeacherPaywall.ensureCanAddStudent(
          context: context,
          ref: ref,
          currentStudentCount: _students.length,
        );
        if (!ok) {
          if (mounted) {
            setState(() {
              _message = '학생 좌석이 부족해 수락하지 못했습니다.';
            });
          }
          return;
        }
        if (!mounted) return;
      }
      final repository = ref.read(friendRepositoryProvider);
      if (accept) {
        await repository.acceptRequest(request.id);
      } else {
        await repository.rejectRequest(request.id);
      }
      if (!mounted) return;
      setState(() {
        _incoming = _incoming.where((r) => r.id != request.id).toList();
        _message = accept ? '신청을 수락했습니다. 친구 목록에서 연결을 확인하세요.' : '신청을 거절했습니다.';
      });
      _refreshInboxBadge();
      try {
        final links = await repository.listFriends();
        if (!mounted) return;
        final uid = ref.read(cloudSyncServiceProvider).currentUid ?? '';
        setState(() {
          _friends = links;
          _students = links.where((f) => f.isMyStudent(uid)).toList();
        });
      } catch (_) {
        if (mounted) {
          setState(() => _message = '신청 처리는 완료되었습니다. 연결 목록은 새로고침해 주세요.');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _message = '신청을 처리하지 못했습니다: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leaveFriendship(FriendLink friend) async {
    if (_busy) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('관계 끊기'),
        content: Text(
          '${friend.displayName}님과의 연결을 끊을까요?\n'
          '상대는 새로고침하면 목록에서 사라집니다. 나중에 다시 신청할 수 있습니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('관계 끊기'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(friendRepositoryProvider).leaveFriendship(friend.uid);
      if (!mounted) return;
      setState(() => _message = '${friend.displayName}님과 연결을 끊었습니다.');
      await _reload();
    } catch (e) {
      if (mounted) {
        setState(() => _message = '관계를 끊지 못했습니다: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _buildInboxTab(EdgeInsets pad) {
    final claimed = _claimedLocal();
    final readMailCount = _inbox
        .where(InboxNotifications.canBulkDeleteProgressMail)
        .length;
    final claimedGiftCount = _gifts
        .where(
          (g) =>
              InboxNotifications.canBulkDeleteGift(g, locallyClaimed: claimed),
        )
        .length;
    return ListView(
      padding: pad,
      children: [
        if (_inbox.isNotEmpty || _gifts.isNotEmpty) ...[
          InboxBulkBar(
            selecting: _selecting,
            selectedCount: _selMailIds.length + _selGiftIds.length,
            allSelected: _allInboxSelected,
            busy: _busy,
            readCount: readMailCount + claimedGiftCount,
            onStartSelect: _startSelecting,
            onCancel: _stopSelecting,
            onToggleAll: _toggleSelectAll,
            onDeleteSelected: _deleteSelected,
            onDeleteRead: _deleteReadInbox,
          ),
          const SizedBox(height: 4),
        ],
        _SectionCard(
          title: '받은 숙제',
          child: _myHomework.isEmpty
              ? const Text(
                  '아직 받은 숙제가 없습니다.',
                  style: TextStyle(color: Color(0xFF627168)),
                )
              : Column(
                  children: [
                    for (final task in _myHomework)
                      ListTile(
                        title: Text(
                          task.titleKo,
                          style: const TextStyle(color: Color(0xFF243B30)),
                        ),
                        subtitle: Text(
                          '${task.subject.labelKo} · ${task.status.labelKo}'
                          '${task.deadlineAt == null ? '' : '\n제출기한 ${_formatTime(task.deadlineAt!)}'}',
                          style: const TextStyle(color: Color(0xFF475B50)),
                        ),
                        trailing: task.status == HomeworkStatus.assigned
                            ? TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => _openHomeworkStage(task),
                                child: Text(task.isCustom ? '완료 표시' : '학습 열기'),
                              )
                            : null,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),

        if (_incoming.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SectionCard(
            title: '받은 친구·선생님 신청 (${_incoming.length})',
            child: Column(
              children: [
                for (final r in _incoming)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.fromName,
                          style: const TextStyle(
                            color: Color(0xFF243B30),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (r.isRelationChange)
                          Text(
                            '관계 변경 신청 · 현재 ${r.baseRelation['relation'] == 'friend' ? '친구' : '선생·학생'}',
                            style: const TextStyle(
                              color: Color(0xFF92712E),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        Text(switch (r.relationOffer) {
                          RelationOffer.friend => '친구 신청',
                          RelationOffer.iAmTeacher => '선생님 연결 신청 · 수락하면 내가 학생',
                          RelationOffer.iAmStudent => '학생 연결 신청 · 수락하면 내가 선생님',
                        }, style: const TextStyle(color: Color(0xFF475B50))),
                        if (r.createdAt != null)
                          Text(
                            _formatTime(r.createdAt!),
                            style: const TextStyle(
                              color: Color(0xFF627168),
                              fontSize: 12,
                            ),
                          ),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _respondToRequest(r, accept: true),
                              child: const Text('수락'),
                            ),
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _respondToRequest(r, accept: false),
                              child: const Text('거절'),
                            ),
                          ],
                        ),
                        const Divider(color: Color(0xFFE4DED2)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (_incoming.isEmpty)
          const _SectionCard(
            title: '받은 친구·선생님 신청',
            child: Text(
              '받은 연결 신청이 없습니다. 새 신청이 도착하면 여기에 표시됩니다.',
              style: TextStyle(color: Color(0xFF627168)),
            ),
          ),
        const SizedBox(height: 14),

        if (ref.watch(googleAccountProvider)?.isAdmin == true) ...[
          _SectionCard(
            title: '관리자',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '개발자 계정으로 특정 아이디코드에 만능 별을 보냅니다.',
                  style: TextStyle(color: Color(0xFF475B50), fontSize: 13),
                ),
                const SizedBox(height: 8),
                StarBurstButton(
                  onPressed: () => context.push(AppRoutes.adminGift),
                  child: const Text('관리자 창 열기'),
                ),
                const SizedBox(height: 8),
                StarBurstButton(
                  onPressed: () => context.push(AppRoutes.adminDeveloperInbox),
                  child: const Text('받은 쪽지함'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        _SectionCard(
          title: '받은 선물',
          child: _gifts.isEmpty
              ? const Text(
                  '아직 받은 선물이 없습니다.',
                  style: TextStyle(color: Color(0xFF627168)),
                )
              : Column(
                  children: [
                    for (final g in _gifts)
                      Dismissible(
                        key: ValueKey('gift-${g.id}'),
                        direction: _selecting
                            ? DismissDirection.none
                            : DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          if (_busy) return false;
                          if (!InboxNotifications.canDeleteGift(
                            g,
                            locallyClaimed: claimed,
                          )) {
                            await _deleteGiftMail(g);
                            return false;
                          }
                          await _deleteGiftMail(g);
                          return false;
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          color: const Color(0xFFC62828),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: _selecting
                              ? () => _toggleGiftSelected(g.id)
                              : null,
                          leading: _selecting
                              ? Checkbox(
                                  key: ValueKey('select-gift-${g.id}'),
                                  value: _selGiftIds.contains(g.id),
                                  onChanged: (_) => _toggleGiftSelected(g.id),
                                )
                              : Icon(
                                  g.claimed || claimed.contains(g.id)
                                      ? Icons.card_giftcard
                                      : Icons.redeem,
                                  color: g.claimed || claimed.contains(g.id)
                                      ? const Color(0xFF748278)
                                      : const Color(0xFFA855F7),
                                ),
                          title: Text(
                            g.subject,
                            style: const TextStyle(
                              color: Color(0xFF243B30),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${g.fromName} · 만능 별 ${g.redStars}개'
                            '${g.createdAt != null ? ' · ${_formatTime(g.createdAt!)}' : ''}',
                            style: const TextStyle(
                              color: Color(0xFF627168),
                              fontSize: 12,
                            ),
                          ),
                          trailing: _selecting
                              ? null
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (g.claimed || claimed.contains(g.id))
                                      const Text(
                                        '받음',
                                        style: TextStyle(
                                          color: Color(0xFF748278),
                                        ),
                                      )
                                    else
                                      TextButton(
                                        onPressed: _busy
                                            ? null
                                            : () => _claimGift(g),
                                        child: const Text('받기'),
                                      ),
                                    IconButton(
                                      tooltip: '삭제',
                                      onPressed: _busy
                                          ? null
                                          : () => _deleteGiftMail(g),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: '받은 진도 메일',
          child: _inbox.isEmpty
              ? const Text(
                  '아직 받은 진도 상황이 없습니다.\n친구가 「진도 상황 전송」으로 보내면 여기에 쌓입니다.',
                  style: TextStyle(color: Color(0xFF627168)),
                )
              : Column(
                  children: [
                    for (final m in _inbox)
                      Dismissible(
                        key: ValueKey('mail-${m.id}'),
                        direction: _selecting
                            ? DismissDirection.none
                            : DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          if (_busy) return false;
                          await _deleteProgressMail(m);
                          return false;
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          color: const Color(0xFFC62828),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: _selecting
                              ? Checkbox(
                                  key: ValueKey('select-mail-${m.id}'),
                                  value: _selMailIds.contains(m.id),
                                  onChanged: (_) => _toggleMailSelected(m.id),
                                )
                              : Icon(
                                  m.read
                                      ? Icons.mark_email_read_outlined
                                      : Icons.mark_email_unread,
                                  color: m.read
                                      ? const Color(0xFF748278)
                                      : const Color(0xFF92712E),
                                ),
                          title: Text(
                            m.subject,
                            style: TextStyle(
                              color: const Color(0xFF243B30),
                              fontWeight: m.read
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${m.fromName}'
                            '${m.createdAt != null ? ' · ${_formatTime(m.createdAt!)}' : ''}',
                            style: const TextStyle(
                              color: Color(0xFF627168),
                              fontSize: 12,
                            ),
                          ),
                          trailing: _selecting
                              ? null
                              : IconButton(
                                  tooltip: '삭제',
                                  onPressed: _busy
                                      ? null
                                      : () => _deleteProgressMail(m),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                          onTap: _selecting
                              ? () => _toggleMailSelected(m.id)
                              : () => _openMail(m),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildFriendsTab(EdgeInsets pad, String myUid) {
    return ListView(
      padding: pad,
      children: [
        _SectionCard(
          title: '관계 명부 · 생활기록부',
          child: _friends.isEmpty
              ? const Text(
                  '연결된 사람이 없습니다. 연결 탭에서 신청을 보내세요.',
                  style: TextStyle(color: Color(0xFF475B50)),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final friend in _friends) ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.badge_outlined,
                          color: Color(0xFF92712E),
                        ),
                        title: Text(
                          friend.displayName,
                          style: const TextStyle(
                            color: Color(0xFF243B30),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          friend.relationLabelFor(myUid),
                          style: const TextStyle(color: Color(0xFF214D46)),
                        ),
                        onTap: () => _openStudentProgress(friend),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          FilledButton.tonal(
                            onPressed: () => _openStudentProgress(friend),
                            child: const Text('생활기록부'),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _changeRelation(friend),
                            child: const Text('관계 변경'),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _leaveFriendship(friend),
                            child: const Text('관계 끊기'),
                          ),
                          TextButton(
                            onPressed: _busy ? null : () => _sendMailTo(friend),
                            child: const Text('진도 전송'),
                          ),
                        ],
                      ),
                      const Divider(color: Color(0xFFD6D0C2), height: 26),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  /// 학생을 걸러 학년에 맞는 숙제를 한꺼번에 보내는 화면.
  Future<void> _openBulkHomework() async {
    if (!mounted || _students.isEmpty) return;
    final teacherUid = ref.read(cloudSyncServiceProvider).currentUid ?? '';
    final sent = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => TeacherBulkHomeworkScreen(
          students: _students.map(_studentForDisplay).toList(),
          teacherUid: teacherUid,
        ),
      ),
    );
    if (!mounted || sent == null) return;
    setState(() => _message = '숙제 $sent건을 보냈습니다.');
    await _reload();
  }

  Widget _buildStudentsTab(EdgeInsets pad) {
    final isDeveloper = AdminConfig.isAdminEmail(
      ref.watch(googleAccountProvider)?.email,
    );
    return ListView(
      padding: pad,
      children: [
        Builder(
          builder: (context) {
            final email = ref.watch(googleAccountProvider)?.email;
            final prefs = ref.watch(sharedPreferencesProvider);
            final paid = TeacherEntitlement.homeworkSendSkipsStars(
              email,
              prefs,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                paid
                    ? '선생님 구독 중이라 숙제를 보내도 노란별이 빠지지 않습니다. '
                          '연결할 수 있는 학생 수에는 제한이 없습니다.'
                    : '숙제는 학생 1명당 노란별 1개입니다. '
                          '구독하지 않으면 학생 3명까지 연결하고 숙제를 보낼 수 있습니다.',
                style: const TextStyle(
                  color: Color(0xFF475B50),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            );
          },
        ),
        if (_students.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('open-student-wrong-check'),
                onPressed: _openStudentWrongCheck,
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('학생 오답 체크하기'),
              ),
            ),
          ),
        if (_students.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const Key('open-bulk-homework'),
                onPressed: _openBulkHomework,
                icon: const Icon(Icons.groups_2_outlined),
                label: const Text('숙제 일괄 전송'),
              ),
            ),
          ),
        _SectionCard(
          title: '학생 생활기록부',
          child: _students.isEmpty
              ? const Text(
                  '등록된 학생이 없습니다.\n'
                  '연결 추가에서 「내가 선생님」을 고르거나,\n'
                  '학생이 「내가 학생」으로 요청하고 수락하면 여기에 표시됩니다.',
                  style: TextStyle(color: Color(0xFF627168), height: 1.4),
                )
              : Column(
                  children: [
                    for (final s in _students)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.person_outline,
                          color: Color(0xFF286376),
                        ),
                        title: Row(
                          children: [
                            Flexible(
                              child: InkWell(
                                onTap: () => _editStudentName(s),
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    _studentName(s),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF243B30),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: '학생 이름 수정',
                              onPressed: () => _editStudentName(s),
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 17,
                                color: Color(0xFF748278),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          '수학 ${s.progress.math.levelsCompleted} · '
                          '단어 ${s.progress.word.levelsCompleted} · '
                          '문법 ${s.progress.grammar.levelsCompleted} · '
                          '과학 ${s.progress.science.levelsCompleted} · '
                          '국어 ${s.progress.korean.levelsCompleted} · '
                          '역사 ${s.progress.history.levelsCompleted} · '
                          '사회 ${s.progress.social.levelsCompleted} · '
                          'XP ${s.progress.totalXp}',
                          style: const TextStyle(
                            color: Color(0xFF627168),
                            fontSize: 12,
                          ),
                        ),
                        trailing: Wrap(
                          spacing: 0,
                          children: [
                            TextButton(
                              onPressed: () => _openAssignHomeworkSheet(s),
                              child: const Text('숙제 내기'),
                            ),
                            TextButton.icon(
                              key: ValueKey('student-analysis-${s.uid}'),
                              onPressed: () => _openStudentAnalysis(s),
                              icon: const Icon(
                                Icons.insights_rounded,
                                size: 17,
                                color: Color(0xFF1D3557),
                              ),
                              label: const Text(
                                '진도·상태분석',
                                style: TextStyle(color: Color(0xFF1D3557)),
                              ),
                            ),
                            if (isDeveloper)
                              TextButton.icon(
                                onPressed: _busy
                                    ? null
                                    : () => _sendStarsToStudent(s),
                                icon: const Icon(Icons.star_rounded, size: 17),
                                label: const Text('별 보내기'),
                              ),
                            IconButton(
                              tooltip: '생활기록부 보기',
                              onPressed: () => _openStudentProgress(s),
                              icon: const Icon(
                                Icons.chevron_right,
                                color: Color(0xFF748278),
                              ),
                            ),
                          ],
                        ),
                        onTap: () => _openStudentProgress(s),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildAchievementsTab(EdgeInsets pad) {
    final sync = ref.read(cloudSyncServiceProvider);
    final progress = sync.buildLocalProgress();
    final prefs = ref.read(sharedPreferencesProvider);
    final mathScores = TrainingScoreRepository(prefs).getAllBestRecords();
    final wordScores = WordScoreRepository(prefs).getAllBestRecords();
    final mathWrong = ref.read(mathWrongRepositoryProvider).loadAll().length;
    final englishWrong =
        ref.read(englishWrongRepositoryProvider).loadAll().length +
        ref.read(englishExamWrongRepositoryProvider).loadAll().length;
    final koreanWrong = ref
        .read(koreanExamWrongRepositoryProvider)
        .loadAll()
        .length;
    final sCount =
        mathScores.values.where((r) => r.grade == MathGrade.s).length +
        wordScores.values.where((r) => r.grade == MathGrade.s).length;
    final subjects = <_AchievementSubject>[
      _AchievementSubject(
        '수학',
        progress.math,
        allSkillLevels.length,
        mathScores.values.where((r) => r.grade == MathGrade.s).length,
        mathWrong,
        const Color(0xFF286376),
      ),
      _AchievementSubject(
        '영단어',
        progress.word,
        _wordThemeCount,
        wordScores.values.where((r) => r.grade == MathGrade.s).length,
        0,
        const Color(0xFF307646),
      ),
      _AchievementSubject(
        '영문법',
        progress.grammar,
        grammarBasicUnit1Levels.length,
        0,
        0,
        const Color(0xFF9A6330),
      ),
      _AchievementSubject(
        '영어 문제',
        const SubjectProgress(),
        null,
        0,
        englishWrong,
        const Color(0xFF456A91),
      ),
      _AchievementSubject(
        '과학',
        progress.science,
        PhysicsForest.allLevels.length,
        0,
        0,
        const Color(0xFF78538D),
      ),
      _AchievementSubject(
        '국어 문법',
        progress.korean,
        KoreanGrammarForest.allLevels.length,
        0,
        koreanWrong,
        const Color(0xFF26746E),
      ),
      _AchievementSubject(
        '역사',
        progress.history,
        HistoryForest.allLevels.where((e) => e.playable).length,
        0,
        0,
        const Color(0xFF92712E),
      ),
      _AchievementSubject(
        '사회',
        progress.social,
        socialIntegrated1Units.length + socialIntegrated2Units.length,
        0,
        0,
        const Color(0xFF5E7B3A),
      ),
    ];
    final completed = subjects.fold<int>(
      0,
      (sum, s) => sum + s.progress.levelsCompleted,
    );
    final total = subjects.fold<int>(0, (sum, s) => sum + (s.total ?? 0));
    final completion = total == 0
        ? 0.0
        : (completed / total).clamp(0.0, 1.0).toDouble();
    final aiWrong = ref.read(aiWrongNoteRepositoryProvider).loadAll().length;

    return ListView(
      padding: pad,
      children: [
        _SectionCard(
          title: '나의 업적',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '전체 진도 ${(completion * 100).round()}%',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF214D46),
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: completion,
                  minHeight: 10,
                  color: const Color(0xFF2D8A78),
                  backgroundColor: const Color(0xFFD8E5C7),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '완료 단원 $completed / $total · S등급 $sCount개 · XP ${progress.totalXp} · 연속 학습 ${progress.streak}일',
              ),
              const SizedBox(height: 4),
              const Text(
                'S등급은 등급이 저장되는 수학·영단어 기록을 기준으로 집계합니다.',
                style: TextStyle(fontSize: 12, color: Color(0xFF627168)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: '과목별 완성도와 오답노트',
          child: Column(
            children: [
              for (final subject in subjects) ...[
                _AchievementSubjectTile(subject: subject),
                const SizedBox(height: 8),
              ],
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF286376),
                ),
                title: const Text('AI 오답노트'),
                subtitle: Text('$aiWrong개 저장됨 · 수학·영어·비문학 분석 노트를 한곳에서 확인'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.aiWrongNote),
              ),
              const SizedBox(height: 4),
              const Text(
                '별관(한글놀이·단어놀이의 별도 학습 기록)은 이 화면의 전체 진도에서 제외했습니다.',
                style: TextStyle(fontSize: 12, color: Color(0xFF627168)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AchievementSubject {
  const _AchievementSubject(
    this.title,
    this.progress,
    this.total,
    this.sCount,
    this.wrongCount,
    this.accent,
  );
  final String title;
  final SubjectProgress progress;
  final int? total;
  final int sCount;
  final int wrongCount;
  final Color accent;
}

class _AchievementSubjectTile extends StatelessWidget {
  const _AchievementSubjectTile({required this.subject});
  final _AchievementSubject subject;

  @override
  Widget build(BuildContext context) {
    final total = subject.total;
    final double? ratio = total == null || total == 0
        ? null
        : (subject.progress.levelsCompleted / total).clamp(0.0, 1.0).toDouble();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: subject.accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: subject.accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  subject.title,
                  style: TextStyle(
                    color: subject.accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                total == null
                    ? '완료 ${subject.progress.levelsCompleted}개'
                    : '${((ratio ?? 0) * 100).round()}%',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475B50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: ratio ?? 0,
            minHeight: 7,
            color: subject.accent,
            backgroundColor: subject.accent.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 7),
          Text(
            '완료 ${subject.progress.levelsCompleted}개${total == null ? '' : ' / $total'} · 평균 ${subject.progress.bestAvgScore}점 · S등급 ${subject.sCount}개 · 오답노트 ${subject.wrongCount}개',
            style: const TextStyle(fontSize: 12, color: Color(0xFF627168)),
          ),
        ],
      ),
    );
  }
}

class _ProgressDetailBody extends StatelessWidget {
  const _ProgressDetailBody({required this.progress});
  final ProgressSummary progress;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final updated = p.updatedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'XP ${p.totalXp} · 연속 ${p.streak}일 · 별 R${p.redStars} B${p.blueStars} Y${p.yellowStars}'
          '${updated != null ? '\n동기화: ${updated.month}/${updated.day} ${updated.hour.toString().padLeft(2, '0')}:${updated.minute.toString().padLeft(2, '0')}' : ''}',
          style: const TextStyle(color: Color(0xFF475B50), height: 1.35),
        ),
        const SizedBox(height: 14),
        _SubjectBlock(
          title: '수학',
          subject: p.math,
          accent: const Color(0xFF286376),
        ),
        const SizedBox(height: 10),
        _SubjectBlock(
          title: '영단어',
          subject: p.word,
          accent: const Color(0xFF307646),
        ),
        const SizedBox(height: 10),
        _SubjectBlock(
          title: '영문법',
          subject: p.grammar,
          accent: const Color(0xFF9A6330),
        ),
        const SizedBox(height: 10),
        _SubjectBlock(
          title: '과학',
          subject: p.science,
          accent: const Color(0xFF78538D),
        ),
        const SizedBox(height: 10),
        _SubjectBlock(
          title: '국어 문법',
          subject: p.korean,
          accent: const Color(0xFF26746E),
        ),
        const SizedBox(height: 10),
        _SubjectBlock(
          title: '역사',
          subject: p.history,
          accent: const Color(0xFF92712E),
        ),
        const SizedBox(height: 10),
        _SubjectBlock(
          title: '사회',
          subject: p.social,
          accent: const Color(0xFF5E7B3A),
        ),
      ],
    );
  }
}

class _SubjectBlock extends StatelessWidget {
  const _SubjectBlock({
    required this.title,
    required this.subject,
    required this.accent,
  });

  final String title;
  final SubjectProgress subject;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (const Color(0xFF243B30)).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '완료 ${subject.levelsCompleted} · 평균점수 ${subject.bestAvgScore}',
            style: const TextStyle(color: Color(0xFF475B50), fontSize: 13),
          ),
          if (subject.recentLevels.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...subject.recentLevels
                .take(6)
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      '· ${e.levelId}'
                      '${e.score != null ? '  ${e.score}점' : ''}'
                      '${e.grade != null ? '  (${e.grade})' : ''}',
                      style: const TextStyle(
                        color: Color(0xFF627168),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (const Color(0xFF92712E)).withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFF475B50), height: 1.35),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD6D0C2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF214D46),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
