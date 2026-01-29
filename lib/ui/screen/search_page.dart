import 'dart:async';
import 'package:app_game_fedrian/controllers/game_controller.dart';
import 'package:app_game_fedrian/ui/currency_format.dart';
import 'package:app_game_fedrian/ui/screen/game_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

String selectedTag = "";

class _SearchPageState extends State<SearchPage> {
  final GameController controller = Get.find<GameController>();
  final TextEditingController textController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.searchGames("");
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      controller.searchGames(query.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color steamDarkBackground = Color(0xFF171A21);
    const Color steamInputColor = Color(0xFF2A3442);

    return Scaffold(
      backgroundColor: steamDarkBackground,
      appBar: AppBar(
        backgroundColor: steamDarkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            _debounce?.cancel();
            controller.searchResults.clear();
            controller.isSearching.value = false;

            Get.back();
          },
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: steamInputColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: TextField(
            controller: textController,
            autofocus: true,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: "Cari....",
              hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
              prefixIcon: const Icon(
                Icons.search,
                color: Colors.white30,
                size: 20,
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.close, color: Colors.white30, size: 18),
                onPressed: () {
                  setState(() {
                    selectedTag = "";
                    textController.clear();
                  });
                  _debounce?.cancel();
                  controller.searchGames("");
                },
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSearchTag("Action"),
                  const SizedBox(width: 8),
                  _buildSearchTag("RPG"),
                  const SizedBox(width: 8),
                  _buildSearchTag("Strategy"),
                  const SizedBox(width: 8),
                  _buildSearchTag("Adventure"),
                  const SizedBox(width: 8),
                  _buildSearchTag("Simulation"),
                ],
              ),
            ),
          ),
          const Divider(color: Colors.white10),

          Expanded(
            child: Obx(() {
              final results = controller.searchResults;
              final isSearching = controller.isSearching.value;

              if (isSearching && results.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF4E7D9A)),
                );
              }

              if (!isSearching && results.isEmpty) {
                return const Center(
                  child: Text(
                    "Game tidak ditemukan",
                    style: TextStyle(color: Colors.white30),
                  ),
                );
              }

              return ListView.builder(
                itemCount: results.length,
                key: const PageStorageKey('search_results_list'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                itemBuilder: (context, index) {
                  final game = results[index];

                  return Container(
                    key: ValueKey(game.id),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B2838),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(8),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          game.imageUrl,
                          width: 100,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: 100,
                                height: 60,
                                color: Colors.white10,
                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.white24,
                                ),
                              ),
                        ),
                      ),
                      title: Text(
                        game.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),

                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            if (game.discount > 0) ...[
                              Text(
                                CurrencyFormat.convertToIdr(
                                  game.originalPrice,
                                  0,
                                ),
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 11,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Colors.redAccent,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              game.price == 0
                                  ? "Free to Play"
                                  : CurrencyFormat.convertToIdr(game.price, 0),
                              style: TextStyle(
                                color: game.discount > 0
                                    ? const Color(0xFFBEEE11)
                                    : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onTap: () => Get.to(() => GameDetailPage(game: game)),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTag(String label) {
    bool isActive = selectedTag == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTag = isActive ? "" : label;
          textController.text = selectedTag;
        });
        controller.searchGames(textController.text);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF4E7D9A)
              : const Color(0xFF4E7D9A).withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? Colors.white70
                : const Color(0xFF4E7D9A).withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFF4E7D9A).withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            if (isActive) ...[
              const Icon(Icons.check, color: Colors.white, size: 14),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
