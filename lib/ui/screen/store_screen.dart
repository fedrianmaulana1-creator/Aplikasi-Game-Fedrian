import 'package:app_game_fedrian/ui/widget/game_list.dart';
import 'package:flutter/material.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});
  final List<Map<String, dynamic>> featuredGames = const [
    {
      'image': 'assets/images/cyberpunk.jpg',
      'price': 450000.0,
      'title': 'Cyberpunk 2077',
    },
    {
      'image': 'assets/images/baldurs_gate.jpg',
      'price': 375000.0,
      'title': 'Baldur\'s Gate 3',
    },
    {
      'image': 'assets/images/elden_ring.jpg',
      'price': 550000.0,
      'title': 'Elden Ring',
    },
    {
      'image': 'assets/images/witcher.jpg',
      'price': 200000.0,
      'title': 'The Witcher 3',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const Color steamDark = Color(0xFF1B2838);
    const Color searchColor = Color(0xFF28384A);

    return Scaffold(
      backgroundColor: steamDark,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            backgroundColor: steamDark,
            pinned: true,
            expandedHeight: 140.0,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: EdgeInsets.zero,
              background: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildLogo(),
                          const Text(
                            'FENRYS',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                          _buildProfile(context),
                        ],
                      ),
                      const SizedBox(height: 10.0),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari Game...',
                          hintStyle: const TextStyle(color: Colors.grey),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.grey,
                          ),
                          filled: true,
                          fillColor: searchColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: BorderSide.none,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 10,
                          ),
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildListDelegate([
              _buildFeaturedCarousel(context),
              GameGridSection(
                title: 'Penawaran Spesial',
                items: specialOffersData,
              ),
              const SizedBox(height: 50),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return ClipOval(
      child: Image.asset(
        'assets/images/Joystick.png',
        width: 32,
        height: 32,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildProfile(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profil diklik!')));
      },
      child: const CircleAvatar(
        radius: 16,
        backgroundImage: AssetImage('assets/images/profile.png'),
      ),
    );
  }

  Widget _buildFeaturedCarousel(BuildContext context) {
    String _formatRupiah(double price) {
      return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
    }

    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: featuredGames.length,
        itemBuilder: (context, index) {
          final game = featuredGames[index];
          return Container(
            width: MediaQuery.of(context).size.width * 0.85,
            margin: EdgeInsets.only(left: index == 0 ? 16.0 : 8.0, right: 8.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              image: DecorationImage(
                image: AssetImage(game['image']),
                fit: BoxFit.cover,
              ),
            ),
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game['title'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 3,
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatRupiah(game['price']),
                  style: const TextStyle(
                    color: Colors.lightGreenAccent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 3,
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }
}
