import 'package:app_game_fedrian/models/game_model.dart';
import 'package:app_game_fedrian/ui/screen/game_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_game_fedrian/controllers/wishlist_controller.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  String _toRupiah(double price) {
    if (price == 0) return "Free to Play";
    final String formatted = price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }

  @override
  Widget build(BuildContext context) {
    final WishlistController controller = Get.find<WishlistController>();

    return Scaffold(
      backgroundColor: const Color(0xFF171A21),
      appBar: AppBar(
        title: const Text(
          "WISHLIST",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF171A21),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF1A9FFF)),
          );
        }

        if (controller.wishlistItems.isEmpty) {
          return _buildEmptyWishlist();
        }

        return AnimationLimiter(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: controller.wishlistItems.length,
            itemBuilder: (context, index) {
              final data = controller.wishlistItems[index];
              final game = data['games'];

              if (game == null) return const SizedBox();

              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 500),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: _buildWishlistItem(
                      context,
                      game,
                      controller,
                      key: ValueKey(game['id']),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildWishlistItem(
    BuildContext context,
    dynamic game,
    WishlistController controller, {
    Key? key,
  }) {
    final String image = game['image_url'] ?? '';
    final String title = game['title'] ?? 'No Title';
    final double original = (game['original_price'] ?? 0).toDouble();
    final double discounted = (game['price'] ?? 0).toDouble();
    final int gameId = game['id'];

    return Container(
      key: key,
      color: const Color(0xFF28384A),
      margin: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Get.to(
              () => GameDetailPage(game: GameModel.fromJson(game)),
              transition: Transition.rightToLeftWithFade,
              duration: const Duration(milliseconds: 400),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.0),
                  child: SizedBox(
                    width: 120,
                    height: 70,
                    child: Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) =>
                          Container(color: Colors.black26),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      _buildPriceWidget(original, discounted),
                    ],
                  ),
                ),

                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white38,
                    size: 20,
                  ),
                  onPressed: () {
                    controller.toggleWishlist(gameId);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyWishlist() {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 800),
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.8 + (0.2 * value), child: child),
          );
        },
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 80, color: Colors.white24),
            SizedBox(height: 16),
            Text(
              "Wishlist kamu masih kosong",
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceWidget(double original, double discounted) {
    bool hasDiscount = original > discounted && discounted != 0;

    return Row(
      children: [
        if (hasDiscount) ...[
          Text(
            _toRupiah(original),
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white54,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          _toRupiah(discounted),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: hasDiscount ? const Color(0xFFBEEE11) : Colors.white,
          ),
        ),
      ],
    );
  }
}
