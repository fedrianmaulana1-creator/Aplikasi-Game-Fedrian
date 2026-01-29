import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'dart:async';
import 'package:app_game_fedrian/controllers/auth_controller.dart';
import 'package:app_game_fedrian/controllers/library_controller.dart';
import 'package:app_game_fedrian/controllers/game_controller.dart';
import 'package:app_game_fedrian/controllers/cart_controller.dart';
import 'package:app_game_fedrian/ui/screen/game_detail_page.dart';
import 'package:app_game_fedrian/ui/screen/search_page.dart';
import 'package:app_game_fedrian/ui/screen/cart_page.dart';
import 'package:app_game_fedrian/ui/screen/notifikasi_page.dart';
import 'package:app_game_fedrian/ui/widget/category_section.dart';
import 'package:app_game_fedrian/ui/widget/game_list.dart';
import 'package:app_game_fedrian/ui/currency_format.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  late PageController _pageController;
  Timer? _carouselTimer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85, initialPage: 0);
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      final GameController controller = Get.find<GameController>();
      if (controller.featuredGames.isNotEmpty) {
        if (_currentPage < controller.featuredGames.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }

        if (_pageController.hasClients) {
          _pageController.animateToPage(
            _currentPage,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOutQuart,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GameController controller = Get.put(GameController());
    Get.put(CartController());

    const Color steamDarkBackground = Color(0xFF171A21);

    return Scaffold(
      backgroundColor: steamDarkBackground,
      body: SafeArea(
        child: AnimationLimiter(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: AnimationConfiguration.toStaggeredList(
              duration: const Duration(milliseconds: 600),
              childAnimationBuilder: (widget) => SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(child: widget),
              ),
              children: [
                _buildTopHeaderSection(),
                _buildFeaturedCarousel(context, controller),
                const SizedBox(height: 10),
                const CategorySection(),
                const SizedBox(height: 20),
                const GameGridSection(title: 'Penawaran Spesial'),
                const SizedBox(height: 20),
                const PopularGameSection(),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeaderSection() {
    final cartController = Get.find<CartController>();
    final authController = Get.find<AuthController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 15),
      child: Row(
        children: [
          const Icon(Icons.grid_view_rounded, color: Colors.white70, size: 28),
          const SizedBox(width: 15),
          const Text(
            "FENRYS",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
          const Spacer(),
          _buildHeaderIcon(
            Icons.search,
            () => Get.to(() => const SearchPage()),
          ),
          _buildHeaderIcon(
            Icons.notifications_none_outlined,
            () => Get.to(() => const NotificationPage()),
          ),
          _buildCartBadge(cartController),
          const SizedBox(width: 8),
          Hero(
            tag: 'profile_pic',
            child: Obx(
              () => CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white10,
                backgroundImage: NetworkImage(authController.userPhoto),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedCarousel(
    BuildContext context,
    GameController controller,
  ) {
    final cartController = Get.find<CartController>();
    final libraryController = Get.put(LibraryController());

    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      child: Obx(() {
        if (controller.isLoading.value) {
          return _buildShimmerLoading(context);
        }

        return PageView.builder(
          controller: _pageController,
          onPageChanged: (index) => _currentPage = index,
          physics: const BouncingScrollPhysics(),
          itemCount: controller.featuredGames.length,
          itemBuilder: (context, index) {
            final game = controller.featuredGames[index];
            return AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                double value = 1.0;
                if (_pageController.position.haveDimensions) {
                  value = (_pageController.page! - index).abs();
                  value = (1 - (value * 0.05)).clamp(0.9, 1.0);
                }
                return Transform.scale(scale: value, child: child);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: () => Get.to(() => GameDetailPage(game: game)),
                      child: Hero(
                        tag: 'game_${game.id}',
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.0),
                            image: DecorationImage(
                              image: NetworkImage(game.imageUrl),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12.0),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.85),
                                ],
                              ),
                            ),
                            padding: const EdgeInsets.all(12.0),
                            alignment: Alignment.bottomLeft,
                            child: _buildGameInfo(game),
                          ),
                        ),
                      ),
                    ),
                    _buildAdaptiveButton(
                      game,
                      libraryController,
                      cartController,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withOpacity(0.05),
      highlightColor: Colors.white.withOpacity(0.1),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 2,
        itemBuilder: (context, index) => Container(
          width: MediaQuery.of(context).size.width * 0.85,
          margin: const EdgeInsets.only(left: 16, right: 8),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildGameInfo(dynamic game) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          game.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Row(
          children: [
            if (game.discount > 0) ...[
              Text(
                CurrencyFormat.convertToIdr(game.originalPrice, 0),
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              game.price == 0
                  ? "Free"
                  : CurrencyFormat.convertToIdr(game.price, 0),
              style: TextStyle(
                color: game.discount > 0
                    ? Colors.lightGreenAccent
                    : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdaptiveButton(
    dynamic game,
    LibraryController libraryController,
    CartController cartController,
  ) {
    return Positioned(
      bottom: 16,
      right: 15,
      child: Obx(() {
        final bool isOwned = libraryController.ownedGames.any(
          (owned) => owned['game_id'] == game.id,
        );
        final bool isInCart = cartController.cartItems.any(
          (item) => item['game_id'] == game.id,
        );

        IconData iconData = isOwned
            ? Icons.download_for_offline_rounded
            : Icons.add_shopping_cart;

        Color bgColor = isOwned || isInCart
            ? Colors.white.withOpacity(0.15)
            : const Color(0xFF67C1F5).withOpacity(0.8);

        VoidCallback action;
        if (isOwned) {
          action = () => Get.snackbar(
            "Library",
            "Game tersedia di library",
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF1B2838).withOpacity(0.7),
            colorText: Colors.white.withOpacity(0.9),
            margin: const EdgeInsets.all(15),
            duration: const Duration(seconds: 2),
            barBlur: 10,
          );
        } else if (isInCart) {
          action = () => Get.snackbar(
            "Info",
            "Game sudah ada di keranjang",
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF1B2838).withOpacity(0.7),
            colorText: Colors.white.withOpacity(0.9),
            margin: const EdgeInsets.all(15),
            duration: const Duration(seconds: 2),
            barBlur: 10,
          );
        } else {
          action = () => cartController.addToCart(game.id);
        }

        return GestureDetector(
          onTap: action,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Icon(iconData, color: Colors.white, size: 22),
          ),
        );
      }),
    );
  }

  Widget _buildHeaderIcon(IconData icon, VoidCallback onTap) => IconButton(
    onPressed: onTap,
    icon: Icon(icon, color: Colors.white70, size: 24),
  );

  Widget _buildCartBadge(CartController cartController) {
    return GestureDetector(
      onTap: () => Get.to(() => const CartPage()),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(
              Icons.shopping_cart_outlined,
              color: Colors.white,
              size: 26,
            ),
          ),
          Obx(() {
            final count = cartController.cartItems.length;
            if (count == 0) return const SizedBox.shrink();
            return Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$count',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            );
          }),
        ],
      ),
    );
  }
}
