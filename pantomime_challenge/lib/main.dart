import 'dart:math';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:share_plus/share_plus.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'splash_screen.dart';
import 'dart:async';

void main() {
  runApp(const PantomimeApp());
}

class PantomimeApp extends StatelessWidget {
  const PantomimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) => MaterialApp(
        title: 'Pantomime Challenge',
      theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF181A20),
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.tealAccent, brightness: Brightness.dark),
          useMaterial3: true,
          fontFamily: GoogleFonts.poppins().fontFamily,
        ),
        home: const AppEntry(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AppEntry extends StatefulWidget {
  const AppEntry({Key? key}) : super(key: key);
  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _showSplash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(onFinish: () {}); // onFinish wird nicht benötigt
    } else {
      return const SplashHomePage();
    }
  }
}

class SplashHomePage extends StatefulWidget {
  const SplashHomePage({super.key});

  @override
  State<SplashHomePage> createState() => _SplashHomePageState();
}

class _SplashHomePageState extends State<SplashHomePage> {
  final List<String> _emojis = [
    '😃', '😎', '🤩', '🥳', '🦄', '🐸', '🐼', '🦊', '🐵', '👽', '👾', '🤖',
    '🧙‍♂️', '🧛‍♀️', '🧟', '🧞', '🧚', '🦸', '🦹', '👸', '🤠', '👻', '🎩', '🧑‍🚀', '🧑‍🎤'
  ];
  final List<Color> _cardColors = [
    Colors.tealAccent,
    Colors.orangeAccent,
    Colors.deepPurpleAccent,
    Colors.lightGreenAccent,
    Colors.pinkAccent,
    Colors.amberAccent,
    Colors.cyanAccent,
    Colors.limeAccent,
  ];
  final Random _random = Random();
  final List<_PlayerCardData> _players = [];
  bool _challengesEnabled = true;
  bool _showRules = false;

  // Kategorien-Definitionen
  final List<Map<String, dynamic>> categories = [
    {'name': 'Alltag', 'icon': Icons.home, 'premium': false},
    {'name': 'Berufe', 'icon': Icons.work, 'premium': false},
    {'name': 'Tiere', 'icon': Icons.pets, 'premium': false},
    {'name': 'Sportarten', 'icon': Icons.sports_soccer, 'premium': false},
    {'name': 'Promis', 'icon': Icons.star, 'premium': true},
    {'name': 'Filme & Serien', 'icon': Icons.movie, 'premium': true},
    {'name': 'Abstrakt', 'icon': Icons.bubble_chart, 'premium': true},
    {'name': 'Kinder', 'icon': Icons.child_care, 'premium': false},
    {'name': 'Essen & Trinken', 'icon': Icons.fastfood, 'premium': false},
    {'name': 'Länder & Städte', 'icon': Icons.public, 'premium': true},
  ];
  List<String> _selectedCategories = ['Alltag']; // Anfangs ist Alltag vorausgewählt

  // 1. Im State von SplashHomePage:
  int _selectedTimerSeconds = 60; // Standardwert

