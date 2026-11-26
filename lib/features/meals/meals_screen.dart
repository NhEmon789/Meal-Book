import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/dates/app_dates.dart';
import '../../core/format/app_format.dart';
import '../../core/l10n/error_text.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/month_selector.dart';
import '../../data/models/meal_day.dart';
import '../../data/models/month_doc.dart';
import '../summary/summary_providers.dart';

bool _same(MealEntry a, MealEntry b) =>
    a.l == b.l && a.lg == b.lg && a.d == b.d && a.dg == b.dg;

String _weekday(AppFormat f, DateTime d) =>
    f.digits(DateFormat.E(f.languageCode).format(d));

/// হেডার ও প্রতিটি সারি একই প্রস্থ ব্যবহার করে, তাই লেবেল ও টিক এক লাইনে থাকে।
const double _boxSize = 42;
const double _boxGap = 8;
const double _guestW = 64;

class MealsScreen extends ConsumerStatefulWidget {
  const MealsScreen({super.key});

  @override
  ConsumerState<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends ConsumerState<MealsScreen> {
  double _stripItem = 64;

  bool _sheetMode = false;
  DateTime _selected = DateTime.now();
  final Map<String, MealEntry> _draft = {};
  String? _draftKey;
  String? _centeredFor;
  final _strip = ScrollController();

  @override
  void dispose() {
    _strip.dispose();
    super.dispose();
  }

  // ---------- ডেটা হেল্পার ----------
  Map<String, MealEntry> _savedEntries(String dateKey) {
    for (final d in ref.read(monthMealsProvider).value ?? const <MealDay>[]) {
      if (d.date == dateKey) return d.entries;
    }
    return const <String, MealEntry>{};
  }

  Future<bool> _write(
    String monthId,
    String dateKey,
    Map<String, MealEntry> changes,
  ) async {
    final t = AppL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(mealRepositoryProvider);
    final messId = ref.read(messIdProvider);
    final actor = ref.read(actorProvider);
    try {
      for (final e in changes.entries) {
        await repo.setMeal(
          messId: messId,
          monthId: monthId,
          date: dateKey,
          memberUid: e.key,
          entry: e.value,
          actor: actor,
        );
      }
      return true;
    } catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(repoErrorText(t, e))));
      return false;
    }
  }

  Future<bool> _save() async {
    final monthId = ref.read(selectedMonthIdProvider);
    final dateKey = AppDates.dayId(_selected);
    final saved = _savedEntries(dateKey);
    final changes = {
      for (final e in _draft.entries)
        if (!_same(e.value, saved[e.key] ?? const MealEntry())) e.key: e.value,
    };
    if (changes.isNotEmpty) {
      if (!await _write(monthId, dateKey, changes)) return false;
    }
    if (!mounted) return true;
    setState(_draft.clear);
    if (changes.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(AppL10n.of(context).mealsSaved)));
    }
    return true;
  }

  Future<void> _selectDay(DateTime d) async {
    if (AppDates.isSameDay(d, _selected)) return;
    if (!await _save() || !mounted) return;
    setState(() => _selected = d);
  }

  void _openDayFromSheet(DateTime d) {
    setState(() {
      _selected = d;
      _sheetMode = false;
      _centeredFor = null;
    });
  }

  Future<void> _toggleView() async {
    if (!await _save() || !mounted) return;
    setState(() {
      _sheetMode = !_sheetMode;
      _centeredFor = null;
    });
  }

  Future<void> _editCell(DateTime d, String uid, String name) async {
    final f = ref.read(formatProvider);
    final monthId = ref.read(selectedMonthIdProvider);
    final dateKey = AppDates.dayId(d);
    final cur = _savedEntries(dateKey)[uid] ?? const MealEntry();
    final res = await showMealEditSheet(
      context,
      title: name,
      subtitle: f.dayLabel(d),
      initial: cur,
    );
    if (res == null || !mounted || _same(res, cur)) return;
    await _write(monthId, dateKey, {uid: res});
  }

  void _centerStrip(int index, {required bool animate}) {
    if (!_strip.hasClients) return;
    final pos = _strip.position;
    final target =
        (index * _stripItem - (pos.viewportDimension - _stripItem) / 2).clamp(
          0.0,
          pos.maxScrollExtent,
        );
    if (animate) {
      _strip.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _strip.jumpTo(target);
    }
  }

  // ---------- build ----------
  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final monthId = ref.watch(selectedMonthIdProvider);
    final monthAsync = ref.watch(selectedMonthProvider);
    final month = monthAsync.value;
    final meals = ref.watch(monthMealsProvider).value ?? const <MealDay>[];
    final members = ref.watch(membersProvider).value ?? const [];
    final names = {for (final m in members) m.uid: m.name};
    final byDate = {for (final d in meals) d.date: d};

    _stripItem = (MediaQuery.sizeOf(context).width - 16) / 5;

    final days = AppDates.daysOfMonth(monthId);
    if (!days.any((d) => AppDates.isSameDay(d, _selected))) {
      final now = DateTime.now();
      _selected = days.firstWhere(
        (d) => AppDates.isSameDay(d, now),
        orElse: () => days.first,
      );
    }
    final key = '$monthId|${AppDates.dayId(_selected)}';
    if (_draftKey != key) {
      _draft.clear();
      _draftKey = key;
    }

    Widget content;
    if (month == null) {
      content = Center(
        child: monthAsync.isLoading
            ? const CircularProgressIndicator()
            : Text(t.noMonthStarted),
      );
    } else {
      content = Column(
        children: [
          if (!month.isOpen) _SettledBanner(text: t.monthSettledNote),
          Expanded(
            child: _sheetMode
                ? _SheetView(
                    month: month,
                    monthId: monthId,
                    byDate: byDate,
                    names: names,
                    onOpenDay: _openDayFromSheet,
                    onEditCell: (d, uid) =>
                        _editCell(d, uid, names[uid] ?? uid),
                  )
                : _dayView(t, f, month, monthId, byDate, names, days),
          ),
        ],
      );
    }

    return Scaffold(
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
                          t.mealEntry,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: _sheetMode ? t.viewDay : t.viewSheet,
                    child: Material(
                      color: cs.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: cs.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: InkWell(
                        customBorder: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onTap: month == null ? null : _toggleView,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            _sheetMode
                                ? Icons.view_day_outlined
                                : Icons.calendar_month_outlined,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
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

  Widget _dayView(
    AppL10n t,
    AppFormat f,
    MonthDoc month,
    String monthId,
    Map<String, MealDay> byDate,
    Map<String, String> names,
    List<DateTime> days,
  ) {
    final dateKey = AppDates.dayId(_selected);
    final saved = byDate[dateKey]?.entries ?? const <String, MealEntry>{};
    MealEntry entryOf(String uid) =>
        _draft[uid] ?? saved[uid] ?? const MealEntry();
    final editable = month.isOpen;
    final uids = month.participantUids;
    final total = uids.fold<int>(0, (s, u) => s + entryOf(u).total);
    final dirty = _draft.entries.any(
      (e) => !_same(e.value, saved[e.key] ?? const MealEntry()),
    );
    final cs = Theme.of(context).colorScheme;

    void setDraft(String uid, MealEntry e) => setState(() => _draft[uid] = e);

    final centerKey = '$monthId|$dateKey';
    if (_centeredFor != centerKey) {
      final first = _centeredFor == null;
      _centeredFor = centerKey;
      final index = days.indexWhere((d) => AppDates.isSameDay(d, _selected));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _centerStrip(index, animate: !first);
      });
    }

    final labelStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: cs.onSurfaceVariant,
    );

    Widget headLabel(String s) => SizedBox(
      width: _boxSize,
      child: Center(child: Text(s, style: labelStyle, maxLines: 1)),
    );

    return Column(
      children: [
        _DayStrip(
          days: days,
          selected: _selected,
          controller: _strip,
          f: f,
          itemExtent: _stripItem,
          hasMeals: (d) => (byDate[AppDates.dayId(d)]?.totalMeals ?? 0) > 0,
          onSelect: _selectDay,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: editable
                      ? () => setState(() {
                          for (final u in uids) {
                            _draft[u] = entryOf(u).copyWith(l: 1, d: 1);
                          }
                        })
                      : null,
                  icon: const Icon(Icons.done_all, size: 18),
                  label: Text(
                    t.allPresent,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(t.colMember, style: labelStyle)),
                          headLabel(t.lunch),
                          const SizedBox(width: _boxGap),
                          headLabel(t.dinner),
                          const SizedBox(width: _guestW),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (var i = 0; i < uids.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: cs.outlineVariant.withValues(alpha: 0.5),
                          ),
                        _MemberTile(
                          uid: uids[i],
                          name: names[uids[i]] ?? uids[i],
                          entry: entryOf(uids[i]),
                          editable: editable,
                          guestsLabel: t.guestsCount(
                            f.integer(
                              entryOf(uids[i]).lg + entryOf(uids[i]).dg,
                            ),
                          ),
                          addGuestLabel: t.addGuestShort,
                          onLunch: () => setDraft(
                            uids[i],
                            entryOf(
                              uids[i],
                            ).copyWith(l: entryOf(uids[i]).l == 1 ? 0 : 1),
                          ),
                          onDinner: () => setDraft(
                            uids[i],
                            entryOf(
                              uids[i],
                            ).copyWith(d: entryOf(uids[i]).d == 1 ? 0 : 1),
                          ),
                          onGuest: () async {
                            final res = await showMealEditSheet(
                              context,
                              title: names[uids[i]] ?? uids[i],
                              subtitle: f.dayLabel(_selected),
                              initial: entryOf(uids[i]),
                            );
                            if (res != null && mounted) setDraft(uids[i], res);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          label: t.dayTotalMeals,
          total: f.integer(total),
          saveLabel: t.saveMeals,
          enabled: editable && dirty,
          onSave: _save,
        ),
      ],
    );
  }
}

// =====================================================================
class _SettledBanner extends StatelessWidget {
  const _SettledBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: cs.onSecondaryContainer),
      ),
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.days,
    required this.selected,
    required this.controller,
    required this.f,
    required this.itemExtent,
    required this.hasMeals,
    required this.onSelect,
  });

  final List<DateTime> days;
  final DateTime selected;
  final ScrollController controller;
  final AppFormat f;
  final double itemExtent;
  final bool Function(DateTime) hasMeals;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    return SizedBox(
      height: 80,
      child: ListView.builder(
        controller: controller,
        scrollDirection: Axis.horizontal,
        itemExtent: itemExtent,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: days.length,
        itemBuilder: (context, i) {
          final d = days[i];
          final sel = AppDates.isSameDay(d, selected);
          final today = AppDates.isSameDay(d, now);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: sel ? AppPalette.seed : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: sel
                    ? [
                        BoxShadow(
                          color: AppPalette.seed.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _weekday(f, d),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11,
                      color: sel ? Colors.white70 : cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    f.integer(d.day),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: sel
                          ? Colors.white
                          : (today
                                ? cs.primary
                                : cs.onSurface.withValues(alpha: 0.7)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasMeals(d)
                          ? (sel ? Colors.white : AppPalette.seed)
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MealBox extends StatelessWidget {
  const _MealBox({
    required this.ticked,
    required this.enabled,
    required this.onTap,
  });

  final bool ticked, enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: _boxSize,
        height: _boxSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ticked ? AppPalette.seed : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ticked ? AppPalette.seed : cs.outlineVariant,
            width: 1.5,
          ),
        ),
        child: ticked
            ? const Icon(Icons.check_rounded, size: 22, color: Colors.white)
            : null,
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.uid,
    required this.name,
    required this.entry,
    required this.editable,
    required this.guestsLabel,
    required this.addGuestLabel,
    required this.onLunch,
    required this.onDinner,
    required this.onGuest,
  });

  final String uid, name, guestsLabel, addGuestLabel;
  final MealEntry entry;
  final bool editable;
  final VoidCallback onLunch, onDinner, onGuest;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          MemberAvatar(uid: uid, name: name, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  guestsLabel,
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          _MealBox(ticked: entry.l == 1, enabled: editable, onTap: onLunch),
          const SizedBox(width: _boxGap),
          _MealBox(ticked: entry.d == 1, enabled: editable, onTap: onDinner),
          SizedBox(
            width: _guestW,
            height: 44,
            child: InkWell(
              onTap: editable ? onGuest : null,
              borderRadius: BorderRadius.circular(10),
              child: Center(
                child: Text(
                  addGuestLabel,
                  maxLines: 1,
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.label,
    required this.total,
    required this.saveLabel,
    required this.enabled,
    required this.onSave,
  });

  final String label, total, saveLabel;
  final bool enabled;
  final Future<bool> Function() onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppPalette.deep,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppPalette.deep.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  total,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: AppPalette.gold,
              foregroundColor: Colors.black87,
              disabledBackgroundColor: Colors.white24,
              disabledForegroundColor: Colors.white54,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: enabled ? () => onSave() : null,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: Text(saveLabel),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// শিট ভিউ (Excel-এর মতো)
class _SheetView extends ConsumerStatefulWidget {
  const _SheetView({
    required this.month,
    required this.monthId,
    required this.byDate,
    required this.names,
    required this.onOpenDay,
    required this.onEditCell,
  });

  final MonthDoc month;
  final String monthId;
  final Map<String, MealDay> byDate;
  final Map<String, String> names;
  final ValueChanged<DateTime> onOpenDay;
  final void Function(DateTime day, String uid) onEditCell;

  @override
  ConsumerState<_SheetView> createState() => _SheetViewState();
}

class _SheetViewState extends ConsumerState<_SheetView> {
  static const double _rowH = 44;
  final _v = ScrollController();

  @override
  void initState() {
    super.initState();
    _jumpToToday();
  }

  @override
  void didUpdateWidget(covariant _SheetView old) {
    super.didUpdateWidget(old);
    if (old.monthId != widget.monthId) _jumpToToday();
  }

  @override
  void dispose() {
    _v.dispose();
    super.dispose();
  }

  void _jumpToToday() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_v.hasClients) return;
      final now = DateTime.now();
      final days = AppDates.daysOfMonth(widget.monthId);
      final i = days.indexWhere((d) => AppDates.isSameDay(d, now));
      final target = i < 0 ? 0.0 : (i - 2) * _rowH;
      _v.jumpTo(target.clamp(0.0, _v.position.maxScrollExtent));
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final money = Theme.of(context).extension<MoneyColors>()!;
    final summary = ref.watch(summaryProvider);
    final month = widget.month;
    final names = widget.names;
    final uids = month.participantUids;
    final days = AppDates.daysOfMonth(widget.monthId);
    final now = DateTime.now();
    final editable = month.isOpen;

    const dateW = 50.0, totalW = 50.0, cellMin = 46.0;
    final minWidth = dateW + totalW + cellMin * uids.length;
    final line = BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5));
    const head = TextStyle(fontSize: 11, fontWeight: FontWeight.w700);
    final footBg = BoxDecoration(
      color: cs.primaryContainer.withValues(alpha: 0.45),
    );
    final widths = <int, TableColumnWidth>{
      0: const FixedColumnWidth(dateW),
      for (var i = 1; i <= uids.length; i++) i: const FlexColumnWidth(),
      uids.length + 1: const FixedColumnWidth(totalW),
    };
    final border = TableBorder(horizontalInside: line, verticalInside: line);

    Widget cell(Widget child, {VoidCallback? onTap}) => InkWell(
      onTap: onTap,
      child: Container(
        height: _rowH,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: child,
      ),
    );

    Widget fit(String s, {TextStyle? style}) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(s, style: style ?? const TextStyle(fontSize: 11)),
    );

    Widget netCell(int net) {
      final c = net > 0 ? money.gain : (net < 0 ? money.owe : cs.outline);
      final s = net == 0
          ? f.integer(0)
          : '${net > 0 ? '+' : '−'}${f.money(net.abs(), symbol: false)}';
      return cell(
        fit(
          s,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c),
        ),
      );
    }

    // ---------- স্থির হেডার ----------
    final headerTable = Table(
      columnWidths: widths,
      border: border,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.7),
          ),
          children: [
            cell(fit(t.date, style: head)),
            for (final u in uids) cell(fit(names[u] ?? u, style: head)),
            cell(
              Text(
                t.totalMeals,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: head.copyWith(fontSize: 10),
              ),
            ),
          ],
        ),
      ],
    );

    // ---------- স্ক্রল হওয়া অংশ ----------
    final bodyTable = Table(
      columnWidths: widths,
      border: border,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final d in days)
          () {
            final day = widget.byDate[AppDates.dayId(d)];
            final isToday = AppDates.isSameDay(d, now);
            final dayTotal = uids.fold<int>(
              0,
              (s, u) => s + (day?.entries[u]?.total ?? 0),
            );
            return TableRow(
              decoration: isToday
                  ? BoxDecoration(color: cs.primary.withValues(alpha: 0.12))
                  : null,
              children: [
                cell(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        f.integer(d.day),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      fit(
                        _weekday(f, d),
                        style: TextStyle(
                          fontSize: 10,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => widget.onOpenDay(d),
                ),
                for (final u in uids)
                  () {
                    final n = day?.entries[u]?.total ?? 0;
                    return cell(
                      n > 0
                          ? Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppPalette.seed.withValues(
                                  alpha: n >= 2 ? 0.2 : 0.1,
                                ),
                              ),
                              child: Text(
                                f.integer(n),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppPalette.seed,
                                ),
                              ),
                            )
                          : Text(
                              '·',
                              style: TextStyle(color: cs.outlineVariant),
                            ),
                      onTap: editable ? () => widget.onEditCell(d, u) : null,
                    );
                  }(),
                cell(
                  Text(
                    dayTotal > 0 ? f.integer(dayTotal) : '',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            );
          }(),
        TableRow(
          decoration: footBg,
          children: [
            cell(fit(t.colMeals, style: head)),
            for (final u in uids)
              cell(
                fit(
                  f.integer(summary?.of(u)?.meals ?? 0),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            cell(
              fit(
                f.integer(summary?.totalMeals ?? 0),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        TableRow(
          decoration: footBg,
          children: [
            cell(fit(t.colCost, style: head)),
            for (final u in uids)
              cell(fit(f.money(summary?.of(u)?.costPaisa ?? 0, symbol: false))),
            cell(fit(f.money(summary?.totalBazarPaisa ?? 0, symbol: false))),
          ],
        ),
        TableRow(
          decoration: footBg,
          children: [
            cell(fit(t.colNet, style: head)),
            for (final u in uids) netCell(summary?.of(u)?.net ?? 0),
            cell(const SizedBox()),
          ],
        ),
      ],
    );

    Widget stat(String label, String value) => Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      children: [
        if (summary != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                stat(t.totalMeals, f.integer(summary.totalMeals)),
                const SizedBox(width: 8),
                stat(
                  t.bazarCost,
                  f.money(summary.totalBazarPaisa, trimZero: true),
                ),
                const SizedBox(width: 8),
                stat(t.mealRate, f.number(summary.rateTaka)),
              ],
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth < minWidth ? minWidth : box.maxWidth;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: w,
                      height: box.maxHeight,
                      child: Column(
                        children: [
                          headerTable,
                          Expanded(
                            child: SingleChildScrollView(
                              controller: _v,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  bodyTable,
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      t.sheetHint,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
// =====================================================================
// একজন সদস্যের একদিনের মিল এডিট
Future<MealEntry?> showMealEditSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required MealEntry initial,
}) {
  return showModalBottomSheet<MealEntry>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _MealEditSheet(title: title, subtitle: subtitle, initial: initial),
  );
}

class _MealEditSheet extends ConsumerStatefulWidget {
  const _MealEditSheet({
    required this.title,
    required this.subtitle,
    required this.initial,
  });
  final String title, subtitle;
  final MealEntry initial;

  @override
  ConsumerState<_MealEditSheet> createState() => _MealEditSheetState();
}

class _MealEditSheetState extends ConsumerState<_MealEditSheet> {
  late MealEntry _e = widget.initial;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          Text(
            widget.subtitle,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          _EditRow(
            label: t.lunch,
            ticked: _e.l == 1,
            guests: _e.lg,
            guestsText: f.integer(_e.lg),
            guestLabel: t.guestMeal,
            decreaseLabel: t.decrease,
            increaseLabel: t.increase,
            onTick: () =>
                setState(() => _e = _e.copyWith(l: _e.l == 1 ? 0 : 1)),
            onGuests: (n) => setState(() => _e = _e.copyWith(lg: n)),
          ),
          const SizedBox(height: 10),
          _EditRow(
            label: t.dinner,
            ticked: _e.d == 1,
            guests: _e.dg,
            guestsText: f.integer(_e.dg),
            guestLabel: t.guestMeal,
            decreaseLabel: t.decrease,
            increaseLabel: t.increase,
            onTick: () =>
                setState(() => _e = _e.copyWith(d: _e.d == 1 ? 0 : 1)),
            onGuests: (n) => setState(() => _e = _e.copyWith(dg: n)),
          ),
          const SizedBox(height: 20),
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
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _e),
                  child: Text(t.save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditRow extends StatelessWidget {
  const _EditRow({
    required this.label,
    required this.ticked,
    required this.guests,
    required this.guestsText,
    required this.guestLabel,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.onTick,
    required this.onGuests,
  });

  final String label, guestsText, guestLabel, decreaseLabel, increaseLabel;
  final bool ticked;
  final int guests;
  final VoidCallback onTick;
  final ValueChanged<int> onGuests;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: GestureDetector(
            onTap: onTick,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 50,
              decoration: BoxDecoration(
                color: ticked ? AppPalette.seed : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: ticked ? AppPalette.seed : cs.outlineVariant,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (ticked) ...[
                    const Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ticked ? Colors.white : cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: Column(
            children: [
              Text(
                guestLabel,
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: decreaseLabel,
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: guests > 0 ? () => onGuests(guests - 1) : null,
                  ),
                  Text(
                    guestsText,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: guests > 0 ? AppPalette.seed : cs.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    tooltip: increaseLabel,
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => onGuests(guests + 1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
