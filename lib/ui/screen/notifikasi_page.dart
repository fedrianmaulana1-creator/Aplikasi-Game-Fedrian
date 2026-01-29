import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color steamDarkBackground = Color(0xFF171A21);
    const Color steamCardColor = Color(0xFF1B2838);

    return Scaffold(
      backgroundColor: steamDarkBackground,
      appBar: AppBar(
        backgroundColor: steamDarkBackground,
        elevation: 0,
        title: const Text(
          "NOTIFIKASI",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text(
              "Tandai Baca",
              style: TextStyle(color: Color(0xFF67C1F5), fontSize: 12),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: 5,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemBuilder: (context, index) {
          bool isPromo = index % 2 == 0;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: steamCardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      color: isPromo
                          ? const Color(0xFFBEEE11)
                          : const Color(0xFF67C1F5),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                (isPromo
                                        ? const Color(0xFFBEEE11)
                                        : const Color(0xFF67C1F5))
                                    .withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isPromo
                                ? Icons.local_offer_outlined
                                : Icons.info_outline,
                            color: isPromo
                                ? const Color(0xFFBEEE11)
                                : const Color(0xFF67C1F5),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    isPromo
                                        ? "PENAWARAN KHUSUS"
                                        : "INFO SISTEM",
                                    style: TextStyle(
                                      color: isPromo
                                          ? const Color(0xFFBEEE11)
                                          : const Color(0xFF67C1F5),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const Text(
                                    "2 jam yang lalu",
                                    style: TextStyle(
                                      color: Colors.white24,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isPromo
                                    ? "Game di wishlist kamu diskon 75%!"
                                    : "Pembaruan sistem versi 1.0.2 telah selesai.",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isPromo
                                    ? "Cyberpunk 2077 sekarang hanya Rp 450.000. Jangan lewatkan kesempatan ini!"
                                    : "Kami telah memperbaiki beberapa bug pada halaman Library.",
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
