import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _search = TextEditingController();
  String _catFilter = 'all';

  static const _catMeta = {
    'hot-coffee':  ('☕', 'Hot Coffee'),
    'iced-coffee': ('🧊', 'Iced Coffee'),
    'espresso':    ('⚡', 'Espresso'),
    'frappe':      ('🥤', 'Frappe'),
    'tea':         ('🍵', 'Tea'),
    'pastries':    ('🥐', 'Pastries'),
    'beans':       ('🫘', 'Beans'),
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final q = _search.text.toLowerCase();

    final filtered = state.activeProducts.where((p) {
      if (q.isNotEmpty && !p.name.toLowerCase().contains(q)) return false;
      if (_catFilter != 'all' && p.category != _catFilter) return false;
      return true;
    }).toList();

    // Group by category
    final Map<String, List<Product>> grouped = {};
    for (final p in filtered) {
      grouped.putIfAbsent(p.category, () => []).add(p);
    }

    final totalItems = state.activeProducts.length;
    final avail = state.activeProducts.where((p) => p.availability == 'available').length;
    final cats = state.activeProducts.map((p) => p.category).toSet().length;
    final avgPrice = state.activeProducts.isEmpty ? 0.0 : state.activeProducts.fold(0.0, (s, p) => s + p.price) / state.activeProducts.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(children: [
        // KPI strip
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 2.4,
          children: [
            KpiCard(emoji: '🍽', value: '$totalItems', label: 'Total Items', bgColor: c.primaryLight),
            KpiCard(emoji: '✅', value: '$avail', label: 'Available', bgColor: c.greenLight),
            KpiCard(emoji: '💰', value: '₱${avgPrice.toStringAsFixed(2)}', label: 'Avg Price', bgColor: c.amberLight),
            KpiCard(emoji: '📂', value: '$cats', label: 'Categories', bgColor: c.blueLight),
          ],
        ),
        const SizedBox(height: 12),
        // Search + category filter
        AppCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(children: [
            Row(children: [
              Expanded(child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: dmSans(size: 13, color: c.text),
                decoration: InputDecoration(
                  hintText: 'Search items…',
                  hintStyle: dmSans(size: 13, color: c.muted),
                  prefixIcon: Icon(Icons.search, size: 16, color: c.muted),
                  filled: true, fillColor: c.bg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.primary, width: 1.5)),
                ),
              )),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _showAddItem,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(9)),
                  child: Text('＋ Add', style: dmSans(size: 13, weight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _CatChip(label: 'All', active: _catFilter == 'all', onTap: () => setState(() => _catFilter = 'all')),
                ..._catMeta.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: _CatChip(label: '${e.value.$1} ${e.value.$2}', active: _catFilter == e.key, onTap: () => setState(() => _catFilter = e.key)),
                )),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // Menu items by category
        if (filtered.isEmpty)
          AppCard(child: Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('No items found.', style: dmSans(color: c.muted)))))
        else
          ...grouped.entries.map((entry) {
            final meta = _catMeta[entry.key] ?? ('📋', entry.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                padding: const EdgeInsets.all(0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                    child: Row(children: [
                      Text(meta.$1, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Text(meta.$2, style: dmSans(size: 14, weight: FontWeight.w800, color: c.text)),
                      const Spacer(),
                      StatusBadge(label: '${entry.value.length}', bg: c.primaryLight, fg: c.primary),
                    ]),
                  ),
                  const AppDivider(),
                  ...entry.value.map((p) => _MenuItemRow(product: p,
                    onEdit: () => _showEditItem(p),
                    onDelete: () => _confirmDelete(p))),
                ]),
              ),
            );
          }),
      ]),
    );
  }

  void _showAddItem() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _MenuItemModal(product: null));
  }

  void _showEditItem(Product p) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _MenuItemModal(product: p));
  }

  void _confirmDelete(Product p) {
    final c = context.read<AppState>().colors;
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: c.card,
      title: Text('Archive Item', style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
      content: Text('Archive "${p.name}"? It will be moved to the Menu Archive and permanently deleted after 30 days.', style: dmSans(color: c.text2)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: dmSans(color: c.muted))),
        TextButton(onPressed: () { Navigator.pop(context); context.read<AppState>().archiveProduct(p.id); },
          child: Text('Archive', style: dmSans(color: c.red, weight: FontWeight.w700))),
      ],
    ));
  }
}

