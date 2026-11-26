import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/member_avatar.dart';
import '../../core/widgets/run_action.dart';

class MembersScreen extends ConsumerWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppL10n.of(context);
    final f = ref.watch(formatProvider);
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mess = ref.watch(messProvider).value;
    final me = ref.watch(actorProvider);
    final messId = ref.watch(messIdProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final month = ref.watch(selectedMonthProvider).value;
    final members = (ref.watch(membersProvider).value ?? const [])
        .where((m) => m.isActive)
        .toList();
    final beige = dark ? cs.surfaceContainerHighest : const Color(0xFFF3E8D8);

    if (mess == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.ourMembers)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    String subtitle(String uid) {
      if (uid == mess.adminUid && uid == me.uid) return t.youAdmin;
      if (uid == mess.adminUid) return t.adminBadge;
      if (uid == me.uid) return t.you;
      return t.messMember;
    }

    Future<void> onMenu(String v, String uid) async {
      final repo = ref.read(messRepositoryProvider);
      if (v == 'admin') {
        if (!await confirmDialog(context, t.transferConfirm)) return;
        if (!context.mounted) return;
        await runAction(context, () => repo.transferAdmin(messId, uid, me));
      } else {
        if (!await confirmDialog(context, t.removeConfirm)) return;
        if (!context.mounted) return;
        await runAction(context, () => repo.removeMember(messId, uid, me));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t.ourMembers,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.seed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  t.membersCount(f.integer(members.length)),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.seed,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          // ---- ব্যানার ----
          Container(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              color: AppPalette.seed.withValues(alpha: dark ? 0.2 : 0.10),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4,
                  children: [
                    for (final m in members.take(6))
                      MemberAvatar(uid: m.uid, name: m.name, size: 38),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  t.oneMessFamily,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t.familyTagline,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ---- সদস্য তালিকা ----
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < members.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                      color: cs.outlineVariant.withValues(alpha: 0.5),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        MemberAvatar(
                          uid: members[i].uid,
                          name: members[i].name,
                          size: 44,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                members[i].name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                subtitle(members[i].uid),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isAdmin && members[i].uid != mess.adminUid)
                          PopupMenuButton<String>(
                            onSelected: (v) => onMenu(v, members[i].uid),
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'admin',
                                child: Text(t.makeAdmin),
                              ),
                              PopupMenuItem(
                                value: 'remove',
                                child: Text(t.removeMember),
                              ),
                            ],
                          )
                        else
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppPalette.seed,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ---- আমন্ত্রণ কোড ----
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.inviteCodeTitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          mess.inviteCode,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3,
                            color: AppPalette.seed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: mess.inviteCode));
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(t.codeCopied)));
                    },
                    child: Text(t.copy),
                  ),
                  if (isAdmin)
                    IconButton(
                      tooltip: t.newCode,
                      icon: const Icon(Icons.refresh),
                      onPressed: () => runAction(
                        context,
                        () => ref
                            .read(messRepositoryProvider)
                            .regenerateInviteCode(messId, me),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ---- এই মাসের সদস্য ----
          if (month != null) ...[
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  28 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.participants,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    for (final m in members)
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.trailing,
                        title: Text(m.name),
                        value: month.participantUids.contains(m.uid),
                        onChanged: isAdmin && month.isOpen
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
                                        actor: me,
                                      ),
                                );
                              }
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),

          // ---- নোট ----
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: beige,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.group_outlined,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t.adminSetupNote,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => context.push('/duty'),
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(t.viewDutyList),
          ),
        ],
      ),
    );
  }
}
