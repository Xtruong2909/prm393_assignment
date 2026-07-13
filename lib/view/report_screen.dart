import 'package:flutter/material.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/repository/auth_session.dart';
import 'package:project/repository/database_helper.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // Biến lưu trữ dữ liệu
  Map<String, dynamic> generalReport = {'TotalOrders': 0, 'TotalRevenue': 0.0};
  List<Map<String, dynamic>> productReport = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  // Hàm gọi DB để lấy dữ liệu
  Future<void> _loadReportData() async {
    final general = await DatabaseHelper.instance.getGeneralReport();
    final products = await DatabaseHelper.instance.getProductUsageReport();

    setState(() {
      generalReport = general;
      productReport = products;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthSession.hasAnyRole(['Admin'])) {
      return Scaffold(
        appBar: AppBar(title: const Text('Báo cáo doanh thu (Admin)')),
        body: const Center(
          child: Text('Bạn không có quyền truy cập màn hình này.'),
        ),
      );
    }

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Format tiền tệ cho đẹp
    final totalRevenue =
        (generalReport['TotalRevenue'] as num?)?.toDouble() ?? 0.0;
    final totalOrders = generalReport['TotalOrders'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beverage Analytics'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. DASHBOARD TỔNG QUAN ---
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Tổng Đơn Hàng',
                    '$totalOrders',
                    Icons.receipt_long,
                    AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Doanh Thu (VNĐ)',
                    '${totalRevenue.toStringAsFixed(0)}',
                    Icons.monetization_on,
                    AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // --- 2. BÁO CÁO SẢN PHẨM ĐÃ BÁN (Product Used) ---
            const Text(
              'Top Sản Phẩm Bán Chạy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: productReport.isEmpty
                  ? const Center(child: Text('Chưa có dữ liệu bán hàng.'))
                  : ListView.builder(
                      itemCount: productReport.length,
                      itemBuilder: (context, index) {
                        final item = productReport[index];
                        final revenue = (item['Revenue'] as num).toDouble();

                        // Tính phần trăm để làm biểu đồ so sánh
                        final maxRevenue =
                            (productReport.first['Revenue'] as num).toDouble();
                        final percentage = revenue / maxRevenue;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item['ProductName'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    '${revenue.toStringAsFixed(0)} đ',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Đã bán: ${item['TotalSold']} đơn vị',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Biểu đồ Progress Bar
                              Stack(
                                children: [
                                  Container(
                                    height: 8,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: percentage,
                                    child: Container(
                                      height: 8,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            AppColors.primary,
                                            AppColors.primaryDark,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      // Nút Refresh để Admin cập nhật dữ liệu mới nhất
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            isLoading = true;
          });
          _loadReportData();
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  // Widget vẽ thẻ thống kê (Card)
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
