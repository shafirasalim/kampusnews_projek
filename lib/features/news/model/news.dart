import 'package:cloud_firestore/cloud_firestore.dart';

class News {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final String content;
  final String source;
  final Timestamp publishedAt;

  News({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.content,
    required this.source,
    required this.publishedAt,
  });
}
