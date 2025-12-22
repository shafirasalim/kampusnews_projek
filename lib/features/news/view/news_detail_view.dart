import 'package:flutter/material.dart';

import '../model/news.dart';
import '../../history/repository/reading_history_repository.dart';
import '../../saved/repository/saved_news_repository.dart';

class NewsDetailView extends StatefulWidget {
  final News news;

  const NewsDetailView({
    super.key,
    required this.news,
  });

  @override
  State<NewsDetailView> createState() => _NewsDetailViewState();
}

class _NewsDetailViewState extends State<NewsDetailView> {
  final savedRepo = SavedNewsRepository();

  @override
  void initState() {
    super.initState();

    // simpan ke riwayat baca. sekali saja
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ReadingHistoryRepository().addOrUpdateHistory(
        newsId: widget.news.id,
        title: widget.news.title,
        category: widget.news.category,
        thumbnail: widget.news.imageUrl,
        content: widget.news.content,
      );
    });
  }

  Future<void> _toggleBookmark(bool isSaved) async {
    if (isSaved) {
      await savedRepo.removeNews(widget.news.id);
    } else {
      await savedRepo.saveNews(
        newsId: widget.news.id,
        title: widget.news.title,
        category: widget.news.category,
        thumbnail: widget.news.imageUrl,
        content: widget.news.content,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: savedRepo.isSavedStream(widget.news.id),
      builder: (context, snapshot) {
        final isSaved = snapshot.data ?? false;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.blue,
            title: const Text(
              'KampusNews',
              style: TextStyle(color: Colors.white),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon: Icon(
                  isSaved
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  color: Colors.white,
                ),
                onPressed: () => _toggleBookmark(isSaved),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  widget.news.imageUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return Container(
                      height: 220,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image, size: 48),
                    );
                  },
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.news.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Text(
                            widget.news.source,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '•',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.news.publishedAt
                                .toDate()
                                .toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Text(
                        widget.news.content,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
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
    );
  }
}
