import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  var cartItems = <dynamic>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCart();
  }

  double get totalPrice {
    return cartItems.fold(0, (sum, item) {
      final price = item['games']['price'] ?? 0;
      return sum + price;
    });
  }

  void clearData() {
    cartItems.clear();
    isLoading.value = false;
  }

  Future<void> fetchCart() async {
    try {
      isLoading.value = true;
      final userId = _supabase.auth.currentUser?.id;

      if (userId == null) {
        print("User belum login");
        return;
      }

      final response = await _supabase
          .from('cart')
          .select('*, games(*)')
          .eq('user_id', userId);

      print("Data dari Supabase: $response");
      cartItems.assignAll(response);
    } catch (e) {
      print("Error fetch cart: $e");

      Get.snackbar("Error", "Gagal memuat keranjang. Cek kolom database.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addToCart(int gameId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      Get.snackbar(
        "Login Dulu",
        "Silakan login untuk belanja",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final existing = cartItems.any((item) => item['game_id'] == gameId);

      if (existing) {
        Get.snackbar(
          "Info",
          "Game sudah ada di keranjang",
          backgroundColor: Colors.orange,
        );
      } else {
        await _supabase.from('cart').insert({
          'user_id': userId,
          'game_id': gameId,
        });
        await fetchCart();
        Get.snackbar(
          "Berhasil",
          "Masuk ke keranjang!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar("Error", "Gagal menambah ke keranjang");
    }
  }

  Future<void> removeFromCart(int cartId) async {
    try {
      await _supabase.from('cart').delete().eq('id', cartId);

      cartItems.removeWhere((item) => item['id'] == cartId);

      Get.rawSnackbar(
        messageText: const Text(
          "Game telah dihapus dari Keranjang",
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        icon: const Icon(Icons.delete_forever, color: Colors.white),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent.withOpacity(0.9),
        borderRadius: 12,
        margin: const EdgeInsets.fromLTRB(20, 50, 20, 0),
        duration: const Duration(milliseconds: 1500),
        barBlur: 10,
        isDismissible: true,
        borderColor: Colors.white.withOpacity(0.2),
        boxShadows: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );
    } catch (e) {
      Get.rawSnackbar(
        message: "Gagal menghapus item",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.black87,
        margin: const EdgeInsets.fromLTRB(20, 50, 20, 0),
      );
    }
  }
}
