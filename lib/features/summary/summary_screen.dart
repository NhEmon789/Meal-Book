import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/dates/app_dates.dart';
import '../../core/format/app_format.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/month_selector.dart';
import 'month_summary.dart';
import 'settle_actions.dart';
import 'summary_providers.dart';

String _netLine(AppL10n t, AppFormat f, int net) {
  if (net > 0) return t.willGet(f.money(net));
  if (net < 0) return t.mustPay(f.money(-net));
  return t.settledEven;
}

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final money = Theme.of(context).extension<MoneyColors>()!;
    final month = ref.watch(selectedMonthProvider).value;
    final summary = ref.watch(summaryProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final names = {
      for (final m in ref.watch(membersProvider).value ?? const [])
        m.uid: m.name,
    };
    String nameOf(String u) => names[u] ?? u;

    Future<void> share(MonthSummary s) async {
      final b = StringBuffer()
        ..writeln(t.shareTitle(f.monthYear(AppDates.parseMonthId(month!.id))))
        ..writeln(
          '${t.mealRate}: ${f.number(s.rateTaka)} '
          '(${month.isOpen ? t.provisional : t.finalRate})',
        )
        ..writeln('${t.bazarCost}: ${f.money(s.totalBazarPaisa)}')
        ..writeln('${t.totalMeals}: ${f.integer(s.totalMeals)}')
        ..writeln();
      for (final m in s.members) {
        b.writeln(
          '${nameOf(m.uid)} (${f.integer(m.meals)}): ${_netLine(t, f, m.net)}',
        );
      }
      if (s.transfers.isNotEmpty) {
        b
          ..writeln()
          ..writeln(t.whoPaysWhom);
        for (final x in s.transfers) {
          b.writeln(
            t.payLine(
              nameOf(x.fromUid),
              nameOf(x.toUid),
              f.money(x.amountPaisa),
            ),
          );
        }
      }
      await SharePlus.instance.share(ShareParams(text: b.toString()));
    }

    final appBar = AppBar(
      title: Text(
        t.monthHisab,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      actions: [
        if (summary != null)
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: t.share,
            onPressed: () => share(summary),
          ),
      ],
    );

    if (month == null || summary == null) {
      return Scaffold(
        appBar: appBar,
        body: Center(child: Text(t.noMonthStarted)),
      );
    }

    // ---------- টেবিল ----------
   const rowH = 48.0;
    const head = TextStyle(fontSize: 11, fontWeight: FontWeight.w700);
    final line = BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5));
    final widths = <int, TableColumnWidth>{
      0: const FlexColumnWidth(2.3),
      1: const FixedColumnWidth(30),
      2: const FlexColumnWidth(1.5),
      3: const FlexColumnWidth(1.5),
      4: const FlexColumnWidth(1.9),
    };

    Widget cell(
      Widget child, {
      Alignment align = Alignment.center,
      double h = rowH,
    }) => Container(
      height: h,
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: child,
    );

    Widget fit(
      String s, {
      TextStyle? style,
      Alignment align = Alignment.center,
    }) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align,
      child: Text(s, style: style ?? const TextStyle(fontSize: 12)),
    );

    Widget netCell(int net) {
      if (net == 0) {
        return cell(
          fit(
            t.settledEven,
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
          ),
        );
      }
      final c = net > 0 ? money.gain : money.owe;
      return cell(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            fit(
              '${net > 0 ? '+' : '−'}${f.money(net.abs())}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: c,
              ),
            ),
            Text(
              net > 0 ? t.willGetLabel : t.mustPayLabel,
              style: TextStyle(fontSize: 10, color: c),
            ),
          ],
        ),
      );
    }

    final table = Table(
      columnWidths: widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(horizontalInside: line),
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.6),
          ),
          children: [
            cell(
              fit(t.colMember, style: head, align: Alignment.centerLeft),
              align: Alignment.centerLeft,
              h: 42,
            ),
            cell(fit(t.colMeals, style: head), h: 42),
            cell(fit(t.colSpent, style: head), h: 42),
            cell(fit(t.colMealCost, style: head), h: 42),
            cell(fit(t.colNet, style: head), h: 42),
          ],
        ),
        for (final m in summary.members)
          TableRow(
            children: [
              cell(
                Row(
                  children: [
                    MemberAvatar(uid: m.uid, name: nameOf(m.uid), size: 22),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        nameOf(m.uid),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                align: Alignment.centerLeft,
              ),
              cell(
                fit(
                  f.integer(m.meals),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              cell(fit(f.money(m.spentPaisa, symbol: false, trimZero: true))),
              cell(fit(f.money(m.costPaisa, symbol: false, trimZero: true))),
              netCell(m.net),
            ],
          ),
        TableRow(
          decoration: BoxDecoration(
            color: AppPalette.seed.withValues(alpha: 0.10),
          ),
          children: [
            cell(
              fit(t.totalRow, style: head, align: Alignment.centerLeft),
              align: Alignment.centerLeft,
              h: 44,
            ),
            cell(
              fit(
                f.integer(summary.totalMeals),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              h: 44,
            ),
            cell(
              fit(
                f.money(summary.totalBazarPaisa, symbol: false),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              h: 44,
            ),
            cell(
              fit(
                f.money(summary.totalBazarPaisa, symbol: false),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              h: 44,
            ),
            cell(const SizedBox(), h: 44),
          ],
        ),
      ],
    );

    // ---------- লেনদেন ----------
    Widget transferCard(int i, SettleTransfer x) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              child: Text(
                f.integer(i + 1),
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Row(
                children: [
                  MemberAvatar(
                    uid: x.fromUid,
                    name: nameOf(x.fromUid),
                    size: 30,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      nameOf(x.fromUid),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  MemberAvatar(uid: x.toUid, name: nameOf(x.toUid), size: 30),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      nameOf(x.toUid),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              f.money(x.amountPaisa),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: appBar,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          28 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: MonthSelector(
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 10),

          // ---- রেট কার্ড ----
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 20),
            decoration: BoxDecoration(
              color: AppPalette.seed.withValues(alpha: dark ? 0.2 : 0.10),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.gold.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      month.isOpen ? t.provisional : t.finalRate,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppPalette.seed,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  t.ratePerMeal,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  '৳${f.number(summary.rateTaka)}',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: AppPalette.seed,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${f.money(summary.totalBazarPaisa)} ÷ '
                  '${f.integer(summary.totalMeals)} ${t.colMeals}',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---- টেবিল ----
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: table,
          ),
          const SizedBox(height: 22),

          // ---- কে কাকে দেবেন ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.settleTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  summary.transfers.isEmpty
                      ? t.noTransfers
                      : t.transfersCount(f.integer(summary.transfers.length)),
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < summary.transfers.length; i++)
            transferCard(i, summary.transfers[i]),
          const SizedBox(height: 8),

          

          if (isAdmin) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => toggleSettle(context, ref, month),
              icon: Icon(month.isOpen ? Icons.lock_outline : Icons.lock_open),
              label: Text(month.isOpen ? t.settleMonth : t.reopenMonth),
            ),
          ],
        ],
      ),
    );
  }
}
