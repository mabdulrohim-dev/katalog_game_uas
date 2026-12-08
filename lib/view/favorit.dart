import 'package:flutter/material.dart';
import '../model/game.dart';
import '../viewmodel/favorite_service.dart';
import '../viewmodel/fetchgame.dart';
import '../widgets/game_card.dart';

class Favorit extends StatefulWidget {
  const Favorit({super.key});

  @override
  State<Favorit> createState() => _FavoritState();
}

class _FavoritState extends State<Favorit> {
  late Future<List<Game>> _future;

  @override
  void initState() {
    super.initState();
    _future = fetchGames();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF171D25),
        elevation: 0,
      ),
      body: ValueListenableBuilder<Set<int>>(
        valueListenable: FavoriteService.favorites,
        builder: (context, favIds, _) {
          return FutureBuilder<List<Game>>(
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

              final favGames =
                  snapshot.data!.where((g) => favIds.contains(g.id)).toList();

              if (favGames.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.favorite_border, color: Colors.cyanAccent, size: 72),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada game favorit',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00D2FF),
                        ),
                        onPressed: () => Navigator.pushNamed(context, '/list'),
                        child: const Text(
                          'Jelajahi game',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${favGames.length} game tersimpan',
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: favGames.length,
                      itemBuilder: (context, index) {
                        final game = favGames[index];
                        return GameCard(
                          game: game,
                          onTap: () =>
                              Navigator.pushNamed(context, '/detail', arguments: game.id),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}