import 'package:flutter/material.dart';

const List<Map<String, dynamic>> newsData = [
  {
    'image': 'assets/images/gtavi.jpg',
    'title': 'Rockstar mengundang kontroversi dengan pengumuman GTA VI',
    'developer': 'Rockstar Games',
    'date': '20 Nov 2025',
  },
  {
    'image': 'assets/images/baldurs_gate.jpg',
    'title': 'Baldur dengan pacth baru menghadirkan konten epik',
    'developer': 'Larian Studios',
    'date': '17 Oct 2025',
  },
  {
    'image': 'assets/images/ghost.jpg',
    'title': 'Ghosr of yotei mengalahkan ghost of tsushima dalam fitur',
    'developer': 'Sucker Punch Productions',
    'date': '30 Sep 2025',
  },
  {
    'image': 'assets/images/Wukong.jpeg',
    'title': 'Game yang diremehkan Black Myth Wukong raih sukses besar',
    'developer': 'Game Science',
    'date': '25 Aug 2025',
  },
];

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkBg = Color(0xFF1B2838);
    const Color cardBg = Color(0xFF28384A);

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: const Text(
          'Berita Game Terbaru',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: darkBg,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Memuat ulang berita...')),
              );
            },
          ),
        ],
      ),

      body: ListView.builder(
        itemCount: newsData.length,
        itemBuilder: (context, index) {
          final article = newsData[index];
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 6.0,
            ),
            child: _NewsCard(article: article, cardColor: cardBg),
          );
        },
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final Map<String, dynamic> article;
  final Color cardColor;

  const _NewsCard({required this.article, required this.cardColor});

  @override
  Widget build(BuildContext context) {
    final String image = article['image'];
    final String title = article['title'];
    final String dev = article['developer'];
    final String date = article['date'];

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Membuka berita: $title')));
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade800,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.white70,
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(
                  Icons.people_alt_outlined,
                  size: 12,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey.shade300,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: dev,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const TextSpan(text: ' | '),
                      TextSpan(text: date),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
