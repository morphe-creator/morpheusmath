import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';

/// 관리자 Google 계정(AdminConfig.googleEmails) 로그인 전용. 아이디코드로 유저 찾아 선물 발송.
class AdminGiftScreen extends ConsumerStatefulWidget {
  const AdminGiftScreen({super.key});

  @override
  ConsumerState<AdminGiftScreen> createState() => _AdminGiftScreenState();
}

class _AdminGiftScreenState extends ConsumerState<AdminGiftScreen> {
  final _codeCtrl = TextEditingController();
  final _amountCtrl = TextEditingController(text: '10');
  final _noteCtrl = TextEditingController();
  var _busy = false;
  String? _message;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final amount = int.tryParse(_amountCtrl.text.trim()) ?? 0;
    setState(() {
      _busy = true;
      _message = null;
    });
    final err = await ref
        .read(friendRepositoryProvider)
        .sendOmniGift(
          inviteCode: _codeCtrl.text,
          redStars: amount,
          message: _noteCtrl.text,
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = err ?? '우편함에 넣었습니다. 상대가 「받기」를 누르면 만능 별이 들어갑니다.';
    });
    if (err == null) {
      _codeCtrl.clear();
      _noteCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(googleAccountProvider);
    final allowed = AdminConfig.isAdminEmail(account?.email);

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('관리자 · 선물'),
          actions: [
            IconButton(
              tooltip: '별 이상 기록',
              icon: const Icon(Icons.warning_amber_rounded),
              onPressed: () => context.push(AppRoutes.adminStarAnomalies),
            ),
          ],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                Navigator.of(context).maybePop();
              }
            },
          ),
        ),
        body: SafeArea(
          child: !allowed
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      '이 창은 개발자 Google 계정으로만 열 수 있습니다.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Text(
                      '로그인: ${account?.email ?? ''}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '상대 아이디코드로 만능 별을 보냅니다. 친구 추가가 없어도 됩니다.',
                      style: TextStyle(color: Colors.white70, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _codeCtrl,
                      textCapitalization: TextCapitalization.characters,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: '아이디코드',
                        labelStyle: TextStyle(color: Colors.white54),
                        hintText: '예: AB12CD',
                        hintStyle: TextStyle(color: Colors.white30),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: '만능 별 개수',
                        labelStyle: TextStyle(color: Colors.white54),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: '쪽지 (선택)',
                        labelStyle: TextStyle(color: Colors.white54),
                      ),
                    ),
                    const SizedBox(height: 20),
                    StarBurstButton(
                      onPressed: _busy ? null : _send,
                      child: Text(_busy ? '보내는 중…' : '우편함에 넣기'),
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _message!,
                        style: AppTypography.statValue(context).copyWith(
                          fontSize: 14,
                          color: Colors.amberAccent,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
