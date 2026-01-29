import 'package:app_game_fedrian/controllers/cart_controller.dart';
import 'package:app_game_fedrian/ui/screen/cart_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_game_fedrian/controllers/game_controller.dart';
import 'package:app_game_fedrian/ui/screen/game_detail_page.dart';
import 'package:app_game_fedrian/controllers/library_controller.dart';

class CategoryResultPage extends StatelessWidget {
  final String categoryName;
  const CategoryResultPage({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    const Color steamDark = Color(0xFF171A21);
    const Color steamCard = Color(0xFF1B2838);

    final GameController gameController = Get.find<GameController>();
    final CartController cartController = Get.find<CartController>();

    final LibraryController libraryController = Get.put(LibraryController());

    final filteredGames = gameController.getGamesByCategory(categoryName);

    return Scaffold(
      backgroundColor: steamDark,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: steamDark,
        centerTitle: true,
        title: Text(
          categoryName.toUpperCase(),
          style: const TextStyle(
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [_buildCartBadge(cartController, steamDark)],
      ),
      body: filteredGames.isEmpty
          ? _buildEmptyState(categoryName)
          : GridView.builder(
              padding: const EdgeInsets.all(12.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              itemCount: filteredGames.length,
              itemBuilder: (context, index) {
                final game = filteredGames[index];

                return GestureDetector(
                  onTap: () => Get.to(() => GameDetailPage(game: game)),
                  child: Container(
                    decoration: BoxDecoration(
                      color: steamCard,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          Image.network(
                            game.imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(color: Colors.black26),
                          ),

                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Obx(() {
                              final bool isOwned = libraryController.ownedGames
                                  .any((owned) => owned['game_id'] == game.id);

                              final bool isInCart = cartController.cartItems
                                  .any((item) => item['game_id'] == game.id);

                              IconData iconData;
                              Color bgColor;
                              Color iconColor;
                              VoidCallback action;

                              if (isOwned) {
                                iconData = Icons.download_for_offline_rounded;
                                bgColor = Colors.grey.withOpacity(0.6);
                                iconColor = Colors.white;
                                action = () => Get.snackbar(
                                  "Library",
                                  "Game ini tersedia di Library.",
                                );
                              } else if (isInCart) {
                                iconData = Icons.add_shopping_cart;
                                bgColor = Colors.grey.withOpacity(0.6);
                                iconColor = Colors.white54;
                                action = () => Get.snackbar(
                                  "Info",
                                  "Game sudah ada di keranjang",
                                );
                              } else {
                                iconData = Icons.add_shopping_cart;
                                bgColor = const Color(0xFF67C1F5);
                                iconColor = Colors.white;
                                action = () =>
                                    cartController.addToCart(game.id);
                              }

                              return GestureDetector(
                                onTap: action,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(12),
                                    ),
                                  ),
                                  child: Icon(
                                    iconData,
                                    color: iconColor,
                                    size: 22,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildCartBadge(CartController cartController, Color steamDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Get.to(() => const CartPage()),
          ),
          Obx(() {
            int count = cartController.cartItems.length;
            if (count == 0) return const SizedBox();
            return Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: steamDark, width: 1.5),
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String categoryName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            'No games found in "$categoryName"',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
