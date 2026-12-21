import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'lobby_button_style.dart';

class LobbyReferralDialog extends ConsumerStatefulWidget {
  const LobbyReferralDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const LobbyReferralDialog(),
  );

  @override
  ConsumerState<LobbyReferralDialog> createState() =>
      _LobbyReferralDialogState();
}

class _LobbyReferralDialogState extends ConsumerState<LobbyReferralDialog> {
  final _input = TextEditingController();
  final _codePattern = RegExp(r'^[A-HJ-NP-Z2-9]{6}$');
  String? _uid;
  String? _myCode;
  String? _message;
  bool _busy = false;
  bool _used = false;
  bool _noticeIsError = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadCode();
    });
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  String? get _currentUid =>
      FirebaseBootstrap.isReady ? FirebaseAuth.instance.currentUser?.uid : null;

  Future<Map<Object?, Object?>> _call(
    String name,
    Map<String, Object> data,
  ) async {
    final uid = _uid;
    if (uid == null || _currentUid != uid) {
      throw StateError('Session changed');
    }
    final result = await FirebaseFunctions.instanceFor(
      region: PurchaseRecorder.region,
    ).httpsCallable(name).call(data);
    if (_currentUid != uid || result.data is! Map) {
      throw StateError('Session changed or invalid result');
    }
    return Map<Object?, Object?>.from(result.data as Map);
  }

  String _messageFor(Object error) {
    final code = error is FirebaseFunctionsException ? error.code : '';
    return switch (code) {
      'unauthenticated' => '로그인한 뒤 다시 열어 주세요.',
      'permission-denied' => '계정 이메일을 확인한 뒤 다시 시도해 주세요.',
      'invalid-argument' => '추천인 코드 형식을 확인해 주세요.',
      'not-found' => '등록되지 않은 코드예요.',
      'failed-precondition' => switch (error is FirebaseFunctionsException
          ? error.details
          : null) {
        'self' => '내 아이디 코드는 등록할 수 없어요.',
        'wallet' => '별 잔액을 먼저 동기화한 뒤 다시 시도해 주세요.',
        'wallet-full' => '하늘별 잔액이 가득 차서 보상을 받을 수 없어요.',
        _ => '내 아이디 코드를 확인할 수 없어요. 다시 로그인한 뒤 시도해 주세요.',
      },
      'already-exists' => '이 계정은 이미 추천인 코드를 등록했어요.',
      _ => '아직 추천인 코드 서버에 연결할 수 없어요. 나중에 다시 시도해 주세요.',
    };
  }

  Future<void> _loadCode() async {
    if (_busy) return;
    _uid = _currentUid;
    if (_uid == null) {
      setState(() => _message = '로그인한 뒤 추천인 코드를 확인할 수 있어요.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
      _myCode = null;
      _used = false;
    });
    try {
      final response = await _call('getMyReferralCode', const {});
      final code = response['code'];
      if (code is! String || !_codePattern.hasMatch(code)) {
        throw const FormatException('Invalid server code');
      }
      if (mounted)
        setState(() {
          _myCode = code;
          _used = response['used'] == true;
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _noticeIsError = true;
          _message = _messageFor(error);
        });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reserve() async {
    if (_busy || _used || _myCode == null) return;
    final code = _input.text.trim().toUpperCase().replaceAll(
      RegExp(r'\s+'),
      '',
    );
    if (!_codePattern.hasMatch(code)) {
      setState(() {
        _noticeIsError = true;
        _message = '친구의 6자리 아이디 코드를 확인해 주세요.';
      });
      return;
    }
    if (code == _myCode) {
      setState(() {
        _noticeIsError = true;
        _message = '내 6자리 아이디 코드는 등록할 수 없어요.';
      });
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: _dialogTheme(context),
        child: AlertDialog(
          backgroundColor: _paper,
          surfaceTintColor: Colors.transparent,
          scrollable: true,
          title: _heading('이 코드로 등록할까요?'),
          content: const Text('계정마다 한 번만 등록할 수 있어요. 등록하면 이 코드의 주인에게 보상이 가요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('등록'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || _busy || _used || confirmed != true) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final result = await _call('redeemReferralCode', {'code': code});
      if (result['status'] != 'registered' &&
          result['status'] != 'alreadyRegistered') {
        throw const FormatException('Invalid registration response');
      }
      if (mounted)
        setState(() {
          _used = true;
          _noticeIsError = false;
          _message = '등록했어요. 친구가 추천인 팝업에서 보상을 받을 수 있어요.';
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _noticeIsError = true;
          _message = _messageFor(error);
          if (error is FirebaseFunctionsException &&
              error.code == 'already-exists') {
            _used = true;
          }
        });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _claim() async {
    if (_busy || _myCode == null || _currentUid != _uid) return;
    final sync = ref.read(cloudSyncServiceProvider);
    final orbs = ref.read(horongOrbControllerProvider.notifier);
    final shards = ref.read(starlightShardControllerProvider.notifier);
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      const deviceKey = 'referral_claim_installation_v1';
      var device = prefs.getString(deviceKey);
      if (device == null) {
        final random = Random.secure();
        device = List.generate(
          32,
          (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join();
        if (!await prefs.setString(deviceKey, device)) {
          throw StateError('Could not save reward device.');
        }
      }
      if (_currentUid != _uid) throw StateError('Session changed.');
      await sync.pullAndMergeStars();
      final result = await _call('claimReferralReward', {'device': device});
      if (result['status'] == 'empty') {
        if (mounted)
          setState(() {
            _noticeIsError = false;
            _message = '이 기기에서 받을 새 추천 보상이 없어요.';
          });
        return;
      }
      final receipt = result['receipt'];
      if (result['status'] != 'ready' ||
          receipt is! String ||
          !RegExp(r'^[0-9a-f]{64}$').hasMatch(receipt) ||
          result['blueStars'] != 100 ||
          result['horongOrbs'] != 10 ||
          result['starlightShards'] != 3) {
        throw const FormatException('Invalid reward receipt.');
      }
      if (_currentUid != _uid) throw StateError('Session changed.');
      await orbs.creditReferral(10, receipt);
      if (_currentUid != _uid) throw StateError('Session changed.');
      await shards.creditReferral(3, receipt);
      final ack = await _call('acknowledgeReferralReward', {
        'device': device,
        'receipt': receipt,
      });
      if (ack['status'] != 'complete')
        throw const FormatException('Reward not acknowledged.');
      await sync.pullAndMergeStars();
      if (mounted && _currentUid == _uid)
        setState(() {
          _noticeIsError = false;
          _message = '하늘별 100개 · 호롱의 구슬 10개 · 별빛파편 3개를 받았어요.';
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _noticeIsError = true;
          _message = _messageFor(error);
        });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static const _paper = Color(0xFFFFFAEF);
  static const _ink = Color(0xFF302215);
  static const _muted = Color(0xFF614B36);
  static const _primary = Color(0xFF503522);
  static const _tint = LobbyChromeStyle.label;
  static const _edge = Color(0xFF8C6846);
  static const _disabledSurface = Color(0xFFEADDC8);
  static const _disabledInk = Color(0xFF645441);

  static Widget _heading(String title) => Row(
    children: [
      const DecoratedBox(
        decoration: BoxDecoration(
          color: _primary,
          borderRadius: LobbyChromeStyle.radius,
        ),
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Icon(
            Icons.card_giftcard_rounded,
            size: 20,
            color: LobbyChromeStyle.icon,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          title,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
        ),
      ),
    ],
  );
  static const _error = Color(0xFF8E251C);

  static ThemeData _dialogTheme(BuildContext context) {
    final base = Theme.of(context);
    return base.copyWith(
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: _primary,
        onPrimary: LobbyChromeStyle.label,
        surface: _paper,
        onSurface: _ink,
        onSurfaceVariant: _muted,
        outline: _edge,
        error: _error,
      ),
      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: LobbyChromeStyle.border, width: 1.4),
        ),
        titleTextStyle: TextStyle(
          color: _ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: TextStyle(color: _ink, fontSize: 14, height: 1.35),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: _paper,
        labelStyle: TextStyle(color: _muted),
        floatingLabelStyle: TextStyle(color: _primary),
        counterStyle: TextStyle(color: _muted),
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: _edge)),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: _primary, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: _edge),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: LobbyChromeStyle.label,
          disabledForegroundColor: _disabledInk,
          disabledBackgroundColor: _disabledSurface,
          shape: const RoundedRectangleBorder(
            borderRadius: LobbyChromeStyle.radius,
          ),
          minimumSize: const Size(64, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _primary,
          disabledForegroundColor: _disabledInk,
          minimumSize: const Size(64, 48),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = _myCode;
    return Theme(
      data: _dialogTheme(context),
      child: AlertDialog(
        backgroundColor: _paper,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        scrollable: true,
        title: _heading('추천인 코드'),
        content: SizedBox(
          width: 370,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _tint,
                  borderRadius: LobbyChromeStyle.radius,
                  border: Border.all(color: LobbyChromeStyle.border),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '친구 추천 보상',
                      style: TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '친구가 내 아이디 코드를 등록하면 여기서 보상을 받을 수 있어요.',
                      style: TextStyle(color: _ink),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '하늘별 100개 · 호롱의 구슬 10개 · 별빛파편 3개',
                      style: TextStyle(color: _muted),
                    ),
                  ],
                ),
              ),
              if (code != null) ...[
                const SizedBox(height: 16),
                const Text(
                  '내 6자리 아이디 코드',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
                ),
                Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        code,
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.3,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: '코드 복사',
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: code));
                        if (mounted)
                          setState(() {
                            _noticeIsError = false;
                            _message = '내 코드를 복사했어요.';
                          });
                      },
                      icon: const Icon(Icons.copy_outlined, color: _primary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_used)
                  const Text(
                    '이 계정은 이미 추천인 코드를 등록했어요.',
                    style: TextStyle(color: _ink),
                  )
                else ...[
                  TextField(
                    controller: _input,
                    enabled: !_busy,
                    maxLength: 6,
                    autocorrect: false,
                    textCapitalization: TextCapitalization.characters,
                    style: TextStyle(
                      color: _busy ? _disabledInk : _ink,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      labelText: '친구의 6자리 아이디 코드',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const Text(
                    '친구 연결에 쓰는 아이디 코드와 같아요. 계정마다 한 번만 등록할 수 있어요.',
                    style: TextStyle(color: _muted),
                  ),
                ],
              ],
              if (_busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(semanticsLabel: '추천인 정보 확인 중'),
              ],
              if (_message != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _message!,
                    style: TextStyle(color: _noticeIsError ? _error : _ink),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
          if (!_busy && code == null)
            TextButton(onPressed: _loadCode, child: const Text('다시 시도')),
          if (!_busy && code != null)
            TextButton(onPressed: _claim, child: const Text('추천 보상 받기')),
          if (!_busy && code != null && !_used)
            FilledButton(onPressed: _reserve, child: const Text('코드 등록')),
        ],
      ),
    );
  }
}
