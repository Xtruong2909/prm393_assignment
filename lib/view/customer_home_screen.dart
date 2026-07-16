import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:project/repository/auth_session.dart';
import 'package:project/entity/user.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/view/login_screen.dart';
import 'package:project/view/menu_view_screen.dart';
import 'package:project/view/customer_orders_screen.dart';
import 'package:project/repository/database_helper.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  void _logout(BuildContext context) {
    AuthSession.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: source, maxWidth: 512, maxHeight: 512, imageQuality: 85);
      if (image == null) return;

      final directory = await getApplicationDocumentsDirectory();
      final currentUser = AuthSession.currentUser!;
      final ext = p.extension(image.path);
      final fileName = 'avatar_${currentUser.userId}_${DateTime.now().millisecondsSinceEpoch}$ext';
      final savedPath = p.join(directory.path, fileName);

      // Copy file to persistent app docs folder
      await File(image.path).copy(savedPath);

      // Update database and session
      await DatabaseHelper.instance.updateUserAvatar(currentUser.userId!, savedPath);
      final updatedUser = await DatabaseHelper.instance.getUserById(currentUser.userId!);
      if (updatedUser != null) {
        AuthSession.currentUser = User.fromMap(updatedUser);
      }

      if (mounted) {
        setState(() {});
        Navigator.of(context).pop(); // dismiss bottom sheet
        AppSnackBar.showSuccess(context, "Cập nhật ảnh đại diện thành công!");
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.showError(context, "Không thể chọn ảnh: $e");
      }
    }
  }

  void _showAvatarPicker(BuildContext context) {
    final currentUser = AuthSession.currentUser!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Chọn ảnh đại diện",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                  )
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded, color: Color(0xFF00BFA5)),
                      label: const Text("Thư viện", style: TextStyle(color: Color(0xFF00BFA5))),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF00BFA5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_rounded, color: Color(0xFF00BFA5)),
                      label: const Text("Chụp ảnh", style: TextStyle(color: Color(0xFF00BFA5))),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF00BFA5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "Hoặc chọn ảnh mẫu có sẵn:",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: avatarPresets.length + 1, // presets + default initial option
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    // Default fallback (first letter) option
                    final isSelected = currentUser.avatar == null;
                    return GestureDetector(
                      onTap: () async {
                        await DatabaseHelper.instance.updateUserAvatar(currentUser.userId!, null);
                        final updatedUser = await DatabaseHelper.instance.getUserById(currentUser.userId!);
                        if (updatedUser != null) {
                          AuthSession.currentUser = User.fromMap(updatedUser);
                        }
                        if (mounted) {
                          setState(() {});
                          Navigator.of(this.context).pop();
                          AppSnackBar.showSuccess(this.context, "Đã gỡ ảnh đại diện");
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? const Color(0xFF00BFA5) : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          backgroundColor: const Color(0xFF00BFA5).withValues(alpha: 0.15),
                          child: Text(
                            currentUser.fullName[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00BFA5),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  final preset = avatarPresets[index - 1];
                  final isSelected = currentUser.avatar == preset.key;
                  return GestureDetector(
                    onTap: () async {
                      await DatabaseHelper.instance.updateUserAvatar(currentUser.userId!, preset.key);
                      final updatedUser = await DatabaseHelper.instance.getUserById(currentUser.userId!);
                      if (updatedUser != null) {
                        AuthSession.currentUser = User.fromMap(updatedUser);
                      }
                      if (mounted) {
                        setState(() {});
                        Navigator.of(this.context).pop();
                        AppSnackBar.showSuccess(this.context, "Cập nhật ảnh đại diện thành công!");
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? preset.color : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        backgroundColor: preset.color.withValues(alpha: 0.15),
                        child: Icon(preset.icon, color: preset.color, size: 28),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
      },
    );
  }

  Widget _buildHeaderAvatar(User user) {
    if (user.avatar != null) {
      final preset = AvatarHelper.getPreset(user.avatar);
      if (preset != null) {
        return CircleAvatar(
          radius: 30,
          backgroundColor: Colors.white,
          child: Icon(preset.icon, size: 32, color: preset.color),
        );
      } else {
        try {
          final file = File(user.avatar!);
          if (file.existsSync()) {
            return CircleAvatar(
              radius: 30,
              backgroundImage: FileImage(file),
              backgroundColor: Colors.white,
            );
          }
        } catch (_) {}
      }
    }
    return CircleAvatar(
      radius: 30,
      backgroundColor: Colors.white,
      child: Text(
        user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF00BFA5)),
      ),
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
                InkWell(
                  onTap: () => _showAvatarPicker(context),
                  borderRadius: BorderRadius.circular(30),
                  child: Stack(
                    children: [
                      _buildHeaderAvatar(user),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            size: 12,
                            color: Color(0xFF00BFA5),
                          ),
                        ),
                      )
                    ],
                  ),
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
            BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5))
          ]
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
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
