import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'product_picker.dart';
import 'products.dart';
import '../../core/dates/app_dates.dart';
import '../../core/format/app_format.dart';
import '../../core/l10n/error_text.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/amount_parser.dart';
import '../../core/utils/duty_utils.dart';
import '../../core/widgets/month_selector.dart';
import '../../data/models/bazar_entry.dart';
import '../../data/models/month_doc.dart';

// ---------- সাজানো: তারিখ, তারপর এন্ট্রি দেওয়ার ক্রম ----------
int _ts(BazarEntry e) {
  final dynamic c = e.createdAt;
  return c is DateTime ? c.millisecondsSinceEpoch : 0;
}

int _cmp(BazarEntry a, BazarEntry b) {
  final c = a.date.compareTo(b.date);
  if (c != 0) return c;
  final t = _ts(a).compareTo(_ts(b));
  if (t != 0) return t;
  if (a.id.length != b.id.length) return a.id.length.compareTo(b.id.length);
  return a.id.compareTo(b.id);
}

String _short(AppFormat f, DateTime d) =>
    f.digits(DateFormat('d MMM', f.languageCode).format(d));

String _monthShort(AppFormat f, DateTime d) =>
    f.digits(DateFormat.MMM(f.languageCode).format(d));

class BazarScreen extends ConsumerStatefulWidget {
  const BazarScreen({super.key});

  @override
  ConsumerState<BazarScreen> createState() => _BazarScreenState();
}

class _BazarScreenState extends ConsumerState<BazarScreen> {
  bool _sheetMode = false;

