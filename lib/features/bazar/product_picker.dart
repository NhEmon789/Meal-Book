import 'package:flutter/material.dart';

import '../../core/l10n/gen/app_localizations.dart'; // আপনার AppL10n যেখান থেকে আসে সেটা দিন
import 'products.dart';

/// নির্বাচিত পণ্যের id-এর তালিকা ফেরত দেয়; বাতিল করলে null।
Future<List<String>?> showProductPicker(
  BuildContext context, {
  required Set<String> initial,
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ProductPicker(initial: initial),
  );
}

class _ProductPicker extends StatefulWidget {
  const _ProductPicker({required this.initial});
  final Set<String> initial;

  @override
  State<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<_ProductPicker> {
  late final List<String> _selected = [...widget.initial];
  String _query = '';

  void _toggle(String id) => setState(() {
    _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final q = _query.trim().toLowerCase();
    final list = kProducts
        .where(
          (p) =>
              q.isEmpty || p.bn.contains(q) || p.en.toLowerCase().contains(q),
        )
        .toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          12 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                t.pickProducts,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: t.searchProduct,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: list.isEmpty
                  ? Center(child: Text(t.noProductFound))
                  : GridView.builder(
                      itemCount: list.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.92,
                          ),
                      itemBuilder: (_, i) {
                        final p = list[i];
                        return _ProductCard(
                          product: p,
                          lang: lang,
                          selected: _selected.contains(p.id),
                          onTap: () => _toggle(p.id),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, _selected),
                child: Text(
                  _selected.isEmpty
                      ? t.pickDone
                      : t.pickDoneCount(_selected.length.toString()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.lang,
    required this.selected,
    required this.onTap,
  });
  final Product product;
  final String lang;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? cs.primaryContainer.withValues(alpha: 0.6)
          : Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected
              ? cs.primary
              : cs.outlineVariant.withValues(alpha: 0.5),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(product.emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(height: 8),
                    Text(
                      product.name(lang),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 6,
              bottom: 6,
              child: CircleAvatar(
                radius: 13,
                backgroundColor: selected
                    ? cs.primary
                    : cs.primary.withValues(alpha: 0.85),
                child: Icon(
                  selected ? Icons.check : Icons.add,
                  size: 16,
                  color: cs.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
