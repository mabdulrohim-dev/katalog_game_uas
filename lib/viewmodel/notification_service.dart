import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/game.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _seenKey = 'seen_game_ids';
  static const _enabledKey = 'notif_enabled';

  static Future<void> init() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true;
  }

  static Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
  }

  /// Membandingkan daftar game sekarang dengan game yang pernah dilihat.
  /// Jika ada yang baru, tampilkan notifikasi.
  static Future<void> checkNewGames(List<Game> games) async {
    final prefs = await SharedPreferences.getInstance();
    final currentIds = games.map((g) => g.id.toString()).toSet();
    final seen = (prefs.getStringList(_seenKey) ?? []).toSet();

    // Pertama kali dibuka: simpan saja, jangan notifikasi untuk semua game
    if (seen.isEmpty) {
      await prefs.setStringList(_seenKey, currentIds.toList());
      return;
    }

    final newGames =
        games.where((g) => !seen.contains(g.id.toString())).toList();

    await prefs.setStringList(_seenKey, {...seen, ...currentIds}.toList());

    if (newGames.isEmpty) return;
    if (!await isEnabled()) return;

    final first = newGames.first;
    final body = newGames.length == 1
        ? '${first.title} (${first.genre}) baru ditambahkan'
        : '${first.title} dan ${newGames.length - 1} game lainnya baru ditambahkan';

    await _plugin.show(
      0,
      'Game baru tersedia',
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'new_games',
          'Game Baru',
          channelDescription: 'Notifikasi saat ada game baru',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}