  // 1. Ergänze im State:
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    // Starte mit 3 Spielern
    for (int i = 0; i < 3; i++) {
      _addPlayer();
    }
  }

  // Neue Hilfsliste für verfügbare Avatare
  List<String> availableAvatars = List.from(avatarAssets);

  void _addPlayer() {
    setState(() {
      if (availableAvatars.isNotEmpty) {
        final avatarIndex = _random.nextInt(availableAvatars.length);
        final avatar = availableAvatars.removeAt(avatarIndex);
        _players.add(_PlayerCardData(
          avatarAsset: avatar,
          color: _cardColors[_random.nextInt(_cardColors.length)],
          controller: TextEditingController(),
        ));
      }
      // Wenn keine Avatare mehr verfügbar sind, kann kein Spieler mehr hinzugefügt werden
    });
  }

  void _removePlayer(int index) {
    setState(() {
      _players[index].controller.dispose();
      _players.removeAt(index);
    });
  }

  @override
  void dispose() {
    for (final p in _players) {
      p.controller.dispose();
    }
    super.dispose();
  }

  // Hilfsfunktion: Anzahl Begriffe für aktuelle Auswahl
  int getAvailableWordsCount() {
    int count = 0;
    for (final cat in _selectedCategories) {
      if (categoryWords.containsKey(cat)) {
        count += categoryWords[cat]!.length;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    final maxContentWidth = 500.0;
    final availableWords = getAvailableWordsCount();
    final playerCount = _players.length;
    final notEnoughWords = availableWords < _players.length && _selectedCategories.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFF181A20),
      body: Stack(
        children: [
          // Animierter Hintergrund (subtiler Farbverlauf)
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(seconds: 2),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF232526), Color(0xFF414345), Color(0xFF181A20)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child: Container(
                  height: MediaQuery.of(context).size.height,
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  padding: EdgeInsets.symmetric(horizontal: isWide ? 0 : 24.w, vertical: 16.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: isWide ? 24 : 18.h),
                      // Moderner, animierter Titel mit Glow
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.tealAccent.withOpacity(0.7),
                                  blurRadius: 32,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(Icons.celebration, color: Colors.tealAccent, size: isWide ? 36 : 44),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: ShaderMask(
                                shaderCallback: (Rect bounds) {
                                  return const LinearGradient(
                                    colors: [Colors.tealAccent, Colors.cyanAccent],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds);
                                },
                                child: Text(
                                  'Pantomime Challenge',
                                  style: GoogleFonts.poppins(
                                    fontSize: isWide ? 38 : 38.sp,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2.2,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: Colors.tealAccent.withOpacity(0.7),
                                        blurRadius: 18,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: Icon(_showRules ? Icons.info : Icons.info_outline, color: Colors.tealAccent, size: isWide ? 22 : 30),
                            onPressed: () => setState(() => _showRules = !_showRules),
                            tooltip: 'Regeln anzeigen',
                          ),
                        ],
                      ),
                      SizedBox(height: isWide ? 18 : 18.h),
                      // Kategorie-Auswahl-Button
                      ElevatedButton.icon(
                        onPressed: () async {
                          final result = await showDialog<List<String>>(
                            context: context,
                            builder: (context) {
                              final tempSelected = List<String>.from(_selectedCategories);
                              return StatefulBuilder(
                                builder: (context, setStateDialog) {
                              return AlertDialog(
                                title: Text('Kategorien wählen'),
                                content: SizedBox(
                                  width: 320,
                                  child: ListView(
                                    shrinkWrap: true,
                                    children: categories.map((cat) {
                                      final isPremium = cat['premium'] as bool;
                                      final isSelected = tempSelected.contains(cat['name']);
                                      return CheckboxListTile(
                                        value: isSelected,
                                        onChanged: isPremium ? null : (val) {
                                              setStateDialog(() {
                                          if (val == true) {
                                            if (!tempSelected.contains(cat['name'])) {
                                              tempSelected.add(cat['name']);
                                            }
                                          } else {
                                            tempSelected.removeWhere((c) => c == cat['name']);
                                          }
                                              });
                                        },
                                        title: Row(
                                          children: [
                                            Text(cat['name']),
                                            if (isPremium) ...[
                                              SizedBox(width: 8),
                                              Icon(Icons.lock, color: Colors.amber, size: 18),
                                            ]
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, null),
                                    child: Text('Abbrechen'),
                                  ),
                                  ElevatedButton(
                                        onPressed: tempSelected.isNotEmpty ? () => Navigator.pop(context, tempSelected) : null,
                                    child: Text('Übernehmen'),
                                  ),
                                ],
                              );
                            },
                          );
                            },
                          );
                          if (result != null && result.isNotEmpty) {
                            setState(() {
                              _selectedCategories = result;
                            });
                          }
                        },
                        icon: Icon(Icons.category),
                        label: Text('Kategorie wählen'),
                      ),
                      SizedBox(height: isWide ? 18 : 18.h),
                      if (_showRules)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              margin: EdgeInsets.symmetric(vertical: 12.h),
                              padding: EdgeInsets.all(isWide ? 18 : 18.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.tealAccent.withOpacity(0.12),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: SingleChildScrollView(
                              child: Text(
                                'So funktioniert\'s:\n\n1. Gib die Namen der Mitspieler ein.\n2. Aktiviere die Challenge Cards, wenn ihr möchtet.\n3. Jeder deckt nacheinander seine Karte auf und stellt pantomimisch dar.\n4. Die anderen raten!\n5. Nach einer Runde könnt ihr direkt weiterspielen.\n\nViel Spaß!',
                                style: TextStyle(color: Colors.white, fontSize: isWide ? 16 : 16.sp),
                                textAlign: TextAlign.left,
                                ),
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: isWide ? 24 : 18.h),
                      // Spielerbereich mit Glassmorphism
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _players.length,
                        itemBuilder: (context, index) {
                          final player = _players[index];
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: isWide ? 8 : 8.h),
                            child: Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: player.color.withOpacity(0.35),
                                        blurRadius: 24,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(child: Image.asset(player.avatarAsset, width: isWide ? 44 : 54.w, height: isWide ? 44 : 54.w, fit: BoxFit.cover)),
                                ),
                                SizedBox(width: isWide ? 14 : 14.w),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.13),
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: player.color.withOpacity(0.10),
                                          blurRadius: 12,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: TextField(
                                      controller: player.controller,
                                      textAlign: TextAlign.left,
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: isWide ? 20 : 20.sp,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Name',
                                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(horizontal: isWide ? 18 : 18.w, vertical: isWide ? 12 : 12.h),
                                      ),
                                    ),
                                  ),
                                ),
                                if (_players.length > 2)
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                                    onPressed: () => _removePlayer(index),
                                    tooltip: 'Spieler entfernen',
                                    iconSize: isWide ? 20 : 24,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      SizedBox(height: isWide ? 12 : 12.h),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: (_players.length < 12 && availableAvatars.isNotEmpty) ? _addPlayer : null,
                          icon: const Icon(Icons.add),
                          label: Text('Spieler hinzufügen', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.tealAccent,
                            foregroundColor: Colors.black,
                            textStyle: GoogleFonts.poppins(fontSize: isWide ? 18 : 18.sp, fontWeight: FontWeight.bold),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            minimumSize: Size(isWide ? 180 : 180.w, isWide ? 44 : 44.h),
                            shadowColor: Colors.tealAccent,
                            elevation: 12,
                          ).copyWith(
                            elevation: MaterialStateProperty.all(18),
                            shadowColor: MaterialStateProperty.all(Colors.tealAccent.withOpacity(0.7)),
                          ),
                        ),
                      ),
                      SizedBox(height: isWide ? 28 : 28.h),
                      // Challenge Cards Schalter
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Switch(
                            value: _challengesEnabled,
                            onChanged: (val) => setState(() => _challengesEnabled = val),
                            activeColor: Colors.tealAccent,
                          ),
                          SizedBox(width: isWide ? 8 : 8.w),
                          Text(
                            'Challenge Cards aktivieren',
                            style: GoogleFonts.poppins(color: Colors.tealAccent[100], fontSize: isWide ? 18 : 18.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: isWide ? 36 : 36.h),
                      // Spiel starten Button mit Neon-Glow
                      if (_selectedCategories.isNotEmpty)
                      ElevatedButton(
                        onPressed: _selectedCategories.isNotEmpty && getAvailableWordsCount() >= _players.length
                            ? () {
                          final playerNames = _players.map((p) => p.controller.text.trim().isEmpty ? 'Spieler' : p.controller.text.trim()).toList();
                          final playerEmojis = _players.map((p) => p.avatarAsset).toList();
                          final playerColors = _players.map((p) => p.color).toList();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GameStartScreen(
                                playerNames: playerNames,
                                playerEmojis: playerEmojis,
                                playerColors: playerColors,
                                round: 1,
                                challengesEnabled: _challengesEnabled,
                                selectedCategories: _selectedCategories,
                                roundSeconds: _selectedTimerSeconds, // <--- NEU
                              ),
                            ),
                          );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.tealAccent,
                          minimumSize: Size(isWide ? 240 : 240.w, isWide ? 60 : 60.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          textStyle: GoogleFonts.poppins(fontSize: isWide ? 24 : 24.sp, fontWeight: FontWeight.bold),
                          foregroundColor: Colors.black,
                          shadowColor: Colors.tealAccent,
                          elevation: 18,
                        ).copyWith(
                          elevation: MaterialStateProperty.all(24),
                          shadowColor: MaterialStateProperty.all(Colors.tealAccent.withOpacity(0.8)),
                        ),
                        child: const Text('Spiel starten'),
                      ),
                      SizedBox(height: isWide ? 24 : 24.h),
                      SizedBox(height: isWide ? 18 : 18.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Rundenzeit:', style: GoogleFonts.poppins(color: Colors.tealAccent[100], fontSize: isWide ? 18 : 18.sp, fontWeight: FontWeight.bold)),
                          SizedBox(width: 12),
                          DropdownButton<int>(
                            value: _selectedTimerSeconds,
                            dropdownColor: const Color(0xFF232526),
                            style: GoogleFonts.poppins(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: isWide ? 18 : 18.sp),
                            items: [30, 45, 60].map((sec) => DropdownMenuItem(
                              value: sec,
                              child: Text('$sec Sekunden'),
                            )).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedTimerSeconds = val);
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      // Der folgende Row-Block mit Pause- und Nächster-Spieler-Buttons wird entfernt:
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.center,
                      //   children: [
                      //     ElevatedButton(
                      //       onPressed: _isPaused
                      //           ? () {
                      //               setState(() {
                      //                 _isPaused = false;
                      //               });
                      //             }
                      //           : () {
                      //               setState(() {
                      //                 _isPaused = true;
                      //               });
                      //             },
                      //       style: ElevatedButton.styleFrom(
                      //         backgroundColor: Colors.tealAccent,
                      //         foregroundColor: Colors.black,
                      //         minimumSize: Size(120, 44),
                      //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      //         textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      //       ),
                      //       child: Text(_isPaused ? 'Fortsetzen' : 'Pause'),
                      //     ),
                      //     SizedBox(width: 18),
                      //     ElevatedButton(
                      //       onPressed: _secondsLeft > 0 ? _nextPlayer : null,
                      //       style: ElevatedButton.styleFrom(
                      //         backgroundColor: Colors.tealAccent,
                      //         foregroundColor: Colors.black,
                      //         minimumSize: Size(160, 44),
                      //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      //         textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      //       ),
                      //       child: Text(_currentPlayer < widget.playerNames.length - 1 ? 'Nächster Spieler' : 'Runde beenden'),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GameStartScreen extends StatefulWidget {
  final List<String> playerNames;
  final List<String> playerEmojis;
  final List<Color> playerColors;
  final int round;
  final bool challengesEnabled;
  final List<String> selectedCategories;
  final int roundSeconds;
  const GameStartScreen({super.key, required this.playerNames, required this.playerEmojis, required this.playerColors, required this.round, required this.challengesEnabled, required this.selectedCategories, required this.roundSeconds});

  @override
  State<GameStartScreen> createState() => _GameStartScreenState();
}

class _GameStartScreenState extends State<GameStartScreen> {
  bool _isPaused = false;
  bool _notEnoughWords = false;
  late List<String> _roundWordsPool = [];
  static final List<String> _sampleWords = [
    'Astronaut', 'Pizzabäcker', 'Einhorn', 'Tänzer', 'Superheld', 'Giraffe', 'DJ', 'Fußballer', 'Zauberer', 'Känguru', 'TikTok-Star', 'Pantomime',
    'Schneemann', 'Baggerfahrer', 'Koch', 'Surfer', 'Pilot', 'Ballerina', 'Hund', 'Katze', 'Vogel', 'Clown', 'Ritter', 'Prinzessin', 'Detektiv',
    'Gärtner', 'Bäcker', 'Schwimmer', 'Radfahrer', 'Musiker', 'Zauberwürfel', 'Roboter', 'Pirat', 'Ninja', 'Dinosaurier', 'Feuerwehrmann', 'Polizist',
    'Sänger', 'Maler', 'Trompeter', 'Schmetterling', 'Frosch', 'Löwe', 'Tiger', 'Affe', 'Schlange', 'Elefant', 'Känguru', 'Koch', 'Bäcker',
    'Tänzerin', 'Fußballstar', 'Basketballer', 'Skifahrer', 'Snowboarder', 'Reiter', 'Zauberer', 'Hexe', 'Vampir', 'Werwolf', 'Geist', 'Alien',
    'Youtuber', 'Streamer', 'Influencer', 'Model', 'Wissenschaftler', 'Professor', 'Arzt', 'Lehrer', 'Schüler', 'Bauarbeiter', 'Pilot', 'Astronaut',
    'Taucher', 'Fischer', 'Jäger', 'Bergsteiger', 'Wanderer', 'Jogger', 'Tänzer', 'Schauspieler', 'Regisseur', 'Fotograf', 'Reporter', 'Journalist',
    'Zaubertrick', 'Seiltänzer', 'Akrobat', 'Clown', 'Domteur', 'Zirkusartist', 'Fechter', 'Bogenschütze', 'Schütze', 'Boxer', 'Ringer', 'Karateka',
    // Schwerere Begriffe:
    'Philosoph', 'Zeitschleife', 'Illusionist', 'Archäologe', 'Hypnose', 'Schwerkraft', 'Gedankenblitz', 'Doppelgänger', 'Zeitschrift', 'Paradoxon',
    'Virtuose', 'Choreografie', 'Kaleidoskop', 'Illusion', 'Pantomime-Wettbewerb', 'Gedankenexperiment', 'Schattenspiel', 'Geduldsspiel', 'Zaubertrick', 'Gedankenleser',
  ];
  static final List<String> _sampleChallenges = [
    'Du darfst nur auf einem Bein stehen!',
    'Du musst alles in Zeitlupe machen!',
    'Du darfst deine Arme nicht benutzen!',
    'Du musst Grimassen schneiden!',
    'Du darfst nicht sprechen oder lachen!',
    'Du musst rückwärts laufen!',
    'Du darfst nur hüpfen!',
    'Du musst alles mit geschlossenen Augen machen!',
    'Du darfst nur mit einer Hand gestikulieren!',
    'Du darfst dabei singen!',
    'Du darfst nicht stehen bleiben!',
    'Du musst alles wie ein Roboter machen!',
    'Du darfst nur auf Zehenspitzen gehen!',
    'Du musst alles besonders dramatisch machen!',
    'Du darfst nicht in die Knie gehen!',
    'Du musst alles besonders leise machen!',
    'Du darfst nicht lachen!',
    'Du musst alles besonders schnell machen!',
    'Du darfst nicht blinzeln!',
    'Du musst dabei tanzen!',
    'Du darfst nur mit den Schultern gestikulieren!',
    'Du musst alles wie ein Tier machen!',
    'Du musst nicht auf den Boden schauen!',
    'Du musst alles mit einer Grimasse machen!',
    'Du darfst nicht die Zähne zeigen!',
    'Du musst alles mit einer hohen Stimme machen!',
    'Du darfst nicht die Arme verschränken!',
    'Du musst alles mit einer tiefen Stimme machen!',
    'Du darfst nicht auf einen Punkt zeigen!',
    'Du musst alles mit geschlossenen Lippen machen!',
    // Anspruchsvollere Challenges:
    'Du darfst nur mit den Füßen gestikulieren!',
    'Stelle das Wort rückwärts dar!',
    'Du darfst nicht sprechen oder Geräusche machen!',
    'Du darfst nur mit dem Gesicht arbeiten!',
    'Stelle das Wort als Roboter dar!',
    'Du darfst nur mit geschlossenen Augen spielen!',
    'Stelle das Wort als Schatten dar!',
    'Du musst das Wort in Zeitlupe darstellen!',
    'Du darfst nur mit den Ellenbogen gestikulieren!',
    'Du musst das Wort als Pantomime-Wettbewerb darstellen!',
  ];
  // Für Multi-Karten-Ansicht: Status, ob Karte aufgedeckt ist
  late List<bool> _revealedList;
  static List<String>? _roundWords;
  static List<String>? _roundChallenges;
  static List<int>? _playerOrder; // Neue Reihenfolge für die Runde
  int _currentPlayer = 0;
  late final String _word;
  late final String _challenge;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ConfettiController _confettiController = ConfettiController(duration: const Duration(seconds: 2));

  int _secondsLeft = 0;
  Timer? _timer;
  AudioPlayer? _tickPlayer;
  AudioPlayer? _alarmPlayer;

  List<String> _getCombinedWords() {
    final List<String> combined = [];
    for (final cat in widget.selectedCategories) {
      if (categoryWords.containsKey(cat)) {
        combined.addAll(categoryWords[cat]!);
      }
    }
    return combined;
  }

  @override
  void initState() {
    super.initState();
    _roundWordsPool = _getCombinedWords();
    if (_roundWordsPool.length < widget.playerNames.length) {
      _notEnoughWords = true;
      return;
    }
    // Reihenfolge der Spieler für die Runde mischen, falls noch nicht geschehen oder neue Runde
    if (widget.round == 1 || _playerOrder == null || _playerOrder!.length != widget.playerNames.length) {
      _playerOrder = List.generate(widget.playerNames.length, (i) => i)..shuffle();
    }
    _currentPlayer = _playerOrder![widget.round - 1];
    // Wörter und Challenges wie gehabt
    if (widget.round == 1 || _roundWords == null || _roundWords!.length < widget.playerNames.length) {
      final shuffledWords = List<String>.from(_roundWordsPool)..shuffle();
      _roundWords = shuffledWords.take(widget.playerNames.length).toList();
      if (widget.challengesEnabled) {
        final challenges = List<String>.from(_sampleChallenges)..shuffle();
        _roundChallenges = challenges.take(widget.playerNames.length).toList();
      } else {
        _roundChallenges = null;
      }
    }
    // Alle Karten sind zu Beginn verdeckt
    _revealedList = List.filled(widget.playerNames.length, false);
    _secondsLeft = widget.roundSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = widget.roundSeconds;
    _isPaused = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_isPaused) {
        setState(() {
          _secondsLeft--;
        });
        if (_secondsLeft <= 0) {
          timer.cancel();
          _nextPlayer();
        }
      }
    });
  }

  Future<void> _playTick({bool fast = false}) async {
    _tickPlayer?.stop();
    _tickPlayer = AudioPlayer();
    await _tickPlayer!.play(AssetSource(fast ? 'assets/sounds/tick_fast.mp3' : 'assets/sounds/tick.mp3'));
  }

  Future<void> _playAlarm() async {
    _alarmPlayer?.stop();
    _alarmPlayer = AudioPlayer();
    await _alarmPlayer!.play(AssetSource('assets/sounds/alarm.mp3'));
  }

  void _nextRound() {
    if (widget.round < widget.playerNames.length) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => GameStartScreen(
            playerNames: widget.playerNames,
            playerEmojis: widget.playerEmojis,
            playerColors: widget.playerColors,
            round: widget.round + 1,
            challengesEnabled: widget.challengesEnabled,
            selectedCategories: widget.selectedCategories,
            roundSeconds: widget.roundSeconds,
          ),
        ),
      );
    } else {
      // Nach der Runde Listen zurücksetzen
      _roundWords = null;
      _roundChallenges = null;
      _playerOrder = null;
      // Spiel beenden
      _showModernEndscreen(context);
    }
  }

  void _flipCard(int index) {
    setState(() {
      _revealedList[index] = !_revealedList[index];
    });
  }

  Widget _buildCard(String name, Color color, String? word, String? challenge, bool challengesEnabled, bool isWide) {
    return FlipCard(
      front: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isWide ? 420 : double.infinity,
            maxHeight: isWide ? 320 : double.infinity,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                padding: EdgeInsets.all(isWide ? 18 : 24.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.45),
                      blurRadius: 32,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: color.withOpacity(0.7),
                    width: 3.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Für: ' + name,
                      style: TextStyle(
                        fontSize: isWide ? 22 : 26.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.tealAccent,
                        letterSpacing: 1.2,
                        shadows: [
                          Shadow(blurRadius: 8, color: color.withOpacity(0.5), offset: const Offset(0, 2)),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isWide ? 12 : 18.h),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.45),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(child: Image.asset(widget.playerEmojis[_currentPlayer], width: isWide ? 48 : 72.w, height: isWide ? 48 : 72.w, fit: BoxFit.cover)),
                    ),
                    SizedBox(height: isWide ? 10 : 14.h),
                    // Nur Spielername anzeigen, keine Lösung oder Challenge
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: isWide ? 16 : 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.1,
                        shadows: [
                          Shadow(blurRadius: 8, color: color.withOpacity(0.5), offset: const Offset(0, 2)),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: isWide ? 6 : 10.h),
                    Text(
                      'Zum Aufdecken tippen',
                      style: GoogleFonts.poppins(fontSize: isWide ? 12 : 14.sp, color: Colors.white.withOpacity(0.7)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      back: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isWide ? 420 : double.infinity,
            maxHeight: isWide ? 320 : double.infinity,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                padding: EdgeInsets.all(isWide ? 18 : 24.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.85), Colors.tealAccent.withOpacity(0.7), Colors.cyanAccent.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.35),
                      blurRadius: 36,
                      offset: const Offset(0, 12),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                    width: 2.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Avatar kann bleiben, aber kleiner
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.45),
                            blurRadius: 24,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(child: Image.asset(widget.playerEmojis[_currentPlayer], width: isWide ? 48 : 72.w, height: isWide ? 48 : 72.w, fit: BoxFit.cover)),
                    ),
                    SizedBox(height: isWide ? 10 : 14.h),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: isWide ? 16 : 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.1,
                        shadows: [
                          Shadow(blurRadius: 8, color: color.withOpacity(0.5), offset: const Offset(0, 2)),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: isWide ? 6 : 10.h),
                    Text(
                      word ?? '',
                      style: GoogleFonts.poppins(fontSize: isWide ? 15 : 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (challengesEnabled && challenge != null) ...[
                      SizedBox(height: isWide ? 6 : 10.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: isWide ? 2 : 6.w),
                        child: Text(
                          challenge,
                          style: GoogleFonts.poppins(fontSize: isWide ? 11 : 14.sp, color: Colors.white70, fontStyle: FontStyle.italic),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    SizedBox(height: isWide ? 6 : 10.h),
                    Text(
                      'Zum Schließen tippen',
                      style: GoogleFonts.poppins(fontSize: isWide ? 9 : 12.sp, color: Colors.white.withOpacity(0.7)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      onFlipBack: () {
        setState(() {
          // _showNextButton = true; // Entferne diese Zeile
        });
        _playFlipSound();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    final state = context.findAncestorStateOfType<_SplashHomePageState>();
    final selected = state?._selectedCategories ?? ['Alltag'];
    final begriffeVorschau = _roundWordsPool.take(5).join(', ');
    final debugText = 'Kategorien: ${selected.join(', ')}\nBegriffe im Pool: ${_roundWordsPool.length}\nVorschau: $begriffeVorschau\nSpieler: ${widget.playerNames.length}';

    if (_notEnoughWords) {
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Text(
              'Zu wenig Begriffe für die Anzahl Spieler! Bitte wähle mehr Kategorien oder entferne Spieler.',
              style: TextStyle(color: Colors.redAccent, fontSize: isWide ? 28 : 20),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_roundWordsPool.isNotEmpty && _roundWordsPool.length < widget.playerNames.length) {
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Text(
              'Zu wenig Begriffe für die Anzahl Spieler! Bitte wähle mehr Kategorien oder entferne Spieler.',
              style: TextStyle(color: Colors.redAccent, fontSize: isWide ? 28 : 20),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF181A20),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Karten für alle Spieler', style: TextStyle(fontSize: isWide ? 28 : 22.sp, color: Colors.tealAccent, fontWeight: FontWeight.bold)),
              SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () => _flipCard(_currentPlayer),
                  child: AnimatedSwitcher(
                    duration: Duration(milliseconds: 400),
                    child: _revealedList[_currentPlayer]
                      ? _buildCardBack(
                          widget.playerNames[_currentPlayer],
                          widget.playerEmojis[_currentPlayer],
                          widget.playerColors[_currentPlayer],
                          _roundWords![_currentPlayer],
                          widget.challengesEnabled && _roundChallenges != null ? _roundChallenges![_currentPlayer] : '',
                          isWide,
                        )
                      : _buildCardFront(
                          widget.playerNames[_currentPlayer],
                          widget.playerEmojis[_currentPlayer],
                          widget.playerColors[_currentPlayer],
                          isWide,
                        ),
                  ),
                ),
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  _nextPlayer();
                },
                child: Text(_currentPlayer < widget.playerNames.length - 1 ? 'Nächster Spieler' : 'Runde beenden'),
              ),
              SizedBox(height: 18),
              Text(
                'Zeit: $_secondsLeft s',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _secondsLeft <= 10 ? Colors.redAccent : Colors.tealAccent,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black45, offset: Offset(0, 2))],
                ),
              ),
              SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _isPaused
                        ? () {
                            setState(() {
                              _isPaused = false;
                            });
                          }
                        : () {
                            setState(() {
                              _isPaused = true;
                            });
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.tealAccent,
                      foregroundColor: Colors.black,
                      minimumSize: Size(120, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    child: Text(_isPaused ? 'Fortsetzen' : 'Pause'),
                  ),
                  SizedBox(width: 18),
                  ElevatedButton(
                    onPressed: _secondsLeft > 0 ? _nextPlayer : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.tealAccent,
                      foregroundColor: Colors.black,
                      minimumSize: Size(160, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    child: Text(_currentPlayer < widget.playerNames.length - 1 ? 'Nächster Spieler' : 'Runde beenden'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardFront(String name, String avatar, Color color, bool isWide) {
    return Container(
      key: ValueKey('front_$name'),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: color.withOpacity(0.7), width: 3.5),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.45), blurRadius: 32, offset: Offset(0, 10)),
        ],
      ),
      padding: EdgeInsets.all(isWide ? 18 : 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Für: $name', style: TextStyle(fontSize: isWide ? 22 : 26.sp, fontWeight: FontWeight.bold, color: Colors.tealAccent)),
          SizedBox(height: isWide ? 12 : 18.h),
          ClipOval(child: Image.asset(avatar, width: isWide ? 48 : 72.w, height: isWide ? 48 : 72.w, fit: BoxFit.cover)),
          SizedBox(height: isWide ? 10 : 14.h),
          Text(name, style: GoogleFonts.poppins(fontSize: isWide ? 16 : 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: isWide ? 6 : 10.h),
          Text('Zum Aufdecken tippen', style: GoogleFonts.poppins(fontSize: isWide ? 12 : 14.sp, color: Colors.white.withOpacity(0.7))),
        ],
      ),
    );
  }

  Widget _buildCardBack(String name, String avatar, Color color, String word, String challenge, bool isWide) {
    return Container(
      key: ValueKey('back_$name'),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF43E97B), Color(0xFF38F9D7), Color(0xFF6D5BFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(36),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 32, offset: Offset(0, 12))],
      ),
      padding: EdgeInsets.all(isWide ? 18 : 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipOval(child: Image.asset(avatar, width: isWide ? 64 : 100.w, height: isWide ? 64 : 100.w, fit: BoxFit.cover)),
          SizedBox(height: isWide ? 12 : 18.h),
          Text(name, textAlign: TextAlign.center, style: TextStyle(fontSize: isWide ? 22 : 28.sp, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: isWide ? 8 : 12.h),
          Text(word, style: TextStyle(fontSize: isWide ? 18 : 26.sp, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
          if (challenge != null && challenge.isNotEmpty) ...[
            SizedBox(height: isWide ? 8 : 14.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isWide ? 4 : 8.w),
              child: Text(challenge, style: TextStyle(fontSize: isWide ? 13 : 16.sp, color: Colors.white70, fontStyle: FontStyle.italic), textAlign: TextAlign.center),
            ),
          ],
          SizedBox(height: isWide ? 8 : 14.h),
          Text('Zum Verdecken tippen', style: TextStyle(fontSize: isWide ? 11 : 14.sp, color: Colors.white.withOpacity(0.7))),
        ],
      ),
    );
  }

  void _showModernEndscreen(BuildContext context) {
    _confettiController.play();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [Colors.tealAccent, Colors.cyanAccent, Colors.pinkAccent, Colors.amberAccent],
              numberOfParticles: 40,
              maxBlastForce: 18,
              minBlastForce: 8,
              emissionFrequency: 0.12,
              gravity: 0.25,
            ),
          ),
          Dialog(
            backgroundColor: const Color(0xFF23242A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Runde beendet!',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.tealAccent,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Spieler-Grid
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.playerNames.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 18),
                      itemBuilder: (context, i) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipOval(child: Image.asset(widget.playerEmojis[i], width: 64.w, height: 64.w, fit: BoxFit.cover)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.playerNames[i],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GameStartScreen(
                                playerNames: widget.playerNames,
                                playerEmojis: widget.playerEmojis,
                                playerColors: widget.playerColors,
                                round: 1,
                                challengesEnabled: widget.challengesEnabled,
                                selectedCategories: widget.selectedCategories,
                                roundSeconds: widget.roundSeconds,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.tealAccent,
                          foregroundColor: Colors.black,
                          minimumSize: Size(140.w, 48.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          textStyle: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                        ),
                        child: const Text('Nochmal spielen'),
                      ),
                      const SizedBox(width: 18),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.12),
                          foregroundColor: Colors.tealAccent,
                          minimumSize: Size(140.w, 48.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          textStyle: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                        ),
                        child: const Text('Zurück zum Menü'),
                      ),
                      const SizedBox(width: 18),
                      ElevatedButton.icon(
                        onPressed: () {
                          final text = 'Wir haben gerade Pantomime Challenge gespielt! 🎉\nMitspieler: ' + widget.playerNames.join(', ');
                          Share.share(text);
                        },
                        icon: const Icon(Icons.share),
                        label: const Text('Teilen'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyanAccent,
                          foregroundColor: Colors.black,
                          minimumSize: Size(140.w, 48.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          textStyle: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _playFlipSound() async {
    await _audioPlayer.play(AssetSource('assets/sounds/flip.mp3'));
  }

  void _nextPlayer() {
    setState(() {
      if (_currentPlayer < widget.playerNames.length - 1) {
        _currentPlayer++;
        _revealedList[_currentPlayer] = false;
        _startTimer();
      } else {
        // Runde beenden
        _timer?.cancel();
        _showModernEndscreen(context);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tickPlayer?.dispose();
    _alarmPlayer?.dispose();
    super.dispose();
  }
}

class _PlayerCardData {
  String avatarAsset;
  final Color color;
  final TextEditingController controller;
  _PlayerCardData({required this.avatarAsset, required this.color, required this.controller});
}

// Anpassung im SplashHomePage/_SplashHomePageState:
// Ersetze _emojis durch avatarAsset-Pfade
// Beispiel-Avatare
final List<String> avatarAssets = [
  'assets/avatars/mime0.jpg',
  'assets/avatars/mime1.jpg',
  'assets/avatars/mime2.jpg',
  'assets/avatars/mime3.jpg',
];

// Kategorien-Definitionen
final List<Map<String, dynamic>> categories = [
  {'name': 'Alltag', 'icon': Icons.home, 'premium': false},
  {'name': 'Berufe', 'icon': Icons.work, 'premium': false},
  {'name': 'Tiere', 'icon': Icons.pets, 'premium': false},
  {'name': 'Sportarten', 'icon': Icons.sports_soccer, 'premium': false},
  {'name': 'Promis', 'icon': Icons.star, 'premium': true},
  {'name': 'Filme & Serien', 'icon': Icons.movie, 'premium': true},
  {'name': 'Abstrakt', 'icon': Icons.bubble_chart, 'premium': true},
  {'name': 'Kinder', 'icon': Icons.child_care, 'premium': false},
  {'name': 'Essen & Trinken', 'icon': Icons.fastfood, 'premium': false},
  {'name': 'Länder & Städte', 'icon': Icons.public, 'premium': true},
];

// Kategorie -> Begriffe
final Map<String, List<String>> categoryWords = {
  'Alltag': [
    'Zähneputzen', 'Staubsaugen', 'Einkaufen', 'Duschen', 'Schlafen', 'Kochen', 'Fernsehen', 'Autofahren', 'Telefonieren', 'Wäsche waschen',
    'Gartenarbeit', 'Buch lesen', 'Musik hören', 'Spazieren gehen', 'Essen kochen', 'Müll rausbringen', 'Backen', 'Aufräumen', 'Kaffee trinken',
    'Wecker stellen', 'Schlüssel suchen', 'Regenschirm aufspannen', 'Fahrrad fahren', 'Blumen gießen', 'Post holen', 'Haustür abschließen',
    'Staubwischen', 'Bügeln', 'E-Mails schreiben', 'Online shoppen', 'Haare föhnen', 'Zähne kontrollieren', 'Paket abholen', 'Wäsche aufhängen',
    'Fenster putzen', 'Rechnung bezahlen', 'Klingel putzen', 'Koffer packen', 'Tisch decken', 'Kerze anzünden', 'Bett machen', 'Schuhe binden',
    'Licht ausschalten', 'Heizung aufdrehen', 'Kühlschrank auffüllen', 'Müll trennen', 'Brief schreiben', 'Katzenklo säubern', 'Blätter fegen',
    'Staubsauger entleeren', 'Einkaufsliste schreiben', 'Wasserkocher einschalten', 'Handy laden', 'Spülmaschine ausräumen', 'Kleider bügeln', 'Kaffeemaschine reinigen', 'Brot schneiden', 'Müllbeutel wechseln', 'Kühlschrank abtauen',
    'Treppe putzen', 'Fenster schließen', 'Heizung abdrehen', 'Licht einschalten', 'Klingel drücken', 'Pflanzen umtopfen', 'Bilder aufhängen', 'Teppich saugen', 'Schrank ausmisten', 'Kleider sortieren',
    'Bücherregal einräumen', 'Schublade aufräumen', 'Tisch abwischen', 'Stuhl rücken', 'Lampe reparieren', 'Steckdose prüfen', 'Wand streichen', 'Nagel einschlagen', 'Batterien wechseln', 'Fernbedienung suchen',
    'Kabel entwirren', 'Karton falten', 'Müll rausbringen', 'Kühlschrank füllen', 'Essen bestellen', 'Wasserkocher entkalken', 'Kissen aufschütteln', 'Decke falten', 'Vorhänge zuziehen', 'Fenster öffnen',
    'Schlüssel abziehen', 'Tasche packen', 'Jacke aufhängen', 'Schuhe putzen', 'Handy suchen', 'Brille putzen', 'Uhr stellen', 'Wecker ausschalten', 'Kaffee kochen', 'Tee aufgießen',
  ],
  'Berufe': [
    'Arzt', 'Lehrer', 'Polizist', 'Feuerwehrmann', 'Bäcker', 'Friseur', 'Pilot', 'Schauspieler', 'Musiker', 'Fußballer',
    'Wissenschaftler', 'Koch', 'Mechaniker', 'Bauarbeiter', 'Tierarzt', 'Journalist', 'Fotograf', 'Zahnarzt', 'Designer', 'Tänzer',
    'Richter', 'Anwalt', 'Verkäufer', 'Gärtner', 'Schriftsteller', 'Architekt', 'Programmierer', 'Elektriker', 'Installateur', 'Kassierer',
    'Notar', 'Apotheker', 'Chemiker', 'Biologe', 'Mathematiker', 'Astronaut', 'Model', 'Sänger', 'Regisseur', 'Kameramann',
    'Buchhalter', 'Pfarrer', 'Philosoph', 'Historiker', 'Dolmetscher', 'Pilotin', 'Kapitän', 'Zugführer', 'Postbote', 'Bergführer',
    'Konditor', 'Florist', 'Optiker', 'Schneider', 'Goldschmied', 'Winzer', 'Schornsteinfeger', 'Tierpfleger', 'Logopäde', 'Sozialarbeiter',
    'Barkeeper', 'Bänker', 'Makler', 'Stewardess', 'Fahrlehrer', 'Taxifahrer', 'Busfahrer', 'Lokführer', 'Schaffner', 'Seemann',
    'Matrose', 'Fischer', 'Jäger', 'Förster', 'Imker', 'Bergmann', 'Zimmermann', 'Maurer', 'Dachdecker', 'Maler',
    'Lackierer', 'Tischler', 'Schlosser', 'Metzger', 'Bäckerin', 'Köchin', 'Kellner', 'Hotelfachmann', 'Rezeptionist', 'Hausmeister',
  ],
  'Tiere': [
    'Hund', 'Katze', 'Vogel', 'Fisch', 'Pferd', 'Kuh', 'Schwein', 'Huhn', 'Schaf', 'Löwe',
    'Tiger', 'Affe', 'Elefant', 'Giraffe', 'Känguru', 'Pinguin', 'Bär', 'Frosch', 'Schlange', 'Krokodil',
    'Eichhörnchen', 'Maus', 'Kaninchen', 'Zebra', 'Delfin', 'Wal', 'Hai', 'Eule', 'Pfau', 'Fuchs',
    'Wolf', 'Igel', 'Kamel', 'Nilpferd', 'Gans', 'Ente', 'Taube', 'Storch', 'Marienkäfer', 'Schmetterling',
    'Biene', 'Ameise', 'Spinne', 'Käfer', 'Mücke', 'Schnecke', 'Krabbe', 'Seestern', 'Qualle', 'Fledermaus',
    'Moskito', 'Gorilla', 'Orang-Utan', 'Panda', 'Koala', 'Waschbär', 'Marder', 'Otter', 'Robbe', 'Seehund',
    'Albatros', 'Strauß', 'Emu', 'Kranich', 'Flamingo', 'Pelikan', 'Kakadu', 'Papagei', 'Wellensittich', 'Kanarienvogel',
    'Schwalbe', 'Spatz', 'Amsel', 'Drossel', 'Star', 'Specht', 'Kuckuck', 'Uhu', 'Schreiadler', 'Milan',
  ],
  'Sportarten': [
    'Fußball', 'Basketball', 'Tennis', 'Schwimmen', 'Laufen', 'Radfahren', 'Boxen', 'Turnen', 'Golf', 'Volleyball',
    'Handball', 'Eishockey', 'Skifahren', 'Snowboarden', 'Reiten', 'Rudern', 'Klettern', 'Surfen', 'Tischtennis', 'Badminton',
    'Baseball', 'Ringen', 'Fechten', 'Judo', 'Skaten', 'Motorradrennen', 'Formel 1', 'Dart', 'Billard', 'Bowling',
    'Schach', 'Rugby', 'Cricket', 'Segeln', 'Windsurfen', 'Triathlon', 'Marathon', 'Hürdenlauf', 'Speerwurf', 'Diskus',
    'Hochsprung', 'Weitsprung', 'Stabhochsprung', 'Synchronschwimmen', 'Eiskunstlauf', 'Bobsport', 'Curling', 'Kanu', 'Wrestling', 'Kickboxen',
    'Taekwondo', 'Karate', 'Jiu-Jitsu', 'Sumo', 'Bogenschießen', 'Schießen', 'Biathlon', 'Nordic Walking', 'Eisklettern', 'Snowkiten',
    'Wasserspringen', 'Turmspringen', 'Synchronspringen', 'Kunstturnen', 'Rhythmische Sportgymnastik', 'Trampolinspringen', 'Cheerleading', 'Basejumping', 'Parkour', 'Slackline',
  ],
  'Promis': [
    'Elon Musk', 'Angela Merkel', 'Cristiano Ronaldo', 'Taylor Swift', 'Shakira', 'Barack Obama', 'Heidi Klum', 'Leonardo DiCaprio', 'Bill Gates', 'Kim Kardashian',
    'Justin Bieber', 'Selena Gomez', 'Ed Sheeran', 'Ariana Grande', 'Lionel Messi', 'Beyoncé', 'Rihanna', 'Mark Zuckerberg', 'Dwayne Johnson', 'Tom Cruise',
    'Helene Fischer', 'Stefan Raab', 'Joko Winterscheidt', 'Klaas Heufer-Umlauf', 'Thomas Gottschalk', 'Elton John', 'Brad Pitt', 'Angelina Jolie', 'Lady Gaga', 'Shawn Mendes',
    'Mats Hummels', 'Manuel Neuer', 'Helmut Schmidt', 'Udo Lindenberg', 'Lena Meyer-Landrut', 'Jan Böhmermann', 'Barbara Schöneberger', 'Günther Jauch', 'Kai Pflaume', 'Bastian Schweinsteiger',
    'Oliver Kahn', 'Lothar Matthäus', 'Steffi Graf', 'Michael Schumacher', 'Dirk Nowitzki', 'Nico Rosberg', 'Veronika Ferres', 'Til Schweiger', 'Matthias Schweighöfer', 'Jürgen Klopp',
  ],
  'Filme & Serien': [
    'Harry Potter', 'James Bond', 'Star Wars', 'Simpsons', 'Batman', 'Spiderman', 'Game of Thrones', 'Breaking Bad', 'Friends', 'SpongeBob',
    'Darth Vader', 'Indiana Jones', 'Forrest Gump', 'Homer Simpson', 'Iron Man', 'Wonder Woman', 'Sherlock Holmes', 'Yoda', 'Gollum', 'Rocky',
    'Die Eiskönigin', 'Minions', 'Bibi Blocksberg', 'Paw Patrol', 'Wickie', 'Mickey Mouse', 'Donald Duck', 'Asterix', 'Obelix', 'Winnie Puuh',
    'Pippi Langstrumpf', 'Aladdin', 'König der Löwen', 'Arielle', 'Rapunzel', 'Cinderella', 'Shrek', 'Kung Fu Panda', 'Die Schlümpfe', 'Heidi',
    'Frozen', 'Toy Story', 'Cars', 'Findet Nemo', 'Ratatouille', 'Die Unglaublichen', 'Wall-E', 'Monster AG', 'Madagascar', 'Ice Age',
  ],
  'Abstrakt': [
    'Freiheit', 'Liebe', 'Zeit', 'Geduld', 'Glück', 'Traum', 'Erinnerung', 'Zukunft', 'Vergangenheit', 'Gedanke',
    'Sehnsucht', 'Hoffnung', 'Angst', 'Mut', 'Stolz', 'Langeweile', 'Neugier', 'Eifersucht', 'Freundschaft', 'Einsamkeit',
    'Vertrauen', 'Gerechtigkeit', 'Neid', 'Dankbarkeit', 'Zufriedenheit', 'Überraschung', 'Verzweiflung', 'Erfolg', 'Misserfolg', 'Glaube',
    'Wunder', 'Inspiration', 'Kreativität', 'Leidenschaft', 'Ruhe', 'Stress', 'Erholung', 'Wille', 'Disziplin', 'Toleranz',
    'Respekt', 'Achtsamkeit', 'Empathie', 'Solidarität', 'Verantwortung', 'Fantasie', 'Wunsch', 'Ziel', 'Vision', 'Mysterium',
  ],
  'Kinder': [
    'Schaukeln', 'Rutschen', 'Sandburg bauen', 'Verstecken spielen', 'Fangen', 'Malen', 'Basteln', 'Klettern', 'Hampelmann', 'Seilspringen',
    'Lego bauen', 'Puzzeln', 'Ball spielen', 'Kuscheln', 'Eis essen', 'Fahrrad fahren', 'Roller fahren', 'Hüpfen', 'Klettern', 'Wasser spritzen',
    'Schneemann bauen', 'Blumen pflücken', 'Kuchen backen', 'Kuscheltier suchen', 'Bilderbuch anschauen', 'Fangen spielen', 'Hula-Hoop', 'Kreide malen', 'Verkleiden', 'Topfschlagen',
    'Bobbycar fahren', 'Schlitten fahren', 'Keks backen', 'Knete formen', 'Murmelbahn bauen', 'Karten spielen', 'Mensch ärgere dich nicht', 'Puzzle legen', 'Brettspiel spielen', 'Würfeln',
    'Kuscheltier verstecken', 'Luftballon aufblasen', 'Wasserpistole spritzen', 'Seifenblasen machen', 'Kastanien sammeln', 'Blätter sammeln', 'Schmetterlinge fangen', 'Schatzsuche', 'Zelt bauen', 'Picknick machen',
  ],
  'Essen & Trinken': [
    'Pizza', 'Spaghetti', 'Suppe', 'Salat', 'Brot', 'Kuchen', 'Eis', 'Apfel', 'Banane', 'Wassermelone',
    'Käse', 'Wurst', 'Milch', 'Kaffee', 'Tee', 'Cola', 'Wasser', 'Saft', 'Pommes', 'Hamburger',
    'Schokolade', 'Bonbon', 'Keks', 'Joghurt', 'Müsli', 'Brötchen', 'Croissant', 'Donut', 'Pfannkuchen', 'Gurke',
    'Tomate', 'Karotte', 'Paprika', 'Traube', 'Birne', 'Pfirsich', 'Erdbeere', 'Kirsche', 'Ananas', 'Kiwi',
    'Mango', 'Avocado', 'Lachs', 'Hähnchen', 'Steak', 'Schnitzel', 'Lasagne', 'Risotto', 'Curry', 'Falafel',
  ],
  'Länder & Städte': [
    'Deutschland', 'Frankreich', 'Italien', 'Spanien', 'USA', 'China', 'Japan', 'Brasilien', 'Ägypten', 'Australien',
    'Berlin', 'Paris', 'Rom', 'London', 'New York', 'Tokio', 'Rio de Janeiro', 'Kairo', 'Sydney', 'Moskau',
    'Hamburg', 'München', 'Köln', 'Barcelona', 'Madrid', 'Lissabon', 'Athen', 'Istanbul', 'Dubai', 'Kapstadt',
    'Wien', 'Prag', 'Budapest', 'Stockholm', 'Oslo', 'Helsinki', 'Kopenhagen', 'Dublin', 'Brüssel', 'Amsterdam',
    'Bern', 'Zürich', 'Genf', 'Luxemburg', 'Monaco', 'San Francisco', 'Los Angeles', 'Toronto', 'Buenos Aires', 'Kapstadt',
  ],
};

// In SplashHomePage/_SplashHomePageState:
List<String> _selectedCategories = ['Alltag'];

// Im Startmenü: Moderner, animierter Titelbereich
class AnimatedTitle extends StatefulWidget {
  const AnimatedTitle({super.key});
  @override
  State<AnimatedTitle> createState() => _AnimatedTitleState();
}

class _AnimatedTitleState extends State<AnimatedTitle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _glowAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.only(top: 32.0, bottom: 32.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _glowAnim,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.tealAccent.withOpacity(_glowAnim.value * 0.5),
                        blurRadius: 18 + 12 * _glowAnim.value,
                        spreadRadius: 2 + 2 * _glowAnim.value,
                      ),
                    ],
                  ),
                  child: Icon(Icons.celebration, color: Colors.tealAccent, size: 44),
                );
              },
            ),
            const SizedBox(width: 16),
            ShaderMask(
              shaderCallback: (Rect bounds) {
                return const LinearGradient(
                  colors: [Colors.tealAccent, Colors.cyanAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds);
              },
              child: Text(
                'Pantomime Challenge',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.2,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.tealAccent.withOpacity(0.7),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.info_outline, color: Colors.tealAccent, size: 30),
              onPressed: () {
                final state = context.findAncestorStateOfType<_SplashHomePageState>();
                if (state != null) {
                  state.setState(() => state._showRules = !state._showRules);
                }
              },
              tooltip: 'Regeln anzeigen',
            ),
          ],
        ),
      ),
    );
  }
}

