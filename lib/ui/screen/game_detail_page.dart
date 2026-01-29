import 'package:app_game_fedrian/controllers/cart_controller.dart';
import 'package:app_game_fedrian/controllers/wishlist_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_game_fedrian/models/game_model.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:app_game_fedrian/controllers/library_controller.dart';
import 'package:app_game_fedrian/ui/currency_format.dart';

class GameDetailPage extends StatefulWidget {
  final GameModel game;
  const GameDetailPage({super.key, required this.game});

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    final videoId = YoutubePlayer.convertUrlToId(widget.game.videoUrl);
    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? '',
      flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final wishlistController = Get.find<WishlistController>();
    final libraryController = Get.put(LibraryController());

    const Color steamDark = Color(0xFF171A21);
    const Color steamCard = Color(0xFF1B2838);

    return Scaffold(
      backgroundColor: steamDark,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: steamDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                widget.game.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.game.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _buildCategoryTags(widget.game),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Text(
                        widget.game.developer,
                        style: const TextStyle(
                          color: Color(0xFF66C0F4),
                          fontSize: 13,
                        ),
                      ),
                      const Text(
                        "  |  ",
                        style: TextStyle(color: Colors.white24),
                      ),
                      Text(
                        widget.game.releaseYear,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.game.discount > 0) ...[
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        color: const Color(0xFFBEEE11),
                                        child: Text(
                                          "-${widget.game.discount}%",
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        CurrencyFormat.convertToIdr(
                                          widget.game.originalPrice,
                                          0,
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white38,
                                          fontSize: 14,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                ],
                                Text(
                                  widget.game.price == 0
                                      ? "Gratis"
                                      : CurrencyFormat.convertToIdr(
                                          widget.game.price,
                                          0,
                                        ),
                                  style: TextStyle(
                                    color: widget.game.discount > 0
                                        ? const Color(0xFFBEEE11)
                                        : Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            Obx(() {
                              bool isInCart = cartController.cartItems.any(
                                (item) => item['game_id'] == widget.game.id,
                              );
                              bool isOwned = libraryController.ownedGames.any(
                                (owned) => owned['game_id'] == widget.game.id,
                              );

                              Color buttonColor;
                              IconData buttonIcon;
                              VoidCallback? action;

                              if (isOwned) {
                                buttonColor = const Color(0xFF214B6B);
                                buttonIcon = Icons.file_download_outlined;
                                action = null;
                              } else if (isInCart) {
                                buttonColor = Colors.grey.withOpacity(0.3);
                                buttonIcon = Icons.shopping_cart_outlined;
                                action = null;
                              } else {
                                buttonColor = const Color(0xFF75B022);
                                buttonIcon = Icons.add_shopping_cart;
                                action = () =>
                                    cartController.addToCart(widget.game.id);
                              }

                              return ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: buttonColor,
                                  disabledBackgroundColor: buttonColor,
                                  minimumSize: const Size(60, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                onPressed: action,
                                child: Icon(buttonIcon, color: Colors.white),
                              );
                            }),
                          ],
                        ),
                        const Divider(height: 30, color: Colors.white10),

                        SizedBox(
                          width: double.infinity,
                          child: Obx(() {
                            bool isWishlisted = wishlistController.wishlistItems
                                .any(
                                  (item) => item['game_id'] == widget.game.id,
                                );

                            return OutlinedButton.icon(
                              onPressed: () => wishlistController
                                  .toggleWishlist(widget.game.id),
                              icon: Icon(
                                isWishlisted
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: const Color(0xFF66C0F4),
                                size: 18,
                              ),
                              label: Text(
                                isWishlisted
                                    ? "DI WISHLIST"
                                    : "TAMBAH KE WISHLIST",
                                style: const TextStyle(
                                  color: Color(0xFF66C0F4),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white10),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  const Divider(height: 40, color: Colors.white10),

                  const Text(
                    "SINOPSIS",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.game.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      height: 1.5,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 30),

                  if (widget.game.videoUrl.isNotEmpty) ...[
                    const Text(
                      "OFFICIAL TRAILER",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: YoutubePlayer(
                        controller: _controller,
                        showVideoProgressIndicator: true,
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],

                  const Text(
                    "SCREENSHOTS",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 150,
                    child: widget.game.screenshots.isEmpty
                        ? const Center(
                            child: Text(
                              "No images available",
                              style: TextStyle(color: Colors.white24),
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: widget.game.screenshots.length,
                            itemBuilder: (context, index) {
                              return Container(
                                width: 250,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      widget.game.screenshots[index],
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 30),

                  _buildSystemRequirements(steamCard, widget.game),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTags(GameModel game) {
    List<String> tags = game.category.split(', ');
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: tags
          .map(
            (tag) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF67C1F5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
                border: Border.all(
                  color: const Color(0xFF67C1F5).withOpacity(0.2),
                ),
              ),
              child: Text(
                tag,
                style: const TextStyle(
                  color: Color(0xFF67C1F5),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildSystemRequirements(Color cardColor, GameModel game) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "PERSYARATAN SISTEM",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _reqColumn("MINIMUM:", game.reqMin),
              const SizedBox(width: 20),
              _reqColumn("RECOMMENDED:", game.reqRec),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reqColumn(String title, String desc) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            desc,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
