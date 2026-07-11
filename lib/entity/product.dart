class Product {
  final int? productID;
  final String productName;
  final String category;
  final double price;
  final String description;
  final String? imageUrl;

  Product({
    this.productID,
    required this.productName,
    required this.category,
    required this.price,
    required this.description,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'ProductID': productID,
      'ProductName': productName,
      'Category': category,
      'Price': price,
      'Description': description,
      'ImageUrl': imageUrl,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      productID: map['ProductID'] as int?,
      productName: map['ProductName'] as String,
      category: map['Category'] as String,
      price: (map['Price'] as num).toDouble(),
      description: map['Description'] as String,
      imageUrl: map['ImageUrl'] as String?,
    );
  }
}
