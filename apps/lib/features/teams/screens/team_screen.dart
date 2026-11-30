import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/organization.dart';
import '../providers/orgs_provider.dart';
import '../widgets/org_widgets.dart';
import '../widgets/team_invite_dialog.dart';
import 'room_chat_screen.dart';

part 'team_dialogs.dart';

class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  void _showInviteDialog(Organization org) {
    showDialog(
      context: context,
      builder: (_) => TeamInviteDialog(orgId: org.id),
    );
  }

  void _showMembers(Organization org, String myUserId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${org.name} 멤버 (${org.members.length}명)'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: org.members.length,
            itemBuilder: (_, i) {
              final m = org.members[i];
              final roleLabel = m.role == 'leader'
                  ? '리더'
                  : m.role == 'sub_leader'
                  ? '부리더'
                  : '';
              return ListTile(
                dense: true,
                title: Row(
                  children: [
                    Text(m.name, style: const TextStyle(fontSize: 14)),
                    if (m.userId == myUserId) ...[
                      const SizedBox(width: 4),
                      Text(
                        '(나)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(
                            ctx,
                          ).colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: Text(m.email, style: const TextStyle(fontSize: 12)),
                trailing: roleLabel.isNotEmpty
                    ? Text(
                        roleLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(ctx).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              );
            },
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final state = ref.watch(orgsProvider);
    final myUserId = ref.watch(authProvider).user?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
        ),
        title: const Text(
          '팀스페이스',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add_outlined),
            tooltip: '팀 참가',
            onPressed: () => _showJoinByToken(),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '팀 만들기',
            onPressed: () => _showCreateOrg(),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.error!,
                    style: TextStyle(color: cs.error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.read(orgsProvider.notifier).load(),
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () => ref.read(orgsProvider.notifier).load(),
              child: _buildBody(context, state, myUserId, cs),
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    OrgsState state,
    String myUserId,
    ColorScheme cs,
  ) {
    if (state.orgs.isEmpty && state.pendingInvites.isEmpty) {
      return ListView(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.group_outlined,
                    size: 64,
                    color: cs.onSurface.withValues(alpha: 0.15),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '소속된 팀이 없습니다.',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.4),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.group_add),
                        label: const Text('팀 참가'),
                        onPressed: () => _showJoinByToken(),
                      ),
                      FilledButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('팀 만들기'),
                        onPressed: () => _showCreateOrg(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (state.pendingInvites.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text(
              '받은 초대',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withValues(alpha: 0.5),
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...state.pendingInvites.map(
            (invite) => PendingInviteTile(
              invite: invite,
              cs: cs,
              onAccept: () => ref
                  .read(orgsProvider.notifier)
                  .respondToInvite(invite.id, true),
              onReject: () => ref
                  .read(orgsProvider.notifier)
                  .respondToInvite(invite.id, false),
            ),
          ),
          const Divider(height: 24),
        ],
        ...state.orgs.map((org) {
          return OrgSection(
            org: org,
            canManageRooms: org.canManageRooms(myUserId),
            myUserId: myUserId,
            cs: cs,
            onRoomTap: (room) => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RoomChatScreen(
                  roomId: room.id,
                  roomName: room.name,
                  myUserId: myUserId,
                ),
              ),
            ),
            onInvite: () => _showInviteDialog(org),
            onAddRoom: () => _showCreateRoom(org),
            onDeleteRoom: (room) => _confirmDeleteRoom(org, room),
            onLeave: () => _confirmLeaveOrg(org, org.createdBy == myUserId),
            onMembers: () => _showMembers(org, myUserId),
          );
        }),
      ],
    );
  }
}
