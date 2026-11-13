import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';

/// 우편함 위쪽 줄: '선택' 모드 시작, '읽은 우편 모두 삭제',
/// 선택 중에는 선택 개수·전체 선택/해제·선택 삭제·취소.
class InboxBulkBar extends StatelessWidget {
  const InboxBulkBar({
    super.key,
    required this.selecting,
    required this.selectedCount,
    required this.allSelected,
    required this.busy,
    required this.readCount,
    required this.onStartSelect,
    required this.onCancel,
    required this.onToggleAll,
    required this.onDeleteSelected,
    required this.onDeleteRead,
  });

  final bool selecting;
  final int selectedCount;
  final bool allSelected;
  final bool busy;

  /// 읽은 우편(지울 수 있는 것) 수. 0이면 '읽은 우편 모두 삭제'를 숨긴다.
  final int readCount;
  final VoidCallback onStartSelect;
  final VoidCallback onCancel;
  final VoidCallback onToggleAll;
  final VoidCallback onDeleteSelected;
  final VoidCallback onDeleteRead;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: selecting
          ? [
              Text(
                '선택 $selectedCount개',
                key: const ValueKey('inbox-selected-count'),
                style: const TextStyle(
                  color: Color(0xFF243B30),
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                key: const ValueKey('inbox-select-all'),
                onPressed: busy ? null : onToggleAll,
                child: Text(allSelected ? '전체 해제' : '전체 선택'),
              ),
              FilledButton.icon(
                key: const ValueKey('inbox-delete-selected'),
                onPressed: busy || selectedCount == 0 ? null : onDeleteSelected,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('선택 삭제'),
              ),
              TextButton(
                key: const ValueKey('inbox-select-cancel'),
                onPressed: busy ? null : onCancel,
                child: const Text('취소'),
              ),
            ]
          : [
              TextButton.icon(
                key: const ValueKey('inbox-select-start'),
                onPressed: busy ? null : onStartSelect,
                icon: const Icon(Icons.checklist, size: 18),
                label: const Text('선택'),
              ),
              if (readCount > 0)
                TextButton.icon(
                  key: const ValueKey('inbox-delete-read'),
                  onPressed: busy ? null : onDeleteRead,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('읽은 우편 모두 삭제'),
                ),
            ],
    );
  }
}

/// 삭제 확인창 문구.
String inboxBulkConfirmText(InboxBulkPlan plan) {
  final base = '${plan.deletableCount}개의 우편을 삭제할까요? 삭제한 우편은 되돌릴 수 없어요.';
  if (plan.skippedUnclaimed <= 0) return base;
  return '$base\n\n${plan.skippedUnclaimed}개는 받지 않은 보상이 있어 남겨 두었어요.';
}

/// 삭제 뒤 안내 문구.
String inboxBulkDeleteMessage(InboxBulkDeleteResult result) {
  final base = '우편 ${result.deleted}개를 지웠어요.';
  if (result.skippedUnclaimed <= 0) return base;
  return '$base ${result.skippedUnclaimed}개는 받지 않은 보상이 있어 남겨 두었어요.';
}

/// 확인창을 띄우고, '삭제'를 눌렀을 때만 [repository]로 지운다.
/// 취소하거나 지울 우편이 없으면 null을 돌려주고 아무것도 지우지 않는다.
Future<InboxBulkDeleteResult?> confirmAndDeleteInbox(
  BuildContext context, {
  required FriendRepository repository,
  required InboxBulkPlan plan,
  Set<String> locallyClaimed = const {},
  VoidCallback? onDeleting,
}) async {
  if (plan.isEmpty) {
    if (plan.skippedUnclaimed > 0) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('삭제할 우편이 없어요'),
          content: Text(
            '${plan.skippedUnclaimed}개는 받지 않은 보상이 있어 남겨 두었어요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('확인'),
            ),
          ],
        ),
      );
    }
    return null;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('우편 삭제'),
      content: Text(inboxBulkConfirmText(plan)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('삭제'),
        ),
      ],
    ),
  );
  if (ok != true) return null;
  onDeleting?.call();
  return repository.deleteInboxItems(
    mailIds: plan.mailIds,
    giftIds: plan.giftIds,
    locallyClaimed: locallyClaimed,
  );
}
