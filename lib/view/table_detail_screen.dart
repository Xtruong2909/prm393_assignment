import 'package:flutter/material.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/entity/table.dart' as entity;
import 'package:project/repository/database_helper.dart';
import 'package:project/view/menu_view_screen.dart';

class TableDetailScreen extends StatefulWidget {
  final entity.Table table;
  final int waiterId;
  final String waiterName;

  const TableDetailScreen({
    super.key,
    required this.table,
    required this.waiterId,
    required this.waiterName,
  });

  @override
  State<TableDetailScreen> createState() => _TableDetailScreenState();
}

class _TableDetailScreenState extends State<TableDetailScreen> {
  late String currentStatus;
  int? _activeOrderId;
  List<Map<String, dynamic>> _servingItems = [];
  bool _loadingServing = false;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.table.status;
    _loadServingData();
  }

  void _updateStatus(String newStatus) async {
    await DatabaseHelper.instance.updateTableStatus(
      widget.table.tableId!,
      newStatus,
    );
    setState(() {
      currentStatus = newStatus;
    });
    String vietStatus = newStatus == 'Reserved'
        ? 'Đã đặt'
        : newStatus == 'Occupied'
        ? 'Đang dùng'
        : 'Trống';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Đã chuyển ${widget.table.tableName} sang $vietStatus"),
      ),
    );
  }

  Future<void> _reloadStatusFromDb() async {
    final latest = await DatabaseHelper.instance.getTableById(
      widget.table.tableId!,
    );
    if (!mounted || latest == null) return;
    setState(() {
      currentStatus = latest.status;
    });
    await _loadServingData();
  }

  Future<void> _loadServingData() async {
    setState(() {
      _loadingServing = true;
    });
    final activeOrder = await DatabaseHelper.instance.getActiveOrderByTable(
      widget.table.tableId!,
    );
    if (activeOrder == null) {
      if (!mounted) return;
      setState(() {
        _activeOrderId = null;
        _servingItems = [];
        _loadingServing = false;
      });
      return;
    }

    final orderId = activeOrder['OrderID'] as int;
    final items = await DatabaseHelper.instance.getOrderItems(orderId);
    if (!mounted) return;
    setState(() {
      _activeOrderId = orderId;
      _servingItems = items;
      _loadingServing = false;
    });
  }

  Future<void> _confirmPayment() async {
    if (_activeOrderId == null) return;
    await DatabaseHelper.instance.completePayment(_activeOrderId!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thanh toán thành công, bàn đã về Empty')),
    );
    await _reloadStatusFromDb();
  }

  @override
  Widget build(BuildContext context) {
    String vietStatus = currentStatus == 'Reserved'
        ? 'Đã đặt'
        : currentStatus == 'Occupied'
        ? 'Đang dùng'
        : 'Bàn trống';
    Color statusColor = currentStatus == 'Empty'
        ? AppColors.success
        : currentStatus == 'Occupied'
        ? AppColors.danger
        : AppColors.warning;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          "Chi tiết ${widget.table.tableName}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Phần đầu hiển thị trạng thái to rõ
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 40,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Trạng thái hiện tại",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 5),
                Text(
                  vietStatus,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  "Thao tác nhanh",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),

                _buildActionButton(
                  icon: Icons.local_drink_rounded,
                  label: "Chọn món nước (Menu)",
                  color: AppColors.primary,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MenuViewScreen(
                          tableId: widget.table.tableId!,
                          tableName: widget.table.tableName,
                          waiterId: widget.waiterId,
                          waiterName: widget.waiterName,
                        ),
                      ),
                    );
                    await _reloadStatusFromDb();
                  },
                ),

                _buildActionButton(
                  icon: Icons.bookmark_added_rounded,
                  label: "Đánh dấu Khách đặt trước",
                  color: Colors.orangeAccent,
                  onTap: () => _updateStatus('Reserved'),
                ),

                _buildActionButton(
                  icon: Icons.cleaning_services_rounded,
                  label: "Giải phóng bàn (Trống)",
                  color: Colors.blueAccent,
                  onTap: () => _updateStatus('Empty'),
                ),

                if (currentStatus == 'Occupied') ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Danh sách món đang phục vụ',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (_loadingServing)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_servingItems.isEmpty)
                    const Card(
                      child: ListTile(
                        title: Text('Chưa có món đang phục vụ cho bàn này.'),
                      ),
                    )
                  else
                    ..._servingItems.map((item) {
                      final quantity = item['Quantity'] as int;
                      final price = (item['Price'] as num).toDouble();
                      return Card(
                        child: ListTile(
                          title: Text(item['ProductName'] as String),
                          subtitle: Text('Số lượng: $quantity'),
                          trailing: Text(
                            '${(quantity * price).toStringAsFixed(0)} đ',
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _servingItems.isEmpty ? null : _confirmPayment,
                      icon: const Icon(Icons.payments),
                      label: const Text('Thanh toán'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],

                const Divider(height: 40),

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Quay lại sơ đồ bàn"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
