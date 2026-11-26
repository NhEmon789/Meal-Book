import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/run_action.dart';
import '../../data/models/month_doc.dart';

Future<void> toggleSettle(
  BuildContext context,
  WidgetRef ref,
  MonthDoc month,
) async {
  final t = AppL10n.of(context);
  final ok = await confirmDialog(
    context,
    month.isOpen ? t.settleConfirm : t.reopenConfirm,
  );
  if (!ok || !context.mounted) return;
  final repo = ref.read(monthRepositoryProvider);
  final messId = ref.read(messIdProvider);
  final actor = ref.read(actorProvider);
  await runAction(
    context,
    () => month.isOpen
        ? repo.settle(messId, month.id, actor)
        : repo.reopen(messId, month.id, actor),
  );
}
