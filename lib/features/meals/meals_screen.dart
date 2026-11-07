import 'package:flutter/material.dart';
import '../../../core/l10n/gen/app_localizations.dart';

class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.navMeals)),
      body: Center(child: Text(t.navMeals)),
    );
  }
}