import 'package:flutter/material.dart';

import '../l10n/error_text.dart';
import '../l10n/gen/app_localizations.dart';

Future<void> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final t = AppL10n.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(repoErrorText(t, e))));
  }
}
