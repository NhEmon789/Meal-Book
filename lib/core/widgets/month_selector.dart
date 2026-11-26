import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dates/app_dates.dart';
import '../l10n/gen/app_localizations.dart';
import '../providers/app_providers.dart';
import '../settings/settings_provider.dart';

class MonthSelector extends ConsumerWidget {
  const MonthSelector({super.key, this.style});

  /// দিলে ছোট লেবেল হিসেবে দেখায় (মিল স্ক্রিনের মতো)।
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final selected = ref.watch(selectedMonthIdProvider);
    final months = ref.watch(monthsProvider).value ?? const [];
    final label = f.monthYear(AppDates.parseMonthId(selected));

    return PopupMenuButton<String>(
      onSelected: (id) => ref.read(selectedMonthIdProvider.notifier).select(id),
      itemBuilder: (_) => [
        for (final m in months)
          PopupMenuItem(
            value: m.id,
            child: Text(
              m.isOpen
                  ? f.monthYear(AppDates.parseMonthId(m.id))
                  : '${f.monthYear(AppDates.parseMonthId(m.id))} (${t.finalRate})',
            ),
          ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              style: style ?? Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Icon(Icons.arrow_drop_down, size: style == null ? 24 : 18),
        ],
      ),
    );
  }
}
