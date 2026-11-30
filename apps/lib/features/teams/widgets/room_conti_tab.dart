import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../../contis/models/conti.dart';
import '../../contis/providers/contis_provider.dart';
import '../../contis/screens/conti_detail_screen.dart';
import '../providers/orgs_provider.dart';

class RoomContiTab extends ConsumerStatefulWidget {
  final String orgId;
  final String myUserId;
  final String roomId;
  const RoomContiTab({
    super.key,
    required this.orgId,
    required this.roomId,
    required this.myUserId,
  });

  @override
  ConsumerState<RoomContiTab> createState() => _RoomContiTabState();
}

class _RoomContiTabState extends ConsumerState<RoomContiTab> {
  List<Conti> _contis = [];
  bool _loading = true;
  bool _loadFailed = false;
  String? _pendingContiId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_pendingContiId != null) return;
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final res = await dio.get('rooms/${widget.roomId}/contis');
      final contis = (res.data as List)
          .map((e) => Conti.fromJson(e as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _contis = contis;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
      }
    }
  }

  Future<void> _openConti(String contiId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ContiDetailScreen(contiId: contiId)),
    );
    if (mounted) await _load();
  }

  Future<void> _unshare(Conti conti) async {
    if (_pendingContiId != null || _loading) return;
    setState(() => _pendingContiId = conti.id);
    try {
      await ref
          .read(contisProvider.notifier)
          .setRoomShare(conti.id, widget.roomId, share: false);
      if (!mounted) return;
      setState(() => _contis.removeWhere((item) => item.id == conti.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('공유를 해제했습니다.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('공유 해제에 실패했습니다.')));
    } finally {
      if (mounted) setState(() => _pendingContiId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return Center(
        child: TextButton(
          onPressed: _load,
          child: const Text('공유 콘티를 불러오지 못했습니다. 다시 시도'),
        ),
      );
    }
    final canManageRoom = ref
        .watch(orgsProvider)
        .orgs
        .any(
          (org) =>
              org.id == widget.orgId && org.canManageRooms(widget.myUserId),
        );
    if (_contis.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 48),
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.list_alt_outlined,
                  size: 48,
                  color: cs.onSurface.withValues(alpha: 0.15),
                ),
                const SizedBox(height: 12),
                Text(
                  '공유된 콘티가 없습니다.',
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.4),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: _contis.length,
        separatorBuilder: (_, i) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final c = _contis[i];
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pendingContiId == null ? () => _openConti(c.id) : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outline.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.music_note,
                              size: 13,
                              color: cs.onSurface.withValues(alpha: 0.4),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${c.songCount}곡',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                            if (c.worshipDate != null) ...[
                              const SizedBox(width: 12),
                              Icon(
                                Icons.calendar_today,
                                size: 12,
                                color: cs.onSurface.withValues(alpha: 0.4),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${c.worshipDate!.year}.${c.worshipDate!.month.toString().padLeft(2, '0')}.${c.worshipDate!.day.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (canManageRoom && c.createdBy == widget.myUserId)
                    if (_pendingContiId == c.id)
                      const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.link_off),
                        tooltip: '공유 해제',
                        onPressed: _pendingContiId == null
                            ? () => _unshare(c)
                            : null,
                      ),
                  Icon(
                    Icons.chevron_right,
                    color: cs.onSurface.withValues(alpha: 0.3),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
