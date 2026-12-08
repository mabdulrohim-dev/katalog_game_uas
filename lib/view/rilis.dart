import 'package:flutter/material.dart';
import '../model/game.dart';
import '../viewmodel/fetchgame.dart';
import '../widgets/game_card.dart';

const List<String> _namaBulan = [
  'Semua', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

const List<String> _daftarPlatform = ['Semua', 'PC', 'Browser'];

class Rilis extends StatefulWidget {
  const Rilis({super.key});

  @override
  State<Rilis> createState() => _RilisState();
}

class _RilisState extends State<Rilis> {
  late Future<List<Game>> _future;
  int _bulanIndex = 0; // 0 = semua bulan
  String _platform = 'Semua';

  @override
  void initState() {
    super.initState();
    _future = fetchGames();
  }

  List<Game> _terapkanFilter(List<Game> games) {
    final hasil = games.where((g) {
      if (_bulanIndex != 0) {
        final tanggal = DateTime.tryParse(g.releaseDate);
        if (tanggal == null || tanggal.month != _bulanIndex) return false;
      }
      if (_platform != 'Semua' &&
          !g.platform.toLowerCase().contains(_platform.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    // Yang paling baru di atas
    hasil.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    return hasil;
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Colors.cyanAccent,
      backgroundColor: const Color(0xFF1B2838),
      side: BorderSide(color: Colors.cyanAccent.withValues(alpha: 0.3)),
      labelStyle: TextStyle(
        color: selected ? Colors.black : Colors.white,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rilis Game', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF171D25),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter bulan
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              itemCount: _namaBulan.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _chip(
                label: _namaBulan[i],
                selected: _bulanIndex == i,
                onTap: () => setState(() => _bulanIndex = i),
              ),
            ),
          ),

          // Filter platform
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              itemCount: _daftarPlatform.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _chip(
                label: _daftarPlatform[i],
                selected: _platform == _daftarPlatform[i],
                onTap: () => setState(() => _platform = _daftarPlatform[i]),
              ),
            ),
          ),

          // Daftar hasil
          Expanded(
            child: FutureBuilder<List<Game>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Gagal memuat data', style: TextStyle(color: Colors.grey)),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.cyanAccent),
                  );
                }

                final games = _terapkanFilter(snapshot.data!);
                if (games.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today, color: Colors.grey, size: 40),
                        SizedBox(height: 8),
                        Text(
                          'Tidak ada game rilis di periode ini',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return GameCard(
                      game: game,
                      onTap: () =>
                          Navigator.pushNamed(context, '/detail', arguments: game.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}