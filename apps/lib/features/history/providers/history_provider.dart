import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../models/history_record.dart';

final historyProvider =
    StateNotifierProvider.autoDispose<
      HistoryNotifier,
      AsyncValue<List<HistoryRecord>>
    >((ref) => HistoryNotifier()..load());

class HistoryNotifier extends StateNotifier<AsyncValue<List<HistoryRecord>>> {
  HistoryNotifier() : super(const AsyncLoading());

  int _loadRequest = 0;
  final _deletingIds = <String>{};

  Future<void> load() async {
    final request = ++_loadRequest;
    state = const AsyncLoading<List<HistoryRecord>>().copyWithPrevious(state);
    final result = await AsyncValue.guard(() async {
      final response = await dio.get<List<dynamic>>('history');
      return response.data!
          .map((entry) => HistoryRecord.fromJson(entry as Map<String, dynamic>))
          .toList();
    });
    if (mounted && request == _loadRequest) state = result;
  }

  Future<void> delete(String id) async {
    if (!_deletingIds.add(id)) return;
    try {
      await dio.delete('history/$id');
      if (!mounted) return;
      final records = state.valueOrNull;
      if (records != null) {
        state = AsyncData(records.where((record) => record.id != id).toList());
      }
      await load();
    } finally {
      _deletingIds.remove(id);
    }
  }
}
