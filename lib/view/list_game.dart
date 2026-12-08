import 'package:flutter/material.dart';
import '../model/game.dart';
import '../viewmodel/fetchgame.dart';
import '../widgets/game_card.dart';

class ListGamePage extends StatefulWidget {
  const ListGamePage({super.key});

  @override
  State<ListGamePage> createState() => _ListGamePageState();
}

class _ListGamePageState extends State<ListGamePage> {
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
        title: const Text('Daftar Game', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF171D25),
        elevation: 0,
      ),
      body: FutureBuilder<List<Game>>(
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

          final games = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: games.length,
            itemBuilder: (context, index) {
              final game = games[index];
              return GameCard(
                game: game,
                onTap: () => Navigator.pushNamed(context, '/detail', arguments: game.id),
              );
            },
          );
        },
      ),
    );
  }
}