import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/features/counsel/data/developer_message_repository.dart';

/// 개발자 계정 전용: 교무실에서 온 쪽지함.
class DeveloperInboxScreen extends ConsumerStatefulWidget {
  const DeveloperInboxScreen({super.key, this.repository});

  final DeveloperMessageRepository? repository;

  @override
  ConsumerState<DeveloperInboxScreen> createState() =>
      _DeveloperInboxScreenState();
}

class _DeveloperInboxScreenState extends ConsumerState<DeveloperInboxScreen> {
  DeveloperMessage? _selected;
  bool _loading = false;
  String? _error;
  List<DeveloperMessage> _items = const [];

  DeveloperMessageRepository get _repo =>
      widget.repository ?? ref.read(developerMessageRepositoryProvider);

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
      final items = await _repo.list();
      if (!mounted) return;
      setState(() {
        _items = items;
        if (_selected != null) {
          _selected = items.cast<DeveloperMessage?>().firstWhere(
            (m) => m?.id == _selected!.id,
            orElse: () => _selected,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '쪽지를 불러오지 못했어요.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(DeveloperMessage message) async {
    setState(() => _selected = message);
    if (message.read) return;
    try {
      await _repo.markRead(message.id);
      if (!mounted) return;
      setState(() {
        _items = [
          for (final m in _items)
            if (m.id == message.id)
              DeveloperMessage(
                id: m.id,
                senderUid: m.senderUid,
                senderEmail: m.senderEmail,
                nickname: m.nickname,
                grade: m.grade,
                appVersion: m.appVersion,
                createdAt: m.createdAt,
                body: m.body,
                read: true,
                reply: m.reply,
                repliedAt: m.repliedAt,
              )
            else
              m,
        ];
        _selected = _items.firstWhere(
          (m) => m.id == message.id,
          orElse: () => message,
        );
      });
    } catch (_) {
      // 목록은 그대로 두고, 다음에 다시 열면 읽음 표시를 시도한다.
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed = AdminConfig.isAdminEmail(
      ref.watch(googleAccountProvider)?.email,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(_selected == null ? '받은 쪽지함' : '쪽지 보기'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_selected != null) {
              setState(() => _selected = null);
              return;
            }
            if (context.canPop()) {
              context.pop();
            } else {
              Navigator.of(context).maybePop();
            }
          },
        ),
        actions: [
          if (allowed)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: '다시 불러오기',
              onPressed: _loading ? null : _load,
            ),
        ],
      ),
      body: !allowed
          ? const Center(child: Text('개발자 계정만 볼 수 있어요.'))
          : _selected == null
          ? _buildList()
          : _MessageDetail(
              message: _selected!,
              repository: _repo,
              onSaved: _load,
            ),
    );
  }

  Widget _buildList() {
    return Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        if (_error != null)
          Padding(padding: const EdgeInsets.all(12), child: Text(_error!)),
        Expanded(
          child: _items.isEmpty && !_loading
              ? const Center(child: Text('받은 쪽지가 없어요.'))
              : ListView.separated(
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final m = _items[i];
                    final name = m.nickname.isEmpty ? '학습자' : m.nickname;
                    final grade = m.grade.isEmpty ? '학년 미선택' : m.grade;
                    return ListTile(
                      key: ValueKey('developer-message-${m.id}'),
                      leading: Icon(
                        m.read
                            ? Icons.mark_email_read_outlined
                            : Icons.mark_email_unread_rounded,
                        color: m.read ? Colors.grey : const Color(0xFFB8860B),
                      ),
                      title: Text(
                        '$name · $grade',
                        style: TextStyle(
                          fontWeight: m.read
                              ? FontWeight.w500
                              : FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        '${m.preview}\n${formatDeveloperMessageTimeKo(m.createdAt)}'
                        '${m.appVersion.isEmpty ? '' : ' · ${m.appVersion}'}',
                      ),
                      isThreeLine: true,
                      onTap: () => _open(m),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MessageDetail extends StatefulWidget {
  const _MessageDetail({
    required this.message,
    required this.repository,
    required this.onSaved,
  });

  final DeveloperMessage message;
  final DeveloperMessageRepository repository;
  final Future<void> Function() onSaved;

  @override
  State<_MessageDetail> createState() => _MessageDetailState();
}

class _MessageDetailState extends State<_MessageDetail> {
  late final TextEditingController _replyCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _replyCtrl = TextEditingController(text: widget.message.reply);
  }

  @override
  void didUpdateWidget(covariant _MessageDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.id != widget.message.id) {
      _replyCtrl.text = widget.message.reply;
    }
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveReply() async {
    setState(() => _saving = true);
    try {
      await widget.repository.saveReply(widget.message.id, _replyCtrl.text);
      await widget.onSaved();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('메모를 저장했어요.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('메모를 저장하지 못했어요.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final name = m.nickname.isEmpty ? '학습자' : m.nickname;
    final grade = m.grade.isEmpty ? '학년 미선택' : m.grade;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(
          name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          '$grade'
          '${m.senderEmail.isEmpty ? '' : ' · ${m.senderEmail}'}'
          '\n${formatDeveloperMessageTimeKo(m.createdAt)}'
          '${m.appVersion.isEmpty ? '' : ' · 앱 ${m.appVersion}'}',
          style: const TextStyle(color: Color(0xFF5A5A5A), height: 1.4),
        ),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8EC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD4A574)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              m.body,
              style: const TextStyle(
                fontSize: 16,
                height: 1.45,
                color: Color(0xFF2A2118),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('개발자 메모', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text(
          '학생 화면에는 아직 보여 주지 않아요. 나중에 확인할 메모만 남겨 두세요.',
          style: TextStyle(fontSize: 13, color: Color(0xFF5A5A5A)),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('developer-reply-field'),
          controller: _replyCtrl,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: '답장이나 처리 메모',
            border: OutlineInputBorder(),
          ),
        ),
        if (m.hasReply && m.repliedAt != null) ...[
          const SizedBox(height: 6),
          Text(
            '마지막 저장 ${formatDeveloperMessageTimeKo(m.repliedAt)}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF5A5A5A)),
          ),
        ],
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _saving ? null : _saveReply,
            child: Text(_saving ? '저장 중…' : '메모 저장'),
          ),
        ),
      ],
    );
  }
}
