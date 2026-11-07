enum RepoErrorCode {
  notFound,
  notAllowed,
  monthSettled,
  invalidCode,
  invalidData,
  alreadyExists,
}

/// UI এই code দেখে l10n থেকে বাংলা/ইংরেজি বার্তা বেছে নেবে।
class RepoException implements Exception {
  final RepoErrorCode code;
  final String message; // ডেভেলপারের জন্য
  const RepoException(this.code, this.message);

  @override
  String toString() => 'RepoException(${code.name}): $message';
}
