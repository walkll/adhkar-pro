import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/tasbeeh_session_model.dart';
import '../../data/repositories/tasbeeh_repository.dart';

/// Provides the local Isar [TasbeehRepository].
final tasbeehRepositoryProvider = Provider<TasbeehRepository>(
  (ref) => TasbeehRepositoryImpl(),
);

/// Fetches the most recent Tasbeeh sessions (default limit: 20).
final recentTasbeehSessionsProvider =
    FutureProvider<List<TasbeehSessionModel>>((ref) {
  final repo = ref.watch(tasbeehRepositoryProvider);
  return repo.getRecentSessions();
});

/// Computes the cumulative lifetime Tasbeeh count across all sessions.
final totalTasbeehCountProvider = FutureProvider<int>((ref) {
  final repo = ref.watch(tasbeehRepositoryProvider);
  return repo.getTotalTasbeehCount();
});