  Future<void> _delete(String monthId, BazarEntry e) async {
    final t = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(bazarRepositoryProvider);
    final messId = ref.read(messIdProvider);
    final actor = ref.read(actorProvider);
    try {
      await repo.softDelete(messId, monthId, e.id, actor);
    } catch (err) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(repoErrorText(t, err))));
      return;
    }
    messenger.clearSnackBars();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(t.bazarDeleted),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: t.undo,
          onPressed: () =>
              repo.restore(messId, monthId, e.id, actor).catchError((_) {}),
        ),
      ),
    );
  
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final month = ref.watch(selectedMonthProvider).value;
    final monthId = ref.watch(selectedMonthIdProvider);
    final all = ref.watch(monthBazarProvider).value ?? const <BazarEntry>[];
    final entries = all.where((e) => !e.deleted).toList()..sort(_cmp);
    final trashCount = all.where((e) => e.deleted).length;
    final Map<String, String> names = {
      for (final m in ref.watch(membersProvider).value ?? const [])
        m.uid: m.name,
    };
    final editable = month != null && month.isOpen;
    final total = entries.fold<int>(0, (s, e) => s + e.amountPaisa);
    final byBuyer = <String, int>{};
    for (final e in entries) {
      byBuyer[e.buyerUid] = (byBuyer[e.buyerUid] ?? 0) + e.amountPaisa;
    }

    // বেশি থেকে কম ক্রমে সাজানো, breakdown ও shares একই ক্রমে
    final sortedBuyers = byBuyer.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final breakdown = [
      for (final x in sortedBuyers)
        MapEntry(names[x.key] ?? x.key, f.money(x.value, trimZero: true)),
    ];

    final shares = [for (final x in sortedBuyers) x.value.toDouble()];
    // অ্যাভাটারের সাথে একই রঙ (uid অনুযায়ী)
    final colors = [for (final x in sortedBuyers) AppPalette.avatar(x.key)];
    Widget iconBtn(
      IconData icon,
      String tip,
      VoidCallback? onTap, {
      int badge = 0,
    }) {
      return Tooltip(
        message: tip,
        child: Material(
          color: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Badge(
                  isLabelVisible: badge > 0,
                  label: Text(f.integer(badge)),
                  offset: const Offset(6, -6),
                  child: Icon(icon, size: 22),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget content;
    if (month == null) {
      content = Center(child: Text(t.noMonthStarted));
    } else if (_sheetMode) {
      content = _SheetView(
        month: month,
        entries: entries,
        names: names,
        total: total,
        editable: editable,
      );
    } else {
      content = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _SummaryCard(
            label: t.totalBazarLabel,
            total: f.money(total),
            breakdown: breakdown,
            shares: shares,
            colors: colors,
            left: t.entriesCount(f.integer(entries.length)),
            right: entries.isEmpty
                ? ''
                : t.lastEntry(
                    _short(f, AppDates.parseDayId(entries.last.date)),
                  ),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Center(child: Text(t.noBazar)),
            )
          else
            for (final e in entries)
              Dismissible(
                key: ValueKey(e.id),
                direction: editable
                    ? DismissDirection.endToStart
                    : DismissDirection.none,
                background: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: AlignmentDirectional.centerEnd,
                  color: cs.errorContainer,
                  child: Icon(Icons.delete_outline, color: cs.onErrorContainer),
                ),
                onDismissed: (_) => _delete(monthId, e),
                child: _EntryRow(
                  entry: e,
                  date: AppDates.parseDayId(e.date),
                  title: e.items.isEmpty ? (names[e.buyerUid] ?? '') : e.items,
                  subtitle: t.boughtBy(names[e.buyerUid] ?? e.buyerUid),
                  amount: f.money(e.amountPaisa),
                  f: f,
                  onTap: editable ? () => _openSheet(context, entry: e) : null,
                ),
              ),
        ],
      );
    }

    return Scaffold(
      floatingActionButton: editable && !_sheetMode
          ? FloatingActionButton.extended(
              backgroundColor: AppPalette.seed,
              foregroundColor: Colors.white,
              onPressed: () => _openSheet(context),
              icon: const Icon(Icons.add),
              label: Text(t.addBazar),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MonthSelector(
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          t.bazarCost,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  iconBtn(
                    _sheetMode
                        ? Icons.view_list_rounded
                        : Icons.table_chart_outlined,
                    _sheetMode ? t.viewList : t.viewSheet,
                    month == null
                        ? null
                        : () => setState(() => _sheetMode = !_sheetMode),
                  ),
                  const SizedBox(width: 8),
                  iconBtn(
                    Icons.delete_outline,
                    t.trash,
                    month == null ? null : () => _openTrash(context, monthId),
                    badge: trashCount,
                  ),
                ],
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.total,
    required this.breakdown,
    required this.left,
    required this.right,
    this.shares = const [],
    this.colors = const [],
  });

  final String label, total, left, right;
  final List<MapEntry<String, String>> breakdown;
  final List<double> shares;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    Color colorAt(int i) => i < colors.length ? colors[i] : cs.primary;
    final hasBar =
        shares.length == breakdown.length && shares.any((s) => s > 0);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [cs.surfaceContainerHighest, cs.surfaceContainerHigh]
              : [
                  cs.primaryContainer.withValues(alpha: 0.75),
                  cs.primaryContainer.withValues(alpha: 0.35),
                ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cs.primary.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: icon + label + entry chip ──
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.shopping_basket_rounded,
                  size: 18,
                  color: cs.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: dark ? 0.3 : 0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  left,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Total ──
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              total,
              style: TextStyle(
                fontSize: 36,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
          ),

          // ── Stacked share bar ──
          if (hasBar) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    for (int i = 0; i < shares.length; i++)
                      if (shares[i] > 0)
                        Expanded(
                          flex: (shares[i] * 1000).round().clamp(1, 1 << 30),
                          child: Container(
                            margin: EdgeInsets.only(
                              right: i == shares.length - 1 ? 0 : 2,
                            ),
                            color: colorAt(i),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],

          // ── Legend (2 columns) ──
          if (breakdown.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              runSpacing: 8,
              children: [
                for (int i = 0; i < breakdown.length; i++)
                  FractionallySizedBox(
                    widthFactor: breakdown.length == 1 ? 1 : 0.5,
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: (i.isEven && breakdown.length > 1) ? 10 : 0,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: colorAt(i),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              breakdown[i].key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            breakdown[i].value,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],

          // ── Footer ──
          if (right.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: cs.onSurface.withValues(alpha: 0.1)),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.event_rounded, size: 14, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  right,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.entry,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.f,
    required this.onTap,
  });

  final BazarEntry entry;
  final DateTime date;
  final String title, subtitle, amount;
  final AppFormat f;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: cs.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      f.integer(date.day),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _monthShort(f, date),
                      style: TextStyle(
                        fontSize: 10,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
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
              const SizedBox(width: 8),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// শিট ভিউ: তারিখ | নাম | টাকা (Excel-এর মতো)
class _SheetView extends ConsumerWidget {
  const _SheetView({
    required this.month,
    required this.entries,
    required this.names,
    required this.total,
    required this.editable,
  });

  final MonthDoc month;
  final List<BazarEntry> entries;
  final Map<String, String> names;
  final int total;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final days = AppDates.daysOfMonth(month.id);
    final now = DateTime.now();

    final byDay = <String, List<BazarEntry>>{};
    for (final e in entries) {
      byDay.putIfAbsent(e.date, () => []).add(e);
    }

    const head = TextStyle(fontSize: 12, fontWeight: FontWeight.w800);
    final line = BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5));

    Widget cell(
      Widget child, {
      VoidCallback? onTap,
      Alignment align = Alignment.centerLeft,
      double h = 46,
    }) => InkWell(
      onTap: onTap,
      child: Container(
        height: h,
        alignment: align,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: child,
      ),
    );

    final rows = <TableRow>[
      TableRow(
        decoration: BoxDecoration(
          color: cs.primaryContainer.withValues(alpha: 0.7),
        ),
        children: [
          cell(Text(t.date, style: head)),
          cell(Text(t.colMember, style: head)),
          cell(Text(t.amount, style: head), align: Alignment.centerRight),
        ],
      ),
      for (final d in days)
        () {
          final key = AppDates.dayId(d);
          final list = byDay[key] ?? const <BazarEntry>[];
          final sum = list.fold<int>(0, (s, e) => s + e.amountPaisa);
          final isToday = AppDates.isSameDay(d, now);
          final buyers = <String>{
            for (final e in list) names[e.buyerUid] ?? e.buyerUid,
          }.join(', ');
          final dutyUid = dutyUidFor(month, key);
          final dutyName = dutyUid == null ? '' : (names[dutyUid] ?? dutyUid);
          final onTap = editable
              ? () => _openSheet(context, initialDate: d)
              : null;

          return TableRow(
            decoration: BoxDecoration(
              color: isToday
                  ? cs.primary.withValues(alpha: 0.12)
                  : (list.isNotEmpty
                        ? AppPalette.seed.withValues(alpha: 0.05)
                        : null),
            ),
            children: [
              cell(
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        f.integer(d.day),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _monthShort(f, d),
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                onTap: onTap,
              ),
              cell(
                Text(
                  list.isNotEmpty ? buyers : dutyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: list.isNotEmpty
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: list.isNotEmpty
                        ? cs.onSurface
                        : cs.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                ),
                onTap: onTap,
              ),
              cell(
                Text(
                  list.isEmpty
                      ? '·'
                      : f.money(sum, symbol: false, trimZero: true),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: list.isEmpty ? cs.outlineVariant : cs.onSurface,
                  ),
                ),
                align: Alignment.centerRight,
                onTap: onTap,
              ),
            ],
          );
        }(),
      TableRow(
        decoration: BoxDecoration(
          color: AppPalette.seed.withValues(alpha: 0.14),
        ),
        children: [
          cell(const SizedBox()),
          cell(Text(t.totalBazarLabel, style: head)),
          cell(
            Text(
              f.money(total, trimZero: true),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            align: Alignment.centerRight,
          ),
        ],
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Table(
            columnWidths: const {
              0: FixedColumnWidth(92),
              1: FlexColumnWidth(),
              2: FixedColumnWidth(96),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: line),
            children: rows,
          ),
        ),
      ],
    );
  }
}

