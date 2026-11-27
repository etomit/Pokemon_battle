import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../services/database_helper.dart';
import '../services/pokemon_service.dart';

class PokemonProvider with ChangeNotifier {
  List<Map<String, dynamic>> _pokemonList = [];
  final List<Map<String, dynamic>> _randomTeam = [];
  final List<Map<String, dynamic>> _userTeam = [];
  final Random _random = Random();

  List<Map<String, dynamic>> get pokemonList => _pokemonList;
  List<Map<String, dynamic>> get randomTeam => _randomTeam;
  List<Map<String, dynamic>> get userTeam => _userTeam;

  // Récupère la liste des Pokémon. L'entrée n°0 de l'API (MissingNo.) est
  // écartée une fois pour toutes ici.
  Future<void> fetchPokemonList() async {
    try {
      final data = await PokemonService.fetchAllPokemon();
      _pokemonList = data.where((pokemon) => pokemon["pokedex_id"] != 0).toList();
      notifyListeners();
    } catch (error) {
      debugPrint("Erreur lors de la récupération de la liste des Pokémon: $error");
    }
  }

  /// Pokémon dont le nom français contient [query] (insensible à la casse).
  List<Map<String, dynamic>> searchPokemon(String query) {
    if (query.isEmpty) return _pokemonList;
    final lowerQuery = query.toLowerCase();
    return _pokemonList
        .where((pokemon) => (pokemon["name"]["fr"] as String).toLowerCase().contains(lowerQuery))
        .toList();
  }

  // Générer une équipe aléatoire de 6 Pokémon distincts
  void generateRandomTeam() {
    if (_pokemonList.length < 6) return; // Liste pas encore chargée
    _randomTeam.clear();
    while (_randomTeam.length < 6) {
      final randomPokemon = _pokemonList[_random.nextInt(_pokemonList.length)];
      if (!_randomTeam.contains(randomPokemon)) {
        _randomTeam.add(randomPokemon);
      }
    }
    notifyListeners();
  }

  void addPokemonToUserTeam(Map<String, dynamic> pokemon) {
    if (_userTeam.length < 6 && !_userTeam.contains(pokemon)) {
      _userTeam.add(pokemon);
      notifyListeners();
    }
  }

  void removePokemonFromUserTeam(Map<String, dynamic> pokemon) {
    _userTeam.remove(pokemon);
    notifyListeners();
  }

  void clearUserTeam() {
    _userTeam.clear();
    notifyListeners();
  }

  Future<void> saveBattleHistory(String username, String result) {
    return DatabaseHelper.instance.insertBattle(
      username,
      result,
      jsonEncode(_userTeam),
      jsonEncode(_randomTeam),
    );
  }
}
