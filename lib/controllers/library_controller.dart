import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_game_fedrian/controllers/cart_controller.dart';

class LibraryController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  var ownedGames = <dynamic>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchLibrary();
  }

  void clearData() {
    ownedGames.clear();
    isLoading.value = false;
  }

  Future<void> fetchLibrary() async {
    try {
      isLoading.value = true;
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final response = await _supabase
          .from('library')
          .select('*, games(*)')
          .eq('user_id', userId);

      ownedGames.value = response;
    } catch (e) {
      print("Error fetch library: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkout() async {
    try {
      print("--- MEMULAI CHECKOUT ---");
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final cartController = Get.find<CartController>();

      if (cartController.cartItems.isEmpty) {
        Get.snackbar("Info", "Keranjang kamu masih kosong");
        return;
      }

      final List<Map<String, dynamic>> toLibrary = cartController.cartItems.map(
        (item) {
          return {'user_id': userId, 'game_id': item['game_id']};
        },
      ).toList();

      await _supabase.from('library').insert(toLibrary);
      await _supabase.from('cart').delete().eq('user_id', userId);

      cartController.cartItems.clear();
      await fetchLibrary();

      Get.snackbar("Berhasil", "Pembelian sukses! Cek koleksi Anda.");
      print("Checkout Berhasil!");
    } catch (e) {
      print("ERROR CHECKOUT: $e");
      Get.snackbar("Error", "Gagal bayar: $e");
    }
  }

  bool isGameOwned(int gameId) {
    return ownedGames.any((item) => item['game_id'] == gameId);
  }
}
