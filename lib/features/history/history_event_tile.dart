import 'package:flutter/material.dart';

/// ধূসর ছোট চিপ ("ইমন · দুপুর ০ → ১")
class HistoryChip extends StatelessWidget {
  const HistoryChip(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}

/// টাইমলাইনের একটি সারি: বামে আইকনের গোল ও খাড়া রেখা, ডানে লেখা।
class HistoryEventTile extends StatelessWidget {
  const HistoryEventTile({
    super.key,
    required this.icon,
    required this.sentence,
    required this.when,
    required this.chips,
    required this.isLast,
    required this.onTap,
    this.moreLabel,
  });

  final IconData icon;
  final String sentence;
  final String when;
  final List<String> chips;
  final String? moreLabel; // "+২" (বাকি চিপ)
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: 19,
            top: 40,
            bottom: 0,
            width: 2,
            child: ColoredBox(color: scheme.outlineVariant),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 56),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (when.isNotEmpty)
                    Text(
                      when,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    sentence,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (chips.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final c in chips) HistoryChip(c),
                        if (moreLabel != null) HistoryChip(moreLabel!),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surface,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Icon(icon, size: 20, color: scheme.primary),
          ),
        ),
      ],
    );
  }
}
