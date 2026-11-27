import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pokemon_provider.dart';
import 'pokemon_detail_screen.dart';

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  // La liste de l'API contient déjà toutes les infos affichées dans le détail :
  // inutile de refaire une requête réseau à chaque survol.
  Map<String, dynamic>? hoveredPokemon;
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PokemonProvider>(context);
    final pokemonList = provider.searchPokemon(searchQuery);

    return Scaffold(
      backgroundColor: Colors.red[700],
      appBar: AppBar(
        title: Text("Pokédex", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red[900],
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Rechercher un Pokémon...",
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: provider.pokemonList.isEmpty
                      ? Center(child: CircularProgressIndicator())
                      : pokemonList.isEmpty
                      ? Center(child: Text("Aucun Pokémon trouvé", style: TextStyle(color: Colors.white)))
                      : ListView.builder(
                    itemCount: pokemonList.length,
                    itemBuilder: (context, index) {
                      final pokemon = pokemonList[index];

                      return MouseRegion(
                        onEnter: (_) {
                          setState(() {
                            hoveredPokemon = pokemon;
                          });
                        },
                        child: ListTile(
                          leading: Image.network(pokemon["sprites"]["regular"], width: 50),
                          title: Text(pokemon["name"]["fr"], style: TextStyle(color: Colors.grey[100])),
                          tileColor: hoveredPokemon == pokemon ? Colors.red[300] : Colors.transparent,
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: hoveredPokemon == null
                      ? Center(
                    child: Text(
                      "Survolez un Pokémon pour voir ses détails",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  )
                      : Container(
                    color: Colors.grey[100],
                    child: PokemonDetailScreen(pokemon: hoveredPokemon!),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
