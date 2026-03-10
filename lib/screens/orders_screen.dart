import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  String _payFilter = 'all';
  String _typeFilter = 'all';
  DateTimeRange? _dateRange;
  int _page = 0;
  static const _perPage = 15;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    final all = state.allOrders.reversed.toList();
    final filtered = all.where((o) {
      final q = _search.text.toLowerCase();
      if (q.isNotEmpty && !o.customer.toLowerCase().contains(q) && !o.id.toString().contains(q)) return false;
      if (_payFilter != 'all' && o.payment != _payFilter) return false;
      if (_typeFilter != 'all' && o.orderType != _typeFilter) return false;
      if (_dateRange != null) {
        if (o.time.isBefore(_dateRange!.start) || o.time.isAfter(_dateRange!.end.add(const Duration(days: 1)))) return false;
      }
      return true;
    }).toList();

    final totalRev = filtered.fold(0.0, (s, o) => s + o.total);
    final dine = filtered.where((o) => o.orderType == 'dine-in').length;
    final take = filtered.where((o) => o.orderType == 'takeout').length;
    final vat = filtered.fold(0.0, (s, o) => s + o.tax);
    final avgOrd = filtered.isEmpty ? 0.0 : totalRev / filtered.length;

    final start = _page * _perPage;
    final pageItems = filtered.skip(start).take(_perPage).toList();
    final totalPages = (filtered.length / _perPage).ceil();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(children: [
        // KPI strip
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 2.4,
          children: [
            KpiCard(emoji: '🧾', value: '${filtered.length}', label: 'Total Orders', sub: 'All time', bgColor: c.primaryLight),
            KpiCard(emoji: '💰', value: '₱${totalRev.toStringAsFixed(0)}', label: 'Revenue', sub: 'Avg ₱${avgOrd.toStringAsFixed(2)}', bgColor: c.greenLight),
            KpiCard(emoji: '🍽', value: '$dine / $take', label: 'Dine-In / Takeout', bgColor: c.blueLight),
            KpiCard(emoji: '💸', value: '₱${vat.toStringAsFixed(0)}', label: 'VAT Collected', bgColor: c.amberLight),
          ],
        ),
        const SizedBox(height: 12),
        // Transaction History
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PanelHeader(
              title: 'Transaction History',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${filtered.length} results', style: dmSans(size: 11, color: c.muted)),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _showExportPicker(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(7)),
                      child: Row(children: [
                        const Text('📄', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Text('Export', style: dmSans(size: 11, weight: FontWeight.w700, color: c.text2)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            const AppDivider(),
            // Search + filters
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(children: [
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() { _page = 0; }),
                  style: dmSans(size: 13, color: c.text),
                  decoration: InputDecoration(
                    hintText: 'Order # or customer…',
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
                  Expanded(child: _buildDropdown('Payment', _payFilter, ['all','cash','gcash','paymaya'], ['All','💵 Cash','📱 GCash','💜 PayMaya'],
                    (v) => setState(() { _payFilter = v!; _page = 0; }))),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDropdown('Type', _typeFilter, ['all','dine-in','takeout'], ['All','🍽 Dine-In','🥡 Takeout'],
                    (v) => setState(() { _typeFilter = v!; _page = 0; }))),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: GestureDetector(
                    onTap: () async {
                      final r = await showDateRangePicker(context: context,
                        firstDate: DateTime(2024), lastDate: DateTime.now(),
                        builder: (ctx, child) => Theme(data: Theme.of(ctx).copyWith(
                          colorScheme: ColorScheme.light(primary: c.primary),
                        ), child: child!));
                      if (r != null) setState(() { _dateRange = r; _page = 0; });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: c.bg, border: Border.all(color: _dateRange != null ? c.primary : c.line), borderRadius: BorderRadius.circular(9)),
                      child: Row(children: [
                        Icon(Icons.calendar_today, size: 14, color: c.muted),
                        const SizedBox(width: 6),
                        Expanded(child: Text(_dateRange != null
                          ? '${DateFormat('MMM d').format(_dateRange!.start)} → ${DateFormat('MMM d').format(_dateRange!.end)}'
                          : 'Date range',
                          style: dmSans(size: 12, color: _dateRange != null ? c.text : c.muted))),
                      ]),
                    ),
                  )),
                  if (_dateRange != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(onTap: () => setState(() { _dateRange = null; _page = 0; }),
                      child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(9)),
                        child: Text('All', style: dmSans(size: 12, weight: FontWeight.w700, color: c.primary)))),
                  ],
                ]),
              ]),
            ),
            const AppDivider(),
            // Order rows
            if (pageItems.isEmpty)
              Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('No orders found.', style: dmSans(color: c.muted))))
            else
              ...pageItems.map((o) => _OrderRow(
                order: o,
                onShowReceipt: () => _showReceipt(context, o),
                onRefund: () => _confirmRefund(context, o),
              )),
            // Pagination
            if (totalPages > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Showing ${start + 1}–${(start + pageItems.length)} of ${filtered.length}', style: dmSans(size: 11, color: c.muted)),
                  Row(children: [
                    GestureDetector(onTap: _page > 0 ? () => setState(() => _page--) : null,
                      child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: c.bg, border: Border.all(color: _page > 0 ? c.line : c.line.withOpacity(0.4)), borderRadius: BorderRadius.circular(7)),
                        child: Text('← Prev', style: dmSans(size: 12, color: _page > 0 ? c.text : c.muted)))),
                    const SizedBox(width: 8),
                    Text('${_page + 1} / $totalPages', style: dmSans(size: 12, weight: FontWeight.w700, color: c.text)),
                    const SizedBox(width: 8),
                    GestureDetector(onTap: _page < totalPages - 1 ? () => setState(() => _page++) : null,
                      child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: c.bg, border: Border.all(color: _page < totalPages - 1 ? c.line : c.line.withOpacity(0.4)), borderRadius: BorderRadius.circular(7)),
                        child: Text('Next →', style: dmSans(size: 12, color: _page < totalPages - 1 ? c.text : c.muted)))),
                  ]),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }

  void _showExportPicker(BuildContext context) {
    final c = context.read<AppState>().colors;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 36, height: 4, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(99))),
          const SizedBox(height: 12),
          Text('Export Order Report', style: playfair(size: 20, weight: FontWeight.w900, color: c.text)),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: PrimaryButton(label: "Today's Report", onTap: () => _export(context, 'today'))),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: PrimaryButton(label: "This Week's Report", onTap: () => _export(context, 'week'))),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: PrimaryButton(label: "This Month's Report", onTap: () => _export(context, 'month'))),
        ]),
      ),
    );
  }

  void _export(BuildContext context, String period) async {
    Navigator.pop(context); // Close the bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exporting ${period} report...'), duration: const Duration(seconds: 10))
    );
    await context.read<AppState>().exportOrdersForPeriod(period);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Report exported successfully!'))
    );
  }

  void _showReceipt(BuildContext context, Order order) {
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<AppState>(),
        child: _ReceiptDialog(order: order),
      ),
    );
  }

  void _confirmRefund(BuildContext context, Order order) {
    final c = context.read<AppState>().colors;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.card,
        title: Text('Confirm Refund', style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
        content: Text('Are you sure you want to refund Order #${order.id} for ₱${order.total.toStringAsFixed(2)}?', style: dmSans(color: c.text2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: dmSans(color: c.muted)),
          ),
          TextButton(
            onPressed: () {
              context.read<AppState>().refundOrder(order.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Order #${order.id} has been refunded.'))
              );
            },
            child: Text('Refund', style: dmSans(color: c.red, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> values, List<String> labels, ValueChanged<String?> onChanged) {
    final c = context.watch<AppState>().colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(9)),
      child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        value: value, isExpanded: true,
        style: dmSans(size: 12, color: c.text),
        dropdownColor: c.card,
        icon: Icon(Icons.expand_more, size: 16, color: c.muted),
        onChanged: onChanged,
        items: List.generate(values.length, (i) => DropdownMenuItem(value: values[i], child: Text(labels[i]))),
      )),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final Order order;
  final VoidCallback onShowReceipt;
  final VoidCallback onRefund;
  const _OrderRow({required this.order, required this.onShowReceipt, required this.onRefund});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final isRefunded = order.status == 'refunded';
    final payColors = {'cash': c.green, 'gcash': c.blue, 'paymaya': Colors.purple};
    final payLabels = {'cash': '💵 Cash', 'gcash': '📱 GCash', 'paymaya': '💜 PayMaya'};
    final payColor = payColors[order.payment] ?? c.muted;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('#${order.id}', style: dmSans(size: 12, weight: FontWeight.w800, color: c.primary)),
            const SizedBox(width: 6),
            Text(order.customer, style: dmSans(size: 13, weight: FontWeight.w600, color: c.text)),
            const Spacer(),
            Text('₱${order.total.toStringAsFixed(2)}', style: dmSans(size: 13, weight: FontWeight.w800, color: c.text)),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(child: Text(order.items.map((i) => '${i.name} ×${i.qty}').join(', '),
              style: dmSans(size: 11, color: c.muted), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 5),
          Row(children: [
            _badge(payLabels[order.payment] ?? '', payColor.withOpacity(0.12), payColor),
            const SizedBox(width: 6),
            _badge(order.orderType == 'dine-in' ? '🍽 Dine-In' : '🥡 Takeout', c.blueLight, c.blue),
            const Spacer(),
            Text(DateFormat('MMM d, hh:mm a').format(order.time), style: dmSans(size: 10, color: c.muted)),
          ]),
          if (isRefunded) ...[
            const SizedBox(height: 10),
            _badge('REFUNDED', c.redLight, c.red),
          ] else ...[
            const SizedBox(height: 10),
            Row(children: [
              _actionButton(context, '📄 Show Receipt', c.primary, onShowReceipt),
              const SizedBox(width: 8),
              _actionButton(context, '↩️ Refund', c.red, onRefund),
            ]),
          ],
        ])),
      ]),
    );
  }

  Widget _badge(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(label, style: dmSans(size: 10, weight: FontWeight.w700, color: fg)),
    );
  }

  Widget _actionButton(BuildContext context, String label, Color color, VoidCallback onTap) {
    final c = context.read<AppState>().colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: c.bg,
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(label, style: dmSans(size: 11, weight: FontWeight.w700, color: color)),
      ),
    );
  }
}

