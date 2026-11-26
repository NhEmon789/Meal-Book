import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/gen/app_localizations.dart';
import '../settings/settings_provider.dart';
import '../theme/app_theme.dart';

/// net > 0 সবুজ "পাবেন", net < 0 লাল "দিতে হবে", ০ হলে "হিসাব সমান"
class NetText extends ConsumerWidget {
  const NetText(this.net, {super.key, this.style});
  final int net;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final colors = Theme.of(context).extension<MoneyColors>()!;
    final base = style ?? const TextStyle();
    if (net > 0) {
      return Text(
        t.willGet(f.money(net)),
        style: base.copyWith(color: colors.gain),
      );
    }
    if (net < 0) {
      return Text(
        t.mustPay(f.money(-net)),
        style: base.copyWith(color: colors.owe),
      );
    }
    return Text(t.settledEven, style: base);
  }
}