class _CatChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _CatChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? c.primary : c.bg,
          border: Border.all(color: active ? c.primary : c.line),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: dmSans(size: 12, weight: FontWeight.w700, color: active ? Colors.white : c.text2)),
      ),
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _MenuItemRow({required this.product, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final isAvailable = product.availability == 'available';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.name, style: dmSans(size: 13, weight: FontWeight.w700, color: isAvailable ? c.text : c.muted)),
          Row(children: [
            if (!isAvailable)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: StatusBadge(label: 'Unavailable', bg: c.redLight, fg: c.red),
              ),
            Text('${product.unit} · ${product.type == 'stock' ? 'Tracked' : 'Manual'}', style: dmSans(size: 11, color: c.muted)),
          ]),
        ])),
        const SizedBox(width: 8),
        Text('₱${product.price.toStringAsFixed(2)}', style: dmSans(size: 14, weight: FontWeight.w800, color: isAvailable ? c.primary : c.muted)),
        const SizedBox(width: 8),
        GestureDetector(onTap: onEdit, child: Opacity(
          opacity: isAvailable ? 1.0 : 0.5,
          child: Padding(padding: const EdgeInsets.all(4), child: Text('✏️', style: const TextStyle(fontSize: 14))))),
        GestureDetector(onTap: onDelete, child: Padding(padding: const EdgeInsets.all(4), child: Icon(Icons.delete_outline, size: 16, color: isAvailable ? c.red : c.muted))),
      ]),
    );
  }
}

class _MenuItemModal extends StatefulWidget {
  final Product? product;
  const _MenuItemModal({this.product});
  @override
  State<_MenuItemModal> createState() => _MenuItemModalState();
}

class _MenuItemModalState extends State<_MenuItemModal> {
  late TextEditingController _name, _price, _cost, _unit, _qty, _threshold;
  String _cat = 'hot-coffee';
  String _type = 'manual'; // 'manual' or 'stock'
  String _availability = 'available'; // 'available' or 'unavailable'

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(text: p != null && p.price > 0 ? p.price.toStringAsFixed(2) : '');
    _cost = TextEditingController(text: p != null && p.cost > 0 ? p.cost.toString() : '');
    _unit = TextEditingController(text: p?.unit ?? 'cups');
    _qty = TextEditingController(text: p != null && p.type == 'stock' ? p.qty.toString() : '0');
    _threshold = TextEditingController(text: p != null && p.type == 'stock' ? p.threshold.toString() : '5');
    _cat = p?.category ?? 'hot-coffee';
    _type = p?.type ?? 'manual';
    _availability = p?.availability ?? 'available';
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _cost.dispose();
    _unit.dispose();
    _qty.dispose();
    _threshold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final isEdit = widget.product != null;
    final price = double.tryParse(_price.text) ?? 0;

