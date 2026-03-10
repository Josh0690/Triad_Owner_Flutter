import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Period tabs
        _PeriodTabs(),
        const SizedBox(height: 12),
        // KPI Grid
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 2.4,
          children: [
            KpiCard(emoji: '💰', value: '₱${state.revenue.toStringAsFixed(2)}', label: 'Revenue', sub: '${state.orderCount} orders', bgColor: c.primaryLight),
            KpiCard(emoji: '🧾', value: '${state.orderCount}', label: 'Orders', sub: 'Avg ₱${state.avgOrder.toStringAsFixed(2)}', bgColor: c.greenLight),
            KpiCard(emoji: '👥', value: '${state.customerCount}', label: 'Customers', sub: '${state.dineInCount} dine · ${state.takeoutCount} take', bgColor: c.blueLight),
            KpiCard(emoji: '☕', value: '${state.itemsSold}', label: 'Items Sold', bgColor: c.amberLight),
          ],
        ),
        const SizedBox(height: 12),
        // Revenue chart
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(children: [
            PanelHeader(
                title: 'Revenue Overview',
                trailing: Text(
                    state.period == 'today' ? 'Today by hour' : (state.period == 'week' ? 'Last 7 days' : 'Last 30 days'),
                    style: dmSans(size: 11, color: c.muted))),
            const AppDivider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: _RevenueChart(),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // Order Types donut
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(children: [
            PanelHeader(title: 'Order Types'),
            const AppDivider(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: _OrderTypesDonut(),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // Top Sellers
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PanelHeader(title: '🏆 Top Sellers'),
            const AppDivider(),
            _TopSellers(),
          ]),
        ),
        const SizedBox(height: 12),
        // Payment breakdown
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(children: [
            PanelHeader(title: '💳 Payments'),
            const AppDivider(),
            Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 14), child: _PaymentBreakdown()),
          ]),
        ),
        const SizedBox(height: 12),
        // Financial summary
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Financial Summary', style: dmSans(size: 14, weight: FontWeight.w800, color: c.text)),
            const SizedBox(height: 10),
            _FinRow('Gross Revenue', '₱${state.revenue.toStringAsFixed(2)}', bold: true),
            _FinRow('VAT (12%)', '₱${(state.revenue * 0.12 / 1.12).toStringAsFixed(2)}'),
            _FinRow('Net Revenue', '₱${(state.revenue / 1.12).toStringAsFixed(2)}', color: c.green),
            const SizedBox(height: 8),
            Container(height: 1, color: c.line),
            const SizedBox(height: 8),
            _FinRow('Total Orders', '${state.orderCount}', bold: true),
          ]),
        ),
        const SizedBox(height: 12),
        // Recent Orders
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PanelHeader(title: 'Recent Orders'),
            const AppDivider(),
            _RecentOrders(),
          ]),
        ),
      ]),
    );
  }

  Widget _FinRow(String label, String value, {bool bold = false, Color? color}) {
    return Builder(builder: (ctx) {
      final c = ctx.watch<AppState>().colors;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: dmSans(size: 13, color: c.text2)),
          Text(value, style: dmSans(size: 13, weight: bold ? FontWeight.w700 : FontWeight.w600, color: color ?? c.text)),
        ]),
      );
    });
  }
}

class _PeriodTabs extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.bg, borderRadius: BorderRadius.circular(9),
        border: Border.all(color: c.line, width: 1.5),
      ),
      child: Row(children: [
        for (final p in [('today', 'Today'), ('week', 'Week'), ('month', 'Month')])
          Expanded(child: GestureDetector(
            onTap: () => state.setPeriod(p.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: state.period == p.$1 ? c.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                boxShadow: state.period == p.$1 ? [BoxShadow(color: c.primary.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))] : [],
              ),
              child: Text(p.$2, textAlign: TextAlign.center,
                style: dmSans(size: 13, weight: FontWeight.w600, color: state.period == p.$1 ? Colors.white : c.muted)),
            ),
          )),
      ]),
    );
  }
}

class _RevenueChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    final List<double> data;
    switch (state.period) {
      case 'week':
        data = state.revenueForWeek;
        break;
      case 'month':
        data = state.revenueForMonth;
        break;
      case 'today':
      default:
        data = state.revenueByHour;
        break;
    }

    final maxVal = data.reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 110,
      child: LineChart(LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: c.line, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true, reservedSize: 18,
            getTitlesWidget: (val, meta) {
              String text;
              final v = val.toInt();

              switch (state.period) {
                case 'today':
                  if (v < 0 || v >= data.length || v % 2 != 0) return const SizedBox.shrink();
                  final hour = 7 + v;
                  text = hour <= 12 ? '${hour}am' : '${hour - 12}pm';
                  break;
                case 'week':
                  if (v < 0 || v >= data.length) return const SizedBox.shrink();
                  // If data is for more than 7 days, it can lead to duplicate day names.
                  // Switch to day-of-month and skip some labels to avoid clutter.
                  final day = DateTime.now().subtract(Duration(days: (data.length - 1) - v));
                  if (data.length > 7) {
                    if (v.isOdd) return const SizedBox.shrink();
                    text = DateFormat.d().format(day);
                  } else {
                    text = DateFormat.E().format(day);
                  }
                  break;
                case 'month':
                default:
                  if (v < 0 || v >= data.length) return const SizedBox.shrink();
                  if (v % 7 != 0 && v != (data.length - 1)) return const SizedBox.shrink();
                  final day = DateTime.now().subtract(Duration(days: (data.length - 1) - v));
                  text = DateFormat.d().format(day);
                  break;
              }
              return Text(text, style: dmSans(size: 9, color: c.muted));
            },
          )),
        ),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: maxVal == 0 ? 100 : maxVal * 1.2,
        lineBarsData: [LineChartBarData(
          spots: List.generate(data.length, (i) => FlSpot(i.toDouble(), data[i])),
          isCurved: true, color: c.primary, barWidth: 2.5,
          belowBarData: BarAreaData(show: true, color: c.primary.withOpacity(0.1)),
          dotData: FlDotData(show: false),
        )],
      )),
    );
  }
}

