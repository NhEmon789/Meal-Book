import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';

Future<bool> confirmDialog(BuildContext context, String message) async {
  final t = AppL10n.of(context);
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(t.confirm),
        ),
      ],
    ),
  );
  return r ?? false;
}
