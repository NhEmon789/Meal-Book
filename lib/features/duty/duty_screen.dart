import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/dates/app_dates.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/duty_utils.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/month_selector.dart';
import '../../core/widgets/run_action.dart';
import '../../data/models/month_doc.dart';

/// "সোম" -> "সো", "বৃহস্পতি" -> "বৃ", "Sun" -> "S"
String _firstLetter(String s) {
  final r = s.runes.toList();
  if (r.isEmpty) return '';
  var n = 1;
  if (r.length > 1 && r[1] >= 0x09BE && r[1] <= 0x09CC) n = 2;
  return String.fromCharCodes(r.take(n));
}

class DutyScreen extends ConsumerStatefulWidget {
  const DutyScreen({super.key});

  @override
  ConsumerState<DutyScreen> createState() => _DutyScreenState();
}

class _DutyScreenState extends ConsumerState<DutyScreen> {
  DateTime? _picked;

  Future<void> _apply(MonthDoc month, List<DutyRange> blocks) => runAction(
    context,
    () => ref
        .read(monthRepositoryProvider)
        .updateDuty(
          messId: ref.read(messIdProvider),
          monthId: month.id,
          blocks: toBlocks(blocks),
          actor: ref.read(actorProvider),
        ),
  );

  Future<void> _edit(MonthDoc month, {DutyRange? range}) async {
    final res = await showModalBottomSheet<DutyRange>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _DutyEditSheet(month: month, initial: range),
    );
    if (res == null || !mounted) return;
    final blocks = assignRange(
      monthId: month.id,
      existing: dutyRanges(month),
      from: res.from,
      to: res.to,
      uid: res.uid,
    );
    await _apply(month, blocks);
  }

  Future<void> _resplit(MonthDoc month) async {
    final days = AppDates.daysOfMonth(month.id);
    final picked = await showDatePicker(
      context: context,
      initialDate: days.first,
      firstDate: days.first,
      lastDate: days.last,
    );
    if (picked == null || !mounted) return;
    final blocks = splitDuty(
      monthId: month.id,
      uids: month.participantUids,
      fromDay: AppDates.dayId(picked),
      existing: dutyRanges(month),
    );
    await _apply(month, blocks);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final month = ref.watch(selectedMonthProvider).value;
    final isAdmin = ref.watch(isAdminProvider);
    final names = {
      for (final m in ref.watch(membersProvider).value ?? const [])
        m.uid: m.name,
    };
    String nameOf(String u) => names[u] ?? u;

    const titleStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);

    if (month == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.dutyScreenTitle, style: titleStyle)),
        body: Center(child: Text(t.noMonthStarted)),
      );
    }

    final ranges = dutyRanges(month);
    final canEdit = isAdmin && month.isOpen;
    final now = DateTime.now();
    final todayKey = AppDates.dayId(now);

    int rangeIndexFor(String key) => ranges.indexWhere(
      (r) => key.compareTo(r.from) >= 0 && key.compareTo(r.to) <= 0,
    );

    final todayIdx = rangeIndexFor(todayKey);
    final pickedIdx = _picked == null
        ? todayIdx
        : rangeIndexFor(AppDates.dayId(_picked!));

    int dayOf(String key) => int.parse(key.substring(8));
    String mon(String key) => f.digits(
      DateFormat.MMM(f.languageCode).format(AppDates.parseDayId(key)),
    );
    String rangeText(DutyRange r) =>
        '${f.integer(dayOf(r.from))}–${f.integer(dayOf(r.to))} ${mon(r.to)}';

    // ---------- আজকের দায়িত্ব ----------
    final today = todayIdx >= 0 ? ranges[todayIdx] : null;
    final hero = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        gradient: AppPalette.heroGradient,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              t.todayDuty,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
          const SizedBox(height: 12),
          if (today == null)
            Text(
              t.noDuty,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: MemberAvatar(
                uid: today.uid,
                name: nameOf(today.uid),
                size: 52,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              nameOf(today.uid),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${rangeText(today)} · ${t.daysCount(f.integer(today.days))}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ],
      ),
    );

    // ---------- ক্যালেন্ডার ----------
    final first = AppDates.parseMonthId(month.id);
    final dayCount = AppDates.daysInMonth(first.year, first.month);
    final offset = first.weekday % 7; // রবিবার = ০
    final rowCount = ((offset + dayCount) / 7).ceil();

    Widget dayCell(int cell) {
      final day = cell - offset + 1;
      if (day < 1 || day > dayCount) {
        return const Expanded(child: SizedBox(height: 40));
      }
      final d = DateTime(first.year, first.month, day);
      final key = AppDates.dayId(d);
      final isToday = AppDates.isSameDay(d, now);
      final inBlock =
          pickedIdx >= 0 &&
          key.compareTo(ranges[pickedIdx].from) >= 0 &&
          key.compareTo(ranges[pickedIdx].to) <= 0;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _picked = d),
          child: Container(
            height: 40,
            margin: const EdgeInsets.all(2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday
                  ? AppPalette.seed
                  : (inBlock ? AppPalette.seed.withValues(alpha: 0.14) : null),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              f.integer(day),
              style: TextStyle(
                fontSize: 13,
                fontWeight: isToday || inBlock
                    ? FontWeight.w800
                    : FontWeight.w500,
                color: isToday ? Colors.white : null,
              ),
            ),
          ),
        ),
      );
    }

    final calendar = Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        child: Column(
          children: [
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: Text(
                        _firstLetter(
                          DateFormat.E(
                            f.languageCode,
                          ).format(DateTime(2024, 1, 7 + i)),
                        ),
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            for (var r = 0; r < rowCount; r++)
              Row(children: [for (var c = 0; c < 7; c++) dayCell(r * 7 + c)]),
          ],
        ),
      ),
    );

    // ---------- তালিকা ----------
    final listCard = ranges.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(20),
            child: Center(child: Text(t.noDutySet)),
          )
        : Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < ranges.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                      color: cs.outlineVariant.withValues(alpha: 0.5),
                    ),
                  InkWell(
                    onTap: () => setState(
                      () => _picked = AppDates.parseDayId(ranges[i].from),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: i == todayIdx
                                    ? AppPalette.seed
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: MemberAvatar(
                              uid: ranges[i].uid,
                              name: nameOf(ranges[i].uid),
                              size: 40,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nameOf(ranges[i].uid),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  rangeText(ranges[i]),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.seed.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              t.daysCount(f.integer(ranges[i].days)),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          if (canEdit)
                            IconButton(
                              tooltip: t.editDuty,
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _edit(month, range: ranges[i]),
                            )
                          else
                            const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );

    return Scaffold(
      appBar: AppBar(title: Text(t.dutyScreenTitle, style: titleStyle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: MonthSelector(
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 10),
          hero,
          const SizedBox(height: 14),
          calendar,
          const SizedBox(height: 20),
          Text(
            t.dutyList,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          listCard,
          if (canEdit) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: () => _edit(month),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(t.addDuty),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () => _resplit(month),
                  icon: const Icon(Icons.call_split, size: 18),
                  label: Text(t.splitDuty),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Center(
            child: Text(
              t.dutyNote,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// দায়িত্ব যোগ/বদলের শিট
class _DutyEditSheet extends ConsumerStatefulWidget {
  const _DutyEditSheet({required this.month, this.initial});
  final MonthDoc month;
  final DutyRange? initial;

  @override
  ConsumerState<_DutyEditSheet> createState() => _DutyEditSheetState();
}

class _DutyEditSheetState extends ConsumerState<_DutyEditSheet> {
  late String _uid;
  late DateTime _from;
  late DateTime _to;

  @override
  void initState() {
    super.initState();
    final days = AppDates.daysOfMonth(widget.month.id);
    final r = widget.initial;
    if (r != null) {
      _uid = r.uid;
      _from = AppDates.parseDayId(r.from);
      _to = AppDates.parseDayId(r.to);
    } else {
      final now = DateTime.now();
      _uid = widget.month.participantUids.first;
      _from = days.firstWhere(
        (d) => AppDates.isSameDay(d, now),
        orElse: () => days.first,
      );
      _to = _from;
    }
  }

  Future<DateTime?> _pick(DateTime initial) {
    final days = AppDates.daysOfMonth(widget.month.id);
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: days.first,
      lastDate: days.last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final names = {
      for (final m in ref.watch(membersProvider).value ?? const [])
        m.uid: m.name,
    };
    final uids = [
      ...widget.month.participantUids,
      if (!widget.month.participantUids.contains(_uid)) _uid,
    ];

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
            widget.initial == null ? t.addDuty : t.editDuty,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: ValueKey(_uid),
            initialValue: _uid,
            decoration: InputDecoration(labelText: t.dutyMember),
            items: [
              for (final u in uids)
                DropdownMenuItem(value: u, child: Text(names[u] ?? u)),
            ],
            onChanged: (v) => setState(() => _uid = v ?? _uid),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final p = await _pick(_from);
                    if (p == null) return;
                    setState(() {
                      _from = p;
                      if (_to.isBefore(_from)) _to = _from;
                    });
                  },
                  child: Text(
                    '${t.fromDate}: ${f.date(_from)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final p = await _pick(_to);
                    if (p == null) return;
                    setState(() {
                      _to = p;
                      if (_to.isBefore(_from)) _from = _to;
                    });
                  },
                  child: Text(
                    '${t.toDate}: ${f.date(_to)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            t.dutyEditHint,
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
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
                child: FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    DutyRange(_uid, AppDates.dayId(_from), AppDates.dayId(_to)),
                  ),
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
