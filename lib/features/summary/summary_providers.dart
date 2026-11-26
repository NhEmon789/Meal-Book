import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import 'month_summary.dart';

final summaryProvider = Provider<MonthSummary?>((ref) {
  final month = ref.watch(selectedMonthProvider).value;
  if (month == null) return null;
  return computeSummary(
    participants: month.participantUids,
    days: ref.watch(monthMealsProvider).value ?? const [],
    bazar: ref.watch(monthBazarProvider).value ?? const [],
  );
});