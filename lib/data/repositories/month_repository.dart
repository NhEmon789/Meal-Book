import '../models/duty_block.dart';
import '../models/month_doc.dart';
import 'actor.dart';

abstract interface class MonthRepository {
  Stream<List<MonthDoc>> watchMonths(String messId); // নতুন আগে
  Stream<MonthDoc?> watchMonth(String messId, String monthId);

  /// শুধু admin
  Future<void> startMonth({
    required String messId,
    required MonthDoc month,
    required Actor actor,
  });
  Future<void> updateDuty({
    required String messId,
    required String monthId,
    required List<DutyBlock> blocks,
    required Actor actor,
  });
  Future<void> updateParticipants({
    required String messId,
    required String monthId,
    required List<String> uids,
    required Actor actor,
  });
  Future<void> settle(String messId, String monthId, Actor actor);
  Future<void> reopen(String messId, String monthId, Actor actor);
}
