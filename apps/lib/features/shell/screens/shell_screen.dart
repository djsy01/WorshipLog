import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../contis/screens/contis_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../songs/screens/songs_screen.dart';
import '../../teams/screens/team_screen.dart';
import '../providers/shell_tab_provider.dart';

// 탭별 Navigator 키 — 탭 내부에서 상세 페이지를 push 해도 footer nav가 유지됨
final homeNavKey = GlobalKey<NavigatorState>();
final contisNavKey = GlobalKey<NavigatorState>();
final teamNavKey = GlobalKey<NavigatorState>();
final settingsNavKey = GlobalKey<NavigatorState>();

class ShellScreen extends ConsumerWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(shellTabProvider);

    return PopScope(
      // 탭 내부 Navigator에 이전 페이지가 있으면 뒤로 가기, 없으면 앱 종료
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final navKey = switch (index) {
          0 => homeNavKey,
          contisTabIndex => contisNavKey,
          3 => teamNavKey,
          4 => settingsNavKey,
          _ => null,
        };
        if (navKey?.currentState?.canPop() == true) {
          navKey!.currentState!.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: index,
          children: [
            // 홈 탭 — 내부 Navigator로 콘티 상세 push 가능
            Navigator(
              key: homeNavKey,
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => const HomeScreen(),
              ),
            ),
            const SongsScreen(),
            // 콘티 탭 — 내부 Navigator로 콘티 상세 push 가능
            Navigator(
              key: contisNavKey,
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => const ContisScreen(),
              ),
            ),
            Navigator(
              key: teamNavKey,
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => const TeamScreen(),
              ),
            ),
            Navigator(
              key: settingsNavKey,
              onGenerateRoute: (_) =>
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) =>
                ref.read(shellTabProvider.notifier).state = i,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: '홈',
              ),
              NavigationDestination(
                icon: Icon(Icons.music_note_outlined),
                selectedIcon: Icon(Icons.music_note),
                label: '찬양',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_alt_outlined),
                selectedIcon: Icon(Icons.list_alt),
                label: '콘티',
              ),
              NavigationDestination(
                icon: Icon(Icons.group_outlined),
                selectedIcon: Icon(Icons.group),
                label: '팀',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: '설정',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