    return Container(
      decoration: BoxDecoration(color: c.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 14),
        Text(isEdit ? 'Edit Menu Item' : 'Add Menu Item', style: playfair(size: 18, color: c.text)),
        const SizedBox(height: 8),
        // Price preview
        Container(
          width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            Text('₱${price.toStringAsFixed(2)}', style: playfair(size: 26, color: c.primary)),
            Text('Selling Price (incl. 12% VAT)', style: dmSans(size: 11, color: c.muted)),
          ]),
        ),
        const SizedBox(height: 14),
        AppTextField(controller: _name, label: 'Item Name', hint: 'e.g. Hazelnut Latte'),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: AppTextField(controller: _price, label: 'Selling Price (₱)', keyboardType: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(child: AppTextField(controller: _cost, label: 'Cost / COGS (₱)', keyboardType: TextInputType.number)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: AppTextField(controller: _unit, label: 'Unit', hint: 'cups / pcs / bags')),
          const SizedBox(width: 10),
          Expanded(child: _CatDropdownField(value: _cat, onChanged: (v) => setState(() => _cat = v!))),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _LabeledDropdown(label: 'Availability', value: _availability, items: const ['available', 'unavailable'], labels: const ['Available', 'Unavailable'], onChanged: (v) => setState(() => _availability = v!))),
          const SizedBox(width: 10),
          Expanded(child: _LabeledDropdown(label: 'Type', value: _type, items: const ['manual', 'stock'], labels: const ['Manual (Unlimited)', 'Tracked (Stock)'], onChanged: (v) => setState(() => _type = v!))),
        ]),
        if (_type == 'stock') ...[
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: AppTextField(controller: _qty, label: 'Current Stock', keyboardType: TextInputType.number)),
            const SizedBox(width: 10),
            Expanded(child: AppTextField(controller: _threshold, label: 'Low Threshold', keyboardType: TextInputType.number)),
          ]),
        ],
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: OutlineButton2(label: 'Cancel', onTap: () => Navigator.pop(context))),
          const SizedBox(width: 10),
          Expanded(child: PrimaryButton(label: isEdit ? '✓ Save' : '✓ Add Item', onTap: _save)),
        ]),
      ])),
    );
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Name required.'))); return; }
    final state = context.read<AppState>();
    final p = Product(
      id: widget.product?.id ?? state.getNextProductId(),
      name: name, category: _cat, type: _type, availability: _availability,
      qty: _type == 'stock' ? (int.tryParse(_qty.text) ?? 0) : 999,
      threshold: _type == 'stock' ? (int.tryParse(_threshold.text) ?? 5) : 0,
      unit: _unit.text.trim().isEmpty ? 'cups' : _unit.text.trim(),
      price: double.tryParse(_price.text) ?? 0,
      cost: double.tryParse(_cost.text) ?? 0,
    );
    if (widget.product != null) { state.updateProduct(p); } else { state.addProduct(p); }
    Navigator.pop(context);
  }
}

class _LabeledDropdown extends StatelessWidget {
  final String label, value;
  final List<String> items;
  final List<String> labels;
  final ValueChanged<String?> onChanged;
  const _LabeledDropdown({required this.label, required this.value, required this.items, required this.labels, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)),
      const SizedBox(height: 5),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(9)),
        child: DropdownButtonHideUnderline(child: DropdownButton<String>(
          value: value, isExpanded: true,
          style: dmSans(size: 13, color: c.text),
          dropdownColor: c.card,
          icon: Icon(Icons.expand_more, size: 16, color: c.muted),
          onChanged: onChanged,
          items: List.generate(items.length, (i) => DropdownMenuItem(value: items[i], child: Text(labels[i]))),
        )),
      ),
    ]);
  }
}

class _CatDropdownField extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;
  const _CatDropdownField({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Category', style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)),
      const SizedBox(height: 5),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(9)),
        child: DropdownButtonHideUnderline(child: DropdownButton<String>(
          value: value, isExpanded: true,
          style: dmSans(size: 12, color: c.text),
          dropdownColor: c.card,
          icon: Icon(Icons.expand_more, size: 16, color: c.muted),
          onChanged: onChanged,
          items: const [
            DropdownMenuItem(value: 'hot-coffee', child: Text('☕ Hot Coffee')),
            DropdownMenuItem(value: 'iced-coffee', child: Text('🧊 Iced Coffee')),
            DropdownMenuItem(value: 'espresso', child: Text('⚡ Espresso')),
            DropdownMenuItem(value: 'frappe', child: Text('🥤 Frappe')),
            DropdownMenuItem(value: 'tea', child: Text('🍵 Tea')),
            DropdownMenuItem(value: 'pastries', child: Text('🥐 Pastries')),
            DropdownMenuItem(value: 'beans', child: Text('🫘 Beans')),
          ],
        )),
      ),
    ]);
  }
}
