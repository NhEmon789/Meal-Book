import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/dates/app_dates.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/duty_utils.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/run_action.dart';
import '../../data/models/month_doc.dart';
import '../summary/settle_actions.dart';

DateTime _nextBase(List<MonthDoc> months) {
  if (months.isEmpty) return DateTime.now();
  final last = AppDates.parseMonthId(months.first.id);
  return DateTime(last.year, last.month + 1, 1);
}

/// সর্বশেষ মাস চলতি মাস বা তার আগের হলে তবেই নতুন মাস শুরু করা যায়।
bool _canStartNext(List<MonthDoc> months) =>
    months.isEmpty ||
    months.first.id.compareTo(AppDates.monthId(DateTime.now())) <= 0;

Future<void> _startNext(BuildContext context, WidgetRef ref) async {
  final members = (ref.read(membersProvider).value ?? const []).where(
    (m) => m.isActive,
  );
  final uids = [for (final m in members) m.uid];
  final months = ref.read(monthsProvider).value ?? const <MonthDoc>[];
  
  if (!_canStartNext(months)) return;
  final base = _nextBase(months);


  final id = AppDates.monthId(base);
  final days = AppDates.daysInMonth(base.year, base.month);
  final doc = MonthDoc(
    id: id,
    startDate: DateTime.utc(base.year, base.month, 1),
    endDate: DateTime.utc(base.year, base.month, days),
    participantUids: uids,
    dutyBlocks: toBlocks(splitDuty(monthId: id, uids: uids)),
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

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final months = ref.watch(monthsProvider).value ?? const <MonthDoc>[];
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final mess = ref.watch(messProvider).value;
    final me = ref.watch(actorProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final month = ref.watch(selectedMonthProvider).value;
    final messName = mess?.name ?? '';
    final beige = dark ? cs.surfaceContainerHighest : const Color(0xFFF3E8D8);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: cs.onSurfaceVariant,
        ),
      ),
    );

        Widget tile(
      IconData icon,
      String title, {
      String? subtitle,
      Widget? trailing,
      VoidCallback? onTap,
    }) => InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: cs.onSurfaceVariant),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            trailing ??
                (onTap != null
                    ? Icon(Icons.chevron_right, color: cs.onSurfaceVariant)
                    : const SizedBox()),
          ],
        ),
      ),
    );

    Widget divider() => Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: cs.outlineVariant.withValues(alpha: 0.5),
    );

    Widget group(List<Widget> children) => Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t.settings,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          // ---- প্রোফাইল ----
          Row(
            children: [
              MemberAvatar(uid: me.uid, name: me.name, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      me.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAdmin
                          ? t.roleAdminMess(messName)
                          : t.roleMemberMess(messName),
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
                  color: AppPalette.seed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  t.you,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.seed,
                  ),
                ),
              ),
            ],
          ),

          // ---- ব্যক্তিগত পছন্দ ----
          section(t.personalPrefs),
          group([
            tile(
              Icons.language,
              t.language,
              trailing: SegmentedButton<String>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                segments: const [
                  ButtonSegment(value: 'bn', label: Text('বাংলা')),
                  ButtonSegment(value: 'en', label: Text('EN')),
                ],
                selected: {s.locale.languageCode},
                onSelectionChanged: (v) => n.setLocale(Locale(v.first)),
              ),
            ),
            divider(),
            tile(
              Icons.dark_mode_outlined,
              t.darkTheme,
              trailing: Switch(
                value: dark,
                onChanged: (v) =>
                    n.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ),
            divider(),
            tile(
              Icons.pin_outlined,
              t.banglaDigits,
              trailing: Switch(
                value: s.banglaDigits,
                onChanged: n.setBanglaDigits,
              ),
            ),
          ]),

          // ---- মেস ব্যবস্থাপনা ----
          section(t.messManagement),
          group([
            tile(
              Icons.group_outlined,
              t.membersAndInvite,
              onTap: () => context.push('/members'),
            ),
            divider(),
            tile(
              Icons.calendar_month_outlined,
              t.dutyScreenTitle,
              onTap: () => context.push('/duty'),
            ),
            divider(),
            tile(
              Icons.account_balance_wallet_outlined,
              t.monthHisab,
              onTap: () => context.push('/hisab'),
            ),
                        if (isAdmin) ...[
              divider(),
              tile(
                Icons.event_available_outlined,
                t.startMonth,
                subtitle: _canStartNext(months)
                    ? t.startMonthNamed(f.monthYear(_nextBase(months)))
                    : t.nextMonthAlready,
                onTap: _canStartNext(months)
                    ? () => _startNext(context, ref)
                    : null,
              ),
            ],
          ]),

          // ---- মাস সেটল / রিওপেন ----
          if (month != null) ...[
            const SizedBox(height: 16),
            Material(
              color: beige,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  if (!isAdmin) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(t.errNotAllowed)));
                    return;
                  }
                  toggleSettle(context, ref, month);
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        month.isOpen ? Icons.lock_outline : Icons.lock_open,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              month.isOpen ? t.settleMonth : t.reopenMonth,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              t.adminOnlyNote,
                              style: TextStyle(
                                fontSize: 11,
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
            ),
          ],
        ],
      ),
    );
  }
}
