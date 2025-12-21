import 'package:flutter/material.dart';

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
            _buildHeadline(),
            const SizedBox(height: 16),
            _buildCategory(),
            const SizedBox(height: 16),
            _buildNewsList(),
          ],
        ),
      ),

    );
  }

  Widget _buildHeadline() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              'https://images.unsplash.com/photo-1523050854058-8df90110c9f1',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mahasiswa UGM Kembangkan E-Voting',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'E-Voting untuk Pemilu Raya',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text('Berita Kampus', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('Akademik', style: TextStyle(color: Colors.grey)),
          Text('Teknologi', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildNewsList() {
    final news = [
      {
        'title': 'UGM Gelar Wisuda Tahun 2024',
        'source': 'NewsEdu',
        'time': '5 jam lalu',
      },
      {
        'title': 'Video. Inovasi Robotika dalam Pembelajaran',
        'source': 'KompasU',
        'time': '5 hari lalu',
      },
      {
        'title': 'UI Buka Program Beasiswa 2024',
        'source': 'KampusNews',
        'time': '1 hari lalu',
      },
    ];

    return ListView.builder(
      itemCount: news.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final item = news[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Card(
            child: ListTile(
              leading: Container(
                width: 60,
                height: 60,
                color: Colors.grey.shade300,
                child: const Icon(Icons.image),
              ),
              title: Text(
                item['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Sumber. ${item['source']} • ${item['time']}',
              ),
              onTap: () {},
            ),
          ),
        );
      },
    );
  }
}
