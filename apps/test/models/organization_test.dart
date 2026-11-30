import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/teams/models/organization.dart';

import '../support/team_fixture.dart';

void main() {
  final team = Organization.fromJson(teamJson);

  test('Organization maps nested members, rooms and role fallbacks', () {
    expect(team.name, '예배팀');
    expect(team.createdBy, 'leader');
    expect(team.members.first.email, 'leader@example.com');
    expect(team.rooms.single.id, 'room-1');
    expect(team.rooms.single.name, '연습방');
    expect(team.roleOf('leader'), 'leader');
    expect(team.roleOf('sub_leader'), 'sub_leader');
    expect(team.roleOf('member'), 'member');
    expect(team.roleOf('unknown'), 'member');
  });

  test('Only leaders and sub-leaders can rename a team or room', () {
    expect(team.canManageRooms('leader'), isTrue);
    expect(team.canManageRooms('sub_leader'), isTrue);
    expect(team.canManageRooms('member'), isFalse);
    expect(team.canManageRooms('unknown'), isFalse);
  });

  // Match the action conditions in the web TeamMembersModal.
  const allowed = (kick: true, transfer: true, toggleSubLeader: true);
  const kickOnly = (kick: true, transfer: false, toggleSubLeader: false);
  const denied = (kick: false, transfer: false, toggleSubLeader: false);

  test(
    'Privileged peers cannot be kicked when the web role rules forbid it',
    () {
      const peerLeader = OrgMember(
        id: 'peer-leader',
        userId: 'peer-leader',
        role: 'leader',
        name: '다른 방장',
        email: 'peer-leader@example.com',
      );
      const peerSubLeader = OrgMember(
        id: 'peer-sub-leader',
        userId: 'peer-sub-leader',
        role: 'sub_leader',
        name: '다른 부방장',
        email: 'peer-sub-leader@example.com',
      );

      expect(team.memberPermissions('leader', peerLeader), denied);
      expect(team.memberPermissions('sub_leader', peerSubLeader), denied);
    },
  );

  const matrix = {
    'leader': {'leader': denied, 'sub_leader': allowed, 'member': allowed},
    'sub_leader': {'leader': denied, 'sub_leader': denied, 'member': kickOnly},
    'member': {'leader': denied, 'sub_leader': denied, 'member': denied},
    'unknown': {'leader': denied, 'sub_leader': denied, 'member': denied},
  };

  for (final entry in matrix.entries) {
    test('${entry.key} has the same member permissions as the web app', () {
      for (final target in team.members) {
        expect(
          team.memberPermissions(entry.key, target),
          entry.value[target.userId],
          reason: 'Target role: ${target.role}',
        );
      }
    });
  }
}
