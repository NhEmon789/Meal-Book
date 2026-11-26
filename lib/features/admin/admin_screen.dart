import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/utils/duty_utils.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/month_selector.dart';
import '../../core/widgets/run_action.dart';
import '../../data/models/month_doc.dart';
import '../summary/settle_actions.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});
  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int? _swapFirst;

  Future<void> _swap(MonthDoc month, int i) async {
    if (_swapFirst == null) {
      setState(() => _swapFirst = i);
      return;
    }
    final first = _swapFirst!;
    setState(() => _swapFirst = null);
    if (first == i) return;
    final r = dutyRanges(month);
    final a = r[first].uid, b = r[i].uid;
    r[first] = r[first].withUid(b);
    r[i] = r[i].withUid(a);
    await runAction(
      context,
      () => ref
          .read(monthRepositoryProvider)
          .updateDuty(
            messId: ref.read(messIdProvider),
            monthId: month.id,
            blocks: toBlocks(r),
            actor: ref.read(actorProvider),
          ),
    );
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
    await runAction(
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
  }

  Future<void> _startNext(List<String> activeUids) async {
    final months = ref.read(monthsProvider).value ?? const <MonthDoc>[];
    final base = months.isEmpty
        ? DateTime.now()
        : () {
            final last = AppDates.parseMonthId(months.first.id);
            return DateTime(last.year, last.month + 1, 1);
          }();
    final id = AppDates.monthId(base);
    final days = AppDates.daysInMonth(base.year, base.month);
    final doc = MonthDoc(
      id: id,
      startDate: DateTime.utc(base.year, base.month, 1),
      endDate: DateTime.utc(base.year, base.month, days),
      participantUids: activeUids,
      dutyBlocks: toBlocks(splitDuty(monthId: id, uids: activeUids)),
    );
    await runAction(context, () async {
      await ref
          .read(monthRepositoryProvider)
          .startMonth(
            messId: ref.read(messIdProvider),
            month: doc,
            actor: ref.read(actorProvider),
          );
      ref.read(selectedMonthIdProvider.notifier).select(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final mess = ref.watch(messProvider).value;
    final isAdmin = ref.watch(isAdminProvider);
    final month = ref.watch(selectedMonthProvider).value;
    final members = (ref.watch(membersProvider).value ?? const [])
        .where((m) => m.isActive)
        .toList();
    final names = {for (final m in members) m.uid: m.name};
    final messId = ref.watch(messIdProvider);
    final actor = ref.watch(actorProvider);

    if (mess == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.navAdmin)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final ranges = month == null ? const <DutyRange>[] : dutyRanges(month);
    final canEditMonth = isAdmin && month != null && month.isOpen;

    return Scaffold(
      appBar: AppBar(title: Text(t.navAdmin)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!isAdmin)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(t.adminOnly),
              ),
            ),

          // ---- সদস্য ----
          Text(t.membersTitle, style: Theme.of(context).textTheme.titleMedium),
          for (final m in members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(m.name),
              subtitle: m.uid == mess.adminUid ? Text(t.adminBadge) : null,
              trailing: isAdmin && m.uid != mess.adminUid
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: t.makeAdmin,
                          icon: const Icon(Icons.admin_panel_settings_outlined),
                          onPressed: () async {
                            if (!await confirmDialog(
                              context,
                              t.transferConfirm,
                            )){
                              return;
                            }
                            if (!context.mounted) return;
                            await runAction(
                              context,
                              () => ref
                                  .read(messRepositoryProvider)
                                  .transferAdmin(messId, m.uid, actor),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: t.removeMember,
                          icon: const Icon(Icons.person_remove_outlined),
                          onPressed: () async {
                            if (!await confirmDialog(context, t.removeConfirm)){
                              return;
                            }
                            if (!context.mounted) return;
                            await runAction(
                              context,
                              () => ref
                                  .read(messRepositoryProvider)
                                  .removeMember(messId, m.uid, actor),
                            );
                          },
                        ),
                      ],
                    )
                  : null,
            ),
          const Divider(height: 32),

          // ---- ইনভাইট কোড ----
          Text(t.inviteCode, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  mess.inviteCode,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(letterSpacing: 3),
                ),
              ),
              IconButton(
                tooltip: t.copy,
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: mess.inviteCode));
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(t.codeCopied)));
                },
              ),
              if (isAdmin)
                TextButton(
                  onPressed: () => runAction(
                    context,
                    () => ref
                        .read(messRepositoryProvider)
                        .regenerateInviteCode(messId, actor),
                  ),
                  child: Text(t.newCode),
                ),
            ],
          ),
          const Divider(height: 32),

          // ---- মাস ----
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: MonthSelector(),
          ),
          const SizedBox(height: 8),
          if (month == null)
            Text(t.noMonthStarted)
          else ...[
            Text(
              t.participants,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final m in members)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(m.name),
                value: month.participantUids.contains(m.uid),
                onChanged: canEditMonth
                    ? (v) {
                        final next = v == true
                            ? [...month.participantUids, m.uid]
                            : month.participantUids
                                  .where((u) => u != m.uid)
                                  .toList();
                        runAction(
                          context,
                          () => ref
                              .read(monthRepositoryProvider)
                              .updateParticipants(
                                messId: messId,
                                monthId: month.id,
                                uids: next,
                                actor: actor,
                              ),
                        );
                      }
                    : null,
              ),
            const SizedBox(height: 16),
            Text(t.dutyTitle, style: Theme.of(context).textTheme.titleMedium),
            if (ranges.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(t.noDutySet),
              )
            else ...[
              Text(t.swapHint, style: Theme.of(context).textTheme.bodySmall),
              for (var i = 0; i < ranges.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  selected: _swapFirst == i,
                  title: Text(names[ranges[i].uid] ?? ranges[i].uid),
                  subtitle: Text(
                    t.rangeLine(
                      f.integer(int.parse(ranges[i].from.substring(8))),
                      f.integer(int.parse(ranges[i].to.substring(8))),
                    ),
                  ),
                  trailing: Text(t.daysCount(f.integer(ranges[i].days))),
                  onTap: canEditMonth ? () => _swap(month, i) : null,
                ),
            ],
            const SizedBox(height: 8),
            if (canEditMonth)
              OutlinedButton.icon(
                onPressed: () => _resplit(month),
                icon: const Icon(Icons.call_split),
                label: Text(t.splitDuty),
              ),
            if (isAdmin) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => toggleSettle(context, ref, month),
                icon: Icon(month.isOpen ? Icons.lock : Icons.lock_open),
                label: Text(month.isOpen ? t.settleMonth : t.reopenMonth),
              ),
            ],
          ],
          if (isAdmin) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _startNext([for (final m in members) m.uid]),
              icon: const Icon(Icons.event_available),
              label: Text(t.startMonth),
            ),
          ],
        ],
      ),
    );
  }
}
