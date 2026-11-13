import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

/// 관리자 전용: 별 사용 카테고리 요약(클라우드는 주간 업로드분).
Future<void> showAdminStarSpendSummary(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => const _AdminStarSpendSummaryDialog(),
  );
}

class _AdminStarSpendSummaryDialog extends ConsumerStatefulWidget {
  const _AdminStarSpendSummaryDialog();

  @override
  ConsumerState<_AdminStarSpendSummaryDialog> createState() =>
      _AdminStarSpendSummaryDialogState();
}

class _AdminStarSpendSummaryDialogState
    extends ConsumerState<_AdminStarSpendSummaryDialog> {
  var _loading = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshCloud());
  }

  Future<void> _refreshCloud() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _status = null;
    });
    final map = await ref
        .read(cloudSyncServiceProvider)
        .fetchMyStarSpendForAdmin();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _status = map == null
          ? '클라우드를 불러오지 못했습니다. (로그인·네트워크 확인)'
          : (map.isEmpty ? '클라우드에 아직 업로드된 소모 요약이 없습니다.' : null);
    });
  }

  String _fmtAt(DateTime? at) {
    if (at == null) return '없음';
    final l = at.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${l.year}-${two(l.month)}-${two(l.day)} ${two(l.hour)}:${two(l.minute)}';
  }

  List<MapEntry<String, int>> _sorted(Map<String, int> m) {
    final list = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(googleAccountProvider);
    final allowed = AdminConfig.isAdminEmail(account?.email);
    final repo = ref.watch(gamificationRepositoryProvider);
    final localTotals = _sorted(repo.spendTotalsByCategory());
    final pending = _sorted(repo.pendingSpendByCategory());
    final cloud = _sorted(repo.cachedCloudStarSpend());
    final lastUpload = repo.lastStarSpendUploadAt;
    final cacheAt = repo.starSpendCloudCacheAt;
    final recent = repo.readLedgerEntries().reversed.take(12).toList();

    return Dialog(
      backgroundColor: const Color(0xFF1E2A24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: !allowed
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '관리자 계정만 볼 수 있습니다.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '별 사용 요약',
                            style: AppTypography.chalkTitle(
                              context,
                            ).copyWith(fontSize: 16),
                          ),
                        ),
                        IconButton(
                          tooltip: '클라우드 새로고침',
                          onPressed: _loading ? null : _refreshCloud,
                          icon: _loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.refresh,
                                  color: Colors.white70,
                                ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white70),
                        ),
                      ],
                    ),
                    Text(
                      '업로드: 광고 시청 성공 시, 이전 업로드로부터 7일 이상이면 카테고리 합계만 전송.\n'
                      '마지막 업로드: ${_fmtAt(lastUpload)} · 캐시: ${_fmtAt(cacheAt)}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                    if (_status != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _status!,
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView(
                        children: [
                          _blockTitle('클라우드 누적 소모'),
                          if (cloud.isEmpty)
                            const Text(
                              '아직 기록이 없습니다.',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            )
                          else
                            ...cloud.map(_row),
                          const SizedBox(height: 12),
                          _blockTitle('대기 중(미업로드)'),
                          if (pending.isEmpty)
                            const Text(
                              '대기 분량 없음',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            )
                          else
                            ...pending.map(_row),
                          const SizedBox(height: 12),
                          _blockTitle('로컬 누적 소모'),
                          if (localTotals.isEmpty)
                            const Text(
                              '아직 기록된 사용 내역이 없어요.',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            )
                          else
                            ...localTotals.map(_row),
                          const SizedBox(height: 12),
                          _blockTitle('최근 로컬 원장'),
                          if (recent.isEmpty)
                            const Text(
                              '아직 기록된 사용 내역이 없어요.',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            )
                          else
                            ...recent.map((e) {
                              final d = e.at.toLocal();
                              String two(int n) => n.toString().padLeft(2, '0');
                              final when =
                                  '${two(d.month)}/${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
                              final sign = e.delta > 0 ? '+' : '';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '$when · ${e.kind.shortKo} $sign${e.delta} · ${e.labelKo}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _blockTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      t,
      style: const TextStyle(
        color: Colors.amberAccent,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
    ),
  );

  Widget _row(MapEntry<String, int> e) {
    final cat = StarLedgerCategory.fromStorageKey(e.key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              cat.labelKo,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          Text(
            '${e.value}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
