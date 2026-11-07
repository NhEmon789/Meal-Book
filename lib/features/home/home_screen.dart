
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final colors = Theme.of(context).extension<MoneyColors>()!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: t.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('${t.mealRate}: ${f.number(63.5862)}  (${t.provisional})'),
        Text('${t.bazarCost}: ${f.money(184400)}'),
        Text('${t.totalMeals}: ${f.integer(29)}'),
        Text(t.willGet(f.money(120814)), style: TextStyle(color: colors.gain)),
        Text(t.mustPay(f.money(38152)), style: TextStyle(color: colors.owe)),
        Text(t.settledEven),
      ]),
    );
  }
}