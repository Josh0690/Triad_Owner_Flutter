import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});
  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final _search = TextEditingController();
  String _catFilter = 'all';
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    final productToRestock = state.productToRestock;
    if (productToRestock != null) {
      // Use a post-frame callback to show the dialog after the build is complete.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Clear the state first to avoid re-triggering
          context.read<AppState>().setProductToRestock(null);
          _showQuickRestockDialog(productToRestock);
        }
      });
    }

    final filtered = state.activeProducts.where((p) {
      final q = _search.text.toLowerCase();
      if (q.isNotEmpty && !p.name.toLowerCase().contains(q)) return false;
      if (_catFilter != 'all' && p.category != _catFilter) return false;
      if (_statusFilter == 'low' && p.stockStatus == 'ok') return false;
      return true;
    }).toList();

    return Column(children: [
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        child: Column(children: [
          // Stat cards
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 2.4,
            children: [
              KpiCard(emoji: '📦', value: '${state.totalSKUs}', label: 'Total SKUs', bgColor: c.primaryLight),
              KpiCard(emoji: '⚠️', value: '${state.needRestockCount}', label: 'Need Restock', bgColor: c.redLight),
              KpiCard(emoji: '✅', value: '${state.wellStockedCount}', label: 'Well Stocked', bgColor: c.greenLight),
              KpiCard(emoji: '💸', value: '₱${state.totalStockValue.toStringAsFixed(0)}', label: 'Stock Value', bgColor: c.amberLight),
            ],
          ),
          const SizedBox(height: 12),
          // Alerts
          if (state.lowStockProducts.isNotEmpty) ...[
            AppCard(
              padding: const EdgeInsets.all(0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                PanelHeader(title: '🚨 Alerts', trailing:
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: c.redLight, borderRadius: BorderRadius.circular(99)),
                    child: Text('${state.lowStockProducts.length}', style: dmSans(size: 11, weight: FontWeight.w700, color: c.red)))),
                const AppDivider(),
                ...state.lowStockProducts.map((p) => _AlertRow(
                  product: p,
                  onRestock: () => _showQuickRestockDialog(p),
                )),
              ]),
            ),
            const SizedBox(height: 12),
          ],
          // Inventory table
          AppCard(
            padding: const EdgeInsets.all(0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PanelHeader(title: 'Inventory', trailing: GestureDetector(
                onTap: _showAddProduct,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(8)),
                  child: Text('＋ Add', style: dmSans(size: 12, weight: FontWeight.w700, color: Colors.white)),
                ),
              )),
              const AppDivider(),
              // Search + filters
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(children: [
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    style: dmSans(size: 13, color: c.text),
                    decoration: InputDecoration(
                      hintText: 'Search products…',
                      hintStyle: dmSans(size: 13, color: c.muted),
                      prefixIcon: Icon(Icons.search, size: 16, color: c.muted),
                      filled: true, fillColor: c.bg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.primary, width: 1.5)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    _FilterChip(label: 'All', active: _statusFilter == 'all', onTap: () => setState(() => _statusFilter = 'all')),
                    const SizedBox(width: 6),
                    _FilterChip(label: '⚠ Low', active: _statusFilter == 'low', onTap: () => setState(() => _statusFilter = 'low')),
                    const SizedBox(width: 6),
                    Expanded(child: _CatDropdown(value: _catFilter, onChanged: (v) => setState(() => _catFilter = v ?? 'all'))),
                  ]),
                ]),
              ),
              const AppDivider(),
              // Product rows
              if (filtered.isEmpty)
                Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('No products found.', style: dmSans(color: c.muted))))
              else
                ...filtered.map((p) => _ProductRow(product: p, onEdit: () => _showEditProduct(p), onDelete: () => _confirmDelete(p))),
            ]),
          ),
          const SizedBox(height: 12),
          // Quick restock
          _QuickRestockPanel(),
          const SizedBox(height: 12),
          // Audit log
          _AuditPanel(),
        ]),
      )),
    ]);
  }

  void _showQuickRestockDialog(Product product) {
    showDialog(
      context: context,
      // Provide AppState to the dialog's context tree
      builder: (_) => ChangeNotifierProvider.value(
          value: context.read<AppState>(), child: _QuickRestockDialog(product: product)),
    );
  }

  void _showAddProduct() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _ProductModal(product: null));
  }

  void _showEditProduct(Product p) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _ProductModal(product: p));
  }

  void _confirmDelete(Product p) {
    final c = context.read<AppState>().colors;
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: context.read<AppState>().colors.card,
      title: Text('Archive Product', style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
      content: Text('Archive "${p.name}"? It will be moved to the Menu Archive and permanently deleted after 30 days.', style: dmSans(color: c.text2)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: dmSans(color: c.muted))),
        TextButton(onPressed: () { Navigator.pop(context); context.read<AppState>().archiveProduct(p.id); },
          child: Text('Archive', style: dmSans(color: c.red, weight: FontWeight.w700))),
      ],
    ));
  }
}

