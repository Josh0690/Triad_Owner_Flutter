import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class MenuArchiveScreen extends StatefulWidget {
  const MenuArchiveScreen({super.key});
  @override
  State<MenuArchiveScreen> createState() => _MenuArchiveScreenState();
}

class _MenuArchiveScreenState extends State<MenuArchiveScreen> {
  static const _catMeta = {
    'hot-coffee': ('☕', 'Hot Coffee'),
    'iced-coffee': ('🧊', 'Iced Coffee'),
    'espresso': ('⚡', 'Espresso'),
    'frappe': ('🥤', 'Frappe'),
    'tea': ('🍵', 'Tea'),
    'pastries': ('🥐', 'Pastries'),
    'beans': ('🫘', 'Beans'),
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    final archived = state.archivedProducts;

    // Group by category
    final Map<String, List<Product>> grouped = {};
    for (final p in archived) {
      grouped.putIfAbsent(p.category, () => []).add(p);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(children: [
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(Icons.archive_outlined, color: c.muted, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Archived items are permanently deleted after 30 days.',
                style: dmSans(color: c.muted, size: 13),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        if (archived.isEmpty)
          AppCard(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                      child: Text('The menu archive is empty.',
                          style: dmSans(color: c.muted)))))
        else
          ...grouped.entries.map((entry) {
            final meta = _catMeta[entry.key] ?? ('📋', entry.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                padding: const EdgeInsets.all(0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                        child: Row(children: [
                          Text(meta.$1, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(meta.$2,
                              style: dmSans(
                                  size: 14,
                                  weight: FontWeight.w800,
                                  color: c.text)),
                        ]),
                      ),
                      const AppDivider(),
                      ...entry.value.map((p) => _ArchivedItemRow(
                            product: p,
                            onRestore: () =>
                                context.read<AppState>().restoreProduct(p.id),
                            onDelete: () => _confirmDelete(p),
                          )),
                    ]),
              ),
            );
          }),
      ]),
    );
  }

  void _confirmDelete(Product p) {
    final c = context.read<AppState>().colors;
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              backgroundColor: c.card,
              title: Text('Delete Permanently',
                  style:
                      dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
              content: Text(
                  'Permanently delete "${p.name}"? This action cannot be undone.',
                  style: dmSans(color: c.text2)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: dmSans(color: c.muted))),
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<AppState>().permanentlyDeleteProduct(p.id);
                    },
                    child: Text('Delete',
                        style:
                            dmSans(color: c.red, weight: FontWeight.w700))),
              ],
            ));
  }
}

class _ArchivedItemRow extends StatelessWidget {
  final Product product;
  final VoidCallback onRestore;
  final VoidCallback onDelete;
  const _ArchivedItemRow(
      {required this.product,
      required this.onRestore,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final daysLeft = product.archivedAt != null
        ? 30 - DateTime.now().difference(product.archivedAt!).inDays
        : 30;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
                child: Text(product.name,
                    style: dmSans(
                        size: 13, weight: FontWeight.w700, color: c.muted))),
            const SizedBox(width: 8),
            Text('₱${product.price.toStringAsFixed(2)}',
                style: dmSans(
                    size: 14, weight: FontWeight.w800, color: c.muted)),
          ]),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.timer_outlined, color: c.muted, size: 14),
              const SizedBox(width: 4),
              Text('$daysLeft days left', style: dmSans(size: 11, color: c.muted)),
              const Spacer(),
              GestureDetector(
                onTap: onRestore,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.bg,
                    border: Border.all(color: c.line),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text('↩️ Restore', style: dmSans(size: 11, weight: FontWeight.w700, color: c.primary)),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.bg,
                    border: Border.all(color: c.line),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text('🗑️ Delete', style: dmSans(size: 11, weight: FontWeight.w700, color: c.red)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}