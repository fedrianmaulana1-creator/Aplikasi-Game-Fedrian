import 'package:flutter/material.dart';

const List<Map<String, dynamic>> wishlistItemsData = [
  {
    'image': 'assets/images/final.jpg',
    'title': 'Final Fantasy XVI Remake',
    'originalPrice': 59.99,
    'discountedPrice': 59.99,
  },
  {
    'image': 'assets/images/kimetsu.jpg',
    'title': 'Kimetsu no Yaiba: Hinokami Keppuutan 2',
    'originalPrice': 41.00,
    'discountedPrice': 34.99,
  },
  {
    'image': 'assets/images/ghost.jpg',
    'title': 'Ghost of Yotei',
    'originalPrice': 100.00,
    'discountedPrice': 54.00,
  },
  {
    'image': 'assets/images/Wukong.jpeg',
    'title': 'Black Myth: Wukong',
    'originalPrice': 59.99,
    'discountedPrice': 39.00,
  },
];

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});
  String _toRupiah(double usdPrice) {
    const double rate = 15000.0;
    final int rpValue = (usdPrice * rate).round();
    final String formatted = rpValue.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  @override
  Widget build(BuildContext context) {
    const Color steamDark = Color(0xFF1B2838);
    return Scaffold(
      backgroundColor: steamDark,
      appBar: AppBar(
        title: const Text(
          'Wishlist Saya',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: steamDark,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: wishlistItemsData.length,
        itemBuilder: (context, index) {
          final item = wishlistItemsData[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 1.0),
            child: _buildWishlistItem(context, item),
          );
        },
      ),
    );
  }

  Widget _buildPriceWidget(double original, double discounted) {
    final bool onSale = original > discounted;
    final String percent = onSale
        ? '-${((1 - (discounted / original)) * 100).toStringAsFixed(0)}%'
        : '';
    return Row(
      children: [
        if (onSale)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            color: Colors.redAccent,
            child: Text(
              percent,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),

        const SizedBox(width: 8),
        if (onSale)
          Text(
            _toRupiah(original),
            style: const TextStyle(
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
              fontSize: 12,
            ),
          ),

        const SizedBox(width: 8),
        Text(
          _toRupiah(discounted),
          style: TextStyle(
            color: onSale ? Colors.greenAccent : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildWishlistItem(BuildContext context, Map<String, dynamic> item) {
    final String image = item['image'];
    final String title = item['title'];
    final double original = item['originalPrice'];
    final double discounted = item['discountedPrice'];

    const Color itemColor = Color(0xFF28384A);

    return Container(
      color: itemColor,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(4.0),
            child: SizedBox(
              width: 120,
              height: 70,
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade700,
                    alignment: Alignment.center,
                    child: const Icon(Icons.error, color: Colors.white70),
                  );
                },
              ),
            ),
          ),

          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                _buildPriceWidget(original, discounted),
              ],
            ),
          ),

          IconButton(
            icon: const Icon(Icons.close, color: Colors.grey, size: 20),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Hapus $title dari Wishlist!')),
              );
            },
          ),
        ],
      ),
    );
  }
}