class _AlertRow extends StatelessWidget {
  final Product product;
  final VoidCallback onRestock;
  const _AlertRow({required this.product, required this.onRestock});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final isCrit = product.stockStatus == 'critical';
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: isCrit ? c.redLight : c.amberLight,
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(children: [
        Text(isCrit ? '🔴' : '🟡', style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(child: Text(product.name, style: dmSans(size: 13, weight: FontWeight.w700, color: c.text))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: isCrit ? c.red : c.amber, borderRadius: BorderRadius.circular(6)),
          child: Text('${product.qty} ${product.unit}', style: dmSans(size: 11, weight: FontWeight.w700, color: Colors.white)),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onRestock,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('Restock', style: dmSans(size: 11, weight: FontWeight.w700, color: Colors.white)),
          ),
        ),
      ]),
    );
  }
}

class _ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _ProductRow({required this.product, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final status = product.stockStatus;
    Color statusColor = status == 'critical' ? c.red : status == 'low' ? c.amber : c.green;
    String statusLabel = status == 'critical' ? 'Critical' : status == 'low' ? 'Low' : 'OK';
    Color statusBg = status == 'critical' ? c.redLight : status == 'low' ? c.amberLight : c.greenLight;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.name, style: dmSans(size: 13, weight: FontWeight.w700, color: c.text)),
          Text('${product.category} · ${product.unit}', style: dmSans(size: 11, color: c.muted)),
        ])),
        if (product.type == 'stock') ...[
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${product.qty}', style: dmSans(size: 14, weight: FontWeight.w800, color: statusColor)),
            StatusBadge(label: statusLabel, bg: statusBg, fg: statusColor),
          ]),
          const SizedBox(width: 8),
        ],
        Row(children: [
          GestureDetector(onTap: onEdit, child: Container(
            padding: const EdgeInsets.all(6),
            child: Text('✏️', style: const TextStyle(fontSize: 14)),
          )),
          GestureDetector(onTap: onDelete, child: Container(
            padding: const EdgeInsets.all(6),
            child: Icon(Icons.delete_outline, size: 16, color: c.red),
          )),
        ]),
      ]),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.active, required this.onTap});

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

class _CatDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;
  const _CatDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        value: value, isExpanded: true,
        style: dmSans(size: 12, color: c.text),
        dropdownColor: c.card,
        icon: Icon(Icons.expand_more, size: 16, color: c.muted),
        onChanged: onChanged,
        items: const [
          DropdownMenuItem(value: 'all', child: Text('All Categories')),
          DropdownMenuItem(value: 'hot-coffee', child: Text('☕ Hot Coffee')),
          DropdownMenuItem(value: 'iced-coffee', child: Text('🧊 Iced Coffee')),
          DropdownMenuItem(value: 'espresso', child: Text('⚡ Espresso')),
          DropdownMenuItem(value: 'frappe', child: Text('🥤 Frappe')),
          DropdownMenuItem(value: 'tea', child: Text('🍵 Tea')),
          DropdownMenuItem(value: 'pastries', child: Text('🥐 Pastries')),
          DropdownMenuItem(value: 'beans', child: Text('🫘 Beans')),
        ],
      )),
    );
  }
}

class _QuickRestockPanel extends StatefulWidget {
  @override
  State<_QuickRestockPanel> createState() => _QuickRestockPanelState();
}

class _QuickRestockPanelState extends State<_QuickRestockPanel> {
  int? _selectedId;
  final _productSearch = TextEditingController();
  final _productFocus = FocusNode();
  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _productSearch.dispose();
    _productFocus.dispose();
    _qty.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final trackedProducts = state.products.where((p) => p.type == 'stock').toList();

