import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  final _search = TextEditingController();
  String _typeFilter = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    final filteredLog = state.auditLog.where((e) {
      final q = _search.text.toLowerCase();
      if (q.isNotEmpty && !e.message.toLowerCase().contains(q)) return false;
      if (_typeFilter != 'all' && e.type != _typeFilter) return false;
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: AppCard(
        padding: const EdgeInsets.all(0),
        child: Column(children: [
          PanelHeader(title: 'Full Audit Log', trailing: Text('${filteredLog.length} entries', style: dmSans(size: 11, color: c.muted))),
          const AppDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: dmSans(size: 13, color: c.text),
                decoration: InputDecoration(
                  hintText: 'Search log messages…',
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _FilterChip(label: 'All', active: _typeFilter == 'all', onTap: () => setState(() => _typeFilter = 'all')),
                  _FilterChip(label: '📦 Restock', active: _typeFilter == 'restock', onTap: () => setState(() => _typeFilter = 'restock')),
                  _FilterChip(label: '➕ Add', active: _typeFilter == 'add', onTap: () => setState(() => _typeFilter = 'add')),
                  _FilterChip(label: '✏️ Edit', active: _typeFilter == 'edit', onTap: () => setState(() => _typeFilter = 'edit')),
                  _FilterChip(label: '🗑 Delete', active: _typeFilter == 'delete', onTap: () => setState(() => _typeFilter = 'delete')),
                  _FilterChip(label: '↩️ Refund', active: _typeFilter == 'refund', onTap: () => setState(() => _typeFilter = 'refund')),
                ].expand((w) => [w, const SizedBox(width: 6)]).toList()..removeLast()),
              ),
            ]),
          ),
          const AppDivider(),
          if (filteredLog.isEmpty)
            Padding(padding: const EdgeInsets.all(20), child: Center(child: Text('No audit entries found.', style: dmSans(color: c.muted))))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredLog.length,
              itemBuilder: (context, index) {
                final e = filteredLog[index];
                return GestureDetector(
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
                );
              },
            ),
        ]),
      ),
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