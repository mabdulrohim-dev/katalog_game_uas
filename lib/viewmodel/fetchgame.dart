import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../model/game.dart';

const _baseUrl = 'https://www.freetogame.com/api';

Future<List<Game>> fetchGames() async {
  try {
    final response = await http
        .get(Uri.parse('$_baseUrl/games'))
        .timeout(const Duration(seconds: 6));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => Game.fromJson(item)).toList();
    }
  } catch (_) {
    // Jika offline atau timeout, lanjut ke data lokal
  }
  return _loadLocalGames();
}

Future<List<Game>> _loadLocalGames() async {
  final localData = await rootBundle.loadString('assets/data/games.json');
  final List<dynamic> data = json.decode(localData);
  return data.map((item) => Game.fromJson(item)).toList();
}

Future<Map<String, dynamic>> fetchDataFromAPI(int idGame) async {
  try {
    final response = await http
        .get(Uri.parse('$_baseUrl/game?id=$idGame'))
        .timeout(const Duration(seconds: 6));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is Map<String, dynamic>) return data;
    }
  } catch (_) {
    // Jika offline atau timeout, lanjut ke data lokal
  }

  final localData = await rootBundle.loadString('assets/data/games.json');
  final List<dynamic> data = json.decode(localData);
  final matches = data.where((item) => item['id'] == idGame);

  if (matches.isEmpty) {
    throw Exception('Game dengan ID $idGame tidak ditemukan');
  }
  return Map<String, dynamic>.from(matches.first);
}