import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/news.dart';
import 'news_detail_view.dart';
import '../../saved/repository/saved_news_repository.dart';

class NewsListView extends StatelessWidget {
  const NewsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final savedRepo = SavedNewsRepository();

    final List<News> newsList = [
      News(
        id: '1',
        title: 'Kegiatan Kampus Hari Ini',
        category: 'Kampus',
        imageUrl:
            'https://via.placeholder.com/300x200.png?text=KampusNews',
        content: 'Isi berita kampus hari ini...',
        source: 'KampusNews',
        publishedAt: Timestamp.now(),
      ),
      News(
        id: '2',
        title: 'Pengumuman Akademik',
        category: 'Akademik',
        imageUrl:
            'https://via.placeholder.com/300x200.png?text=Akademik',
        content: 'Isi pengumuman akademik...',
        source: 'Akademik Center',
        publishedAt: Timestamp.now(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Berita Kampus'),
      ),
      body: ListView.builder(
        itemCount: newsList.length,
        itemBuilder: (context, index) {
          final news = newsList[index];

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  news.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.article),
                ),
              ),

              title: Text(
                news.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              subtitle: Text('${news.source} • ${news.category}'),

              trailing: StreamBuilder<bool>(
                stream: savedRepo.isSavedStream(news.id),
                builder: (context, snapshot) {
                  final isSaved = snapshot.data ?? false;

                  return IconButton(
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: isSaved ? Colors.blue : Colors.grey,
                    ),
                    onPressed: () async {
                      if (isSaved) {
                        await savedRepo.removeNews(news.id);
                      } else {
                        await savedRepo.saveNews(
                          newsId: news.id,
                          title: news.title,
                          category: news.category,
                          thumbnail: news.imageUrl,
                          content: news.content,
                        );
                      }
                    },
                  );
                },
              ),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NewsDetailView(news: news),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
