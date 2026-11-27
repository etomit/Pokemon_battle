import 'package:flutter/material.dart';

class PokemonDetailScreen extends StatelessWidget {
  final Map<String, dynamic> pokemon;

  const PokemonDetailScreen({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    final stats = pokemon["stats"];

    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Image.network(pokemon["sprites"]["regular"], width: 150),
          Text(
            pokemon["name"]["fr"],
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          SizedBox(height: 10),
          pokemon["types"].isEmpty
              ? Container()
              : Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              children: pokemon["types"].map<Widget>((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Image.network(
                    type["image"],
                    width: 30,
                    height: 30,
                  ),
                );
              }).toList(),
            ),
          ),

          SizedBox(height: 10),
          Text("PV: ${stats["hp"]}", style: TextStyle(fontSize: 18, color: Colors.green[800])),
          Text("Attaque: ${stats["atk"]}", style: TextStyle(fontSize: 18, color: Colors.red[700])),
          Text("Attaque spé: ${stats["spe_atk"]}", style: TextStyle(fontSize: 18, color: Colors.red[900])),
          Text("Défense: ${stats["def"]}", style: TextStyle(fontSize: 18, color: Colors.blue[500])),
          Text("Défense spé: ${stats["spe_def"]}", style: TextStyle(fontSize: 18, color: Colors.blue[800])),
          Text("Vitesse: ${stats["vit"]}", style: TextStyle(fontSize: 18, color: Colors.grey[900])),
        ],
      ),
    );
  }
}
