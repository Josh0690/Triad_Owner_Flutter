import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class AppState extends ChangeNotifier {
  AppThemeMode themeMode = AppThemeMode.light;
  String ownerName = 'Josh Estrada';
  String ownerEmoji = '🧑‍💼';
  int currentTab = 0; // 0=dash,1=orders,2=stock,3=menu,4=more
  String period = 'today'; // 'today'|'week'|'month'

  Product? productToRestock;
  List<NotificationItem> notifications = [];
  List<AuditEntry> auditLog = [];
  Set<int> dismissedAlerts = {};

  // ── Products ──
  List<Product> products = [
    Product(id:1, name:'Caramel Latte',         category:'hot-coffee', type:'manual',qty:999,threshold:0,unit:'cups', price:3.95,cost:0),
    Product(id:2, name:'Americano',             category:'hot-coffee', type:'manual',qty:999,threshold:0,unit:'cups', price:3.10,cost:0),
    Product(id:3, name:'Cappuccino',            category:'hot-coffee', type:'manual',qty:999,threshold:0,unit:'cups', price:3.50,cost:0),
    Product(id:4, name:'Mocha Latte',           category:'hot-coffee', type:'manual',qty:999,threshold:0,unit:'cups', price:3.75,cost:0),
    Product(id:5, name:'Matcha Latte',          category:'hot-coffee', type:'manual',qty:999,threshold:0,unit:'cups', price:3.85,cost:0),
    Product(id:6, name:'Golden Turmeric Latte', category:'hot-coffee', type:'manual',qty:999,threshold:0,unit:'cups', price:2.40,cost:0),
    Product(id:7, name:'Iced Latte',            category:'iced-coffee',type:'manual',qty:999,threshold:0,unit:'cups', price:3.80,cost:0),
    Product(id:8, name:'Vanilla Cold Brew',     category:'iced-coffee',type:'manual',qty:999,threshold:0,unit:'cups', price:3.95,cost:0),
    Product(id:9, name:'Single Espresso',       category:'espresso',   type:'manual',qty:999,threshold:0,unit:'shots',price:2.20,cost:0),
    Product(id:10,name:'Double Espresso',       category:'espresso',   type:'manual',qty:999,threshold:0,unit:'shots',price:2.95,cost:0),
    Product(id:11,name:'Mocha Frappe',          category:'frappe',     type:'manual',qty:999,threshold:0,unit:'cups', price:4.25,cost:0),
    Product(id:12,name:'Caramel Frappe',        category:'frappe',     type:'manual',qty:999,threshold:0,unit:'cups', price:4.35,cost:0),
    Product(id:13,name:'Matcha Latte (Iced)',   category:'tea',        type:'manual',qty:999,threshold:0,unit:'cups', price:3.85,cost:0),
    Product(id:14,name:'Classic Black Tea',     category:'tea',        type:'manual',qty:999,threshold:0,unit:'cups', price:2.50,cost:0),
    Product(id:15,name:'Butter Croissant',      category:'pastries',   type:'stock', qty:12, threshold:8, unit:'pcs', price:2.40,cost:45),
    Product(id:16,name:'Chocolate Muffin',      category:'pastries',   type:'stock', qty:8,  threshold:6, unit:'pcs', price:2.80,cost:38),
    Product(id:17,name:'Darkfruit Blend 250g',  category:'beans',      type:'stock', qty:14, threshold:5, unit:'bags',price:8.99,cost:280),
    Product(id:18,name:'Mono Blend 250g',       category:'beans',      type:'stock', qty:3,  threshold:5, unit:'bags',price:9.50,cost:295),
    Product(id:19,name:'Espresso Beans 250g',   category:'beans',      type:'stock', qty:20, threshold:5, unit:'bags',price:10.99,cost:310),
    Product(id:20,name:'House Blend 250g',      category:'beans',      type:'stock', qty:2,  threshold:5, unit:'bags',price:8.99,cost:270),
  ];
  int _nextProductId = 21;

  // ── Staff ──
  List<StaffMember> staffList = [
    StaffMember(id:1,first:'Maria',last:'Santos',email:'maria@triadcoffee.com',phone:'0915-123-4567',role:'Shift Lead',pin:'1234',schedule:'Mon–Fri · 7AM–3PM',status:'active',joined:'2024-01-15'),
    StaffMember(id:2,first:'Carlos',last:'Reyes',email:'carlos@triadcoffee.com',phone:'0917-234-5678',role:'Barista',pin:'2345',schedule:'Tue–Sat · 7AM–3PM',status:'active',joined:'2024-03-02'),
    StaffMember(id:3,first:'Ana',last:'Cruz',email:'ana@triadcoffee.com',phone:'0923-456-7890',role:'Cashier',pin:'3456',schedule:'Mon–Fri · 3PM–11PM',status:'active',joined:'2024-04-10'),
    StaffMember(id:4,first:'Josh',last:'Estrada',email:'josh@triadcoffee.com',phone:'0998-765-4321',role:'Manager',pin:'0000',schedule:'Mon–Fri · 7AM–3PM',status:'active',joined:'2023-11-01'),
    StaffMember(id:5,first:'Lena',last:'Gomez',email:'lena@triadcoffee.com',phone:'0909-876-5432',role:'Barista',pin:'4567',schedule:'Wed–Sun · 7AM–3PM',status:'inactive',joined:'2024-06-20'),
    StaffMember(id:6,first:'Rico',last:'Dela Cruz',email:'rico@triadcoffee.com',phone:'0906-543-2109',role:'Cashier',pin:'5678',schedule:'Weekends Only',status:'active',joined:'2024-08-05'),
  ];
  int _nextStaffId = 7;

  // ── Orders ──
  late List<Order> allOrders;

  AppState() {
    allOrders = _seedOrders();
    purgeOldArchives();
    _seedStockNotifications();
  }

  void _seedStockNotifications() {
    for (final p in products) {
      if (p.stockStatus != 'ok') {
        notifications.add(NotificationItem(
          icon: p.stockStatus == 'critical' ? '🔴' : '🟡',
          message: '${p.name} — ${p.stockStatus == 'critical' ? 'critically low' : 'running low'} (${p.qty} ${p.unit})',
          time: 'Now',
          unread: true,
          category: 'stock',
        ));
      }
    }
  }

  List<Order> _seedOrders() {
    final rng = Random(42);
    const names = ['Ana R.','Juan D.','Carlo M.','Lea S.','Mark P.','Tina B.','Rico G.','Clara F.','Ben N.','Joy T.'];
    final menu = [
      {'id':1,'name':'Caramel Latte','price':3.95},
      {'id':2,'name':'Americano','price':3.10},
      {'id':3,'name':'Cappuccino','price':3.50},
      {'id':5,'name':'Matcha Latte','price':3.85},
      {'id':7,'name':'Iced Latte','price':3.80},
      {'id':8,'name':'Vanilla Cold Brew','price':3.95},
      {'id':11,'name':'Mocha Frappe','price':4.25},
      {'id':12,'name':'Caramel Frappe','price':4.35},
      {'id':14,'name':'Classic Black Tea','price':2.50},
      {'id':15,'name':'Butter Croissant','price':2.40},
    ];
    const payments = ['gcash','gcash','gcash','paymaya','cash','cash'];
    const types = ['dine-in','dine-in','takeout'];
    final now = DateTime.now();
    final orders = <Order>[];
    int ordId = 1;
    for (int day = 59; day >= 0; day--) {
      final count = 9 + rng.nextInt(13);
      for (int i = 0; i < count; i++) {
        final hour = 7 + rng.nextInt(13);
        final t = DateTime(now.year, now.month, now.day - day, hour, rng.nextInt(60));
        final n = 1 + rng.nextInt(3);
        final itms = <OrderItem>[];
        for (int j = 0; j < n; j++) {
          final m = menu[rng.nextInt(menu.length)];
          final ex = itms.where((x) => x.productId == m['id']).firstOrNull;
          if (ex != null) {
            ex.qty++;
          } else {
            itms.add(OrderItem(productId: m['id'] as int, name: m['name'] as String, price: m['price'] as double));
          }
        }
        final sub = itms.fold(0.0, (s, x) => s + x.price * x.qty);
        final tax = sub * 0.12;
        orders.add(Order(
          id: ordId++,
          customer: names[rng.nextInt(names.length)],
          persons: 1 + rng.nextInt(4),
          orderType: types[rng.nextInt(types.length)],
          payment: payments[rng.nextInt(payments.length)],
          items: itms,
          subtotal: sub,
          tax: tax,
          total: sub + tax,
          status: 'completed',
          time: t,
        ));
      }
    }
    return orders;
  }

  // ── Getters ──
  AppColors get colors => AppTheme.of(themeMode);

  List<Product> get activeProducts => products.where((p) => !p.isArchived).toList();
  List<Product> get archivedProducts => products.where((p) => p.isArchived).toList();
  List<StaffMember> get activeStaff => staffList.where((s) => !s.isArchived).toList();
  List<StaffMember> get archivedStaff => staffList.where((s) => s.isArchived).toList();

  List<Product> get lowStockProducts => activeProducts.where((p) => p.stockStatus != 'ok' && !dismissedAlerts.contains(p.id)).toList();

  int get unreadNotifCount => notifications.where((n) => n.unread).length + lowStockProducts.length;

  List<Order> get filteredOrders {
    final now = DateTime.now();
    return allOrders.where((o) {
      if (period == 'today') return o.time.day == now.day && o.time.month == now.month && o.time.year == now.year;
      if (period == 'week') return o.time.isAfter(now.subtract(const Duration(days: 7)));
      return o.time.isAfter(now.subtract(const Duration(days: 30)));
    }).toList();
  }

  List<Order> get _activeFilteredOrders => filteredOrders.where((o) => o.status != 'refunded').toList();

  // ── Dashboard KPIs ──
  double get revenue => _activeFilteredOrders.fold(0.0, (s, o) => s + o.total);
  int get orderCount => _activeFilteredOrders.length;
  double get avgOrder => orderCount == 0 ? 0 : revenue / orderCount;
  int get customerCount => _activeFilteredOrders.fold(0, (s, o) => s + o.persons);
  int get itemsSold => _activeFilteredOrders.fold(0, (s, o) => s + o.items.fold(0, (ss, i) => ss + i.qty));

  Map<String, int> get topSellers {
    final map = <String, int>{};
    for (final o in _activeFilteredOrders) {
      for (final i in o.items) {
        map[i.name] = (map[i.name] ?? 0) + i.qty;
      }
    }
    final sorted = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(5));
  }

  Map<String, double> get paymentBreakdown {
    final map = {'cash': 0.0, 'gcash': 0.0, 'paymaya': 0.0};
    for (final o in _activeFilteredOrders) {
      map[o.payment] = (map[o.payment] ?? 0) + o.total;
    }
    return map;
  }

  Map<String, double> get categoryBreakdown {
    final map = <String, double>{};
    for (final o in _activeFilteredOrders) {
      for (final i in o.items) {
        final p = activeProducts.firstWhere((p) => p.id == i.productId, orElse: () => activeProducts.first);
        map[p.category] = (map[p.category] ?? 0) + i.price * i.qty;
      }
    }
    return map;
  }

  List<double> get revenueByHour {
    final hours = List.filled(13, 0.0); // 7am-7pm
    final now = DateTime.now();
    for (final o in allOrders.where((o) => o.time.day == now.day && o.time.month == now.month && o.status != 'refunded')) {
      final h = o.time.hour - 7;
      if (h >= 0 && h < 13) hours[h] += o.total;
    }
    return hours;
  }

  List<double> get revenueForWeek {
    final days = List.filled(7, 0.0);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final o in _activeFilteredOrders) {
      final orderDate = DateTime(o.time.year, o.time.month, o.time.day);
      final diff = today.difference(orderDate).inDays;
      if (diff >= 0 && diff < 7) {
        days[6 - diff] += o.total; // 6 is today, 0 is 6 days ago
      }
    }
    return days;
  }

  List<double> get revenueForMonth {
    final days = List.filled(30, 0.0);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final o in _activeFilteredOrders) {
      final orderDate = DateTime(o.time.year, o.time.month, o.time.day);
      final diff = today.difference(orderDate).inDays;
      if (diff >= 0 && diff < 30) {
        days[29 - diff] += o.total; // 29 is today, 0 is 29 days ago
      }
    }
    return days;
  }

  int get dineInCount => _activeFilteredOrders.where((o) => o.orderType == 'dine-in').length;
  int get takeoutCount => _activeFilteredOrders.where((o) => o.orderType == 'takeout').length;

  // ── Stock ──
  int get totalSKUs => activeProducts.where((p) => p.type == 'stock').length;
  int get needRestockCount => activeProducts.where((p) => p.stockStatus != 'ok').length;
  int get wellStockedCount => activeProducts.where((p) => p.type == 'stock' && p.stockStatus == 'ok').length;
  double get totalStockValue => activeProducts.where((p) => p.type == 'stock').fold(0.0, (s, p) => s + p.stockValue);

  // ── Mutations ──
  void setTheme(AppThemeMode mode) { themeMode = mode; notifyListeners(); }
  void setTab(int tab) { currentTab = tab; notifyListeners(); }
  void setPeriod(String p) { period = p; notifyListeners(); }
  void setOwnerName(String name) { ownerName = name; notifyListeners(); }

  void setProductToRestock(Product? p) {
    productToRestock = p;
    notifyListeners();
  }

  void addAudit(String msg, {String type = 'edit', String? objectType, int? objectId}) {
    final now = DateTime.now();
    auditLog.insert(0, AuditEntry(message: msg, type: type, time: DateFormat('hh:mm a').format(now), objectType: objectType, objectId: objectId));
    notifyListeners();
  }

  void pushNotif(String msg, {String icon = '📣', String? category}) {
    final now = DateTime.now();
    notifications.insert(0, NotificationItem(
      icon: icon, message: msg,
      time: DateFormat('hh:mm a').format(now),
      category: category,
    ));
    notifyListeners();
  }

  void markAllNotifsRead() {
    for (final n in notifications) { n.unread = false; }
    notifyListeners();
  }

  void restockProduct(int id, int qty, double cost, [String? note]) {
    final p = products.firstWhere((x) => x.id == id);
    p.qty += qty;
    if (cost > 0) p.cost = cost;
    dismissedAlerts.remove(id);
    final noteString = (note != null && note.isNotEmpty) ? ' ($note)' : '';
    addAudit('Restocked ${p.name}: +$qty ${p.unit}$noteString', type: 'restock', objectType: 'product', objectId: p.id);
    pushNotif('📦 Restocked ${p.name} (+$qty)', icon: '📦', category: 'restock');
    notifyListeners();
  }

  void addProduct(Product p) {
    products.add(p.copyWith());
    addAudit('Added product: ${p.name}', type: 'add', objectType: 'product', objectId: p.id);
    notifyListeners();
  }

  void updateProduct(Product p) {
    final idx = products.indexWhere((x) => x.id == p.id);
    if (idx != -1) { products[idx] = p; addAudit('Updated: ${p.name}', objectType: 'product', objectId: p.id); notifyListeners(); }
  }

  void archiveProduct(int id) {
    final p = products.firstWhere((x) => x.id == id);
    p.isArchived = true;
    p.archivedAt = DateTime.now();
    addAudit('Archived: ${p.name}', type: 'delete', objectType: 'product', objectId: p.id);
    notifyListeners();
  }

  void restoreProduct(int id) {
    final p = products.firstWhere((x) => x.id == id);
    p.isArchived = false;
    p.archivedAt = null;
    addAudit('Restored: ${p.name}', type: 'add', objectType: 'product', objectId: p.id);
    notifyListeners();
  }

  void permanentlyDeleteProduct(int id) {
    final p = products.firstWhere((x) => x.id == id);
    products.removeWhere((x) => x.id == id);
    addAudit('Permanently deleted: ${p.name}', type: 'delete');
    notifyListeners();
  }

  void purgeOldArchives() {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    products.removeWhere((p) => p.isArchived && p.archivedAt != null && p.archivedAt!.isBefore(thirtyDaysAgo));
    staffList.removeWhere((s) => s.isArchived && s.archivedAt != null && s.archivedAt!.isBefore(thirtyDaysAgo));
  }

  int getNextProductId() => _nextProductId++;

  void refundOrder(int orderId) {
    final order = allOrders.firstWhere((o) => o.id == orderId);
    if (order.status == 'refunded') return;

    order.status = 'refunded';

    // Restock items from the order
    for (final item in order.items) {
      final pIdx = products.indexWhere((p) => p.id == item.productId);
      if (pIdx != -1 && products[pIdx].type == 'stock') {
        products[pIdx].qty += item.qty;
      }
    }

    addAudit('Refunded Order #${order.id}', type: 'refund', objectType: 'order', objectId: order.id);
    pushNotif('↩️ Order #${order.id} refunded.', category: 'refund');
    notifyListeners();
  }

  void addStaff(StaffMember s) {
    staffList.add(s);
    addAudit('New staff: ${s.fullName} (${s.role})', type: 'add', objectType: 'staff', objectId: s.id);
    pushNotif('👥 New staff added: ${s.fullName}', icon: '👥');
    notifyListeners();
  }

  void updateStaff(StaffMember s) {
    final idx = staffList.indexWhere((x) => x.id == s.id);
    if (idx != -1) { staffList[idx] = s; addAudit('Staff updated: ${s.fullName}', objectType: 'staff', objectId: s.id); notifyListeners(); }
  }

  void toggleStaffStatus(int id) {
    final s = staffList.firstWhere((x) => x.id == id);
    s.status = s.status == 'active' ? 'inactive' : 'active';
    addAudit('Staff ${s.fullName} set to ${s.status}', objectType: 'staff', objectId: s.id);
    notifyListeners();
  }

  void archiveStaff(int id) {
    final s = staffList.firstWhere((x) => x.id == id);
    s.isArchived = true;
    s.archivedAt = DateTime.now();
    addAudit('Staff archived: ${s.fullName}', type: 'delete', objectType: 'staff', objectId: s.id);
    notifyListeners();
  }

  void restoreStaff(int id) {
    final s = staffList.firstWhere((x) => x.id == id);
    s.isArchived = false;
    s.archivedAt = null;
    addAudit('Staff restored: ${s.fullName}', type: 'add', objectType: 'staff', objectId: s.id);
    notifyListeners();
  }

  void permanentlyDeleteStaff(int id) {
    final s = staffList.firstWhere((x) => x.id == id);
    staffList.removeWhere((x) => x.id == id);
    addAudit('Staff permanently deleted: ${s.fullName}', type: 'delete');
    notifyListeners();
  }

  int getNextStaffId() => _nextStaffId++;

  Future<void> exportOrdersForPeriod(String periodToExport) async {
    final now = DateTime.now();
    final ordersToExport = allOrders.where((o) {
      if (periodToExport == 'today') return o.time.day == now.day && o.time.month == now.month && o.time.year == now.year;
      if (periodToExport == 'week') return o.time.isAfter(now.subtract(const Duration(days: 7)));
      if (periodToExport == 'month') return o.time.isAfter(now.subtract(const Duration(days: 30)));
      return false;
    }).toList();

    List<List<dynamic>> rows = [];
    // Header
    rows.add([
      'Order ID', 'Date', 'Time', 'Customer', 'Type', 'Payment',
      'Subtotal', 'Tax', 'Total', 'Status', 'Items'
    ]);

    // Data rows
    for (final order in ordersToExport.reversed) {
      rows.add([
        order.id,
        DateFormat('yyyy-MM-dd').format(order.time),
        DateFormat('HH:mm').format(order.time),
        order.customer,
        order.orderType,
        order.payment,
        order.subtotal.toStringAsFixed(2),
        order.tax.toStringAsFixed(2),
        order.total.toStringAsFixed(2),
        order.status,
        order.items.map((i) => '${i.name} (x${i.qty})').join('; ')
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    Uint8List bytes = Uint8List.fromList(csv.codeUnits);

    await FileSaver.instance.saveFile(
      name: 'TriadCoffee_Report_${periodToExport}_${DateFormat('yyyy-MM-dd').format(DateTime.now())}',
      bytes: bytes,
      ext: 'csv',
      mimeType: MimeType.csv,
    );
  }
}
