import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../repository/reading_history_repository.dart';
import '../../news/model/news.dart';
import '../../news/view/news_detail_view.dart';

class ReadingHistoryView extends StatelessWidget {
  const ReadingHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final historyRepo = ReadingHistoryRepository();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Hapus Semua Riwayat'),
                  content: const Text(
                    'Yakin ingin menghapus seluruh riwayat baca?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, true),
                      child: const Text(
                        'Hapus',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await historyRepo.deleteAllHistory();
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: historyRepo.getHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada riwayat baca',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final items = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data = items[index].data();
              final newsId = data['newsId'];

              final dynamic readAtRaw = data['readAt'];
              final Timestamp publishedAt = readAtRaw
                      is Timestamp
                  ? readAtRaw
                  : Timestamp.fromDate(
                      DateTime.parse(readAtRaw),
                    );

              final news = News(
                id: data['newsId'],
                title: data['title'],
                category: data['category'],
                imageUrl: data['thumbnail'] ?? '',
                content: data['content'] ?? '',
                source: 'Riwayat Baca',
                publishedAt: publishedAt,
              );

              return Dismissible(
                key: ValueKey(newsId),
                direction:
                    DismissDirection.endToStart,
                background: Container(
                  padding:
                      const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                onDismissed: (_) async {
                  await historyRepo.deleteHistory(
                    newsId,
                  );
                },
                child: InkWell(
                  borderRadius:
                      BorderRadius.circular(12),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NewsDetailView(
                          news: news,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset:
                              const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(8),
                          child: news.imageUrl
                                  .isNotEmpty
                              ? Image.network(
                                  news.imageUrl,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, _, _) =>
                                          const Icon(
                                    Icons.article,
                                    size: 32,
                                  ),
                                )
                              : const Icon(
                                  Icons.article,
                                  size: 32,
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                news.title,
                                maxLines: 2,
                                overflow:
                                    TextOverflow
                                        .ellipsis,
                                style:
                                    const TextStyle(
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),
                              const SizedBox(
                                  height: 4),
                              Text(
                                news.category,
                                style:
                                    const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.grey,
                          ),
                          onPressed: () async {
                            await historyRepo
                                .deleteHistory(
                              newsId,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
