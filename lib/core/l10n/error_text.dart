import '../../data/repositories/repo_exception.dart';
import 'gen/app_localizations.dart';

String repoErrorText(AppL10n t, Object e) {
  if (e is RepoException) {
    return switch (e.code) {
      RepoErrorCode.notAllowed => t.errNotAllowed,
      RepoErrorCode.monthSettled => t.monthSettledNote,
      _ => t.errGeneric,
    };
  }
  return t.errGeneric;
}