    return AppCard(
      padding: const EdgeInsets.all(0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PanelHeader(title: '⚡ Quick Restock'),
        const AppDivider(),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            // Product select
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Product', style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)),
              const SizedBox(height: 5),
              RawAutocomplete<Product>(
                textEditingController: _productSearch,
                focusNode: _productFocus,
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) return const Iterable<Product>.empty();
                  return trackedProducts.where((p) => p.name.toLowerCase().contains(textEditingValue.text.toLowerCase()));
                },
                displayStringForOption: (Product option) => option.name,
                onSelected: (Product selection) => setState(() => _selectedId = selection.id),
                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    style: dmSans(size: 13, color: c.text),
                    decoration: InputDecoration(
                      hintText: 'Type to search product…',
                      hintStyle: dmSans(size: 13, color: c.muted),
                      filled: true, fillColor: c.bg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.primary, width: 1.5)),
                    ),
                  );
                },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4, color: c.card,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9), side: BorderSide(color: c.line)),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width - 52,
                        child: ListView.builder(
                          padding: EdgeInsets.zero, shrinkWrap: true, itemCount: options.length,
                          itemBuilder: (BuildContext context, int index) {
                            final option = options.elementAt(index);
                            return ListTile(
                              dense: true,
                              title: Text(option.name, style: dmSans(size: 13, color: c.text)),
                              onTap: () => onSelected(option),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: AppTextField(controller: _qty, label: 'Qty to Add', hint: 'e.g. 10', keyboardType: TextInputType.number)),
              const SizedBox(width: 10),
              Expanded(child: AppTextField(controller: _cost, label: 'Unit Cost (₱)', hint: 'e.g. 270', keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: 10),
            AppTextField(controller: _note, label: 'Note', hint: 'e.g. Delivered by supplier…'),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: GestureDetector(
              onTap: _doRestock,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(9),
                  boxShadow: [BoxShadow(color: c.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]),
                child: Center(child: Text('📦 Confirm Restock', style: dmSans(size: 14, weight: FontWeight.w700, color: Colors.white))),
              ),
            )),
          ]),
        ),
      ]),
    );
  }

  void _doRestock() {
    if (_selectedId == null && _productSearch.text.isNotEmpty) {
      final match = context.read<AppState>().products.where((p) => p.type == 'stock' && p.name.toLowerCase() == _productSearch.text.toLowerCase()).firstOrNull;
      if (match != null) _selectedId = match.id;
    }

    if (_selectedId == null || _qty.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select a product and enter quantity.')));
      return;
    }
    final qty = int.tryParse(_qty.text) ?? 0;
    final cost = double.tryParse(_cost.text) ?? 0;
    final note = _note.text.trim();
    if (qty <= 0) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Enter a valid quantity.'))); return; }
    context.read<AppState>().restockProduct(_selectedId!, qty, cost, note);
    setState(() { _selectedId = null; _productSearch.clear(); _qty.clear(); _cost.clear(); _note.clear(); _productFocus.unfocus(); });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ Restocked successfully!')));
  }
}

class _AuditPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    return AppCard(
      padding: const EdgeInsets.all(0),
      child: Column(children: [
        PanelHeader(
          title: '📋 Recent Activity',
          trailing: GestureDetector(
            onTap: () => context.read<AppState>().setTab(6),
            child: Text('View All →', style: dmSans(size: 12, color: c.primary, weight: FontWeight.w600)),
          ),
        ),
        const AppDivider(),
        if (state.auditLog.isEmpty)
          Padding(padding: const EdgeInsets.all(20), child: Center(child: Text('No audit entries yet.', style: dmSans(color: c.muted))))
        else
          ...state.auditLog.take(5).map((e) => GestureDetector(
            onTap: () => _showAuditDetails(context, e),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
              child: Row(children: [
                Text(_auditIcon(e.type), style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 8),
                Expanded(child: Text(e.message, style: dmSans(size: 12, color: c.text2))),
                Text(e.time, style: dmSans(size: 11, color: c.muted)),
              ]),
            ),
          )),
      ]),
    );
  }

  String _auditIcon(String type) {
    switch (type) {
      case 'add': return '➕';
      case 'delete': return '🗑';
      case 'restock': return '📦';
      case 'refund': return '↩️';
      default: return '✏️';
    }
  }

  void _showAuditDetails(BuildContext context, AuditEntry entry) {
    final state = context.read<AppState>();
    final c = state.colors;

    Widget? content;
    String title = 'Audit Details';

    if (entry.objectId == null) {
      // No details to show, just the message
    } else if (entry.objectType == 'order') {
      final order = state.allOrders.where((o) => o.id == entry.objectId).firstOrNull;
      if (order != null) {
        title = 'Order #${order.id}';
        content = _OrderDetails(order: order);
      }
    } else if (entry.objectType == 'product') {
      final product = state.products.where((p) => p.id == entry.objectId).firstOrNull;
      title = 'Product Event';
      content = _ProductDetails(entry: entry, product: product);
    } else if (entry.objectType == 'staff') {
      final staff = state.staffList.where((s) => s.id == entry.objectId).firstOrNull;
      if (staff != null) {
        title = 'Staff Event: ${staff.fullName}';
        content = _StaffDetails(entry: entry, staff: staff);
      }
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.card,
        title: Text(title, style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
        content: SingleChildScrollView(child: content ?? Text(entry.message, style: dmSans(color: c.text2))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Close', style: dmSans(color: c.primary, weight: FontWeight.w700))),
        ],
      ),
    );
  }
}

