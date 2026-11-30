import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../models/organization.dart';

class OrgsState {
  final List<Organization> orgs;
  final bool isLoading;
  final String? error;
  final List<PendingInvite> pendingInvites;

  const OrgsState({
    this.orgs = const [],
    this.isLoading = false,
    this.error,
    this.pendingInvites = const [],
  });

  OrgsState copyWith({
    List<Organization>? orgs,
    bool? isLoading,
    String? error,
    List<PendingInvite>? pendingInvites,
  }) => OrgsState(
    orgs: orgs ?? this.orgs,
    isLoading: isLoading ?? this.isLoading,
    error: error,
    pendingInvites: pendingInvites ?? this.pendingInvites,
  );
}

class OrgsNotifier extends StateNotifier<OrgsState> {
  OrgsNotifier() : super(const OrgsState(isLoading: true)) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final results = await Future.wait([
        dio.get('organizations'),
        dio.get('organizations/invites'),
      ]);
      final orgs = (results[0].data as List)
          .map((e) => Organization.fromJson(e as Map<String, dynamic>))
          .toList();
      final invites = (results[1].data as List)
          .map((e) => PendingInvite.fromJson(e as Map<String, dynamic>))
          .toList();
      state = OrgsState(orgs: orgs, pendingInvites: invites);
    } catch (e) {
      state = OrgsState(error: e.toString());
    }
  }

  Future<Organization?> create({
    required String name,
    String? description,
  }) async {
    try {
      final res = await dio.post(
        'organizations',
        data: {
          'name': name,
          if (description != null && description.isNotEmpty)
            'description': description,
        },
      );
      final org = Organization.fromJson(res.data as Map<String, dynamic>);
      state = state.copyWith(orgs: [org, ...state.orgs]);
      return org;
    } catch (_) {
      return null;
    }
  }

  Future<Organization?> joinByToken(String token) async {
    try {
      final res = await dio.post('organizations/join/$token');
      final org = Organization.fromJson(res.data as Map<String, dynamic>);
      state = state.copyWith(orgs: [org, ...state.orgs]);
      return org;
    } catch (_) {
      return null;
    }
  }

  Future<bool> leave(String orgId) async {
    try {
      await dio.delete('organizations/$orgId/leave');
      state = state.copyWith(
        orgs: state.orgs.where((o) => o.id != orgId).toList(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> remove(String orgId) async {
    try {
      await dio.delete('organizations/$orgId');
      state = state.copyWith(
        orgs: state.orgs.where((o) => o.id != orgId).toList(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> respondToInvite(String inviteId, bool accept) async {
    try {
      if (accept) {
        final res = await dio.post('organizations/invites/$inviteId/accept');
        final org = Organization.fromJson(res.data as Map<String, dynamic>);
        state = state.copyWith(
          orgs: [org, ...state.orgs.where((o) => o.id != org.id)],
          pendingInvites: state.pendingInvites
              .where((i) => i.id != inviteId)
              .toList(),
        );
      } else {
        await dio.post('organizations/invites/$inviteId/reject');
        state = state.copyWith(
          pendingInvites: state.pendingInvites
              .where((i) => i.id != inviteId)
              .toList(),
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<OrgRoom?> createRoom(
    String orgId,
    String name, {
    String? description,
  }) async {
    try {
      final res = await dio.post(
        'rooms',
        data: {
          'orgId': orgId,
          'name': name,
          if (description != null && description.isNotEmpty)
            'description': description,
        },
      );
      final room = OrgRoom.fromJson(res.data as Map<String, dynamic>);
      state = state.copyWith(
        orgs: state.orgs
            .map(
              (o) => o.id == orgId ? o.copyWith(rooms: [...o.rooms, room]) : o,
            )
            .toList(),
      );
      return room;
    } catch (_) {
      return null;
    }
  }

  Future<String?> renameOrg(String orgId, String name) async {
    try {
      final res = await dio.patch<Map<String, dynamic>>(
        'organizations/$orgId',
        data: {'name': name},
      );
      final updated = Organization.fromJson(res.data!);
      if (mounted) _updateOrg(orgId, (org) => org.copyWith(name: updated.name));
      return null;
    } catch (error) {
      return _errorMessage(error, '팀 이름 변경에 실패했습니다.');
    }
  }

  Future<String?> renameRoom(String orgId, String roomId, String name) async {
    try {
      final res = await dio.patch<Map<String, dynamic>>(
        'rooms/$roomId',
        data: {'name': name},
      );
      final updated = OrgRoom.fromJson(res.data!);
      if (mounted) {
        _updateOrg(
          orgId,
          (org) => org.copyWith(
            rooms: [
              for (final room in org.rooms) room.id == roomId ? updated : room,
            ],
          ),
        );
      }
      return null;
    } catch (error) {
      return _errorMessage(error, '채팅방 이름 변경에 실패했습니다.');
    }
  }

  Future<bool> deleteRoom(String orgId, String roomId) async {
    try {
      await dio.delete('rooms/$roomId');
      state = state.copyWith(
        orgs: state.orgs
            .map(
              (o) => o.id == orgId
                  ? o.copyWith(
                      rooms: o.rooms.where((r) => r.id != roomId).toList(),
                    )
                  : o,
            )
            .toList(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> kickMember(String orgId, String userId) async {
    try {
      await dio.delete('organizations/$orgId/members/$userId');
      if (mounted) {
        _updateOrg(
          orgId,
          (org) => org.copyWith(
            members: org.members
                .where((member) => member.userId != userId)
                .toList(),
          ),
        );
      }
      return null;
    } catch (error) {
      return _errorMessage(error, '멤버 추방에 실패했습니다.');
    }
  }

  Future<String?> transferLeader(String orgId, String userId) =>
      _changeMemberRole(
        orgId,
        'organizations/$orgId/members/$userId/transfer',
        '방장 이전에 실패했습니다.',
      );

  Future<String?> setSubLeader(String orgId, String userId, bool isSubLeader) =>
      _changeMemberRole(
        orgId,
        'organizations/$orgId/members/$userId/sub-leader',
        '부방장 설정에 실패했습니다.',
        data: {'isSubLeader': isSubLeader},
      );

  Future<String?> _changeMemberRole(
    String orgId,
    String path,
    String failure, {
    Map<String, bool>? data,
  }) async {
    try {
      final res = await dio.patch(path, data: data);
      final org = Organization.fromJson(res.data as Map<String, dynamic>);
      if (mounted) _updateOrg(orgId, (_) => org);
      return null;
    } catch (error) {
      return _errorMessage(error, failure);
    }
  }

  void _updateOrg(String orgId, Organization Function(Organization) update) {
    state = state.copyWith(
      orgs: [for (final org in state.orgs) org.id == orgId ? update(org) : org],
    );
  }

  String _errorMessage(Object error, String fallback) {
    final body = error is DioException ? error.response?.data : null;
    final message = body is Map ? body['message'] : null;
    return message is String ? message : fallback;
  }

  Future<(bool, String)> inviteByEmail(String orgId, String email) async {
    try {
      final res = await dio.post<Map<String, dynamic>>(
        'organizations/$orgId/invite-email',
        data: {'email': email},
      );
      final message = res.data?['message'];
      return (true, message is String ? message : '$email님께 초대장을 보냈습니다.');
    } catch (error) {
      return (false, _errorMessage(error, '초대에 실패했습니다.'));
    }
  }

  Future<String?> createInviteToken(String orgId) async {
    try {
      final res = await dio.post('organizations/$orgId/invite');
      return res.data['token'] as String;
    } catch (_) {
      return null;
    }
  }
}

final orgsProvider = StateNotifierProvider<OrgsNotifier, OrgsState>(
  (ref) => OrgsNotifier(),
);
