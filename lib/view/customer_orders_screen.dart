import 'package:flutter/material.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/repository/auth_session.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final customerId = AuthSession.currentUser!.userId!;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Đơn hàng của tôi"),
        backgroundColor: AppColors.background,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseHelper.instance.getOrdersByCustomer(customerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Bạn chưa có đơn hàng nào."));
          }

          final orders = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final status = order['Status'];

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  title: Text(
                    "Mã đơn: #${order['OrderID']}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Ngày đặt: ${DateTime.parse(order['CreatedAt']).toLocal().toString().split('.')[0]}",
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Tổng tiền: ${order['TotalAmount'].toStringAsFixed(0)} đ",
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _getStatusColor(status)),
                    ),
                    child: Text(
                      _getStatusText(status),
                      style: TextStyle(
                        color: _getStatusColor(status),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.warning;
      case 'Preparing':
        return AppColors.primary;
      case 'Ready':
        return AppColors.success;
      case 'Paid':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'Pending':
        return "ĐANG CHỜ";
      case 'Preparing':
        return "ĐANG PHA CHẾ";
      case 'Ready':
        return "HOÀN THÀNH";
      case 'Paid':
        return "ĐÃ THANH TOÁN";
      default:
        return status;
    }
  }
}
