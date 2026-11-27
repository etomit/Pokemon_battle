import 'dart:convert';
import 'package:http/http.dart' as http;

/// Accès à l'API Tyradex (https://tyradex.vercel.app).
class PokemonService {
  static const String baseUrl = "https://tyradex.vercel.app/api/v1/pokemon";

  /// Récupère tous les Pokémon (avec leurs stats, types et résistances).
  static Future<List<Map<String, dynamic>>> fetchAllPokemon() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception("Échec de récupération des Pokémon (HTTP ${response.statusCode})");
    }
  }
}
