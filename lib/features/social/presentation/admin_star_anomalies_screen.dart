import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';

/// 관리자 전용: 최근 별 이상 기록(star_anomalies). 서버 `listStarAnomalies`로 읽는다.
class AdminStarAnomaliesScreen extends ConsumerStatefulWidget {
  const AdminStarAnomaliesScreen({super.key});

  @override
  ConsumerState<AdminStarAnomaliesScreen> createState() =>
      _AdminStarAnomaliesScreenState();
}

class _AdminStarAnomaliesScreenState
    extends ConsumerState<AdminStarAnomaliesScreen> {
  static const _kindLabel = {'red': '만능', 'blue': '하늘', 'yellow': '노랑'};

  bool _onlyCritical = true;
  bool _loading = false;
  String? _error;
  List<Map<String, Object?>> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable('listStarAnomalies')
          .call({'onlyCritical': _onlyCritical});
      final data = res.data;
      final raw = data is Map ? data['items'] : null;
      final items = <Map<String, Object?>>[
        if (raw is List)
          for (final e in raw)
            if (e is Map) Map<String, Object?>.from(e),
      ];
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '불러오지 못했어요: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _kst(Object? iso) {
    final d = DateTime.tryParse('${iso ?? ''}');
    if (d == null) return '';
    final k = d.toUtc().add(const Duration(hours: 9));
    String p(int n) => n.toString().padLeft(2, '0');
    return '${k.month}/${k.day} ${p(k.hour)}:${p(k.minute)} KST';
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        AdminConfig.isAdminEmail(ref.watch(googleAccountProvider)?.email);
    return Scaffold(
      appBar: AppBar(
        title: const Text('관리자 · 별 이상 기록'),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: !allowed
          ? const Center(child: Text('관리자만 볼 수 있어요.'))
          : Column(
              children: [
                SwitchListTile(
                  title: const Text('알림 대상(심각)만 보기'),
                  value: _onlyCritical,
                  onChanged: _loading
                      ? null
                      : (v) {
                          setState(() => _onlyCritical = v);
                          _load();
                        },
                ),
                if (_loading) const LinearProgressIndicator(),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(_error!),
                  ),
                Expanded(
                  child: _items.isEmpty && !_loading
                      ? const Center(child: Text('기록이 없어요.'))
                      : ListView.separated(
                          itemCount: _items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final a = _items[i];
                            final nick = '${a['nickname'] ?? ''}'.trim();
                            final uid = '${a['uid'] ?? ''}';
                            final kind = _kindLabel['${a['kind']}'] ?? '가치';
                            final critical = a['severity'] == 'critical';
                            return ListTile(
                              leading: Icon(
                                critical
                                    ? Icons.warning_amber_rounded
                                    : Icons.info_outline,
                                color: critical ? Colors.redAccent : null,
                              ),
                              title: Text(
                                '${nick.isEmpty ? uid : nick} · $kind '
                                '${a['before'] ?? '없음'}→${a['after'] ?? '없음'}',
                              ),
                              subtitle: Text(
                                '${a['rule']} · ${_kst(a['createdAt'])}'
                                '${nick.isEmpty ? '' : '\n$uid'}',
                              ),
                              isThreeLine: nick.isNotEmpty,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
