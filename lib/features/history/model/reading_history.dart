class ReadingHistory {
  final String newsId;
  final String title;
  final String category;
  final String thumbnail;
  final DateTime readAt;

  ReadingHistory({
    required this.newsId,
    required this.title,
    required this.category,
    required this.thumbnail,
    required this.readAt,
  });

  factory ReadingHistory.fromMap(Map<String, dynamic> map) {
    return ReadingHistory(
      newsId: map['newsId'],
      title: map['title'],
      category: map['category'],
      thumbnail: map['thumbnail'],
      readAt: DateTime.parse(map['readAt']),
    );
  }
}
