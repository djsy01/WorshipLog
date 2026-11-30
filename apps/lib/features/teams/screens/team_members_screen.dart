import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/organization.dart';
import '../providers/orgs_provider.dart';

enum _MemberAction {
  kick('추방'),
  transfer('방장 이전'),
  grant('부방장 지정'),
  revoke('부방장 해제');

  const _MemberAction(this.label);

  final String label;
}

const _roles = {
  'leader': (0, '방장'),
  'sub_leader': (1, '부방장'),
  'member': (2, '멤버'),
};

class TeamMembersScreen extends ConsumerStatefulWidget {
  final String orgId;

  const TeamMembersScreen({super.key, required this.orgId});

  @override
  ConsumerState<TeamMembersScreen> createState() => _TeamMembersScreenState();
}

class _TeamMembersScreenState extends ConsumerState<TeamMembersScreen> {
  String? _pendingMember;

  Future<void> _manage(OrgMember member, _MemberAction action) async {
    if (_pendingMember != null) return;
    setState(() => _pendingMember = member.userId);
    try {
      if (!await _confirm(member, action) || !mounted) return;
      final notifier = ref.read(orgsProvider.notifier);
      final error = await switch (action) {
        _MemberAction.kick => notifier.kickMember(widget.orgId, member.userId),
        _MemberAction.transfer => notifier.transferLeader(
          widget.orgId,
          member.userId,
        ),
        _MemberAction.grant || _MemberAction.revoke => notifier.setSubLeader(
          widget.orgId,
          member.userId,
          action == _MemberAction.grant,
        ),
      };
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? '${action.label} 처리가 완료되었습니다.')),
      );
    } finally {
      if (mounted) setState(() => _pendingMember = null);
    }
  }

  Future<bool> _confirm(OrgMember member, _MemberAction action) async {
    if (action != _MemberAction.kick && action != _MemberAction.transfer) {
      return true;
    }
    final kick = action == _MemberAction.kick;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(kick ? '멤버 추방' : '방장 이전'),
        content: Text(
          kick
              ? '${member.name} 님을 팀에서 추방하시겠습니까?'
              : '${member.name} 님에게 방장 권한을 이전하시겠습니까? 이전 후 회원님은 일반 멤버가 됩니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: kick
                ? TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            child: Text(kick ? '추방' : '이전'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orgsProvider);
    final userId = ref.watch(authProvider).user?.id ?? '';
    final org = state.orgs.where((org) => org.id == widget.orgId).firstOrNull;
    final members = [...?org?.members]
      ..sort((left, right) {
        final rank = (_roles[left.role]?.$1 ?? 2).compareTo(
          _roles[right.role]?.$1 ?? 2,
        );
        return rank == 0 ? left.name.compareTo(right.name) : rank;
      });
    return Scaffold(
      appBar: AppBar(
        title: Text(
          org == null ? '멤버 관리' : '${org.name} 멤버 (${members.length}명)',
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : members.isEmpty
          ? Center(
              child: Text(
                state.error == null ? '표시할 멤버가 없습니다.' : '멤버를 불러오지 못했습니다.',
              ),
            )
          : ListView.builder(
              itemCount: members.length,
              itemBuilder: (context, index) => _memberTile(
                members[index],
                userId: userId,
                myRole: org!.roleOf(userId),
              ),
            ),
    );
  }

  Widget _memberTile(
    OrgMember member, {
    required String userId,
    required String myRole,
  }) {
    final isMe = member.userId == userId;
    final canTarget = !isMe && member.role != 'leader';
    final canChangeRole = canTarget && myRole == 'leader';
    final canKick =
        canChangeRole ||
        (canTarget && myRole == 'sub_leader' && member.role == 'member');
    final actions = [
      if (canChangeRole) ...[
        member.role == 'sub_leader'
            ? _MemberAction.revoke
            : _MemberAction.grant,
        _MemberAction.transfer,
      ],
      if (canKick) _MemberAction.kick,
    ];
    return ListTile(
      title: Text(isMe ? '${member.name} (나)' : member.name),
      subtitle: Text('${_roles[member.role]?.$2 ?? '멤버'} · ${member.email}'),
      trailing: actions.isEmpty
          ? null
          : _pendingMember == member.userId
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : PopupMenuButton<_MemberAction>(
              tooltip: '멤버 관리',
              enabled: _pendingMember == null,
              onSelected: (action) => _manage(member, action),
              itemBuilder: (_) => [
                for (final action in actions)
                  PopupMenuItem(value: action, child: Text(action.label)),
              ],
            ),
    );
  }
}
