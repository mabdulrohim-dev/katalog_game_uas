import 'package:flutter/material.dart';
import '../model/game.dart';
import '../viewmodel/fetchgame.dart';
import '../widgets/game_card.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List<Game>> _future;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _future = fetchGames();
  }

  String _mapCategoryToGenre(String label) {
    switch (label) {
      case 'Menembak':
        return 'Shooter';
      case 'Balap':
        return 'Racing';
      case 'Strategi':
        return 'Strategy';
      case 'Sport':
        return 'Sports';
      default:
        return '';
    }
  }

  List<Game> _filterGames(List<Game> games) {
    final query = _searchQuery.toLowerCase();
    return games.where((game) {
      final matchesSearch = game.title.toLowerCase().contains(query) ||
          game.genre.toLowerCase().contains(query);

      bool matchesCategory = true;
      if (_selectedCategory != 'All') {
        final target = _mapCategoryToGenre(_selectedCategory).toLowerCase();
        matchesCategory = game.genre.toLowerCase().contains(target);
      }
      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<Game> _newest(List<Game> games) {
    final sorted = List<Game>.from(games);
    sorted.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    return sorted;
  }

  Widget _buildCategoryItem(IconData icon, String label) {
    final isSelected = _selectedCategory == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = isSelected ? 'All' : label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 75,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.cyanAccent.withValues(alpha: 0.2)
              : const Color(0xFF1B2838),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Colors.cyanAccent
                : Colors.cyanAccent.withValues(alpha: 0.3),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Colors.cyanAccent
                  : Colors.cyanAccent.withValues(alpha: 0.7),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.cyanAccent : Colors.white,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + pencarian
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF171D25),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat Datang',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Info game apa yang kamu butuhkan?',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.grid_view_rounded, color: Colors.cyanAccent),
                          onPressed: () => Navigator.pushNamed(context, '/list'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E141D),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: TextField(
                        style: const TextStyle(color: Colors.white),
                        onChanged: (value) => setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Masukkan judul game...',
                          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                          prefixIcon: const Icon(Icons.search, color: Colors.cyanAccent),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                                  onPressed: () => setState(() => _searchQuery = ''),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Kategori
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCategoryItem(Icons.my_location, 'Menembak'),
                  _buildCategoryItem(Icons.directions_car, 'Balap'),
                  _buildCategoryItem(Icons.extension, 'Strategi'),
                  _buildCategoryItem(Icons.sports_basketball, 'Sport'),
                ],
              ),
              const SizedBox(height: 20),

              // Game Populer
              const Text(
                'Game Populer',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<Game>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const SizedBox(
                      height: 150,
                      child: Center(
                        child: Text('Gagal memuat data', style: TextStyle(color: Colors.grey)),
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const SizedBox(
                      height: 150,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.cyanAccent),
                      ),
                    );
                  }

                  final filtered = _filterGames(snapshot.data!).take(10).toList();
                  if (filtered.isEmpty) {
                    return Container(
                      height: 100,
                      alignment: Alignment.center,
                      child: const Text('Game tidak ditemukan', style: TextStyle(color: Colors.grey)),
                    );
                  }

                  return SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final game = filtered[index];
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/detail', arguments: game.id),
                          child: Container(
                            width: 170,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B2838),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.2)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius:
                                      const BorderRadius.vertical(top: Radius.circular(12)),
                                  child: Image.network(
                                    game.thumbnail,
                                    height: 90,
                                    width: 170,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      height: 90,
                                      color: Colors.grey.shade900,
                                      child: const Icon(Icons.gamepad, color: Colors.cyanAccent),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        game.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        game.genre,
                                        style: const TextStyle(color: Colors.cyanAccent, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Game Terbaru
              const Text(
                'Game Terbaru',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<Game>>(
                future: _future,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();

                  final latest = _newest(_filterGames(snapshot.data!)).take(10).toList();
                  if (latest.isEmpty) return const SizedBox();

                  return Column(
                    children: latest
                        .map((game) => GameCard(
                              game: game,
                              onTap: () =>
                                  Navigator.pushNamed(context, '/detail', arguments: game.id),
                            ))
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}