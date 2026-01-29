import 'package:app_game_fedrian/models/game_model.dart';
import 'package:app_game_fedrian/ui/screen/game_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_game_fedrian/controllers/cart_controller.dart';
import 'package:app_game_fedrian/controllers/library_controller.dart';
import 'package:app_game_fedrian/ui/currency_format.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final libraryController = Get.put(LibraryController());

    const Color steamDark = Color(0xFF171A21);
    const Color steamCard = Color(0xFF1B2838);
    const Color steamBlue = Color(0xFF67C1F5);

    return Scaffold(
      backgroundColor: steamDark,
      appBar: AppBar(
        title: const Text(
          "KERANJANG BELANJA",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 16,
          ),
        ),
        backgroundColor: steamDark,
        elevation: 0,
        centerTitle: true,
      ),
      body: Obx(() {
        if (cartController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: steamBlue),
          );
        }

        if (cartController.cartItems.isEmpty) {
          return _buildEmptyState();
        }

        double totalPrice = cartController.totalPrice;

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 10),
                itemCount: cartController.cartItems.length,

                itemBuilder: (context, index) {
                  final item = cartController.cartItems[index];
                  final game = GameModel.fromJson(item['games']);
                  final bool hasDiscount = game.discount > 0;

                  return GestureDetector(
                    onTap: () {
                      Get.to(() => GameDetailPage(game: game));
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: steamCard,
                        borderRadius: BorderRadius.circular(4),

                        border: Border.all(
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(4),
                            ),
                            child: Image.network(
                              game.imageUrl,
                              width: 120,
                              height: 75,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    game.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      if (hasDiscount) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 2,
                                          ),
                                          margin: const EdgeInsets.only(
                                            right: 6,
                                          ),
                                          color: const Color(0xFFBEEE11),
                                          child: Text(
                                            "-${game.discount}%",
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          CurrencyFormat.convertToIdr(
                                            game.originalPrice,
                                            0,
                                          ),
                                          style: const TextStyle(
                                            color: Colors.white38,
                                            fontSize: 11,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Text(
                                        game.price == 0
                                            ? "Free"
                                            : CurrencyFormat.convertToIdr(
                                                game.price,
                                                0,
                                              ),
                                        style: TextStyle(
                                          color: hasDiscount
                                              ? const Color(0xFFBEEE11)
                                              : Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.white38,
                              size: 20,
                            ),
                            onPressed: () =>
                                cartController.removeFromCart(item['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _buildBottomBar(context, totalPrice, libraryController),
          ],
        );
      }),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    double totalPrice,
    LibraryController lib,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(color: Color(0xFF1B2838)),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total Estimasi",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                Text(
                  CurrencyFormat.convertToIdr(totalPrice, 0),
                  style: const TextStyle(
                    color: Colors.lightGreenAccent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF75B022),
                ),
                onPressed: () => _showPurchaseDialog(context, totalPrice, lib),
                child: const Text(
                  "BELI SEKARANG",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPurchaseDialog(
    BuildContext context,
    double total,
    LibraryController libraryController,
  ) {
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF1B2838),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1B2838), Color(0xFF171A21)],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF75B022).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_checkout_rounded,
                  color: Color(0xFFBEEE11),
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Konfirmasi Pembayaran",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Apakah Anda yakin ingin menyelesaikan\npembelian untuk semua item di keranjang?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total Bayar",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    Text(
                      CurrencyFormat.convertToIdr(total, 0),
                      style: const TextStyle(
                        color: Color(0xFFBEEE11),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => Get.back(),
                      child: const Text(
                        "BATAL",
                        style: TextStyle(
                          color: Colors.white38,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF75B022),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () async {
                        Get.back();
                        await libraryController.checkout();
                      },
                      child: const Text(
                        "BAYAR",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}

Widget _buildEmptyState() {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.shopping_cart_outlined, color: Colors.white24, size: 80),
        SizedBox(height: 16),
        Text(
          "Keranjang Anda kosong",
          style: TextStyle(color: Colors.white38, fontSize: 16),
        ),
      ],
    ),
  );
}
