import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/dates/app_dates.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/duty_utils.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/month_selector.dart';
import '../summary/summary_providers.dart';
import 'home_header.dart';
int _daysLeft(String monthId) {
  final days = AppDates.daysOfMonth(monthId);
  final today = AppDates.dateOnly(DateTime.now());
  if (today.isBefore(days.first)) return days.length;
  if (today.isAfter(days.last)) return 0;
  return days.last.difference(today).inDays;
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final money = Theme.of(context).extension<MoneyColors>()!;
    final month = ref.watch(selectedMonthProvider).value;
    final summary = ref.watch(summaryProvider);
    final names = {
      for (final m in ref.watch(membersProvider).value ?? const []) m.uid: m.name,
    };
    String nameOf(String u) => names[u] ?? u;

    if (month == null || summary == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const HomeHeader(),
              Expanded(child: Center(child: Text(t.noMonthStarted))),
            ],
          ),
        ),
      );
    }

    // আজকের ডিউটি
    String? dutyUid;
    String? dutyLine;
    final todayKey = AppDates.dayId(DateTime.now());
    for (final r in dutyRanges(month)) {
      if (todayKey.compareTo(r.from) >= 0 && todayKey.compareTo(r.to) <= 0) {
        final from = AppDates.parseDayId(r.from);
        final to = AppDates.parseDayId(r.to);
        final mon = f.digits(DateFormat.MMM(f.languageCode).format(to));
        dutyUid = r.uid;
        dutyLine = '${nameOf(r.uid)} · ${f.integer(from.day)}–${f.integer(to.day)} $mon';
        break;
      }
    }

    const white = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.75);

    Widget stat(IconData icon, String label, String value) => Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: soft, size: 20),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: TextStyle(color: soft, fontSize: 10)),
                  Text(value,
                      style: const TextStyle(
                          color: white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        );

    Widget divider() => Container(
        width: 1, height: 28, color: Colors.white.withValues(alpha: 0.18));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const HomeHeader(),

            // ---------- হিরো কার্ড ----------
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2A7A5C), Color(0xFF1B4D3B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -40,
                      top: -40,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 8, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: month.isOpen
                                          ? const Color(0xFF6FE3A5)
                                          : AppPalette.gold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      month.isOpen
                                          ? t.monthRunning
                                          : t.monthSettledChip,
                                      style: const TextStyle(
                                          color: white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(t.monthTotalBazar,
                                  style: TextStyle(color: soft, fontSize: 12)),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  f.money(summary.totalBazarPaisa),
                                  style: const TextStyle(
                                    color: white,
                                    fontSize: 38,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                      month.isOpen
                                          ? t.rateRunning
                                          : t.rateFinal,
                                      style: TextStyle(color: soft, fontSize: 12)),
                                  const SizedBox(width: 8),
                                  Text('৳${f.number(summary.rateTaka)}',
                                      style: const TextStyle(
                                          color: AppPalette.gold,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(width: 6),
                                  Text(t.perMeal,
                                      style: TextStyle(color: soft, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                        Container(
                          color: Colors.black.withValues(alpha: 0.14),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              stat(Icons.restaurant_outlined, t.totalMeals,
                                  f.integer(summary.totalMeals)),
                              divider(),
                              stat(Icons.group_outlined, t.statMembers,
                                  f.integer(month.participantUids.length)),
                              divider(),
                              stat(
                                  Icons.calendar_today_outlined,
                                  t.statDaysLeft,
                                  t.daysCount(f.integer(_daysLeft(month.id)))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
                        Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.restaurant_outlined,
                    label: t.mealEntry,
                    onTap: () => context.go('/meals'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.shopping_bag_outlined,
                    label: t.bazarCost,
                    onTap: () => context.go('/bazar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ---------- আজকের ডিউটি ----------
            Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => context.push('/duty'),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      if (dutyUid != null)
                        MemberAvatar(
                            uid: dutyUid, name: nameOf(dutyUid), size: 44)
                      else
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: cs.surfaceContainerHighest,
                          child: const Icon(Icons.shopping_bag_outlined),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.todayBazarDuty,
                                style: TextStyle(
                                    fontSize: 11, color: cs.onSurfaceVariant)),
                            const SizedBox(height: 2),
                            Text(dutyLine ?? t.noDuty,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ---------- কার কত পাওনা ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.hisabStatus,
                            style: TextStyle(
                                fontSize: 11, color: cs.onSurfaceVariant)),
                        Text(t.whoGetsHow,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/hisab'),
                    child: Text(t.details,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppPalette.seed)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < summary.members.length; i++) ...[
                    if (i > 0)
                      Divider(
                          height: 1,
                          indent: 14,
                          endIndent: 14,
                          color: cs.outlineVariant.withValues(alpha: 0.5)),
                    _PersonRow(
                      uid: summary.members[i].uid,
                      name: nameOf(summary.members[i].uid),
                      mealsText:
                          t.mealsCount(f.integer(summary.members[i].meals)),
                      net: summary.members[i].net,
                      amountText: f.money(summary.members[i].net.abs()),
                      getLabel: t.willGetLabel,
                      payLabel: t.mustPayLabel,
                      evenLabel: t.settledEven,
                      gain: money.gain,
                      owe: money.owe,
                    ),
                  ],
                ],
              ),
            ),
                        const SizedBox(height: 14),
            _SettleCard(
              title: t.settleUpTitle,
              subtitle: t.settleUpSub,
              onTap: () => context.push('/hisab'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.uid,
    required this.name,
    required this.mealsText,
    required this.net,
    required this.amountText,
    required this.getLabel,
    required this.payLabel,
    required this.evenLabel,
    required this.gain,
    required this.owe,
  });

  final String uid, name, mealsText, amountText;
  final String getLabel, payLabel, evenLabel;
  final int net;
  final Color gain, owe;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = net > 0 ? gain : owe;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          MemberAvatar(uid: uid, name: name, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                Text(mealsText,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          if (net == 0)
            Text(evenLabel,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant))
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(net > 0 ? getLabel : payLabel,
                    style: TextStyle(fontSize: 11, color: c)),
                Text(amountText,
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800, color: c)),
              ],
            ),
        ],
      ),
    );
  }
}
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppPalette.seed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: AppPalette.seed),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettleCard extends StatelessWidget {
  const _SettleCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: cs.primaryContainer.withValues(alpha: 0.45),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color:  AppPalette.seed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
