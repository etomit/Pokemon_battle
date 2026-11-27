import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_providers.dart';
import '../providers/pokemon_provider.dart';

class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  late final List<Map<String, dynamic>> playerTeam;
  late final List<Map<String, dynamic>> enemyTeam;
  int currentPlayerIndex = 0;
  int currentEnemyIndex = 0;
  bool battleOver = false;
  String battleLog = "Le combat commence !";
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<PokemonProvider>(context, listen: false);
    // Copie de chaque Pokémon avec des PV de combat (stats de base x2)
    playerTeam = provider.userTeam.map((p) => {...p, 'hp': _maxHp(p)}).toList();
    enemyTeam = provider.randomTeam.map((p) => {...p, 'hp': _maxHp(p)}).toList();

    if (!_teamsReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showErrorDialog();
      });
    }
  }

  bool get _teamsReady => playerTeam.isNotEmpty && enemyTeam.isNotEmpty;

  static int _maxHp(Map<String, dynamic> pokemon) => pokemon['stats']['hp'] * 2;

  static String _name(Map<String, dynamic> pokemon) => pokemon['name']['fr'];

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Erreur"),
        content: Text("Votre équipe ou l'équipe ennemie est incomplète. Veuillez retourner à l'accueil pour corriger cela."),
        actions: [
          TextButton(
            onPressed: () => Navigator.popUntil(context, ModalRoute.withName('/')), // Retour à l'accueil
            child: Text("Retour à l'accueil"),
          ),
        ],
      ),
    );
  }

  /// Retire [amount] PV à [pokemon], sans descendre sous 0 ni dépasser le max.
  void _applyDamage(Map<String, dynamic> pokemon, int amount) {
    pokemon['hp'] = (pokemon['hp'] - amount).clamp(0, _maxHp(pokemon));
  }

  /// Applique une attaque et renvoie le message correspondant.
  /// Des dégâts <= 0 signifient que l'attaque est ratée et blesse l'attaquant.
  String _attack(Map<String, dynamic> attacker, Map<String, dynamic> defender, int damage, {bool riposte = false}) {
    if (damage <= 0) {
      _applyDamage(attacker, -damage);
      return "${_name(attacker)} rate son attaque et se blesse légèrement !";
    }
    _applyDamage(defender, damage);
    return riposte
        ? "${_name(attacker)} riposte et inflige $damage dégâts à ${_name(defender)} !"
        : "${_name(attacker)} attaque ${_name(defender)} et inflige $damage dégâts !";
  }

  /// Gère le K.O. du Pokémon actif d'un camp : envoie le suivant ou termine
  /// le combat. Renvoie `true` si le combat est terminé.
  bool _handleKo({required bool playerSide}) {
    final team = playerSide ? playerTeam : enemyTeam;
    final index = playerSide ? currentPlayerIndex : currentEnemyIndex;
    final pokemon = team[index];
    if (pokemon['hp'] > 0) return false;

    battleLog += " ${_name(pokemon)} est K.O !";
    if (index < team.length - 1) {
      if (playerSide) {
        currentPlayerIndex++;
      } else {
        currentEnemyIndex++;
      }
      battleLog += " ${_name(team[index + 1])} entre en combat !";
      return false;
    }

    battleLog = playerSide
        ? "Défaite... Tous vos Pokémon sont K.O !"
        : "Victoire ! Tous les Pokémon adverses sont K.O !";
    _endBattle(playerSide ? "Défaite" : "Victoire");
    return true;
  }

  void nextTurn() {
    if (battleOver || !_teamsReady) return;

    setState(() {
      final player = playerTeam[currentPlayerIndex];
      final enemy = enemyTeam[currentEnemyIndex];
      final playerDamage = calculateDamage(player, enemy);
      final enemyDamage = calculateDamage(enemy, player);

      // Si les deux attaques font exactement 0 dégâts, ils se blessent tous les deux
      if (playerDamage == 0 && enemyDamage == 0) {
        battleLog = "${_name(player)} et ${_name(enemy)} se ratent tous les deux et prennent 10 dégâts chacun !";
        _applyDamage(player, 10);
        _applyDamage(enemy, 10);
        if (!_handleKo(playerSide: true)) _handleKo(playerSide: false);
        return;
      }

      battleLog = _attack(player, enemy, playerDamage);
      // Un Pokémon K.O. ne riposte pas (et on n'attaque pas un Pokémon K.O.)
      if (enemy['hp'] > 0 && player['hp'] > 0) {
        battleLog += "\n${_attack(enemy, player, enemyDamage, riposte: true)}";
      }
      if (!_handleKo(playerSide: false)) _handleKo(playerSide: true);
    });
  }

  int calculateDamage(Map<String, dynamic> attacker, Map<String, dynamic> defender) {
    double baseDamage = attacker['stats']['atk'].toDouble();
    double multiplier = 1.0;

    for (var type in attacker['types']) {
      for (var resistance in defender['resistances']) {
        if (type['name'] == resistance['name']) {
          multiplier *= resistance['multiplier'];
        }
      }
    }

    double damageModifier = 0.35 + random.nextDouble() * 0.85;
    int calculatedDamage = (baseDamage * multiplier * damageModifier).round();

    bool isCritical = random.nextDouble() < 0.1;
    if (isCritical) {
      calculatedDamage = (calculatedDamage * 1.5).round();
    }

    if (damageModifier > 1.0 && random.nextDouble() < 0.3) {
      return - (calculatedDamage ~/ 10);
    }

    return calculatedDamage;
  }

  Widget buildHealthBar(Map<String, dynamic> pokemon) {
    final maxHp = _maxHp(pokemon);
    final ratio = pokemon['hp'] / maxHp;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: ratio, end: ratio),
      duration: Duration(seconds: 1),
      builder: (context, value, child) {
        Color barColor;
        if (value > 0.6) {
          barColor = Colors.green;
        } else if (value > 0.3) {
          barColor = Colors.yellow;
        } else {
          barColor = Colors.red;
        }

        return Column(
          children: [
            SizedBox(
              width: 150.0,
              child: LinearProgressIndicator(
                value: value,
                color: barColor,
                backgroundColor: Colors.grey,
                minHeight: 10,
              ),
            ),
            Text("${(value * maxHp).round()} PV", style: TextStyle(color: Colors.white)),
          ],
        );
      },
    );
  }

  void _endBattle(String result) {
    battleOver = true;
    final username = Provider.of<AuthProvider>(context, listen: false).username;
    if (username != null) {
      Provider.of<PokemonProvider>(context, listen: false).saveBattleHistory(username, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[800],
      appBar: AppBar(title: Text("Combat Pokémon",style: TextStyle(color: Colors.white),),
          iconTheme: IconThemeData(color: Colors.white),
          backgroundColor: Colors.grey[900]),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!battleOver && _teamsReady) ...[
              buildHealthBar(enemyTeam[currentEnemyIndex]),
              Image.network(enemyTeam[currentEnemyIndex]['sprites']['regular'], width: 150.0),
              SizedBox(height: 20),
              buildHealthBar(playerTeam[currentPlayerIndex]),
              Image.network(playerTeam[currentPlayerIndex]['sprites']['regular'], width: 150.0),
            ],
            SizedBox(height: 30),
            SizedBox(
              height: 60,
              child : Text(battleLog, textAlign: TextAlign.center, style: TextStyle(color: Colors.white),),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: battleOver ? () => Navigator.pop(context) : nextTurn,
              child: Text(battleOver ? "Retour au menu" : "Suivant", style: TextStyle(fontSize: 24,color: Colors.grey[900])),
            ),
          ],
        ),
      ),
    );
  }
}