import 'package:flutter/material.dart';

const List<Map<String, dynamic>> specialOffersData = [
  {
    'title': 'Anno 1800',
    'image': 'assets/images/anno1800.png',
    'originalPrice': 590000.0,
    'discountedPrice': 467000.0,
    'discountPercentage': 20,
  },
  {
    'title': 'Ghost of Yotei',
    'image': 'assets/images/ghost.jpg',
    'originalPrice': 1500000.0,
    'discountedPrice': 810000.0,
    'discountPercentage': 46,
  },
  {
    'title': 'Assassin\'s Creed Shadow',
    'image': 'assets/images/shadow.jpg',
    'originalPrice': 820000.0,
    'discountedPrice': 647800.0,
    'discountPercentage': 21,
  },
  {
    'title': 'Black Myth: Wukong',
    'image': 'assets/images/Wukong.jpeg',
    'originalPrice': 899850.0,
    'discountedPrice': 58500.0,
    'discountPercentage': 49,
  },
  {
    'title': 'Grand Theft Auto VI',
    'image': 'assets/images/gtavi.jpg',
    'originalPrice': 1700000.0,
    'discountedPrice': 870000.0,
    'discountPercentage': 50,
  },
  {
    'title': 'Red Dead Redemption 2',
    'image': 'assets/images/rdr2.jpg',
    'originalPrice': 640000.0,
    'discountedPrice': 320000.0,
    'discountPercentage': 55,
  },
];

class GameGridCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final double originalPrice;
  final double discountedPrice;
  final int discountPercentage;

  const GameGridCard({
    super.key,
    required this.imagePath,
    required this.title,
    required this.originalPrice,
    required this.discountedPrice,
    required this.discountPercentage,
  });

  String _toRupiah(double price) {
    final String formatted = price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }

  Widget _buildPriceInfo() {
    final bool hasDiscount = discountPercentage > 0;
    const Color greenColor = Colors.lightGreenAccent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasDiscount)
          Text(
            _toRupiah(originalPrice),
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          _toRupiah(discountedPrice),
          style: TextStyle(
            color: hasDiscount ? greenColor : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color cardBackground = Color(0xFF28384A);
    const Color steamBlue = Color(0xFF4C7F9B);

    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8.0),
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(imagePath, fit: BoxFit.cover),
                ),
              ),
              if (discountPercentage > 0)
                Positioned(
                  top: 8,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: const BoxDecoration(
                      color: steamBlue,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                    child: Text(
                      '-$discountPercentage%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 8.0, top: 8.0),
            child: _buildPriceInfo(),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0),
            child: SizedBox(
              width: double.infinity,
              height: 38,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$title ditambahkan ke Keranjang!'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: steamBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  elevation: 0,
                ),
                child: const Icon(Icons.shopping_cart, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GameGridSection extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> items;
  const GameGridSection({super.key, required this.title, required this.items});

  Widget _buildSectionTitle() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 20.0, bottom: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(),
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10.0,
            mainAxisSpacing: 10.0,
            childAspectRatio: 0.70,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final game = items[index];
            return GameGridCard(
              imagePath: game['image'],
              title: game['title'],
              originalPrice: game['originalPrice'],
              discountedPrice: game['discountedPrice'],
              discountPercentage: game['discountPercentage'],
            );
          },
        ),
      ],
    );
  }
}
