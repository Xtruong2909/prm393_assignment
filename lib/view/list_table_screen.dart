import 'package:flutter/material.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/entity/table.dart' as entity;
import 'package:project/repository/auth_session.dart';
import 'package:project/view/login_screen.dart';
import 'package:project/view/table_detail_screen.dart';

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
        return Colors.redAccent;
      case 'Reserved':
        return Colors.orangeAccent;
      case 'Empty':
        return const Color(0xFF00BFA5); // Match Beverage theme
      default:
        return Colors.grey;
    }
  }

  void _confirmQuickClear(int tableId, String tableName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Dọn bàn $tableName?'),
        content: const Text('Xác nhận đặt trạng thái bàn về "Trống"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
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
        backgroundColor: const Color(0xFF00BFA5),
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
              children: ['Tất cả', 'Empty', 'Occupied', 'Reserved'].map((status) {
                String label = status == 'Empty' ? 'Trống' : 
                              status == 'Occupied' ? 'Đang dùng' : 
                              status == 'Reserved' ? 'Đã đặt' : 'Tất cả';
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
                    selectedColor: const Color(0xFF00BFA5).withOpacity(0.3),
                    checkmarkColor: const Color(0xFF00BFA5),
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
                final tables = allTables.where((t) => 
                  _filterStatus == 'Tất cả' || t.status == _filterStatus).toList();

                if (tables.isEmpty) {
                  return const Center(child: Text("Không có bàn nào ở trạng thái này."));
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
                    return InkWell(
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
                      onLongPress: () => _confirmQuickClear(table.tableId!, table.tableName),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _getStatusColor(table.status),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 4),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.table_restaurant,
                              color: Colors.white,
                              size: 40,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              table.tableName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              table.status == 'Empty' ? 'Bàn trống' : 
                              table.status == 'Occupied' ? 'Đang dùng' : 'Đã đặt',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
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
