import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final LocalStorageService _storageService = LocalStorageService();
  int _favoriteCount = 0;
  int _historyCount = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final favs = await _storageService.getFavorites();
    final hist = await _storageService.getSearchHistory();
    if (mounted) {
      setState(() {
        _favoriteCount = favs.length;
        _historyCount = hist.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tentang & Penyimpanan',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DapurKita v1.0',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Aplikasi katalog resep masakan Nusantara dengan integrasi Public REST API Wikipedia Indonesia serta fitur bookmark favorit, riwayat pencarian, dan catatan masak pribadi yang tersimpan di perangkat.',
                    style: TextStyle(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statistik Local Storage',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Resep Favorit Tersimpan'),
                      Text(
                        '$_favoriteCount resep',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Riwayat Pencarian'),
                      Text(
                        '$_historyCount kata kunci',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await _storageService.clearSearchHistory();
              await _loadStats();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Riwayat pencarian berhasil dihapus.')),
              );
            },
            icon: const Icon(Icons.history_toggle_off),
            label: const Text('Hapus Riwayat Pencarian'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
            onPressed: () async {
              await _storageService.clearAllData();
              await _loadStats();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Semua data lokal berhasil direset.')),
              );
            },
            icon: const Icon(Icons.delete_forever),
            label: const Text('Reset Semua Data Lokal'),
          ),
        ],
      ),
    );
  }
}
