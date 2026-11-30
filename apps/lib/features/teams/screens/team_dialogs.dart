part of 'team_screen.dart';

extension _TeamDialogs on _TeamScreenState {
  void _showCreateOrg() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('팀 만들기'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: '팀 이름 *'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: '설명 (선택)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final result = await ref
                  .read(orgsProvider.notifier)
                  .create(
                    name: nameCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                  );
              if (result == null && mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('팀 생성에 실패했습니다.')));
              }
            },
            child: const Text('만들기'),
          ),
        ],
      ),
    );
  }

  void _showJoinByToken() {
    final tokenCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('팀 참가'),
        content: TextField(
          controller: tokenCtrl,
          decoration: const InputDecoration(labelText: '초대 토큰'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              if (tokenCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final result = await ref
                  .read(orgsProvider.notifier)
                  .joinByToken(tokenCtrl.text.trim());
              if (result == null && mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('유효하지 않은 토큰입니다.')));
              }
            },
            child: const Text('참가'),
          ),
        ],
      ),
    );
  }

  void _showCreateRoom(Organization org) {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('채팅방 만들기'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: '방 이름 *'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await ref
                  .read(orgsProvider.notifier)
                  .createRoom(org.id, nameCtrl.text.trim());
            },
            child: const Text('만들기'),
          ),
        ],
      ),
    );
  }

  void _showRename(Organization org, [OrgRoom? room]) {
    final notifier = ref.read(orgsProvider.notifier);
    showDialog<void>(
      context: context,
      builder: (_) => RenameDialog(
        label: room == null ? '팀' : '채팅방',
        initialName: room?.name ?? org.name,
        onSave: (name) => room == null
            ? notifier.renameOrg(org.id, name)
            : notifier.renameRoom(org.id, room.id, name),
      ),
    );
  }

  void _confirmDeleteRoom(Organization org, OrgRoom room) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('채팅방 삭제'),
        content: Text('"#${room.name}" 채팅방을 삭제할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(orgsProvider.notifier).deleteRoom(org.id, room.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  void _confirmLeaveOrg(Organization org, bool isOwner) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isOwner ? '팀 삭제' : '팀 나가기'),
        content: Text(
          isOwner
              ? '"${org.name}" 팀을 삭제하시겠습니까? 모든 데이터가 삭제됩니다.'
              : '"${org.name}" 팀에서 나가시겠습니까?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (isOwner) {
                await ref.read(orgsProvider.notifier).remove(org.id);
              } else {
                await ref.read(orgsProvider.notifier).leave(org.id);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(isOwner ? '삭제' : '나가기'),
          ),
        ],
      ),
    );
  }
}
