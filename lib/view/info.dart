import 'package:flutter/material.dart';
import '../viewmodel/favorite_service.dart';
import '../viewmodel/notification_service.dart';

class Info extends StatefulWidget {
  const Info({super.key});

  @override
  State<Info> createState() => _InfoState();
}

class _InfoState extends State<Info> {
  bool _notifOn = true;

  @override
  void initState() {
    super.initState();
    _loadNotif();
  }

  Future<void> _loadNotif() async {
    final value = await NotificationService.isEnabled();
    if (mounted) setState(() => _notifOn = value);
  }

  Future<void> _konfirmasiHapus() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B2838),
        title: const Text('Hapus semua favorit?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Tindakan ini tidak bisa dibatalkan.',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (ok == true) {
      await FavoriteService.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua favorit dihapus')),
        );
      }
    }
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2838),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.2)),
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.cyanAccent,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Info', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF171D25),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Logo dan versi
          _card(
            child: Column(
              children: [
                const Icon(Icons.sports_esports, color: Colors.cyanAccent, size: 56),
                const SizedBox(height: 8),
                const Text(
                  'Katalog Game',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Versi 1.0.0',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
              ],
            ),
          ),

          _card(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentang Aplikasi',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Katalog Game membantu kamu menjelajahi game gratis, melihat '
                  'game yang baru rilis, menyimpan favorit, dan mendapat notifikasi '
                  'saat ada game baru.',
                  style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 13),
                ),
              ],
            ),
          ),

          _card(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sumber Data',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'FreeToGame API (freetogame.com). Jika koneksi tidak tersedia, '
                  'aplikasi memakai data lokal.',
                  style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 13),
                ),
              ],
            ),
          ),

          _card(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengembang',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Nama: [Muhammad Abdul Rochim]',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  'NIM: [240605110179]',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          // Pengaturan
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1B2838),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  activeThumbColor: Colors.cyanAccent,
                  secondary: const Icon(Icons.notifications_active, color: Colors.cyanAccent),
                  title: const Text('Notifikasi game baru',
                      style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Beri tahu saat ada game baru',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                  value: _notifOn,
                  onChanged: (v) async {
                    setState(() => _notifOn = v);
                    await NotificationService.setEnabled(v);
                  },
                ),
                const Divider(height: 1, color: Colors.white10),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  title: const Text('Bersihkan favorit',
                      style: TextStyle(color: Colors.white)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: _konfirmasiHapus,
                ),
                const Divider(height: 1, color: Colors.white10),
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.cyanAccent),
                  title: const Text('Tentang', style: TextStyle(color: Colors.white)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Katalog Game',
                    applicationVersion: '1.0.0',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Dibuat untuk UAS Mobile Programming',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}