class Order {
  final int? orderId;
  final int? tableId; // Allow NULL for online orders
  final int? waiterId; // Allow NULL for online orders
  final double totalAmount;
  final String status; 
  final DateTime createdAt;

  Order({
    this.orderId,
    this.tableId,
    this.waiterId,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'OrderID': orderId,
      'TableID': tableId,
      'WaiterID': waiterId,
      'TotalAmount': totalAmount,
      'Status': status,
      'CreatedAt': createdAt.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      orderId: map['OrderID'] as int?,
      tableId: map['TableID'] as int?,
      waiterId: map['WaiterID'] as int?,
      totalAmount: (map['TotalAmount'] as num).toDouble(),
      status: map['Status'] as String,
      createdAt: DateTime.parse(map['CreatedAt'] as String),
    );
  }
}
