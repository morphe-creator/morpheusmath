import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';

import '../domain/sail_engine.dart';

typedef SailPracticeRun = ({int seasonNo, int startedAtMs, int profit});
typedef SailRankingCall =
    Future<Map<Object?, Object?>> Function(String, Map<String, Object>);

class SailPracticeRankingDialog extends StatefulWidget {
  const SailPracticeRankingDialog({
    super.key,
    this.run,
    this.call = _callServer,
  });
  final SailPracticeRun? run;
  final SailRankingCall call;

  static Future<void> open(BuildContext context, {SailPracticeRun? run}) =>
      showDialog<void>(
        context: context,
        builder: (_) => SailPracticeRankingDialog(run: run),
      );

  static Future<Map<Object?, Object?>> _callServer(
    String name,
    Map<String, Object> args,
  ) async {
    final user = FirebaseBootstrap.isReady
        ? FirebaseAuth.instance.currentUser
        : null;
    if (user == null || user.isAnonymous) throw const _SailSignInRequired();
    final result = await FirebaseFunctions.instanceFor(
      region: PurchaseRecorder.region,
    ).httpsCallable(name).call(args);
    if (FirebaseAuth.instance.currentUser?.uid != user.uid)
      throw const _SailSignInRequired();
    if (result.data is! Map)
      throw const FormatException('Invalid ranking reply');
    return Map<Object?, Object?>.from(result.data as Map);
  }

  @override
  State<SailPracticeRankingDialog> createState() =>
      _SailPracticeRankingDialogState();
}

class _SailSignInRequired implements Exception {
  const _SailSignInRequired();
}

class _SailPracticeRankingDialogState extends State<SailPracticeRankingDialog> {
  Map<Object?, Object?>? _reply;
  bool _busy = true;
  bool _posted = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  String _errorText(Object error) {
    if (error is _SailSignInRequired) return '로그인한 계정에서 연습 순위를 볼 수 있어요.';
    final code = error is FirebaseFunctionsException ? error.code : '';
    return switch (code) {
      'unauthenticated' => '로그인 후 다시 시도해 주세요.',
      'resource-exhausted' => '오늘 공유할 수 있는 횟수를 다 썼어요. 내일 다시 시도해 주세요.',
      'already-exists' => '이미 등록된 시즌이라 기록을 바꿀 수 없어요.',
      'failed-precondition' => '현실 시간 기준으로 시즌이 끝난 뒤 다시 시도해 주세요.',
      'not-found' || 'unimplemented' => '아직 연습 순위 서버가 연결되지 않았어요.',
      _ => '서버에 연결할 수 없어요. 나중에 다시 시도해 주세요.',
    };
  }

  Future<void> _refresh({SailPracticeRun? publish}) async {
    try {
      if (publish != null) {
        final result = await widget.call('submitSailPracticeScore', {
          'seasonNo': publish.seasonNo,
          'startedAtMs': publish.startedAtMs,
          'profit': publish.profit,
        });
        if (!mounted) return;
        setState(() {
          _posted = true;
          _message = switch (result['status']) {
            'already' => '이 시즌은 이미 등록됐어요.',
            'bestUpdated' => '계정의 서버 최고 기록이 갱신됐어요.',
            'recorded' => '시즌은 등록됐지만 기존 최고 기록은 유지돼요.',
            _ => throw const FormatException('Invalid ranking submission'),
          };
        });
      }
      final response = await widget.call('listSailPracticeScores', const {});
      if (response['entries'] is! List)
        throw const FormatException('Invalid ranking list');
      if (mounted) setState(() => _reply = response);
    } catch (error) {
      if (mounted) setState(() => _message = _errorText(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _retry({SailPracticeRun? run}) {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    _refresh(publish: run);
  }

  String _score(int profit) =>
      '${sailSigned(profit)}두캇 · ${sailGradeOf(profit)}등급';

  @override
  Widget build(BuildContext context) {
    final run = widget.run;
    final replay = _reply;
    final best = replay?['myBestProfit'];
    final rows = replay?['entries'] as List? ?? const [];
    return AlertDialog(
      title: const Text('대항해 모페 · 서버 연습 순위'),
      scrollable: true,
      content: SizedBox(
        width: 470,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('기기에서 계산한 기록을 공유합니다. 서버에서 검증한 공식 순위가 아니며 보상은 없어요.'),
            const SizedBox(height: 8),
            const Text('계정마다 끝난 시즌의 최고 순이익 한 건만 표시해요. 이름 대신 익명 선단 코드가 보여요.'),
            if (run != null)
              Text('공유할 시즌 ${run.seasonNo}: ${_score(run.profit)}'),
            if (_busy) const LinearProgressIndicator(),
            if (_message != null) Text(_message!),
            if (best is num) Text('내 서버 최고: ${_score(best.toInt())}'),
            if (replay != null && rows.isEmpty)
              const Text('아직 공유된 연습 기록이 없어요.'),
            for (final row in rows)
              if (row is Map &&
                  row['profit'] is num &&
                  row['rank'] is num &&
                  row['alias'] is String)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Text('${row['rank']}위'),
                  title: Text(
                    '선단 ${row['alias']}${row['isMe'] == true ? ' (나)' : ''}',
                  ),
                  subtitle: Text(_score((row['profit'] as num).toInt())),
                ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('닫기'),
        ),
        if (!_busy) TextButton(onPressed: _retry, child: const Text('새로 고침')),
        if (run != null && replay != null && !_posted)
          FilledButton(
            key: const ValueKey('sail-practice-publish'),
            onPressed: _busy ? null : () => _retry(run: run),
            child: const Text('내 시즌 기록 공유'),
          ),
      ],
    );
  }
}
