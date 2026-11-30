import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

final _packageInfoProvider = FutureProvider(
  (ref) => PackageInfo.fromPlatform(),
);

class SettingsAppInfoTile extends ConsumerWidget {
  const SettingsAppInfoTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final package = ref.watch(_packageInfoProvider);
    return ListTile(
      leading: const Icon(Icons.info_outline),
      title: const Text('앱 정보'),
      subtitle: Text(
        package.when(
          data: (info) => '버전 ${info.version}',
          loading: () => '버전 확인 중',
          error: (_, _) => '버전을 확인할 수 없습니다.',
        ),
      ),
    );
  }
}