// Im GameStartScreen: FlipCard-Widget für die Karte
class FlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;
  final VoidCallback onFlipBack;
  const FlipCard({super.key, required this.front, required this.back, required this.onFlipBack});

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late AnimationController _glowController;
  late Animation<double> _glowAnim;
  bool _isFront = true;
  bool _canFlip = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550), // etwas langsamer, smoother
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    ));
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _glowAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOutSine),
    );
    _glowController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _flip() {
    if (!_canFlip) return;
    setState(() => _canFlip = false);
    if (_isFront) {
      _controller.forward().then((_) {
        setState(() {
          _isFront = false;
          _canFlip = true;
        });
      });
    } else {
      _controller.reverse().then((_) {
        setState(() {
          _isFront = true;
          _canFlip = true;
        });
        widget.onFlipBack();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Responsives Kartenmaß
    final double cardWidth = MediaQuery.of(context).size.width * 0.7;
    final double cardHeight = MediaQuery.of(context).size.height * 0.45;
    return GestureDetector(
      onTap: _flip,
      child: AnimatedBuilder(
        animation: Listenable.merge([_animation, _glowAnim]),
        builder: (context, child) {
          final angle = _animation.value * 3.1416;
          final isFront = angle < 1.57;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: Container(
              width: cardWidth.clamp(220, 340),
              height: cardHeight.clamp(220, 420),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.tealAccent.withOpacity(_glowAnim.value * 0.25),
                    blurRadius: 32 * _glowAnim.value,
                    spreadRadius: 2 + 2 * _glowAnim.value,
                  ),
                ],
              ),
              child: isFront
                  ? widget.front
                  : Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(3.1416),
                      child: widget.back,
                    ),
            ),
          );
        },
      ),
    );
  }
}

// Wackel-Effekt für die Spielerkarte (wenn ein Spieler dran ist)
class ShakeWidget extends StatefulWidget {
  final Widget child;
  const ShakeWidget({super.key, required this.child});
  @override
  State<ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<ShakeWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _offsetAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _offsetAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -4.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4.0, end: 4.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 4.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offsetAnim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_offsetAnim.value, 0),
          child: widget.child,
        );
      },
    );
  }
}

// Avatar-Auswahl: Bild oder Emoji
Widget buildAvatar(String avatarAsset, {double size = 180}) {
  if (avatarAsset.endsWith('.png') || avatarAsset.endsWith('.jpg')) {
    return ClipOval(
      child: Image.asset(
        avatarAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Fallback auf Emoji, falls Bild nicht gefunden
          return Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            child: const Text('👤', style: TextStyle(fontSize: 64)),
          );
        },
      ),
    );
  } else {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.tealAccent.withOpacity(0.35),
            blurRadius: 32,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        avatarAsset,
        style: TextStyle(fontSize: size * 0.7),
      ),
    );
  }
}