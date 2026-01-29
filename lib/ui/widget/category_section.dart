import 'package:app_game_fedrian/ui/screen/category_result_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {
        'name': 'Action',
        'icon': Icons.local_fire_department,
        'color': Colors.orange,
      },
      {'name': 'Adventure', 'icon': Icons.explore, 'color': Colors.green},
      {'name': 'RPG', 'icon': Icons.shield, 'color': Colors.purple},
      {'name': 'Strategy', 'icon': Icons.grid_view, 'color': Colors.blue},
      {
        'name': 'Simulation',
        'icon': Icons.airplanemode_active,
        'color': Colors.teal,
      },
      {'name': 'Horror', 'icon': Icons.scuba_diving, 'color': Colors.red},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "KATEGORI GAME",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.5,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      cat['color'].withOpacity(0.8),
                      const Color(0xFF212C3D),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: InkWell(
                  onTap: () {
                    Get.to(() => CategoryResultPage(categoryName: cat['name']));
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Row(
                      children: [
                        Icon(cat['icon'], color: Colors.white, size: 24),
                        const SizedBox(width: 10),
                        Text(
                          cat['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
