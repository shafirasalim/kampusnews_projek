import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../news/model/news.dart';
import '../../news/view/news_detail_view.dart';
import '../../saved/repository/saved_news_repository.dart';
import '../../auth/view/login_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          'KampusNews',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeadline(context),
            const SizedBox(height: 16),
            _buildCategory(),
            const SizedBox(height: 16),
            _buildNewsList(context),
          ],
        ),
      ),
    );
  }

  // =========================
  // HEADLINE
  // =========================
  Widget _buildHeadline(BuildContext context) {
    final headlineNews = News(
      id: 'headline-1',
      title: 'Mahasiswa UGM Kembangkan E-Voting',
      category: 'Kampus',
      imageUrl:
          'https://images.unsplash.com/photo-1523050854058-8df90110c9f1',
      content: 'Mahasiswa UGM mengembangkan sistem E-Voting.',
      source: 'Kompas',
      publishedAt: Timestamp.now(),
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NewsDetailView(news: headlineNews),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            headlineNews.imageUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // =========================
  // CATEGORY
  // =========================
  Widget _buildCategory() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Berita Kampus',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('Akademik', style: TextStyle(color: Colors.grey)),
          Text('Teknologi', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  // =========================
  // NEWS LIST + BOOKMARK
  // =========================
  Widget _buildNewsList(BuildContext context) {
    final savedRepo = SavedNewsRepository();
    final user = FirebaseAuth.instance.currentUser;

    final List<News> newsList = [
      News(
        id: '1',
        title: 'UGM Gelar Wisuda Tahun 2024',
        category: 'Kampus',
        imageUrl:
            'https://images.unsplash.com/photo-1523050854058-8df90110c9f1',
        content: 'UGM menggelar wisuda tahun 2024.',
        source: 'NewsEdu',
        publishedAt: Timestamp.now(),
      ),
      News(
        id: '2',
        title: 'Inovasi Robotika dalam Pembelajaran',
        category: 'Teknologi',
        imageUrl:
            'https://images.unsplash.com/photo-1581092334651-ddf26d9b9f37',
        content: 'Robotika mulai diterapkan di dunia pendidikan.',
        source: 'KompasU',
        publishedAt: Timestamp.now(),
      ),
    ];

    return ListView.builder(
      itemCount: newsList.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final news = newsList[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                news.imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.image),
              ),
            ),
            title: Text(
              news.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${news.source} • ${news.category}'),

            trailing: StreamBuilder<bool>(
              stream: user == null
                  ? Stream<bool>.value(false)
                  : savedRepo.isSavedStream(news.id),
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
                    if (user == null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LoginView(),
                        ),
                      );
                      return;
                    }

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
    );
  }
}
