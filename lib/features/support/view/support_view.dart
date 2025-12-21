import 'package:flutter/material.dart';

class SupportView extends StatelessWidget {
  const SupportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bantuan & Dukungan'),
        backgroundColor: Colors.blue,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Tentang Aplikasi'),
          _aboutCard(),

          const SizedBox(height: 16),

          _sectionTitle('Pusat Bantuan'),
          _faqCard(),

          const SizedBox(height: 16),

          _sectionTitle('Hubungi Kami'),
          _contactCard(),
        ],
      ),
    );
  }

  // =====================
  // TENTANG APLIKASI
  // =====================
  Widget _aboutCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'KampusNews',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'KampusNews adalah aplikasi berita kampus yang menyediakan '
            'informasi terkini seputar akademik, kegiatan mahasiswa, '
            'dan pengumuman resmi kampus.',
            style: TextStyle(fontSize: 13),
          ),
          SizedBox(height: 8),
          Text(
            'Versi Aplikasi: 1.0.0',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // =====================
  // PUSAT BANTUAN
  // =====================
  Widget _faqCard() {
    return _card(
      child: Column(
        children: const [
          _faqItem(
            question: 'Bagaimana cara mendaftar akun?',
            answer:
                'Klik menu Daftar di halaman profil, lalu isi data yang diminta.',
          ),
          _divider(),
          _faqItem(
            question: 'Saya lupa password, apa yang harus dilakukan?',
            answer:
                'Gunakan fitur Lupa Password di halaman login untuk reset password melalui email.',
          ),
          _divider(),
          _faqItem(
            question: 'Bagaimana cara mengubah profil?',
            answer:
                'Masuk ke halaman Profil, lalu pilih menu Edit Profil.',
          ),
          _divider(),
          _faqItem(
            question: 'Kenapa foto profil tidak muncul?',
            answer:
                'Pastikan koneksi internet aktif dan foto berhasil diunggah.',
          ),
        ],
      ),
    );
  }

  // =====================
  // HUBUNGI KAMI
  // =====================
  Widget _contactCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _contactRow(
            icon: Icons.email,
            label: 'Email',
            value: 'support@kampusnews.app',
          ),
          SizedBox(height: 8),
          _contactRow(
            icon: Icons.phone,
            label: 'WhatsApp',
            value: '+62 812-3456-7890',
          ),
          SizedBox(height: 8),
          _contactRow(
            icon: Icons.access_time,
            label: 'Jam Layanan',
            value: 'Senin – Jumat, 08.00 – 16.00',
          ),
        ],
      ),
    );
  }

  // =====================
  // COMPONENTS
  // =====================
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.15),
            blurRadius: 6,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _faqItem extends StatelessWidget {
  final String question;
  final String answer;

  const _faqItem({
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          answer,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

class _contactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _contactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.blue),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _divider extends StatelessWidget {
  const _divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1),
    );
  }
}
