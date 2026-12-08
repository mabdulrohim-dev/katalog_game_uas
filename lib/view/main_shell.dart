import 'package:flutter/material.dart';
import '../viewmodel/fetchgame.dart';
import '../viewmodel/notification_service.dart';
import 'favorit.dart';
import 'home.dart';
import 'info.dart';
import 'rilis.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    Home(),
    Rilis(),
    Favorit(),
    Info(),
  ];

  @override
  void initState() {
    super.initState();
    _checkNewGames();
  }

  Future<void> _checkNewGames() async {
    try {
      final games = await fetchGames();
      await NotificationService.checkNewGames(games);
    } catch (_) {
      // Gagal cek game baru tidak boleh mengganggu tampilan
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF171D25),
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Rilis'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorit'),
          BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'Info'),
        ],
      ),
    );
  }
}