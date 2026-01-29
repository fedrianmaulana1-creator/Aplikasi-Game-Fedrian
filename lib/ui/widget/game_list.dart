import 'package:app_game_fedrian/controllers/cart_controller.dart';
import 'package:app_game_fedrian/ui/currency_format.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_game_fedrian/controllers/game_controller.dart';
import 'package:app_game_fedrian/controllers/wishlist_controller.dart';
import 'package:app_game_fedrian/ui/screen/game_detail_page.dart';
import 'package:app_game_fedrian/controllers/library_controller.dart';

class GameGridSection extends StatelessWidget {
  final String title;
  const GameGridSection({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final gameController = Get.find<GameController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(title),
        SizedBox(
          height: 290,
          child: Obx(() {
            if (gameController.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final items = gameController.specialOffers;

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final game = items[index];
                return Container(
                  width: 180,
                  margin: const EdgeInsets.only(right: 12),
                  child: GameGridCard(
                    id: game.id,
                    imagePath: game.imageUrl,
                    title: game.title,
                    originalPrice: game.originalPrice,
                    discountedPrice: game.price.toDouble(),
                    discountPercentage: game.discount,
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 1.1,
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 14),
        ],
      ),
    );
  }
}

class GameGridCard extends StatelessWidget {
  final int id;
  final String imagePath;
  final String title;
  final double originalPrice;
  final double discountedPrice;
  final int discountPercentage;

  const GameGridCard({
    super.key,
    required this.id,
    required this.imagePath,
    required this.title,
    required this.originalPrice,
    required this.discountedPrice,
    required this.discountPercentage,
  });

  @override
  Widget build(BuildContext context) {
    final wishlistController = Get.find<WishlistController>();
    final cartController = Get.find<CartController>();
    final libraryController = Get.put(LibraryController());
    final gameController = Get.find<GameController>();

    final bool hasDiscount = discountPercentage > 0;

    return InkWell(
      onTap: () {
        final gameData = gameController.specialOffers.firstWhere(
          (element) => element.id == id,
          orElse: () => gameController.popularGames.firstWhere(
            (element) => element.id == id,
          ),
        );
        Get.to(() => GameDetailPage(game: gameData));
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A222E),
          borderRadius: BorderRadius.circular(8),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: Image.network(
                          imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: Colors.grey[900],
                                child: const Icon(
                                  Icons.broken_image,
                                  color: Colors.white24,
                                ),
                              ),
                        ),
                      ),
                    ),
                    if (hasDiscount)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          color: const Color(0xFFBEEE11),
                          child: Text(
                            "-$discountPercentage%",
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Obx(() {
                        bool isFavorite = wishlistController.wishlistGameIds
                            .contains(id);
                        return IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white70,
                            size: 20,
                          ),
                          onPressed: () =>
                              wishlistController.toggleWishlist(id),
                        );
                      }),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),

                      if (hasDiscount)
                        Text(
                          CurrencyFormat.convertToIdr(originalPrice, 0),
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: Colors.redAccent,
                            decorationThickness: 1.5,
                          ),
                        ),
                      Text(
                        CurrencyFormat.convertToIdr(discountedPrice, 0),
                        style: TextStyle(
                          color: hasDiscount
                              ? const Color(0xFFBEEE11)
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Obx(() {
                final bool isOwned = libraryController.ownedGames.any(
                  (owned) => owned['game_id'] == id,
                );
                final bool isInCart = cartController.cartItems.any(
                  (item) => item['game_id'] == id,
                );

                IconData iconData;
                Color btnColor;
                VoidCallback action;

                if (isOwned) {
                  iconData = Icons.download_for_offline_rounded;
                  btnColor = Colors.white.withOpacity(0.05);
                  action = () =>
                      Get.snackbar("Info", "Game tersedia di Library");
                } else if (isInCart) {
                  iconData = Icons.shopping_cart;
                  btnColor = Colors.grey.withOpacity(0.3);
                  action = () => Get.snackbar("Info", "Sudah di keranjang");
                } else {
                  iconData = Icons.shopping_cart;
                  btnColor = const Color(0xFF4E7D9A);
                  action = () => cartController.addToCart(id);
                }

                return SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    onPressed: action,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: btnColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      elevation: 0,
                    ),
                    child: Icon(iconData, color: Colors.white, size: 20),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class PopularGameSection extends StatelessWidget {
  const PopularGameSection({super.key});

  @override
  Widget build(BuildContext context) {
    final gameController = Get.find<GameController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "GAME POPULER",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 14),
            ],
          ),
        ),
        SizedBox(
          height: 290,
          child: Obx(() {
            final items = gameController.popularGames;
            if (items.isEmpty && !gameController.isLoading.value) {
              return const Center(
                child: Text(
                  "Tidak ada data",
                  style: TextStyle(color: Colors.white24),
                ),
              );
            }

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final game = items[index];
                return Container(
                  width: 180,
                  margin: const EdgeInsets.only(right: 12),
                  child: GameGridCard(
                    id: game.id,
                    imagePath: game.imageUrl,
                    title: game.title,
                    originalPrice: game.originalPrice,
                    discountedPrice: game.price.toDouble(),
                    discountPercentage: game.discount,
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
