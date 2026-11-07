import 'dart:math';

const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // 0/O, 1/I বাদ

/// ৬ অক্ষরের ইনভাইট কোড
String generateInviteCode([Random? random]) {
  final r = random ?? Random.secure();
  return List.generate(6, (_) => _alphabet[r.nextInt(_alphabet.length)]).join();
}
