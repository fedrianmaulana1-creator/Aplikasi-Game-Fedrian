class NewsModel {
  final int id;
  final String title;
  final String developer;
  final String imageUrl;
  final String date;

  NewsModel({
    required this.id,
    required this.title,
    required this.developer,
    required this.imageUrl,
    required this.date,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: json['id'],
      title: json['title'] ?? '',
      developer: json['developer'] ?? 'Unknown Developer',
      imageUrl: json['image_url'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