class _OrderDetails extends StatelessWidget {
  final Order order;
  const _OrderDetails({required this.order});

  @override
  Widget build(BuildContext context) {
    final c = context.read<AppState>().colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Customer: ${order.customer}', style: dmSans(color: c.text2)),
        Text('Date: ${DateFormat('MMM d, yyyy hh:mm a').format(order.time)}', style: dmSans(color: c.text2)),
        const SizedBox(height: 10),
        const AppDivider(),
        const SizedBox(height: 10),
        ...order.items.map((item) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text('${item.name} ×${item.qty}', style: dmSans(color: c.text))),
            Text('₱${(item.price * item.qty).toStringAsFixed(2)}', style: dmSans(color: c.text)),
          ],
        )),
        const SizedBox(height: 10),
        const AppDivider(),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Total', style: dmSans(weight: FontWeight.w700, color: c.text)),
          Text('₱${order.total.toStringAsFixed(2)}', style: dmSans(weight: FontWeight.w700, color: c.text)),
        ]),
      ],
    );
  }
}

class _ProductDetails extends StatelessWidget {
  final AuditEntry entry;
  final Product? product; // Product can be null if it was deleted
  const _ProductDetails({required this.entry, this.product});

  @override
  Widget build(BuildContext context) {
    final c = context.read<AppState>().colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(entry.message, style: dmSans(color: c.text2, weight: FontWeight.w600)),
        if (product != null) ...[
          const SizedBox(height: 10),
          const AppDivider(),
          const SizedBox(height: 10),
          Text('Current Status:', style: dmSans(weight: FontWeight.w700, color: c.text)),
          Text('Stock: ${product!.qty} ${product!.unit}', style: dmSans(color: c.text2)),
          Text('Price: ₱${product!.price.toStringAsFixed(2)}', style: dmSans(color: c.text2)),
          Text('Category: ${product!.category}', style: dmSans(color: c.text2)),
        ] else if (entry.type == 'delete') ...[
          const SizedBox(height: 10),
          Text('(This product has been removed from the inventory.)', style: dmSans(color: c.muted, size: 12)),
        ]
      ],
    );
  }
}

class _StaffDetails extends StatelessWidget {
  final AuditEntry entry;
  final StaffMember? staff; // Can be null if deleted
  const _StaffDetails({required this.entry, this.staff});

  @override
  Widget build(BuildContext context) {
    final c = context.read<AppState>().colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(entry.message, style: dmSans(color: c.text2, weight: FontWeight.w600)),
        if (staff != null) ...[
          const SizedBox(height: 10),
          const AppDivider(),
          const SizedBox(height: 10),
          Text('Current Details:', style: dmSans(weight: FontWeight.w700, color: c.text)),
          Text('Role: ${staff!.role}', style: dmSans(color: c.text2)),
          Text('Status: ${staff!.status}', style: dmSans(color: c.text2)),
          Text('Email: ${staff!.email}', style: dmSans(color: c.text2)),
        ] else if (entry.type == 'delete') ...[
          const SizedBox(height: 10),
          Text('(This staff member has been archived.)', style: dmSans(color: c.muted, size: 12)),
        ]
      ],
    );
  }
}

class _QuickRestockDialog extends StatefulWidget {
  final Product product;
  const _QuickRestockDialog({required this.product});

  @override
  State<_QuickRestockDialog> createState() => _QuickRestockDialogState();
}

class _QuickRestockDialogState extends State<_QuickRestockDialog> {
  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _qty.dispose(); _cost.dispose(); _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.read<AppState>().colors;
    return AlertDialog(
      backgroundColor: c.card,
      title: Text('Restock: ${widget.product.name}', style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(controller: _qty, label: 'Qty to Add', hint: 'e.g. 10', keyboardType: TextInputType.number),
          const SizedBox(height: 10),
          AppTextField(controller: _cost, label: 'Unit Cost (₱)', hint: 'e.g. 270', keyboardType: TextInputType.number),
          const SizedBox(height: 10),
          AppTextField(controller: _note, label: 'Note', hint: 'e.g. Delivered by supplier…'),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: dmSans(color: c.muted))),
        TextButton(onPressed: _doRestock, child: Text('Confirm Restock', style: dmSans(color: c.primary, weight: FontWeight.w700))),
      ],
    );
  }

  void _doRestock() {
    final qty = int.tryParse(_qty.text) ?? 0;
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid quantity.')));
      return;
    }
    final cost = double.tryParse(_cost.text) ?? 0;
    final note = _note.text.trim();
    context.read<AppState>().restockProduct(widget.product.id, qty, cost, note);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ ${widget.product.name} restocked successfully!')));
  }
}