// =====================================================================
// ট্র্যাশ
void _openTrash(BuildContext context, String monthId) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TrashSheet(monthId: monthId),
  );
}

class _TrashSheet extends ConsumerWidget {
  const _TrashSheet({required this.monthId});
  final String monthId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final names = {
      for (final m in ref.watch(membersProvider).value ?? const [])
        m.uid: m.name,
    };
    final deleted =
        (ref.watch(monthBazarProvider).value ?? const <BazarEntry>[])
            .where((e) => e.deleted)
            .toList()
          ..sort(_cmp);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              t.trash,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          if (deleted.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(child: Text(t.trashEmpty)),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final e in deleted)
                    ListTile(
                      title: Text(
                        e.items.isEmpty ? (names[e.buyerUid] ?? '') : e.items,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${f.dayLabel(AppDates.parseDayId(e.date))} • '
                        '${names[e.buyerUid] ?? e.buyerUid} • ${f.money(e.amountPaisa)}',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                      trailing: TextButton.icon(
                        icon: const Icon(Icons.restore),
                        label: Text(t.restore),
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await ref
                                .read(bazarRepositoryProvider)
                                .restore(
                                  ref.read(messIdProvider),
                                  monthId,
                                  e.id,
                                  ref.read(actorProvider),
                                );
                          } catch (err) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(repoErrorText(t, err))),
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// =====================================================================
// যোগ/এডিট শিট
void _openSheet(
  BuildContext context, {
  BazarEntry? entry,
  DateTime? initialDate,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BazarSheet(entry: entry, initialDate: initialDate),
  );
}

class _BazarSheet extends ConsumerStatefulWidget {
  const _BazarSheet({this.entry, this.initialDate});
  final BazarEntry? entry;
  final DateTime? initialDate;

  @override
  ConsumerState<_BazarSheet> createState() => _BazarSheetState();
}

class _BazarSheetState extends ConsumerState<_BazarSheet> {
  late final MonthDoc _month;
  late DateTime _date;
  late String _buyer;
  bool _buyerTouched = false;
  bool _amountError = false;
  final _amount = TextEditingController();
  final _items = TextEditingController();

  @override
  void initState() {
    super.initState();
    _month = ref.read(selectedMonthProvider).value!;
    final days = AppDates.daysOfMonth(_month.id);
    final e = widget.entry;
    if (e != null) {
      _date = AppDates.parseDayId(e.date);
      _buyer = e.buyerUid;
      _buyerTouched = true;
      _amount.text = paisaToPlain(e.amountPaisa);
      _items.text = e.items;
    } else {
      final now = DateTime.now();
      _date =
          widget.initialDate ??
          days.firstWhere(
            (d) => AppDates.isSameDay(d, now),
            orElse: () => days.first,
          );
      _buyer =
          dutyUidFor(_month, AppDates.dayId(_date)) ??
          _month.participantUids.first;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _items.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final days = AppDates.daysOfMonth(_month.id);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: days.first,
      lastDate: days.last,
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      if (!_buyerTouched) {
        _buyer = dutyUidFor(_month, AppDates.dayId(picked)) ?? _buyer;
      }
    });
  }

  Future<void> _pickProducts() async {
    final lang = Localizations.localeOf(context).languageCode;
    final tokens = _items.text
        .split(RegExp(r'[,،]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty);

    final initial = <String>{};
    final custom = <String>[]; // নিজে টাইপ করা, ক্যাটালগে নেই
    for (final tk in tokens) {
      final p = productByName(tk);
      p != null ? initial.add(p.id) : custom.add(tk);
    }

    final result = await showProductPicker(context, initial: initial);
    if (result == null || !mounted) return;

    final names = [for (final id in result) productById(id).name(lang)];
    setState(() => _items.text = [...custom, ...names].join(', '));
  }

  Future<void> _save() async {
    final t = AppL10n.of(context);
    final paisa = parseTakaToPaisa(_amount.text);
    if (paisa == null) {
      setState(() => _amountError = true);
      return;
    }
    final repo = ref.read(bazarRepositoryProvider);
    final messId = ref.read(messIdProvider);
    final actor = ref.read(actorProvider);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final e = widget.entry;
      if (e == null) {
        await repo.add(
          messId: messId,
          monthId: _month.id,
          date: AppDates.dayId(_date),
          buyerUid: _buyer,
          amountPaisa: paisa,
          items: _items.text,
          actor: actor,
        );
      } else {
        await repo.update(
          messId: messId,
          monthId: _month.id,
          entry: e.copyWith(
            date: AppDates.dayId(_date),
            buyerUid: _buyer,
            amountPaisa: paisa,
            items: _items.text,
          ),
          actor: actor,
        );
      }
      nav.pop();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.errGeneric)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final names = {
      for (final m in ref.watch(membersProvider).value ?? const [])
        m.uid: m.name,
    };
    final bottomSpace = math.max(
      MediaQuery.viewInsetsOf(context).bottom,
      MediaQuery.viewPaddingOf(context).bottom,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomSpace),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.entry == null ? t.addBazar : t.editBazar,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text('${t.date}: ${f.date(_date)}'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(_buyer),
            initialValue: _buyer,
            decoration: InputDecoration(labelText: t.buyer),
            items: [
              for (final u in _month.participantUids)
                DropdownMenuItem(value: u, child: Text(names[u] ?? u)),
            ],
            onChanged: (v) => setState(() {
              _buyer = v ?? _buyer;
              _buyerTouched = true;
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: t.amount,
              prefixText: '৳ ',
              errorText: _amountError ? t.invalidAmount : null,
            ),
            onChanged: (_) {
              if (_amountError) setState(() => _amountError = false);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _items,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(labelText: t.items),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickProducts,
            icon: const Icon(Icons.add_shopping_cart, size: 18),
            label: Text(t.pickProducts),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(t.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(onPressed: _save, child: Text(t.save)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
