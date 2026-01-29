import 'package:app_game_fedrian/models/game_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GameController extends GetxController {
  final _supabase = Supabase.instance.client;

  var allGamesList = <GameModel>[].obs;
  var cartItems = <GameModel>[].obs;
  var featuredGames = <GameModel>[].obs;
  var specialOffers = <GameModel>[].obs;
  var popularGames = <GameModel>[].obs;
  var searchResults = <GameModel>[].obs;
  var isSearching = false.obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    fetchGames();
    super.onInit();
  }

  List<GameModel> getGamesByCategory(String categoryName) {
    return allGamesList.where((game) {
      return game.category.toLowerCase().contains(categoryName.toLowerCase());
    }).toList();
  }

  Future<void> searchGames(String query) async {
    try {
      isSearching.value = true;

      var supabaseQuery = _supabase.from('games').select();

      if (query.trim().isNotEmpty) {
        supabaseQuery = supabaseQuery.or(
          'title.ilike.%$query%,category.ilike.%$query%',
        );
      }

      final response = await supabaseQuery;

      final data = response as List;

      searchResults.assignAll(data.map((e) => GameModel.fromJson(e)).toList());
    } catch (e) {
      print("Kesalahan Pencarian Supabase: $e");
      searchResults.clear();
    } finally {
      isSearching.value = false;
    }
  }

  void fetchGames() async {
    try {
      isLoading(true);

      final response = await _supabase
          .from('games')
          .select()
          .order('id', ascending: true);

      final List<GameModel> fetchedData = (response as List)
          .map((game) => GameModel.fromJson(game))
          .toList();

      if (fetchedData.isNotEmpty) {
        allGamesList.assignAll(fetchedData);

        featuredGames.assignAll(
          fetchedData.where((g) => g.id >= 1 && g.id <= 4).toList(),
        );

        specialOffers.assignAll(
          fetchedData.where((g) => g.id >= 5 && g.id <= 8).toList(),
        );

        popularGames.assignAll(fetchedData.where((g) => g.id >= 9).toList());
      }
    } catch (e) {
      print("Error fetch: $e");
    } finally {
      isLoading(false);
    }
  }

  void addToCart(GameModel game) {
    if (!cartItems.contains(game)) {
      cartItems.add(game);
      Get.snackbar(
        "Berhasil",
        "${game.title} masuk keranjang",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );
    } else {
      Get.snackbar("Info", "Game sudah ada di keranjang");
    }
  }

  double get totalPrice => cartItems.fold(0, (sum, item) => sum + item.price);
}
