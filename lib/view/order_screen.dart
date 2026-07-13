import 'package:flutter/material.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/view/customer_home_screen.dart';
import 'package:project/view/list_table_screen.dart';

import 'package:project/repository/auth_session.dart';

class OrderScreen extends StatefulWidget {
  final int? tableId;
  final String tableName;
  final int? waiterId;
  final String waiterName;
  final List<Map<String, dynamic>> items;

  const OrderScreen({
    super.key,
    this.tableId,
    required this.tableName,
    this.waiterId,
    required this.waiterName,
    required this.items,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  bool _isSubmitting = false;

  double get _total {
    var total = 0.0;
    for (final item in widget.items) {
      final price = (item['price'] as num).toDouble();
      final quantity = item['quantity'] as int;
      total += price * quantity;
    }
    return total;
  }

  Future<void> _confirmOrder() async {
    setState(() => _isSubmitting = true);
    try {
      final customerId = AuthSession.currentUser?.role == 'Customer'
          ? AuthSession.currentUser?.userId
          : null;

      final orderId = await DatabaseHelper.instance.createOrder(
        tableId: widget.tableId,
        waiterId: widget.waiterId,
        customerId: customerId,
        items: widget.items,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã tạo order #$orderId cho ${widget.tableName}'),
        ),
      );

      if (AuthSession.currentUser?.role == 'Customer') {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
          (route) => false,
        );
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => TableListScreen(
              waiterId: widget.waiterId!,
              waiterName: widget.waiterName,
            ),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể tạo order: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order - ${widget.tableName}'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final qty = item['quantity'] as int;
                final price = (item['price'] as num).toDouble();
                return Card(
                  child: ListTile(
                    title: Text(item['productName'] as String),
                    subtitle: Text('$qty x ${price.toStringAsFixed(0)} đ'),
                    trailing: Text(
                      '${(qty * price).toStringAsFixed(0)} đ',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tổng: ${_total.toStringAsFixed(0)} đ',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _confirmOrder,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: const Text('Xác nhận Order'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
