import '../models/history_entry.dart';

abstract interface class HistoryRepository {
  /// নতুন আগে। লেখার কাজ অন্য repository করে, এখানে শুধু পড়া।
  Stream<List<HistoryEntry>> watchHistory(String messId, {int limit = 200});
}
