import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/meditation.dart';
import '../providers/meditation_provider.dart';
import '../widgets/meditation_records.dart';
import 'meditation_note_screen.dart';

class MeditationScreen extends ConsumerStatefulWidget {
  const MeditationScreen({super.key});

  @override
  ConsumerState<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends ConsumerState<MeditationScreen> {
  bool _opening = false;

  Future<void> _today() async {
    setState(() => _opening = true);
    try {
      final entry = await ref.read(meditationProvider.notifier).today();
      if (mounted && ModalRoute.isCurrentOf(context) == true) _edit(entry);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('오늘의 말씀을 불러오지 못했어요.')));
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _edit(Meditation entry) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => MeditationNoteScreen(entry: entry)),
  );

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authProvider).status == AuthStatus.authenticated;
    return Scaffold(
      appBar: AppBar(title: const Text('말씀 묵상')),
      floatingActionButton: signedIn
          ? FloatingActionButton.extended(
              onPressed: _opening ? null : _today,
              icon: const Icon(Icons.edit_outlined),
              label: Text(_opening ? '불러오는 중...' : '오늘 묵상'),
            )
          : null,
      body: signedIn
          ? MeditationRecords(onEdit: _edit)
          : Center(
              child: TextButton(
                onPressed: () => context.push('/login'),
                child: const Text('말씀 묵상을 이용하려면 로그인해 주세요.'),
              ),
            ),
    );
  }
}
