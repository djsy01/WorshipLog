import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../teams/providers/orgs_provider.dart';
import '../models/conti_detail.dart';
import '../providers/contis_provider.dart';

class ContiRoomShareSheet extends ConsumerStatefulWidget {
  final ContiDetail conti;
  final String userId;
  final ValueChanged<ContiDetail> onChanged;

  const ContiRoomShareSheet({
    super.key,
    required this.conti,
    required this.userId,
    required this.onChanged,
  });

  @override
  ConsumerState<ContiRoomShareSheet> createState() =>
      _ContiRoomShareSheetState();
}

class _ContiRoomShareSheetState extends ConsumerState<ContiRoomShareSheet> {
  String? _orgId;
  String? _pendingRoomId;
  String? _feedback;
  bool _failed = false;
  late Set<String> _sharedRoomIds = widget.conti.sharedRoomIds;

  Future<void> _toggle(String roomId, bool share) async {
    if (_pendingRoomId != null) return;
    final onChanged = widget.onChanged;
    setState(() {
      _pendingRoomId = roomId;
      _feedback = null;
    });
    try {
      final conti = await ref
          .read(contisProvider.notifier)
          .setRoomShare(widget.conti.id, roomId, share: share);
      onChanged(conti);
      if (!mounted) return;
      setState(() {
        _sharedRoomIds = conti.sharedRoomIds;
        _failed = false;
        _feedback = share ? '채팅방에 공유했습니다.' : '공유를 해제했습니다.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _feedback = share ? '공유에 실패했습니다.' : '공유 해제에 실패했습니다.';
      });
    } finally {
      if (mounted) setState(() => _pendingRoomId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orgsProvider);
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: Column(
          children: [
            ListTile(
              title: const Text('팀 채팅방에 공유'),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: '닫기',
                onPressed: () => Navigator.pop(context),
              ),
            ),
            if (_feedback != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  _feedback!,
                  style: TextStyle(
                    color: _failed ? colors.error : colors.primary,
                  ),
                ),
              ),
            Expanded(child: _buildPicker(state)),
          ],
        ),
      ),
    );
  }

  Widget _buildPicker(OrgsState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: TextButton(
          onPressed: () => ref.read(orgsProvider.notifier).load(),
          child: const Text('팀을 불러오지 못했습니다. 다시 시도'),
        ),
      );
    }
    final teams = state.orgs
        .where(
          (team) => team.canManageRooms(widget.userId) && team.rooms.isNotEmpty,
        )
        .toList();
    if (teams.isEmpty) {
      return const Center(child: Text('방장 또는 부방장 권한이 있는 채팅방이 없습니다.'));
    }
    final selected = teams.where((team) => team.id == _orgId).firstOrNull;
    return ListView(
      children: [
        if (selected == null)
          for (final team in teams)
            ListTile(
              title: Text(team.name),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pendingRoomId == null
                  ? () => setState(() {
                      _orgId = team.id;
                      _feedback = null;
                    })
                  : null,
            )
        else ...[
          ListTile(
            leading: const Icon(Icons.arrow_back),
            title: Text(selected.name),
            onTap: _pendingRoomId == null
                ? () => setState(() {
                    _orgId = null;
                    _feedback = null;
                  })
                : null,
          ),
          for (final room in selected.rooms)
            CheckboxListTile(
              title: Text('# ${room.name}'),
              subtitle: Text(
                _sharedRoomIds.contains(room.id) ? '공유 중' : '공유 안 함',
              ),
              value: _sharedRoomIds.contains(room.id),
              secondary: _pendingRoomId == room.id
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onChanged: _pendingRoomId == null
                  ? (share) => _toggle(room.id, share == true)
                  : null,
            ),
        ],
      ],
    );
  }
}