class _ProductModal extends StatefulWidget {
  final Product? product;
  const _ProductModal({this.product});
  @override
  State<_ProductModal> createState() => _ProductModalState();
}

class _ProductModalState extends State<_ProductModal> {
  late TextEditingController _name, _price, _cost, _qty, _threshold, _unit;
  String _cat = 'hot-coffee';
  String _type = 'manual';

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(text: p != null ? p.price.toString() : '');
    _cost = TextEditingController(text: p != null && p.cost > 0 ? p.cost.toString() : '');
    _qty = TextEditingController(text: p != null && p.type == 'stock' ? p.qty.toString() : '');
    _threshold = TextEditingController(text: p != null ? p.threshold.toString() : '5');
    _unit = TextEditingController(text: p?.unit ?? 'cups');
    _cat = p?.category ?? 'hot-coffee';
    _type = p?.type ?? 'manual';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final isEdit = widget.product != null;

    return Container(
      decoration: BoxDecoration(color: c.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 14),
        Text(isEdit ? 'Edit Product' : 'Add Product', style: playfair(size: 18, color: c.text)),
        const SizedBox(height: 16),
        AppTextField(controller: _name, label: 'Product Name', hint: 'e.g. Caramel Latte'),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: AppTextField(controller: _price, label: 'Selling Price (₱)', keyboardType: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(child: AppTextField(controller: _cost, label: 'Cost (₱)', keyboardType: TextInputType.number)),
        ]),
        const SizedBox(height: 12),
        AppTextField(controller: _unit, label: 'Unit', hint: 'cups / pcs / bags'),
        const SizedBox(height: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Category', style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(9)),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(
              value: _cat, isExpanded: true,
              style: dmSans(size: 13, color: c.text),
              dropdownColor: c.card,
              onChanged: (v) => setState(() => _cat = v!),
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
        ]),
        const SizedBox(height: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Type', style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)),
          const SizedBox(height: 5),
          Row(children: [
            _TypeChip(label: 'Manual', value: 'manual', groupValue: _type, onTap: () => setState(() => _type = 'manual')),
            const SizedBox(width: 8),
            _TypeChip(label: 'Tracked', value: 'stock', groupValue: _type, onTap: () => setState(() => _type = 'stock')),
          ]),
        ]),
        if (_type == 'stock') ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: AppTextField(controller: _qty, label: 'Quantity', keyboardType: TextInputType.number)),
            const SizedBox(width: 10),
            Expanded(child: AppTextField(controller: _threshold, label: 'Low Threshold', keyboardType: TextInputType.number)),
          ]),
        ],
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: OutlineButton2(label: 'Cancel', onTap: () => Navigator.pop(context))),
          const SizedBox(width: 10),
          Expanded(child: PrimaryButton(label: isEdit ? '✓ Save Changes' : '✓ Add Product', onTap: _save)),
        ]),
      ])),
    );
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Name is required.'))); return; }
    final state = context.read<AppState>();
    final p = Product(
      id: widget.product?.id ?? state.getNextProductId(),
      name: name, category: _cat, type: _type,
      qty: _type == 'stock' ? (int.tryParse(_qty.text) ?? 0) : 999,
      threshold: int.tryParse(_threshold.text) ?? 5,
      unit: _unit.text.trim().isEmpty ? 'pcs' : _unit.text.trim(),
      price: double.tryParse(_price.text) ?? 0,
      cost: double.tryParse(_cost.text) ?? 0,
    );
    if (widget.product != null) { state.updateProduct(p); } else { state.addProduct(p); }
    Navigator.pop(context);
  }
}

class _TypeChip extends StatelessWidget {
  final String label, value, groupValue;
  final VoidCallback onTap;
  const _TypeChip({required this.label, required this.value, required this.groupValue, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final active = value == groupValue;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? c.primaryLight : c.bg,
          border: Border.all(color: active ? c.primary : c.line, width: active ? 1.5 : 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: dmSans(size: 13, weight: FontWeight.w700, color: active ? c.primary : c.text2)),
      ),
    );
  }
}
