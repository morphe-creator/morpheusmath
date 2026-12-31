import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/constants/google_oauth_config.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/google_sign_in_diagnosis.dart';
import 'package:morpheusmath/core/services/installed_app_version.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

/// 인트로·온보딩에서 Play 비공개 테스트 구글 로그인 실패를 단계별로 보여 준다.
class GoogleSignInProbeSheet extends ConsumerStatefulWidget {
  const GoogleSignInProbeSheet({super.key, this.initialResult});

  final GoogleSignInResult? initialResult;

  static Future<void> show(BuildContext context, {GoogleSignInResult? result}) async {
    if (!kDebugMode) {
      final prefs = await SharedPreferences.getInstance();
      if (!AdminConfig.isAdminFromPrefs(prefs)) return;
    }
    if (!context.mounted) return;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => GoogleSignInProbeSheet(initialResult: result),
    );
  }

  @override
  ConsumerState<GoogleSignInProbeSheet> createState() =>
      _GoogleSignInProbeSheetState();
}

class _GoogleSignInProbeSheetState
    extends ConsumerState<GoogleSignInProbeSheet> {
  GoogleSignInResult? _result;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
  }

  Future<void> _probe() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await ref.read(googleAuthServiceProvider).signIn();
    if (result.success) {
      try {
        await ref.read(cloudSyncServiceProvider).onSignedIn(claimDevice: true);
        if (mounted) {
          await resolveProgressOwnerConflictIfNeeded(context, ref);
        }
      } catch (_) {}
      ref.invalidate(googleAccountProvider);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
    });
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('진단 내용을 복사했습니다.')));
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(googleAccountProvider);
    final result = _result;
    final diagnosis = result?.resolvedDiagnosis;
    final versionLabel =
        ref.watch(installedVersionLabelProvider).value ??
        AppLaunchConfig.versionLabel;
    final report =
        diagnosis?.buildReport(
          stage: result?.failureStage ?? '점검',
          errorCode: result?.errorCode,
          versionLabel: versionLabel,
        ) ??
        _idleReport(account, versionLabel);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const Text(
                '구글 연동 점검',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'SHA-1이 맞아도 ApiException 10이 나면, 동의 화면 테스트 사용자나 API 키 제한인 경우가 많습니다. 여기서 로그인을 시험하고 원인을 복사하세요.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _chip('버전 $versionLabel'),
                  _chip(kReleaseMode ? 'RELEASE 스토어' : 'DEBUG USB'),
                  _chip(
                    FirebaseBootstrap.isReady ? 'Firebase 준비' : 'Firebase 미준비',
                  ),
                  if (account != null) _chip(account.email),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _busy ? null : _probe,
                icon: Icon(_busy ? Icons.hourglass_top : Icons.login),
                label: Text(_busy ? '로그인 시험 중…' : '지금 로그인 시험'),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  child: GoogleSignInDiagnosticBody(
                    result: result,
                    diagnosis: diagnosis,
                    idleText: report,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _copy(report),
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('진단 전체 복사'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _idleReport(GoogleAccountSnapshot? account, String versionLabel) {
    return GoogleSignInDiagnosis.fromCodes(
      success: account != null,
    ).buildReport(
      stage: account == null ? '아직 시험 전' : '이미 로그인됨',
      errorCode: account == null ? null : 'OK',
      versionLabel: versionLabel,
    );
  }

  Widget _chip(String text) => Chip(
    label: Text(text, style: const TextStyle(fontSize: 11)),
    visualDensity: VisualDensity.compact,
    backgroundColor: const Color(0xFF2A2433),
    labelStyle: const TextStyle(color: Colors.white),
    side: const BorderSide(color: Colors.white24),
  );
}

class GoogleSignInDiagnosticBody extends StatelessWidget {
  const GoogleSignInDiagnosticBody({
    super.key,
    this.result,
    this.diagnosis,
    this.idleText,
  });

  final GoogleSignInResult? result;
  final GoogleSignInDiagnosis? diagnosis;
  final String? idleText;

  @override
  Widget build(BuildContext context) {
    if (result == null) {
      return _box(
        children: [
          _line('패키지', AppLaunchConfig.packageId),
          _line('프로젝트', GoogleOAuthConfig.projectId),
          _line('웹 클라이언트', GoogleOAuthConfig.serverClientId),
          _line('Play 앱서명 SHA-1(참고)', GoogleOAuthConfig.playAppSigningSha1),
          const SizedBox(height: 8),
          Text(
            idleText ?? '「지금 로그인 시험」을 누르면 실제 오류 코드와 원인을 채웁니다.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      );
    }
    if (result!.success) {
      return _box(
        children: [
          const Text(
            '로그인 성공',
            style: TextStyle(
              color: Color(0xFFA5D6A7),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            result!.account?.email ?? '',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      );
    }
    final d = diagnosis ?? result!.resolvedDiagnosis;
    return _box(
      children: [
        _line('실패 단계', result!.failureStage ?? '확인 불가'),
        _line('오류 코드', result!.errorCode ?? '확인 불가'),
        if (d.apiCode != null) _line('ApiException', d.apiCode!),
        const SizedBox(height: 8),
        Text(
          d.verdict,
          style: const TextStyle(
            color: Color(0xFFFFCDD2),
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        for (final c in d.nextChecks)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '· $c',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        const SizedBox(height: 6),
        Text(
          '원문: ${d.raw}',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _box({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A1E2A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF8A80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _line(String k, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Text(
      '$k: $v',
      style: const TextStyle(color: Colors.white, fontSize: 12),
    ),
  );
}
