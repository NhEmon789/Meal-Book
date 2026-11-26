import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/app_dates.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../data/models/history_entry.dart';
import 'history_event_tile.dart';
import 'history_filter_sheet.dart';
import 'history_summary.dart';

const _maxChips = 4;

String _actionLabel(AppL10n t, HistoryAction a) => switch (a) {
  HistoryAction.create => t.actionCreate,
  HistoryAction.update => t.actionUpdate,
  HistoryAction.delete => t.actionDelete,
  HistoryAction.restore => t.actionRestore,
};

String _entityLabel(AppL10n t, HistoryEntity e) => switch (e) {
  HistoryEntity.meal => t.entityMeal,
  HistoryEntity.bazar => t.entityBazar,
  HistoryEntity.duty => t.entityDuty,
  HistoryEntity.month => t.entityMonth,
  HistoryEntity.member => t.entityMember,
};

IconData _entityIcon(HistoryEntity e) => switch (e) {
  HistoryEntity.meal => Icons.restaurant,
  HistoryEntity.bazar => Icons.shopping_bag_outlined,
  HistoryEntity.duty => Icons.calendar_month_outlined,
  HistoryEntity.month => Icons.event_note_outlined,
  HistoryEntity.member => Icons.person_outline,
};

String _fmt(Map<String, dynamic> m, Map<String, String> names) {
  if (m.isEmpty) return '—';
  return m.entries
      .map((e) => '${names[e.key] ?? e.key}: ${e.value}')
      .join('\n');
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HistoryFilter _filter = const HistoryFilter();

  void _setEntity(HistoryEntity? entity) {
    setState(() => _filter = HistoryFilter(uid: _filter.uid, entity: entity));
  }

  void _showDetails(
    BuildContext context, {
    required AppL10n t,
    required HistoryEntry e,
    required String sentence,
    required String when,
    required List<String> chips,
    required Map<String, String> names,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sentence,
                style: Theme.of(
                  c,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (when.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    when,
                    style: Theme.of(c).textTheme.bodySmall?.copyWith(
                      color: Theme.of(c).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (chips.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [for (final c in chips) HistoryChip(c)],
                ),
              ],
              const SizedBox(height: 16),
              Text(t.before, style: Theme.of(c).textTheme.titleSmall),
              Text(_fmt(e.before, names)),
              const SizedBox(height: 12),
              Text(t.after, style: Theme.of(c).textTheme.titleSmall),
              Text(_fmt(e.after, names)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final f = ref.watch(formatProvider);
    final members = ref.watch(membersProvider).value ?? const [];
    final names = {for (final m in members) m.uid: m.name};
    final all = ref.watch(historyProvider).value ?? const <HistoryEntry>[];

    final list = all
        .where(
          (e) =>
              (_filter.uid == null || e.actorUid == _filter.uid) &&
              (_filter.entity == null || e.entity == _filter.entity),
        )
        .toList();

    final texts = SummaryText(
      lunch: t.lunch,
      dinner: t.dinner,
      guestLunch: t.guestLunch,
      guestDinner: t.guestDinner,
      members: t.statMembers,
      settled: t.monthSettledChip,
      running: t.monthRunning,
      resplit: t.dutyResplit,
      admin: t.adminBadge,
      name: (uid) => names[uid] ?? uid,
      digits: (s) => f.digits(s),
      money: (p) => f.money(p),
      day: (k) => f.dayLabel(AppDates.parseDayId(k)),
    );

    Widget buildTile(HistoryEntry e, bool isLast) {
      final chipsAll = summarizeHistory(e, texts);
      final shown = chipsAll.take(_maxChips).toList();
      final more = chipsAll.length - shown.length;
      final ts = e.ts?.toLocal();
      final when = ts == null ? '' : '${f.dayLabel(ts)}, ${f.time(ts)}';
      final sentence =
          '${e.actorName} ${_entityLabel(t, e.entity)} ${_actionLabel(t, e.action)}';
      return HistoryEventTile(
        icon: _entityIcon(e.entity),
        sentence: sentence,
        when: when,
        chips: shown,
        moreLabel: more > 0 ? '+${f.digits('$more')}' : null,
        isLast: isLast,
        onTap: () => _showDetails(
          context,
          t: t,
          e: e,
          sentence: sentence,
          when: when,
          chips: chipsAll,
          names: names,
        ),
      );
    }

    final pills = <(String, HistoryEntity?)>[
      (t.filterAll, null),
      (t.entityMeal, HistoryEntity.meal),
      (t.entityBazar, HistoryEntity.bazar),
      (t.entityDuty, HistoryEntity.duty),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text(
              t.history,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final (label, entity) in pills)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _FilterPill(
                        label: label,
                        selected: _filter.entity == entity,
                        onTap: () => _setEntity(entity),
                      ),
                    ),
                  ),
                _FilterIconButton(
                  active: _filter.isExtraActive,
                  tooltip: t.filterTitle,
                  onTap: () async {
                    final result = await showHistoryFilterSheet(
                      context,
                      members: members,
                      current: _filter,
                    );
                    if (result != null && mounted) {
                      setState(() => _filter = result);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t.recentChanges,
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  t.eventsCount(f.digits('${list.length}')),
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text(t.noHistory)),
              )
            else
              for (var i = 0; i < list.length; i++)
                buildTile(list[i], i == list.length - 1),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outline, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.historyProtectedTitle,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          t.historyProtectedBody,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterIconButton extends StatelessWidget {
  const _FilterIconButton({
    required this.active,
    required this.tooltip,
    required this.onTap,
  });

  final bool active;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: scheme.surface,
        shape: CircleBorder(side: BorderSide(color: scheme.outlineVariant)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.tune, color: scheme.primary),
                if (active)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.surface, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
