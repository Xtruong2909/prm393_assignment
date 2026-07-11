import 'package:flutter/material.dart';
import 'package:project/repository/auth_session.dart';
import 'package:project/view/login_screen.dart';
import 'package:project/view/menu_view_screen.dart';
import 'package:project/view/customer_orders_screen.dart';
import 'package:project/repository/database_helper.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  void _logout(BuildContext context) {
    AuthSession.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthSession.currentUser!;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Beverage Online", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF00BFA5),
        elevation: 0,
        actions: [
          IconButton(onPressed: () => _logout(context), icon: const Icon(Icons.logout_rounded))
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF00BFA5),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white, 
                  child: Text(user.fullName[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5)))
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Xin chào,", style: TextStyle(color: Colors.white70, fontSize: 16)),
                    Text(user.fullName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 30),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text("Hôm nay bạn muốn gì?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(20),
              crossAxisCount: 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              children: [
                _buildMenuCard(
                  context,
                  "ĐẶT MÓN",
                  Icons.shopping_bag_rounded,
                  const Color(0xFF00BFA5),
                  () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MenuViewScreen(
                      tableId: null,
                      tableName: "Đơn Online",
                      waiterId: null,
                      waiterName: "Online Customer",
                    )));
                  },
                ),
                _buildMenuCard(
                  context,
                  "LỊCH SỬ ĐƠN",
                  Icons.history_rounded,
                  const Color(0xFFFF6D00),
                  () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerOrdersScreen()));
                  },
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(30.0),
            child: Text("Đơn hàng của bạn sẽ được gửi trực tiếp đến quầy pha chế.", 
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          )
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
          ]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: color),
            ),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