class _OrderTypesDonut extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final dine = state.dineInCount.toDouble();
    final take = state.takeoutCount.toDouble();
    final total = dine + take;

    return Row(children: [
      SizedBox(
        width: 100, height: 100,
        child: Stack(alignment: Alignment.center, children: [
          PieChart(PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 32,
            sections: total == 0
              ? [PieChartSectionData(value: 1, color: c.line, radius: 18, title: '')]
              : [
                  PieChartSectionData(value: dine, color: c.blue, radius: 18, title: ''),
                  PieChartSectionData(value: take, color: c.green, radius: 18, title: ''),
                ],
          )),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${total.toInt()}', style: dmSans(size: 18, weight: FontWeight.w800, color: c.text)),
            Text('orders', style: dmSans(size: 10, color: c.muted)),
          ]),
        ]),
      ),
      const SizedBox(width: 16),
      Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        _LegendItem(color: c.blue, label: 'Dine-In', value: '${state.dineInCount}'),
        const SizedBox(height: 8),
        _LegendItem(color: c.green, label: 'Takeout', value: '${state.takeoutCount}'),
      ]),
    ]);
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  const _LegendItem({required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 6),
      Text(label, style: dmSans(size: 13, color: c.text2)),
      const SizedBox(width: 8),
      Text(value, style: dmSans(size: 13, weight: FontWeight.w700, color: c.text)),
    ]);
  }
}

class _TopSellers extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final sellers = state.topSellers;
    if (sellers.isEmpty) {
      return Padding(padding: const EdgeInsets.all(20), child: Center(child: Text('No sales yet.', style: dmSans(color: c.muted))));
    }
    final maxVal = sellers.values.reduce((a, b) => a > b ? a : b).toDouble();
    return Column(
      children: sellers.entries.toList().asMap().entries.map((e) {
        final idx = e.key;
        final entry = e.value;
        final pct = maxVal == 0 ? 0.0 : entry.value / maxVal;
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Row(children: [
            Container(
              width: 20, height: 20,
              decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(5)),
              child: Center(child: Text('${idx + 1}', style: dmSans(size: 10, weight: FontWeight.w800, color: c.primary))),
            ),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(entry.key, style: dmSans(size: 13, weight: FontWeight.w600, color: c.text)),
              const SizedBox(height: 3),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: pct, minHeight: 5,
                  backgroundColor: c.line,
                  valueColor: AlwaysStoppedAnimation(c.primary),
                ),
              ),
            ])),
            const SizedBox(width: 8),
            Text('${entry.value}x', style: dmSans(size: 12, weight: FontWeight.w700, color: c.primary)),
          ]),
        );
      }).toList(),
    );
  }
}

class _PaymentBreakdown extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final breakdown = state.paymentBreakdown;
    final total = breakdown.values.fold(0.0, (s, v) => s + v);

    final payInfo = {
      'cash': ('💵 Cash', c.green),
      'gcash': ('📱 GCash', c.blue),
      'paymaya': ('💜 PayMaya', c.primaryLight == c.primary ? c.primary : Colors.purple),
    };

    return Column(
      children: breakdown.entries.map((e) {
        final info = payInfo[e.key]!;
        final pct = total == 0 ? 0.0 : e.value / total;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Text(info.$1, style: dmSans(size: 13, weight: FontWeight.w600, color: c.text2)),
            const SizedBox(width: 8),
            Expanded(child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: pct, minHeight: 7,
                backgroundColor: c.line,
                valueColor: AlwaysStoppedAnimation(c.primary),
              ),
            )),
            const SizedBox(width: 8),
            Text('₱${e.value.toStringAsFixed(0)}', style: dmSans(size: 12, weight: FontWeight.w700, color: c.text)),
          ]),
        );
      }).toList(),
    );
  }
}

class _RecentOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final orders = state.filteredOrders.reversed.take(5).toList();
    if (orders.isEmpty) {
      return Padding(padding: const EdgeInsets.all(20), child: Center(child: Text('No orders yet.', style: dmSans(color: c.muted))));
    }
    return Column(
      children: orders.map((o) => Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('#${o.id} · ${o.customer}', style: dmSans(size: 13, weight: FontWeight.w700, color: c.text)),
            Text(o.items.map((i) => '${i.name} ×${i.qty}').join(', '),
              style: dmSans(size: 11, color: c.muted), overflow: TextOverflow.ellipsis),
          ])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('₱${o.total.toStringAsFixed(2)}', style: dmSans(size: 13, weight: FontWeight.w700, color: c.primary)),
            Text(DateFormat('hh:mm a').format(o.time), style: dmSans(size: 11, color: c.muted)),
          ]),
        ]),
      )).toList(),
    );
  }
}
