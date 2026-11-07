import '../models/bazar_entry.dart';
import 'actor.dart';

abstract interface class BazarRepository {
  /// মোছা এন্ট্রিসহ সব (UI ফিল্টার করবে; Trash এর জন্য deleted == true)
  Stream<List<BazarEntry>> watchBazar(String messId, String monthId);

  Future<BazarEntry> add({
    required String messId,
    required String monthId,
    required String date,
    required String buyerUid,
    required int amountPaisa,
    required String items,
    required Actor actor,
  });

  /// শুধু date, buyerUid, amountPaisa, items বদলায়
  Future<void> update({
    required String messId,
    required String monthId,
    required BazarEntry entry,
    required Actor actor,
  });

  Future<void> softDelete(
    String messId,
    String monthId,
    String id,
    Actor actor,
  );
  Future<void> restore(String messId, String monthId, String id, Actor actor);
}
