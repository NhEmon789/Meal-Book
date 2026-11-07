import '../models/member.dart';
import '../models/mess.dart';
import 'actor.dart';

abstract interface class MessRepository {
  /// নতুন মেস তৈরি; ক্রিয়াকারী admin ও প্রথম সদস্য হন।
  Future<Mess> createMess({required Actor actor, required String name});

  /// ইনভাইট কোড দিয়ে যোগ। ভুল কোডে RepoErrorCode.invalidCode।
  Future<Mess> joinWithCode({required Actor actor, required String code});

  Stream<Mess?> watchMess(String messId);
  Stream<List<Member>> watchMembers(String messId);

  /// শুধু admin
  Future<String> regenerateInviteCode(String messId, Actor actor);
  Future<void> removeMember(String messId, String uid, Actor actor);
  Future<void> transferAdmin(String messId, String newAdminUid, Actor actor);
}
