import 'package:flutter/material.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/repository/auth_session.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/view/product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late DatabaseHelper _dbHelper;
  late Future<List<Map<String, dynamic>>> _productsFuture;
  String _searchQuery = "";
  String _selectedCategory = "Tất cả";

  @override
  void initState() {
    super.initState();
    _dbHelper = DatabaseHelper.instance;
    _loadProducts();
  }

  void _loadProducts() {
    setState(() {
      _productsFuture = _dbHelper.getAllProducts();
    });
  }

  void _deleteProduct(int productId, String productName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xóa sản phẩm'),
          content: Text('Bạn có chắc chắn muốn xóa "$productName"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                await _dbHelper.deleteProduct(productId);
                _loadProducts();
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Xóa sản phẩm thành công')),
                  );
                }
              },
              child: const Text('Xóa', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _navigateToForm({Map<String, dynamic>? product}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => ProductFormScreen(product: product),
          ),
        )
        .then((_) {
          _loadProducts();
        });
  }

  Widget _buildProductImage(Map<String, dynamic> product) {
    final imageUrl = product['ImageUrl']?.toString() ?? '';
    final fallback = Icon(
      _getCategoryIcon(product['Category']),
      color: _getCategoryColor(product['Category']),
    );

    if (imageUrl.isEmpty) return fallback;

    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthSession.hasAnyRole(['Admin'])) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quản lý sản phẩm')),
        body: const Center(
          child: Text('Bạn không có quyền truy cập màn hình này.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: InputDecoration(
            hintText: 'Tìm món nước...',
            hintStyle: const TextStyle(color: AppColors.muted),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            prefixIcon: const Icon(Icons.search, color: AppColors.muted),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            fillColor: AppColors.surface,
          ),
          style: const TextStyle(color: AppColors.text),
          onChanged: (value) {
            setState(() {
              _searchQuery = value.toLowerCase();
            });
          },
        ),
        backgroundColor: AppColors.background,
      ),
      body: Column(
        children: [
          // Category Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: ["Tất cả", "Cà phê", "Trà", "Nước ép", "Đồ ăn"].map((
                cat,
              ) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = cat;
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
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Không có sản phẩm nào'));
                }

                final products = snapshot.data!.where((p) {
                  final nameMatch = p['ProductName']
                      .toString()
                      .toLowerCase()
                      .contains(_searchQuery);
                  final categoryMatch =
                      _selectedCategory == "Tất cả" ||
                      p['Category'] == _selectedCategory;
                  return nameMatch && categoryMatch;
                }).toList();

                if (products.isEmpty) {
                  return const Center(
                    child: Text('Không tìm thấy món nước nào.'),
                  );
                }

                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: _getCategoryColor(
                              product['Category'],
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _buildProductImage(product),
                        ),
                        title: Text(
                          product['ProductName'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${product['Price'].toStringAsFixed(0)} VNĐ',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (BuildContext context) => [
                            PopupMenuItem(
                              child: const Text('Sửa'),
                              onTap: () {
                                Future.delayed(Duration.zero, () {
                                  _navigateToForm(product: product);
                                });
                              },
                            ),
                            PopupMenuItem(
                              child: const Text(
                                'Xóa',
                                style: TextStyle(color: Colors.red),
                              ),
                              onTap: () {
                                _deleteProduct(
                                  product['ProductID'],
                                  product['ProductName'],
                                );
                              },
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Cà phê':
        return Icons.coffee;
      case 'Trà':
        return Icons.local_drink_rounded;
      case 'Nước ép':
        return Icons.local_drink;
      case 'Đồ ăn':
        return Icons.restaurant;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Cà phê':
        return AppColors.secondary;
      case 'Trà':
        return AppColors.primary;
      case 'Nước ép':
        return AppColors.warning;
      case 'Đồ ăn':
        return AppColors.danger;
      default:
        return Colors.grey;
    }
  }
}