class _ReceiptDialog extends StatelessWidget {
  final Order order;
  const _ReceiptDialog({required this.order});

  @override
  Widget build(BuildContext context) {
    final c = context.read<AppState>().colors;
    return AlertDialog(
      backgroundColor: c.card,
      title: Text('Receipt', style: playfair(size: 18, color: c.text)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order #${order.id}', style: dmSans(weight: FontWeight.w700, color: c.text)),
            Text('Customer: ${order.customer}', style: dmSans(color: c.text2)),
            Text('Date: ${DateFormat('MMM d, yyyy hh:mm a').format(order.time)}', style: dmSans(color: c.text2)),
            const SizedBox(height: 10),
            const AppDivider(),
            const SizedBox(height: 10),
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('${item.name} ×${item.qty}', style: dmSans(color: c.text))),
                  Text('₱${(item.price * item.qty).toStringAsFixed(2)}', style: dmSans(color: c.text)),
                ],
              ),
            )),
            const SizedBox(height: 10),
            const AppDivider(),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Subtotal', style: dmSans(color: c.text2)),
              Text('₱${order.subtotal.toStringAsFixed(2)}', style: dmSans(color: c.text2)),
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('VAT (12%)', style: dmSans(color: c.text2)),
              Text('₱${order.tax.toStringAsFixed(2)}', style: dmSans(color: c.text2)),
            ]),
            const SizedBox(height: 5),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Total', style: dmSans(weight: FontWeight.w700, color: c.text, size: 14)),
              Text('₱${order.total.toStringAsFixed(2)}', style: dmSans(weight: FontWeight.w700, color: c.text, size: 14)),
            ]),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Close', style: dmSans(color: c.primary, weight: FontWeight.w700))),
      ],
    );
  }
}
