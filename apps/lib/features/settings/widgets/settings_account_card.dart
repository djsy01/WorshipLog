import 'package:flutter/material.dart';
import '../../auth/models/user_info.dart';

class SettingsAccountCard extends StatelessWidget {
  const SettingsAccountCard({super.key, required this.user});

  final UserInfo? user;

  @override
  Widget build(BuildContext context) {
    final account = user;
    final role = switch (account?.role) {
      'admin' => '관리자',
      'user' => '일반 사용자',
      final role => role,
    };

    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
        title: Text(account?.name ?? '계정 정보 없음'),
        subtitle: account == null
            ? null
            : Text([account.email, ?role].join('\n')),
        isThreeLine: account != null,
      ),
    );
  }
}
