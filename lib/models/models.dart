// models/product.dart
class Product {
  final int id;
  String name;
  String category;
  String type; // 'manual' | 'stock'
  int qty;
  int threshold;
  String unit;
  double price;
  double cost;
  String availability; // 'available' | 'unavailable'
  bool isArchived;
  DateTime? archivedAt;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    required this.qty,
    required this.threshold,
    required this.unit,
    required this.price,
    required this.cost,
    this.availability = 'available',
    this.isArchived = false,
    this.archivedAt,
  });

  String get stockStatus {
    if (type == 'manual') return 'ok';
    if (qty <= threshold * 0.5) return 'critical';
    if (qty <= threshold) return 'low';
    return 'ok';
  }

  double get stockValue => qty * cost;

  Product copyWith({
    String? name,
    String? category,
    String? type,
    int? qty,
    int? threshold,
    String? unit,
    double? price,
    double? cost,
    String? availability,
    bool? isArchived,
    DateTime? archivedAt,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      type: type ?? this.type,
      qty: qty ?? this.qty,
      threshold: threshold ?? this.threshold,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      availability: availability ?? this.availability,
      isArchived: isArchived ?? this.isArchived,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }
}

// models/order.dart
class OrderItem {
  final int productId;
  final String name;
  final double price;
  int qty;
  OrderItem({required this.productId, required this.name, required this.price, this.qty = 1});
}

class Order {
  final int id;
  final String customer;
  final int persons;
  final String orderType; // 'dine-in' | 'takeout'
  final String payment; // 'cash' | 'gcash' | 'paymaya'
  final List<OrderItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final DateTime time;
  bool voided;
  String status;

  Order({
    required this.id,
    required this.customer,
    required this.persons,
    required this.orderType,
    required this.payment,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.time,
    this.voided = false,
    this.status = 'completed',
  });
}

// models/staff.dart
class StaffMember {
  final int id;
  String first;
  String last;
  String email;
  String phone;
  String role;
  String pin;
  String schedule;
  String status; // 'active' | 'inactive'
  String joined;
  bool isArchived;
  DateTime? archivedAt;

  StaffMember({
    required this.id,
    required this.first,
    required this.last,
    required this.email,
    required this.phone,
    required this.role,
    required this.pin,
    required this.schedule,
    required this.status,
    required this.joined,
    this.isArchived = false,
    this.archivedAt,
  });

  String get fullName => '$first $last';
  String get initials => '${first.isNotEmpty ? first[0] : ''}${last.isNotEmpty ? last[0] : ''}'.toUpperCase();
}

// models/notification_item.dart
class NotificationItem {
  final String icon;
  final String message;
  final String time;
  bool unread;
  final String? category; // 'stock' | 'order' | null

  NotificationItem({
    required this.icon,
    required this.message,
    required this.time,
    this.unread = true,
    this.category,
  });
}

// models/audit_entry.dart
class AuditEntry {
  final String message;
  final String type; // 'add' | 'edit' | 'delete' | 'restock'
  final String time;
  final String? objectType; // 'product', 'order', 'staff'
  final int? objectId;

  AuditEntry({required this.message, required this.type, required this.time, this.objectType, this.objectId});
}
