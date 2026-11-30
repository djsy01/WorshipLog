import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../../home/models/bible_verse.dart';
import '../models/meditation.dart';

final meditationProvider =
    StateNotifierProvider.autoDispose<
      MeditationNotifier,
      AsyncValue<List<Meditation>>
    >((ref) => MeditationNotifier());

class MeditationNotifier extends StateNotifier<AsyncValue<List<Meditation>>> {
  MeditationNotifier() : super(const AsyncLoading()) {
    load();
  }

  Future<void> load() async {
    final result = await AsyncValue.guard(() async {
      final response = await dio.get<List<dynamic>>('bible/meditations');
      return response.data!
          .map((row) => Meditation.fromJson(row as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    });
    if (mounted) state = result;
  }

  Future<Meditation> today() async {
    final response = await dio.get<Map<String, dynamic>>('bible/today');
    final json = response.data!;
    final id = json['meditationId'] as String;
    await load();
    for (final entry in stateOrNull?.valueOrNull ?? const <Meditation>[]) {
      if (entry.id == id) return entry;
    }
    if (stateOrNull?.hasError == true) {
      throw StateError('오늘의 묵상 기록을 불러올 수 없습니다.');
    }
    return Meditation(
      id: id,
      verse: BibleVerse.fromJson(json),
      date: DateTime.now(),
    );
  }

  AsyncValue<List<Meditation>>? get stateOrNull => mounted ? state : null;

  Future<void> saveNote(String id, String note) async {
    final response = await dio.patch<Map<String, dynamic>>(
      'bible/meditations/$id',
      data: {'note': note},
    );
    if (response.data?['count'] != 1) throw StateError('묵상 기록이 없습니다.');
    if (mounted) await load();
  }
}
