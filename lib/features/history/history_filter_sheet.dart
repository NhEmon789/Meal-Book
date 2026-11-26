import 'package:flutter/material.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../data/models/history_entry.dart';
import '../../data/models/member.dart';

/// বর্তমান ফিল্টার: কে (uid) ও ধরন (entity)। null মানে "সব"।
class HistoryFilter {
  const HistoryFilter({this.uid, this.entity});
  final String? uid;
  final HistoryEntity? entity;

  /// চিপের সারিতে নেই এমন ধরন বাছা হলে ফিল্টার আইকনে বিন্দু দেখাবে
  bool get isExtraActive =>
      uid != null ||
      entity == HistoryEntity.month ||
      entity == HistoryEntity.member;
}

Future<HistoryFilter?> showHistoryFilterSheet(
  BuildContext context, {
  required List<Member> members,
  required HistoryFilter current,
}) {
  return showModalBottomSheet<HistoryFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _FilterSheet(members: members, current: current),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.members, required this.current});
  final List<Member> members;
  final HistoryFilter current;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _uid = widget.current.uid;
  late HistoryEntity? _entity = widget.current.entity;

  bool get _extraEntity =>
      _entity == HistoryEntity.month || _entity == HistoryEntity.member;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.filterTitle,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Text(t.filterWho, style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(t.allMembers),
                  selected: _uid == null,
                  onSelected: (_) => setState(() => _uid = null),
                ),
                for (final m in widget.members)
                  ChoiceChip(
                    label: Text(m.name),
                    selected: _uid == m.uid,
                    onSelected: (_) => setState(() => _uid = m.uid),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(t.filterOtherTypes, style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(t.entityMonth),
                  selected: _entity == HistoryEntity.month,
                  onSelected: (v) =>
                      setState(() => _entity = v ? HistoryEntity.month : null),
                ),
                ChoiceChip(
                  label: Text(t.entityMember),
                  selected: _entity == HistoryEntity.member,
                  onSelected: (v) =>
                      setState(() => _entity = v ? HistoryEntity.member : null),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _uid = null;
                      if (_extraEntity) _entity = null;
                    }),
                    child: Text(t.filterReset),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      HistoryFilter(uid: _uid, entity: _entity),
                    ),
                    child: Text(t.filterApply),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
