import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WishlistController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  var wishlistItems = <dynamic>[].obs;
  var wishlistGameIds = <int>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchWishlist();
  }

  void clearData() {
    wishlistItems.clear();
    wishlistGameIds.clear();
    isLoading.value = false;
    print("Wishlist data cleared for logout");
  }

  Future<void> fetchWishlist() async {
    try {
      isLoading.value = true;
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final response = await _supabase
          .from('wishlist')
          .select('*, games(*)')
          .eq('user_id', userId);

      wishlistItems.value = response;
      wishlistGameIds.value = (response as List)
          .map((item) => item['game_id'] as int)
          .toList();
    } catch (e) {
      print("Error fetch wishlist: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleWishlist(int gameId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      Get.snackbar("Auth", "Silakan login terlebih dahulu");
      return;
    }

    final bool isAlreadyInWishlist = wishlistGameIds.contains(gameId);

    final List<dynamic> oldItems = List.from(wishlistItems);
    final List<int> oldIds = List.from(wishlistGameIds);

    try {
      if (isAlreadyInWishlist) {
        wishlistGameIds.remove(gameId);
        wishlistItems.removeWhere((item) => item['game_id'] == gameId);

        await _supabase.from('wishlist').delete().match({
          'user_id': userId,
          'game_id': gameId,
        });

        Get.rawSnackbar(
          messageText: const Text(
            "Dihapus dari wishlist",
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          icon: const Icon(Icons.favorite_border, color: Colors.white),
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.redAccent.withOpacity(0.8),
          borderRadius: 12,
          margin: const EdgeInsets.fromLTRB(20, 50, 20, 0),
          duration: const Duration(milliseconds: 1500),
          barBlur: 10,
          isDismissible: true,
          borderColor: Colors.white.withOpacity(0.1),
          boxShadows: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        );
      } else {
        await _supabase.from('wishlist').upsert({
          'user_id': userId,
          'game_id': gameId,
        });

        await fetchWishlist();

        Get.rawSnackbar(
          messageText: const Text(
            "Ditambah ke wishlist",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
          ),
          icon: const Icon(Icons.favorite, color: Colors.white),
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF1A9FFF).withOpacity(0.8),
          borderRadius: 12,
          margin: const EdgeInsets.fromLTRB(20, 50, 20, 0),
          duration: const Duration(milliseconds: 1500),
          barBlur: 10,
        );
      }
    } catch (e) {
      wishlistItems.assignAll(oldItems);
      wishlistGameIds.assignAll(oldIds);
      Get.snackbar(
        "Error",
        "Gagal memperbarui wishlist",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
      );
    }
  }
}
