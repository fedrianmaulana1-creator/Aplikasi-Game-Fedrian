class GameModel {
  final int id;
  final String title;
  final double price;
  final double originalPrice;
  final String imageUrl;
  final int discount;
  final String category;
  final String description;
  final String developer;
  final String releaseYear;
  final List<String> screenshots;
  final String videoUrl;
  final String reqMin;
  final String reqRec;

  GameModel({
    required this.id,
    required this.title,
    required this.price,
    this.originalPrice = 0,
    required this.imageUrl,
    this.discount = 0,
    this.category = 'Other',
    this.description = '',
    this.developer = 'Unknown',
    this.releaseYear = '',

    this.screenshots = const [],
    this.videoUrl = '',
    this.reqMin = '',
    this.reqRec = '',
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      imageUrl: json['image_url'] ?? '',

      screenshots: json['screenshots'] != null
          ? List<String>.from(json['screenshots'])
          : [],
      videoUrl: json['video_url'] ?? '',

      reqMin:
          json['req_min'] ?? 'OS: Windows 10\nProcessor: Intel i5\nRAM: 8GB',
      reqRec:
          json['req_rec'] ?? 'OS: Windows 11\nProcessor: Intel i7\nRAM: 16GB',

      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discount: json['discount'] ?? json['discount_percent'] ?? 0,

      originalPrice:
          (json['original_price'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble() ??
          0.0,

      category: json['category'] ?? 'General',
      description: json['description'] ?? 'No description',
      developer: json['developer'] ?? 'Unknown',
      releaseYear: json['release_year']?.toString() ?? '2024',
    );
  }
}
