
import 'package:flutter/material.dart';
import '../../../core/l10n/gen/app_localizations.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.navMeals)),
      body: Center(child: Text(t.navMeals)),
    );
  }
}