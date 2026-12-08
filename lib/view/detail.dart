import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import '../model/detailgame.dart';
import '../viewmodel/favorite_service.dart';
import '../viewmodel/fetchgame.dart';

class Detail extends StatefulWidget {
  final int gameTerpilih;

  const Detail({super.key, required this.gameTerpilih});

  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  late Future<DetailGame> _future;

  @override
  void initState() {
    super.initState();
    _future = fetchDataFromAPI(widget.gameTerpilih).then(DetailGame.fromJson);
  }

  Row _infoRow(String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
        const Expanded(
          flex: 1,
          child: Text(':', style: TextStyle(color: Colors.white70)),
        ),
        Expanded(
          flex: 8,
          child: Text(value, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _sectionBox({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2838),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<DetailGame>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Gagal memuat detail game.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            );
          }

          final game = snapshot.data!;
          final req = game.minimumSystemRequirements;

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header gambar dengan tombol kembali dan favorit
                  Stack(
                    children: [
                      Image.network(
                        game.thumbnail,
                        fit: BoxFit.cover,
                        height: 220,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                          height: 220,
                          color: Colors.grey.shade900,
                          child: const Icon(Icons.gamepad, color: Colors.cyanAccent, size: 48),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: _circleIcon(Icons.arrow_back_ios_outlined),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: ValueListenableBuilder<Set<int>>(
                          valueListenable: FavoriteService.favorites,
                          builder: (context, favs, _) {
                            final isFav = favs.contains(game.id);
                            return GestureDetector(
                              onTap: () => FavoriteService.toggle(game.id),
                              child: _circleIcon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.redAccent : Colors.cyanAccent,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),

                        _sectionBox(
                          title: 'Informasi Game',
                          children: [
                            _infoRow('Genre', game.genre),
                            const SizedBox(height: 4),
                            _infoRow('Platform', game.platform),
                            const SizedBox(height: 4),
                            _infoRow('Developer', game.developer),
                            const SizedBox(height: 4),
                            _infoRow('Publisher', game.publisher),
                            const SizedBox(height: 4),
                            _infoRow('Rilis', game.releaseDate),
                          ],
                        ),
                        const SizedBox(height: 14),

                        _sectionBox(
                          title: 'Minimum System Requirements',
                          children: [
                            _infoRow('OS', req.os),
                            const SizedBox(height: 4),
                            _infoRow('Processor', req.processor),
                            const SizedBox(height: 4),
                            _infoRow('Memory', req.memory),
                            const SizedBox(height: 4),
                            _infoRow('Graphics', req.graphics),
                            const SizedBox(height: 4),
                            _infoRow('Storage', req.storage),
                          ],
                        ),
                        const SizedBox(height: 14),

                        if (game.screenshots.isNotEmpty) ...[
                          SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: game.screenshots.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.cyanAccent.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: Image.network(
                                      game.screenshots[index].image,
                                      width: 200,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 200,
                                        color: Colors.grey.shade900,
                                        child: const Icon(Icons.broken_image,
                                            color: Colors.grey),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        const Text(
                          'Deskripsi',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ReadMoreText(
                          game.description,
                          trimLines: 3,
                          colorClickableText: Colors.cyanAccent,
                          trimMode: TrimMode.Line,
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            height: 1.5,
                            fontSize: 13,
                          ),
                          trimCollapsedText: 'selengkapnya',
                          trimExpandedText: 'tutup',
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
  }

  Widget _circleIcon(IconData icon, {Color color = Colors.cyanAccent}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}