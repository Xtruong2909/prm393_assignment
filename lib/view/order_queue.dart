import 'package:flutter/material.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/entity/order_queue_item.dart';
import 'package:project/repository/auth_session.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/view/login_screen.dart';

class OrderQueueScreen extends StatefulWidget {
  const OrderQueueScreen({super.key});

  @override
  State<OrderQueueScreen> createState() => _OrderQueueScreenState();
}

//  2. Lớp State quản lý trạng thái của màn hình
class _OrderQueueScreenState extends State<OrderQueueScreen> {
  bool get _canUpdateStatus => AuthSession.hasAnyRole(['Bartender']);

  void _logout(BuildContext context) {
    AuthSession.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'Hàng đợi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () => setState(() {}),
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.muted,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            unselectedLabelStyle: TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 14,
            ),
            tabs: [
              Tab(text: 'Đang chờ'),
              Tab(text: 'Đang pha'),
              Tab(text: 'Đã xong'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderList(status: 'Pending'),
            _buildOrderList(status: 'Preparing'),
            _buildOrderList(status: 'Ready'),
          ],
        ),
      ),
    );
  }

  // Hàm build danh sách (Đã được đưa vào trong lớp State)
  Widget _buildOrderList({required String status}) {
    return FutureBuilder<List<OrderQueueItem>>(
      future: DatabaseHelper.instance.getOrderQueueByStatus(status),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }

        final queueItems = snapshot.data;

        if (queueItems == null || queueItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  status == 'Pending'
                      ? Icons.timer_outlined
                      : status == 'Preparing'
                      ? Icons.coffee_maker_outlined
                      : Icons.check_circle_outline,
                  size: 80,
                  color: Colors.grey.withOpacity(0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Không có đơn hàng nào ${status == 'Pending'
                      ? 'đang chờ'
                      : status == 'Preparing'
                      ? 'đang pha'
                      : 'đã xong'}.',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: queueItems.length,
          itemBuilder: (context, index) {
            final item = queueItems[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border(
                  left: BorderSide(
                    color: status == 'Pending'
                        ? AppColors.warning
                        : status == 'Preparing'
                        ? AppColors.primary
                        : AppColors.success,
                    width: 6,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              item.tableName == "Đơn Online"
                                  ? Icons.language_rounded
                                  : Icons.table_bar_outlined,
                              size: 18,
                              color: item.tableName == "Đơn Online"
                                  ? AppColors.secondary
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              item.tableName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: item.tableName == "Đơn Online"
                                    ? Colors.blue
                                    : const Color(0xFF333333),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${item.order.createdAt.hour}:${item.order.createdAt.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1),
                    ),

                    ...item.details.map((detail) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                '${detail.quantity}x',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    detail.productName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (detail.note != null &&
                                      detail.note!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        'Note: ${detail.note}',
                                        style: const TextStyle(
                                          fontStyle: FontStyle.italic,
                                          color: Colors.orange,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),

                    if (_canUpdateStatus && status != 'Ready') ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: status == 'Pending'
                                ? AppColors.primary
                                : AppColors.secondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            String nextStatus = status == 'Pending'
                                ? 'Preparing'
                                : 'Ready';
                            await DatabaseHelper.instance.updateOrderStatus(
                              item.order.orderId!,
                              nextStatus,
                            );
                            setState(() {});
                          },
                          child: Text(
                            status == 'Pending'
                                ? 'BẮT ĐẦU LÀM'
                                : 'HOÀN THÀNH ĐƠN',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
