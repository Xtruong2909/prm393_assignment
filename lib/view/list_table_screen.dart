import 'package:flutter/material.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/entity/table.dart' as entity;
import 'package:project/repository/auth_session.dart';
import 'package:project/view/login_screen.dart';
import 'package:project/view/table_detail_screen.dart';
import 'package:project/view/app_theme.dart';

class TableListScreen extends StatefulWidget {
  final int waiterId;
  final String waiterName;

  const TableListScreen({
    super.key,
    required this.waiterId,
    required this.waiterName,
  });

  @override
  _TableListScreenState createState() => _TableListScreenState();
}

class _TableListScreenState extends State<TableListScreen> {
  String _filterStatus = 'Tất cả';

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Occupied':
        return AppColors.danger;
      case 'Reserved':
        return AppColors.warning;
      case 'Empty':
        return AppColors.success;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'Occupied':
        return 'Đang dùng';
      case 'Reserved':
        return 'Đã đặt';
      default:
        return 'Bàn trống';
    }
  }

  void _confirmQuickClear(int tableId, String tableName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Dọn bàn $tableName?'),
        content: const Text('Xác nhận đặt trạng thái bàn về "Trống"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              await DatabaseHelper.instance.updateTableStatus(tableId, 'Empty');
              if (mounted) {
                setState(() {});
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Bàn $tableName đã được dọn.')),
                );
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    AuthSession.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sơ đồ bàn Quán Nước"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Bộ lọc trạng thái bàn
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: ['Tất cả', 'Empty', 'Occupied', 'Reserved'].map((
                status,
              ) {
                String label = status == 'Empty'
                    ? 'Trống'
                    : status == 'Occupied'
                    ? 'Đang dùng'
                    : status == 'Reserved'
                    ? 'Đã đặt'
                    : 'Tất cả';
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(label),
                    selected: _filterStatus == status,
                    onSelected: (selected) {
                      setState(() {
                        _filterStatus = status;
                      });
                    },
                    selectedColor: AppColors.primarySoft,
                    checkmarkColor: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<entity.Table>>(
              future: DatabaseHelper.instance.getAllTables(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Không có dữ liệu bàn."));
                }

                final allTables = snapshot.data!;
                final tables = allTables
                    .where(
                      (t) =>
                          _filterStatus == 'Tất cả' ||
                          t.status == _filterStatus,
                    )
                    .toList();

                if (tables.isEmpty) {
                  return const Center(
                    child: Text("Không có bàn nào ở trạng thái này."),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(15),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: tables.length,
                  itemBuilder: (context, index) {
                    final table = tables[index];
                    final statusColor = _getStatusColor(table.status);
                    return Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TableDetailScreen(
                                table: table,
                                waiterId: widget.waiterId,
                                waiterName: widget.waiterName,
                              ),
                            ),
                          );
                          setState(() {});
                        },
                        onLongPress: () =>
                            _confirmQuickClear(table.tableId!, table.tableName),
                        child: Ink(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: const AssetImage(
                                'assets/images/tables/cafe_table_background.jpg',
                              ),
                              fit: BoxFit.cover,
                              colorFilter: ColorFilter.mode(
                                Colors.black.withValues(alpha: 0.48),
                                BlendMode.darken,
                              ),
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: statusColor, width: 2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.table_restaurant_rounded,
                                        color: statusColor,
                                        size: 24,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_outward_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  table.tableName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _getStatusLabel(table.status),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
