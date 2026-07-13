import 'package:flutter/material.dart';
import 'package:project/view/app_theme.dart';
import 'package:project/entity/product.dart';
import 'package:project/repository/database_helper.dart';
import 'package:project/view/order_screen.dart';

class MenuViewScreen extends StatefulWidget {
  final int? tableId;
  final String tableName;
  final int? waiterId;
  final String waiterName;

  const MenuViewScreen({
    super.key,
    this.tableId,
    required this.tableName,
    this.waiterId,
    required this.waiterName,
  });

  @override
  State<MenuViewScreen> createState() => _MenuViewScreenState();
}

class _MenuViewScreenState extends State<MenuViewScreen> {
  final List<String> categories = [
    'Tất cả',
    'Trà',
    'Nước ép',
    'Cà phê',
    'Đồ ăn',
    'Khác',
  ];
  String searchQueries = "";
  final Map<int, Map<String, dynamic>> _cart = {};

  int get _totalItems {
    var total = 0;
    for (final item in _cart.values) {
      total += item['quantity'] as int;
    }
    return total;
  }

  void _addToCart(Product product) {
    final key = product.productID!;
    final existing = _cart[key];
    if (existing == null) {
      _cart[key] = {
        'productId': product.productID,
        'productName': product.productName,
        'price': product.price,
        'quantity': 1,
        'note': null,
      };
    } else {
      existing['quantity'] = (existing['quantity'] as int) + 1;
    }
    setState(() {});
  }

  void _removeFromCart(Product product) {
    final key = product.productID!;
    final existing = _cart[key];
    if (existing == null) return;

    final nextQty = (existing['quantity'] as int) - 1;
    if (nextQty <= 0) {
      _cart.remove(key);
    } else {
      existing['quantity'] = nextQty;
    }
    setState(() {});
  }

  void _goToOrderScreen() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Bạn chưa chọn món nào.')));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderScreen(
          tableId: widget.tableId,
          tableName: widget.tableName,
          waiterId: widget.waiterId,
          waiterName: widget.waiterName,
          items: _cart.values.toList(),
        ),
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    final imageUrl = product.imageUrl;
    final fallback = Icon(
      Icons.local_drink_rounded,
      size: 50,
      color: AppColors.primary.withValues(alpha: 0.5),
    );

    if (imageUrl == null || imageUrl.isEmpty) return fallback;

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
    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Beverage Menu - ${widget.tableName}'),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.muted,
            tabs: categories.map((cat) => Tab(text: cat)).toList(),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Tìm tên món...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQueries = value.toLowerCase();
                  });
                },
              ),
            ),
            Expanded(
              child: TabBarView(
                children: categories.map((cat) {
                  return _buildProductList(category: cat);
                }).toList(),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _goToOrderScreen,
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.receipt_long),
          label: Text('Order ($_totalItems)'),
        ),
      ),
    );
  }

  Widget _buildProductList({required String category}) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: category == 'Tất cả'
          ? DatabaseHelper.instance.getAllProducts()
          : DatabaseHelper.instance.getProductsByCategory(category),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }

        final rawProducts = snapshot.data ?? [];
        List<Product> products = rawProducts
            .map((map) => Product.fromMap(map))
            .where((p) => p.productName.toLowerCase().contains(searchQueries))
            .toList();

        if (products.isEmpty) {
          return const Center(child: Text('Không tìm thấy món nào.'));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            final cartItem = _cart[product.productID];
            final quantity = cartItem != null ? cartItem['quantity'] as int : 0;

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _buildProductImage(product),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.productName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${product.price.toStringAsFixed(0)} đ',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () => _removeFromCart(product),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.remove, size: 16),
                              ),
                            ),
                            Text(
                              '$quantity',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _addToCart(product),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
