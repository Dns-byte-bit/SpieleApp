import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:share_plus/share_plus.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:firebase_core/firebase_core.dart';
import 'splash_screen.dart';
import 'services/premium_service.dart';
import 'services/settings_service.dart';
import 'services/statistics_service.dart';
import 'utils/sound_helper.dart';
import 'utils/vibration_helper.dart';
import 'screens/premium_upgrade_screen.dart';
import 'screens/settings_screen.dart';
// import 'services/ad_service.dart';
import 'dart:async';
import 'package:flutter/services.dart';

// Globaler SettingsService-Zugriff
final SettingsService _settingsService = SettingsService();

// Neue Datenstrukturen für erweiterte Features
enum Difficulty { easy, medium, hard }

class CategoryDesign {
  final String name;
  final IconData icon;
  final Color primaryColor;
  final Color accentColor;
  final String description;
  final bool premium;
  final int wordCount;

  const CategoryDesign({
    required this.name,
    required this.icon,
    required this.primaryColor,
    required this.accentColor,
    required this.description,
    this.premium = false,
    required this.wordCount,
  });
}

class Challenge {
  final String text;
  final Difficulty difficulty;
  final List<String> categories;
  final int timeBonus;
  final String? specialRule;

  const Challenge({
    required this.text,
    required this.difficulty,
    required this.categories,
    this.timeBonus = 0,
    this.specialRule,
  });
}

class GameScore {
  int points = 0;
  int correctGuesses = 0;
  int fastestGuess = 0;
  int totalTime = 0;
  List<String> awards = [];
  Map<String, int> categoryScores = {};

  void addPoints(int points, String category) {
    this.points += points;
    categoryScores[category] = (categoryScores[category] ?? 0) + points;
  }

  void addAward(String award) {
    if (!awards.contains(award)) {
      awards.add(award);
    }
  }
}

class PlayerData {
  final String name;
  final String avatar;
  final Color color;
  final GameScore score;
  final TextEditingController controller;

  PlayerData({
    required this.name,
    required this.avatar,
    required this.color,
    required this.controller,
  }) : score = GameScore();
}

// Erweiterte Kategorien-Designs
final List<CategoryDesign> categoryDesigns = [
  CategoryDesign(
    name: 'Alltag',
    icon: Icons.home,
    primaryColor: Colors.green,
    accentColor: Colors.lightGreen,
    description: 'Alltägliche Aktivitäten und Gegenstände',
    wordCount: 99,
  ),
  CategoryDesign(
    name: 'Berufe',
    icon: Icons.work,
    primaryColor: Colors.blue,
    accentColor: Colors.lightBlue,
    description: 'Verschiedene Berufe und Tätigkeiten',
    wordCount: 100,
  ),
  CategoryDesign(
    name: 'Tiere',
    icon: Icons.pets,
    primaryColor: Colors.orange,
    accentColor: Colors.orangeAccent,
    description: 'Tiere aus aller Welt',
    wordCount: 100,
  ),
  CategoryDesign(
    name: 'Sportarten',
    icon: Icons.sports_soccer,
    primaryColor: Colors.red,
    accentColor: Colors.redAccent,
    description: 'Sportarten und Bewegungen',
    wordCount: 100,
  ),
  CategoryDesign(
    name: 'Promis',
    icon: Icons.star,
    primaryColor: Colors.amber,
    accentColor: Colors.yellow,
    description: 'Berühmte Persönlichkeiten',
    premium: true,
    wordCount: 50,
  ),
  CategoryDesign(
    name: 'Filme & Serien',
    icon: Icons.movie,
    primaryColor: Colors.purple,
    accentColor: Colors.purpleAccent,
    description: 'Filme, Serien und Charaktere',
    premium: true,
    wordCount: 50,
  ),
  CategoryDesign(
    name: 'Abstrakt',
    icon: Icons.bubble_chart,
    primaryColor: Colors.indigo,
    accentColor: Colors.indigoAccent,
    description: 'Abstrakte Konzepte und Gefühle',
    premium: true,
    wordCount: 50,
  ),
  CategoryDesign(
    name: 'Kinder',
    icon: Icons.child_care,
    primaryColor: Colors.pink,
    accentColor: Colors.pinkAccent,
    description: 'Kinderspiele und Aktivitäten',
    wordCount: 50,
  ),
  CategoryDesign(
    name: 'Essen & Trinken',
    icon: Icons.fastfood,
    primaryColor: Colors.brown,
    accentColor: Colors.orange,
    description: 'Essen, Getränke und Küche',
    wordCount: 50,
  ),
  CategoryDesign(
    name: 'Länder & Städte',
    icon: Icons.public,
    primaryColor: Colors.teal,
    accentColor: Colors.tealAccent,
    description: 'Länder, Städte und Orte',
    premium: true,
    wordCount: 50,
  ),
];

// Erweiterte Challenges mit Schwierigkeitsgraden
final List<Challenge> advancedChallenges = [
  // Easy Challenges
  Challenge(
    text: 'Du darfst nur auf einem Bein stehen!',
    difficulty: Difficulty.easy,
    categories: ['Alltag', 'Sportarten'],
    timeBonus: 0,
  ),
  Challenge(
    text: 'Du musst Grimassen schneiden!',
    difficulty: Difficulty.easy,
    categories: ['Alltag', 'Kinder'],
    timeBonus: 0,
  ),
  Challenge(
    text: 'Du darfst nur hüpfen!',
    difficulty: Difficulty.easy,
    categories: ['Sportarten', 'Kinder'],
    timeBonus: 0,
  ),
  
  // Medium Challenges
  Challenge(
    text: 'Du musst alles in Zeitlupe machen!',
    difficulty: Difficulty.medium,
    categories: ['Alltag', 'Sportarten', 'Berufe'],
    timeBonus: 10,
  ),
  Challenge(
    text: 'Du darfst deine Arme nicht benutzen!',
    difficulty: Difficulty.medium,
    categories: ['Alltag', 'Berufe'],
    timeBonus: 15,
  ),
  Challenge(
    text: 'Du musst alles besonders dramatisch machen!',
    difficulty: Difficulty.medium,
    categories: ['Promis', 'Filme & Serien'],
    timeBonus: 10,
  ),
  Challenge(
    text: 'Performt den aktuellsten TikTok-Trend-Tanz!',
    difficulty: Difficulty.medium,
    categories: ['Alltag', 'Kinder', 'Promis'],
    timeBonus: 15,
  ),
  
  // Hard Challenges
  Challenge(
    text: 'Stelle das Wort rückwärts dar!',
    difficulty: Difficulty.hard,
    categories: ['Abstrakt', 'Promis'],
    timeBonus: 30,
  ),
  Challenge(
    text: 'Du darfst nur mit den Füßen gestikulieren!',
    difficulty: Difficulty.hard,
    categories: ['Sportarten', 'Abstrakt'],
    timeBonus: 25,
  ),
  Challenge(
    text: 'Stelle das Wort als Roboter dar!',
    difficulty: Difficulty.hard,
    categories: ['Berufe', 'Abstrakt'],
    timeBonus: 20,
  ),
  Challenge(
    text: 'Erkläre dein Wort wie in einem 30-Sekunden-TikTok-Storytime!',
    difficulty: Difficulty.hard,
    categories: ['Abstrakt', 'Filme & Serien'],
    timeBonus: 25,
  ),
  Challenge(
    text: 'Du musst das Wort in einer anderen Sprache erklären!',
    difficulty: Difficulty.hard,
    categories: ['Länder & Städte', 'Abstrakt'],
    timeBonus: 35,
  ),
];

// Punkte-System
class PointsSystem {
  static const int basePoints = 10;
  static const int speedBonus = 5;
  static const int difficultyBonus = 15;
  static const int challengeBonus = 20;
  
  static int calculatePoints({
    required bool correct,
    required int timeLeft,
    required Difficulty difficulty,
    required bool challengeCompleted,
    required String category,
  }) {
    if (!correct) return 0;
    
    int points = basePoints;
    
    // Speed bonus (mehr Zeit = mehr Punkte)
    points += (timeLeft ~/ 10) * speedBonus;
    
    // Difficulty bonus
    switch (difficulty) {
      case Difficulty.easy:
        points += 0;
        break;
      case Difficulty.medium:
        points += difficultyBonus;
        break;
      case Difficulty.hard:
        points += difficultyBonus * 2;
        break;
    }
    
    // Challenge completion bonus
    if (challengeCompleted) {
      points += challengeBonus;
    }
    
    return points;
  }
  
  static String getAward(int points, int correctGuesses, int fastestGuess) {
    if (points >= 100) return '🏆 Pantomime-Meister';
    if (correctGuesses >= 10) return '🎯 Präzisions-Schütze';
    if (fastestGuess <= 5) return '⚡ Blitz-Schnell';
    if (points >= 50) return '🥉 Bronze-Star';
    return '🎭 Pantomime-Anfänger';
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (temporär deaktiviert)
  // await Firebase.initializeApp();
  
  // Initialize services mit Fehlerbehandlung
  try {
    await PremiumService().initialize();
  } catch (e) {
    print('Fehler bei PremiumService Initialisierung: $e');
    // App trotzdem starten, auch wenn PremiumService fehlschlägt
  }
  
  try {
    await SettingsService().initialize();
  } catch (e) {
    print('Fehler bei SettingsService Initialisierung: $e');
  }
  
  try {
    await StatisticsService().initialize();
  } catch (e) {
    print('Fehler bei StatisticsService Initialisierung: $e');
  }
  
  // await AdService().initialize();
  
  runApp(const PantomimeApp());
}

class PantomimeApp extends StatefulWidget {
  const PantomimeApp({super.key});

  @override
  State<PantomimeApp> createState() => _PantomimeAppState();
}

class _PantomimeAppState extends State<PantomimeApp> {
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) => MaterialApp(
        title: 'Panto',
        theme: AppThemeManager.isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: const AppEntry(),
        debugShowCheckedModeBanner: false,
        showPerformanceOverlay: false,
        // Verhindere weißen Screen beim Start
        builder: (context, widget) {
          return Container(
            color: const Color(0xFF181A20), // Dunkler Hintergrund
            child: widget,
          );
        },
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
  static bool _splashShownOnce = false;
  bool _assetsLoaded = false;
  bool _preloadStarted = false;
  double _loadingProgress = 0.0;
  int _loadedAssets = 0;
  static const int _totalAssets = 7; // 4 Avatare + 3 Sounds

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_preloadStarted) {
      _preloadStarted = true;
      _preloadAssets();
    }
  }

  Future<void> _preloadAssets() async {
    try {
      // Preload Avatare mit Progress (optimiert)
      for (int i = 0; i < avatarAssets.length; i++) {
        try {
          // Verwende unawaited für nicht-blockierendes Preloading wo möglich
          await precacheImage(AssetImage(avatarAssets[i]), context);
          _loadedAssets++;
          if (mounted) {
            setState(() {
              _loadingProgress = _loadedAssets / _totalAssets;
            });
          }
        } catch (e) {
          print('Fehler beim Laden des Avatars ${avatarAssets[i]}: $e');
          // Weiter mit nächstem Asset
        }
      }
      
      // Preload Sounds mit Progress (parallel für bessere Performance)
      final List<String> soundAssets = [
        'assets/sounds/tick.mp3',
        'assets/sounds/tick_fast.mp3',
        'assets/sounds/alarm.mp3',
      ];
      
      // Lade Sounds parallel für schnellere Ladezeiten
      await Future.wait(
        soundAssets.map((sound) async {
          try {
            await rootBundle.load(sound);
            _loadedAssets++;
            if (mounted) {
              setState(() {
                _loadingProgress = _loadedAssets / _totalAssets;
              });
            }
          } catch (e) {
            print('Fehler beim Laden des Sounds $sound: $e');
          }
        }),
      );
      
      if (mounted) {
        setState(() {
          _assetsLoaded = true;
        });
      }
      
      if (!_splashShownOnce) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _showSplash = false;
              _splashShownOnce = true;
            });
          }
        });
      } else {
        if (mounted) {
          setState(() {
            _showSplash = false;
          });
        }
      }
    } catch (e, stackTrace) {
      print('Kritischer Fehler beim Laden der Assets: $e');
      print('Stack Trace: $stackTrace');
      // App trotzdem starten, auch wenn Assets nicht geladen werden konnten
      if (mounted) {
        setState(() {
          _assetsLoaded = true;
          _showSplash = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_assetsLoaded) {
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Moderner Loading-Screen mit Progress
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.tealAccent.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: _loadingProgress,
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.tealAccent),
                    ),
                    ClipOval(
                      child: Image.asset(
                        'assets/avatars/mime0.jpg',
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Lade Assets... ${(_loadingProgress * 100).toInt()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: _loadingProgress,
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.tealAccent),
              ),
            ],
          ),
        ),
      );
    }
    
    if (_showSplash) {
      return SplashScreen(onFinish: () {});
    } else {
      return MainMenu(
        onModeSelected: () {
          // Diese Funktion wird nicht mehr verwendet
        },
      );
    }
  }
}

// Modernes Swipe-Menü mit PageView
class MainMenu extends StatefulWidget {
  final VoidCallback onModeSelected;
  
  const MainMenu({
    Key? key, 
    required this.onModeSelected,
  }) : super(key: key);

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  late PageController _pageController;
  int _currentPage = 0;

  Future<void> _shareApp() async {
    const shareText = '🎭 Panto – das Partyspiel mit Charade-Master & Wavelength!\n'
        'Hol dir die App und starte eure nächste TikTok-Runde: https://panto.app.link/invite';
    await Share.share(shareText, subject: 'Lass uns Panto spielen!');
  }

  final List<GameCard> _games = [
    GameCard(
      title: 'Pantomime',
      subtitle: 'Klassisches Pantomime-Spiel',
      avatarAsset: 'assets/avatars/mime0.jpg', // Pantomime-Figur
      backgroundImageAsset: 'assets/game_modes/pantomime_challenge_bg.jpg', // Hintergrundbild
      color: Colors.tealAccent,
      gradient: [Colors.tealAccent, Colors.cyanAccent],
      onTap: null, // Wird später gesetzt
    ),
    GameCard(
      title: 'Charade-Master',
      subtitle: 'Pantomime, Zeichnen, Geräusche – ein Mix aus fünf Runden',
      avatarAsset: 'assets/avatars/mime1.jpg', // Pantomime-Figur
      backgroundImageAsset: 'assets/game_modes/charade_master_bg.jpg', // Hintergrundbild
      color: Colors.purpleAccent,
      gradient: [Colors.purpleAccent, Colors.deepPurpleAccent],
      onTap: null, // Wird später gesetzt
    ),
    GameCard(
      title: 'Wavelength',
      subtitle: 'Rate zwischen den Extremen',
      avatarAsset: 'assets/avatars/mime2.jpg', // Pantomime-Figur
      backgroundImageAsset: 'assets/game_modes/wavelength_bg.jpg', // Hintergrundbild
      color: Colors.indigoAccent,
      gradient: [Colors.indigoAccent, Colors.purpleAccent],
      onTap: null, // Wird später gesetzt
    ),
    GameCard(
      title: 'Coming Soon',
      subtitle: 'Weitere Spiele in Entwicklung',
      avatarAsset: null, // Kein Icon für Coming Soon
      backgroundImageAsset: null, // Kein Hintergrundbild
      color: Colors.orangeAccent,
      gradient: [Colors.orangeAccent, Colors.deepOrangeAccent],
      onTap: null, // Wird später gesetzt
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Optimierte PageController für smooth swipes
    _pageController = PageController(
      viewportFraction: 0.85,
      initialPage: 0,
    );
    
    // Preload Game Mode Hintergrundbilder für smoother Performance
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preloadGameModeImages();
    });
    
    // Setze die onTap Funktionen
    _games[0].onTap = () {
      VibrationHelper.selectionClick();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const GameModeSelectionPage()),
      );
    };
    _games[1].onTap = () {
      VibrationHelper.selectionClick();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CharadeMasterGame()),
      );
    };
    _games[2].onTap = () {
      VibrationHelper.selectionClick();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const WavelengthGame()),
      );
    };
    _games[3].onTap = () {
      VibrationHelper.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Weitere Spiele kommen bald! 🎮'),
          backgroundColor: Colors.orange,
        ),
      );
    };
  }

  // Preload Game Mode Hintergrundbilder
  Future<void> _preloadGameModeImages() async {
    if (!mounted) return;
    
    for (final game in _games) {
      if (game.backgroundImageAsset != null) {
        try {
          final imageProvider = AssetImage(game.backgroundImageAsset!);
          precacheImage(imageProvider, context);
        } catch (e) {
          // Ignore errors, continue with next image
        }
      }
      if (game.avatarAsset != null) {
        try {
          final imageProvider = AssetImage(game.avatarAsset!);
          precacheImage(imageProvider, context);
        } catch (e) {
          // Ignore errors, continue with next image
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.share, color: AppTheme.primaryColor),
            onPressed: _shareApp,
            tooltip: 'Freunde einladen',
          ),
          IconButton(
            icon: Icon(Icons.settings, color: AppTheme.primaryColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            tooltip: 'Einstellungen',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header mit Titel
          Container(
            padding: const EdgeInsets.all(32),
            child: const _AnimatedTitle(),
          ),
          
          // Swipe-Bereich
          Expanded(
            child: Column(
              children: [
                // PageView für Spiele - Optimiert für smooth swipes
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(), // Smooth bounce effect
                    clipBehavior: Clip.none, // Vermeidet clipping während swipe
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: _games.length,
                    itemBuilder: (context, index) {
                      return RepaintBoundary(
                        child: _buildGameCard(_games[index], isWide),
                      );
                    },
                  ),
                ),
                
                // Page Indicator - Optimiert mit AnimatedSwitcher
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Row(
                      key: ValueKey(_currentPage),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_games.length, (index) {
                        final isActive = _currentPage == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          width: isActive ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: isActive 
                                ? _games[index].color 
                                : Colors.grey.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                
                // Swipe-Hinweis
                Container(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.swipe_left,
                        color: AppTheme.secondaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Swipe für mehr Spiele',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.swipe_right,
                        color: AppTheme.secondaryColor,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(GameCard game, bool isWide) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: GestureDetector(
        onTap: game.onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: game.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: game.color.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Hintergrundbild (große Pantomime-Figur) - nimmt 60-70% des Bildes ein
              if (game.backgroundImageAsset != null)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        // Bild leicht nach rechts/unten versetzt für bessere Komposition
                        Positioned(
                          right: -20,
                          bottom: -30,
                          left: -20,
                          top: -20,
                          child: Image.asset(
                            game.backgroundImageAsset!,
                            fit: BoxFit.cover,
                            alignment: Alignment.centerRight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Gradient-Overlay für bessere Lesbarkeit des Textes (nur oben links)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        game.gradient[0].withOpacity(0.5),
                        game.gradient[1].withOpacity(0.3),
                        Colors.transparent,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.centerRight,
                      stops: const [0.0, 0.3, 0.7],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              
              // Zusätzlicher dunkler Overlay unten rechts für bessere Lesbarkeit
              if (game.backgroundImageAsset != null)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.2),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              
              // Hauptinhalt
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar/Icon nur anzeigen wenn kein Hintergrundbild vorhanden
                    if (game.backgroundImageAsset == null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: game.avatarAsset != null
                          ? ClipOval(
                              child: Image.asset(
                                game.avatarAsset!,
                                width: isWide ? 80 : 64,
                                height: isWide ? 80 : 64,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Icon(
                              game.icon ?? Icons.games,
                              size: isWide ? 60 : 48,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    
                    // Titel
                    Text(
                      game.title,
                      style: GoogleFonts.poppins(
                        fontSize: isWide ? 28 : 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Untertitel
                    Text(
                      game.subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: isWide ? 16 : 14,
                        color: Colors.white.withOpacity(0.9),
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Play Button
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Spielen',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// Datenklasse für Spiel-Karten
class GameCard {
  final String title;
  final String subtitle;
  final IconData? icon; // Optional, falls Avatar verwendet wird
  final String? avatarAsset; // Optional: Pfad zu Avatar-Bild
  final String? backgroundImageAsset; // Optional: Pfad zu Hintergrundbild (große Pantomime-Figur)
  final Color color;
  final List<Color> gradient;
  VoidCallback? onTap;

  GameCard({
    required this.title,
    required this.subtitle,
    this.icon,
    this.avatarAsset,
    this.backgroundImageAsset,
    required this.color,
    required this.gradient,
    this.onTap,
  });
}

// Vereinfachter Title ohne Animationen
class _AnimatedTitle extends StatelessWidget {
  const _AnimatedTitle();

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.theater_comedy, color: Colors.tealAccent, size: isWide ? 36 : 44),
        const SizedBox(width: 14),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Panto Pro',
              style: GoogleFonts.poppins(
                fontSize: isWide ? 44 : 38,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.2,
                color: Colors.white, // Weiße Schriftfarbe
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Neue Seite für die Spielmodus-Auswahl
class GameModeSelectionPage extends StatelessWidget {
  const GameModeSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Pantomime',
          style: GoogleFonts.poppins(
            fontSize: isWide ? 24 : 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.home, color: AppTheme.primaryColor),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            tooltip: 'Zur Hauptseite',
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: EdgeInsets.symmetric(horizontal: isWide ? 0 : 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon und Titel
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.tealAccent.withOpacity(0.1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.tealAccent.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.celebration,
                  size: isWide ? 80 : 60,
                  color: Colors.tealAccent,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Wähle deinen Spielmodus',
                style: GoogleFonts.poppins(
                  fontSize: isWide ? 32 : 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Klassisch oder im Team - du entscheidest!',
                style: GoogleFonts.poppins(
                  fontSize: isWide ? 16 : 14,
                  color: AppTheme.secondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // Classic Mode Button
              _buildModeButton(
                context: context,
                isWide: isWide,
                title: 'Classic Mode',
                subtitle: 'Einfaches Pantomime-Spiel\nEinzelspieler oder Multiplayer mit Challenge Cards',
                icon: Icons.person,
                color: Colors.tealAccent,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SplashHomePage()),
                  );
                },
              ),
              
              const SizedBox(height: 24),
              
              // Team Battle Mode Button
              _buildModeButton(
                context: context,
                isWide: isWide,
                title: 'Team Battle Mode',
                subtitle: 'Spiele im Team gegen andere Teams\n2-4 Teams, 2-6 Spieler pro Team',
                icon: Icons.group,
                color: Colors.orangeAccent,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TeamBattleMode()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton({
    required BuildContext context,
    required bool isWide,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: isWide ? 100 : 80,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 12,
          shadowColor: color.withOpacity(0.6),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: isWide ? 32 : 28, color: Colors.black),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: isWide ? 16 : 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: isWide ? 12 : 10,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: isWide ? 20 : 18,
              color: Colors.black87,
            ),
          ],
        ),
      ),
    );
  }
}

// Charade-Master Game - Erweiterte Pantomime mit verschiedenen Darstellungsarten
class CharadeMasterGame extends StatefulWidget {
  const CharadeMasterGame({super.key});

  @override
  State<CharadeMasterGame> createState() => _CharadeMasterGameState();
}

class _CharadeMasterGameState extends State<CharadeMasterGame> {
  final List<PlayerData> _players = [];
  List<String> _selectedCategories = ['Alltag'];
  int? _selectedTimerSeconds;
  bool _showRules = false;
  bool _isPaused = false;
  bool _showPoints = true;
  bool _hapticFeedback = true;
  
  @override
  void initState() {
    super.initState();
    // Lade Einstellungen aus SettingsService
    _selectedTimerSeconds = _settingsService.timerSeconds;
    _roundSeconds = _settingsService.timerSeconds;
    _hapticFeedback = _settingsService.vibrationEnabled;
    // Starte mit 3 Spielern
    for (int i = 0; i < 3; i++) {
      _addPlayer();
    }
  }
  
  // Classic Mode Einstellungen
  int _roundSeconds = 60; // Wird aus Settings geladen
  int _numberOfRounds = 1; // Anzahl der Runden für Classic Mode
  
  // Charade-Master spezifische Variablen
  List<CharadeMode> _selectedModes = [CharadeMode.pantomime];
  bool _randomModeSelection = true;
  int _selectedRounds = 3; // Anzahl der Runden
  
  // Neuer Zeitmodus
  bool _isTimeMode = false; // Zeitmodus aktiviert
  int _timeModeSeconds = 60; // Standard-Zeit für Zeitmodus
  Map<int, int> _playerWordsSolved = {}; // Anzahl gelöster Wörter pro Spieler
  Map<int, int> _playerWordsSkipped = {}; // Anzahl übersprungener Wörter pro Spieler
  
  // Avatar-Management
  List<String> availableAvatars = List.from(avatarAssets);
  final Random _random = Random();
  
  // Farben für Spieler
  static const List<Color> _cardColors = [
    Colors.tealAccent,
    Colors.orangeAccent,
    Colors.deepPurpleAccent,
    Colors.lightGreenAccent,
    Colors.pinkAccent,
    Colors.amberAccent,
    Colors.cyanAccent,
    Colors.limeAccent,
  ];
  
  void _addPlayer() {
    setState(() {
      if (availableAvatars.isNotEmpty) {
        final avatarIndex = _random.nextInt(availableAvatars.length);
        final avatar = availableAvatars.removeAt(avatarIndex);
        final color = _cardColors[_random.nextInt(_cardColors.length)];
        final controller = TextEditingController();
        
        _players.add(PlayerData(
          name: 'Spieler ${_players.length + 1}',
          avatar: avatar,
          color: color,
          controller: controller,
        ));
      } else {
        // Wenn alle Avatare verwendet wurden, verwende einen zufälligen Avatar
        final avatar = avatarAssets[_random.nextInt(avatarAssets.length)];
        final color = _cardColors[_random.nextInt(_cardColors.length)];
        final controller = TextEditingController();
        
        _players.add(PlayerData(
          name: 'Spieler ${_players.length + 1}',
          avatar: avatar,
          color: color,
          controller: controller,
        ));
      }
    });
  }

  void _removePlayer(int index) {
    setState(() {
      // Avatar wieder zur verfügbaren Liste hinzufügen
      final removedPlayer = _players[index];
      availableAvatars.add(removedPlayer.avatar);
      
      _players[index].controller.dispose();
      _players.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: true, // Automatischer Zurück-Button
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Charade-Master',
          style: GoogleFonts.poppins(
            fontSize: isWide ? 24 : 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        centerTitle: true,
        actions: [],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header mit Icon
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.purpleAccent.withOpacity(0.1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.theater_comedy,
                  size: isWide ? 80 : 60,
                  color: Colors.purpleAccent,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Spieler-Sektion
            _buildSectionTitle('Spieler', Icons.people),
            const SizedBox(height: 16),
            _buildPlayersSection(),
            const SizedBox(height: 24),
            
            // Zeitmodus-Sektion
            _buildSectionTitle('Spielmodus', Icons.timer),
            const SizedBox(height: 16),
            _buildGameModeSection(),
            const SizedBox(height: 24),
            
            // Darstellungsarten-Sektion
            _buildSectionTitle('Darstellungsarten', Icons.theater_comedy),
            const SizedBox(height: 16),
            _buildCharadeModesSection(),
            const SizedBox(height: 24),
            
            // Kategorien-Sektion
            _buildSectionTitle('Kategorien', Icons.category),
            const SizedBox(height: 16),
            _buildCategoriesSection(),
            const SizedBox(height: 24),
            
            // Runden-Sektion
            _buildSectionTitle('Runden', Icons.repeat),
            const SizedBox(height: 16),
            _buildRoundsSection(),
            const SizedBox(height: 24),
            
            // Timer-Sektion
            _buildSectionTitle('Timer', Icons.timer),
            const SizedBox(height: 16),
            _buildTimerSection(),
            const SizedBox(height: 32),
            
            // Start-Button
            _buildStartButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.purpleAccent, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildGameModeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.timer,
              color: AppTheme.primaryColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Spielmodus wählen',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        // Zeitmodus entfernt - verwende "Unbegrenzt" in den Zeiteinstellungen
        
        // Zeitmodus-Einstellungen entfernt
        
        // Spielmodus-Einstellungen
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.repeat,
                  color: Colors.green,
                  size: 24,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Klassischer Modus',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Spiele mehrere Runden mit Punktezählung',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPlayersSection() {
    return Column(
      children: [
        ..._players.asMap().entries.map((entry) {
          final index = entry.key;
          final player = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: player.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: player.color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: AssetImage(player.avatar),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: player.controller,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primaryColor,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Spielername',
                      hintStyle: TextStyle(color: AppTheme.secondaryColor),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                if (_players.length > 2)
                  IconButton(
                    icon: Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () => _removePlayer(index),
                  ),
              ],
            ),
          );
        }).toList(),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _addPlayer,
          icon: Icon(Icons.add, color: Colors.white),
          label: Text('Spieler hinzufügen'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purpleAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildCharadeModesSection() {
    return Column(
      children: [
        // Zufällige Auswahl Toggle
        SwitchListTile(
          title: Text(
            'Zufällige Darstellungsart',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            'Bei jedem Wort wird zufällig eine Darstellungsart gewählt',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          value: _randomModeSelection,
          onChanged: (value) {
            setState(() {
              _randomModeSelection = value;
              if (value) {
                _selectedModes = [CharadeMode.pantomime];
              }
            });
          },
          activeColor: Colors.purpleAccent,
        ),
        const SizedBox(height: 16),
        
        // Darstellungsarten-Auswahl
        if (!_randomModeSelection) ...[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: CharadeMode.values.map((mode) {
              final isSelected = _selectedModes.contains(mode);
              return FilterChip(
                label: Text(mode.displayName),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedModes.add(mode);
                    } else if (_selectedModes.length > 1) {
                      _selectedModes.remove(mode);
                    }
                  });
                },
                selectedColor: Colors.purpleAccent.withOpacity(0.3),
                checkmarkColor: Colors.purpleAccent,
                backgroundColor: Colors.grey.withOpacity(0.1),
                labelStyle: GoogleFonts.poppins(
                  color: isSelected ? Colors.purpleAccent : AppTheme.primaryColor,
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildCategoriesSection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: categoryDesigns.map((category) {
        final isSelected = _selectedCategories.contains(category.name);
        return FilterChip(
          label: Text(category.name),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedCategories.add(category.name);
              } else if (_selectedCategories.length > 1) {
                _selectedCategories.remove(category.name);
              }
            });
          },
          selectedColor: category.primaryColor.withOpacity(0.3),
          checkmarkColor: category.primaryColor,
          backgroundColor: Colors.grey.withOpacity(0.1),
          labelStyle: GoogleFonts.poppins(
            color: isSelected ? category.primaryColor : AppTheme.primaryColor,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRoundsSection() {
    return Column(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [1, 2, 3, 5, 10].map((rounds) {
            final isSelected = _selectedRounds == rounds;
            return FilterChip(
              label: Text('$rounds Runden'),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedRounds = selected ? rounds : _selectedRounds;
                });
              },
              selectedColor: Colors.purpleAccent.withOpacity(0.3),
              checkmarkColor: Colors.purpleAccent,
              backgroundColor: Colors.grey.withOpacity(0.1),
              labelStyle: GoogleFonts.poppins(
                color: isSelected ? Colors.purpleAccent : AppTheme.primaryColor,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(
          'Jeder Spieler hat $_selectedRounds Runden Zeit, so viele Wörter wie möglich zu erraten',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppTheme.secondaryColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTimerSection() {
    return Column(
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [30, 45, 60, 90, 120].map((seconds) {
            final isSelected = _selectedTimerSeconds == seconds;
            return FilterChip(
              label: Text('${seconds}s'),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedTimerSeconds = selected ? seconds : null;
                });
              },
              selectedColor: Colors.purpleAccent.withOpacity(0.3),
              checkmarkColor: Colors.purpleAccent,
              backgroundColor: Colors.grey.withOpacity(0.1),
              labelStyle: GoogleFonts.poppins(
                color: isSelected ? Colors.purpleAccent : AppTheme.primaryColor,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }


  Widget _buildStartButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CharadeGamePage(
                players: _players,
                selectedCategories: _selectedCategories,
                timerSeconds: _isTimeMode ? _timeModeSeconds : (_selectedTimerSeconds ?? _settingsService.timerSeconds),
                selectedModes: _randomModeSelection ? CharadeMode.values.toList() : _selectedModes,
                randomModeSelection: _randomModeSelection,
                totalRounds: _isTimeMode ? 1 : _selectedRounds,
                isTimeMode: _isTimeMode, // Neuer Parameter für Zeitmodus
                challengesEnabled: false, // Challenge Cards nicht im Charade-Master
              ),
            ),
          );
        },
        icon: Icon(Icons.play_arrow, size: 28),
        label: Text(
          _isTimeMode ? 'Zeitmodus starten' : 'Charade-Master starten',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isTimeMode ? Colors.blue : Colors.purpleAccent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final player in _players) {
      player.controller.dispose();
    }
    super.dispose();
  }
}

// Enum für verschiedene Darstellungsarten
enum CharadeMode {
  pantomime('Pantomime', Icons.accessibility, 'Stelle das Wort nur mit Gesten dar'),
  drawing('Zeichnen', Icons.brush, 'Zeichne das Wort'),
  describe('Beschreiben', Icons.chat, 'Beschreibe das Wort ohne es zu nennen'),
  sound('Geräusche', Icons.volume_up, 'Mache Geräusche für das Wort');

  const CharadeMode(this.displayName, this.icon, this.description);
  final String displayName;
  final IconData icon;
  final String description;
}

// Statische Listen für Charade-Master
const List<Color> _cardColors = [
  Colors.tealAccent,
  Colors.orangeAccent,
  Colors.deepPurpleAccent,
  Colors.lightGreenAccent,
  Colors.pinkAccent,
  Colors.amberAccent,
  Colors.cyanAccent,
  Colors.limeAccent,
];

// Das eigentliche Charade-Master Spiel
class CharadeGamePage extends StatefulWidget {
  final List<PlayerData> players;
  final List<String> selectedCategories;
  final int timerSeconds;
  final List<CharadeMode> selectedModes;
  final bool randomModeSelection;
  final int totalRounds;
  final bool isTimeMode; // Neuer Parameter für Zeitmodus
  final bool challengesEnabled; // Challenge Cards aktivieren

  const CharadeGamePage({
    super.key,
    required this.players,
    required this.selectedCategories,
    required this.timerSeconds,
    required this.selectedModes,
    required this.randomModeSelection,
    required this.totalRounds,
    this.isTimeMode = false, // Standard: klassischer Modus
    this.challengesEnabled = false, // Standard: Challenge Cards deaktiviert
  });

  @override
  State<CharadeGamePage> createState() => _CharadeGamePageState();
}

class _CharadeGamePageState extends State<CharadeGamePage> with TickerProviderStateMixin {
  late AnimationController _timerController;
  late AnimationController _cardController;
  late AnimationController _flipController;
  
  Timer? _timer;
  int _currentTime = 0;
  int _currentPlayerIndex = 0;
  int _currentRound = 1;
  String _currentWord = '';
  CharadeMode _currentMode = CharadeMode.pantomime;
  bool _isFlipped = false;
  bool _isPaused = false;
  bool _showAnswer = false;
  
  // Neues Speed-Round System
  late int _totalRounds; // Wird aus widget.totalRounds gesetzt
  Map<int, int> _playerScores = {}; // Spieler-Punkte
  bool _gameEnded = false;
  int _currentPlayerRound = 1; // Aktuelle Runde des Spielers
  bool _isPlayerTurn = true; // Ist der Spieler noch dran?
  
  // Zeitmodus-Variablen
  Map<int, int> _playerWordsSolved = {}; // Anzahl gelöster Wörter pro Spieler
  Map<int, int> _playerWordsSkipped = {}; // Anzahl übersprungener Wörter pro Spieler
  bool _isTimeMode = false; // Zeitmodus aktiviert
  int _currentPlayerTime = 0; // Aktuelle Zeit des Spielers
  
  final Random _random = Random();
  final List<String> _usedWords = [];
  
  // Countdown-Variablen
  bool _showCountdown = true;
  int _countdownNumber = 3;
  Timer? _countdownTimer;
  List<PlayerData> _shuffledPlayers = []; // Randomisierte Spielerliste
  
  // Next Player Screen (wie im Classic Mode)
  bool _showNextPlayerScreen = false;
  
  @override
  void initState() {
    super.initState();
    _totalRounds = widget.totalRounds;
    _currentTime = widget.timerSeconds;
    _isTimeMode = widget.isTimeMode; // Zeitmodus setzen
    _currentPlayerTime = widget.timerSeconds;
    
    // Spieler-Reihenfolge randomisieren
    _shuffledPlayers = List.from(widget.players)..shuffle();
    _currentPlayerIndex = 0; // Beginne bei 0 nach dem Shuffle
    
    // Zeitmodus: Spieler-Statistiken initialisieren
    if (_isTimeMode) {
      for (int i = 0; i < widget.players.length; i++) {
        _playerWordsSolved[i] = 0;
        _playerWordsSkipped[i] = 0;
      }
    }
    
    _timerController = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.timerSeconds),
    );
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    
    // Starte Countdown
    _startCountdown();
  }
  
  void _startCountdown() {
    _countdownNumber = 3;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdownNumber > 1) {
            _countdownNumber--;
          } else {
            _countdownTimer?.cancel();
            _showCountdown = false;
            if (!_isTimeMode) {
              _startNewRound();
            } else {
              _currentPlayerTime = widget.timerSeconds;
              _startNewPlayerTurnTimeMode();
            }
          }
        });
      }
    });
  }

  void _startNewRound() {
    _showCountdown = false; // Countdown ist fertig, starte Spiel
    setState(() {
      _currentWord = _getRandomWord();
      _currentMode = widget.randomModeSelection 
          ? widget.selectedModes[_random.nextInt(widget.selectedModes.length)]
          : widget.selectedModes[_currentRound % widget.selectedModes.length];
      _currentTime = widget.timerSeconds;
      _isFlipped = false;
      _showAnswer = false;
    });
    
    // Timer nur beim ersten Wort des Spielers starten
    if (_currentPlayerRound == 1) {
      _timerController.reset();
      _timerController.forward();
      _startTimer();
    }
  }

  String _getRandomWord() {
    final allWords = <String>[];
    for (final category in widget.selectedCategories) {
      final categoryWords = _getWordsForCategory(category);
      allWords.addAll(categoryWords);
    }
    
    final availableWords = allWords.where((word) => !_usedWords.contains(word)).toList();
    if (availableWords.isEmpty) {
      _usedWords.clear();
      return allWords[_random.nextInt(allWords.length)];
    }
    
    final word = availableWords[_random.nextInt(availableWords.length)];
    _usedWords.add(word);
    return word;
  }

  List<String> _getWordsForCategory(String category) {
    // Erweiterte Wortlisten: Von EINFACH bis SCHWER, große Vielfalt für alle Spielniveaus
    switch (category) {
      case 'Alltag':
        return [
          // EINFACH (für jeden verständlich) - ERWEITERT
          'Essen', 'Schlafen', 'Lesen', 'Fernsehen', 'Telefonieren', 'Gehen', 'Laufen', 'Sitzen', 'Stehen', 'Lachen',
          'Kochen', 'Waschen', 'Zähne putzen', 'Duschen', 'Frühstücken', 'Einkaufen', 'Auto fahren', 'Musik hören', 'Tanzen', 'Sport machen',
          'Spazieren', 'Joggen', 'Frühstück', 'Mittagessen', 'Abendessen', 'Aufwachen', 'Einschlafen', 'Arbeiten', 'Lernen', 'Schreiben',
          'Zeitung lesen', 'Kaffee trinken', 'Tee trinken', 'Wasser trinken', 'Zähneputzen', 'Haare waschen', 'Rasieren', 'Anziehen', 'Ausziehen', 'Schuhe anziehen',
          'Tür öffnen', 'Tür schließen', 'Fenster öffnen', 'Licht anmachen', 'Licht ausmachen', 'Radio hören', 'Zeitung lesen', 'Brief schreiben', 'E-Mail schreiben', 'Nachrichten schicken',
          // NOCH EINFACHER - für Kinder und Anfänger
          'Hallo', 'Tschüss', 'Winken', 'Klatschen', 'Springen', 'Hüpfen', 'Drehen', 'Winken', 'Nicken', 'Schütteln',
          'Trinken', 'Schmecken', 'Riechen', 'Hören', 'Sehen', 'Fühlen', 'Berühren', 'Halten', 'Legen', 'Nehmen',
          'Geben', 'Zeigen', 'Suchen', 'Finden', 'Öffnen', 'Schließen', 'Aufstehen', 'Hinsetzen', 'Hinlegen', 'Aufwachen',
          'Gähnen', 'Strecken', 'Dehnen', 'Bücken', 'Heben', 'Tragen', 'Werfen', 'Fangen', 'Schieben', 'Ziehen',
          'Stoppen', 'Starten', 'Beginnen', 'Aufhören', 'Warten', 'Eilen', 'Langsam', 'Schnell', 'Laut', 'Leise',
          // WEITERE EINFACHE - sehr gängig
          'Winken', 'Klopfen', 'Zählen', 'Sprechen', 'Schreien', 'Flüstern', 'Singen', 'Pfeifen', 'Summen', 'Brüllen',
          'Blinken', 'Zwinkern', 'Starren', 'Schauen', 'Blicken', 'Gucken', 'Beobachten', 'Zusehen', 'Ansehen', 'Anschauen',
          'Küssen', 'Umarmen', 'Drücken', 'Schütteln', 'Streichen', 'Tätscheln', 'Klopfen', 'Pochen', 'Tippen', 'Berühren',
          'Kratzen', 'Reiben', 'Wischen', 'Putzen', 'Säubern', 'Reinigen', 'Waschen', 'Trocknen', 'Bügeln', 'Falten',
          'Packen', 'Auspacken', 'Einpacken', 'Verpacken', 'Wegpacken', 'Aufräumen', 'Sortieren', 'Ordnen', 'Organisieren', 'Stapeln',
          // MITTEL (leicht umsetzbar)
          'Kaffeemaschine reparieren', 'Regenschirm umdrehen', 'Schlüsselbund sortieren', 'Kühlschrank abtauen', 'Bettlaken falten',
          'Kerze auspusten', 'Fahrradkette ölen', 'Blumen umtopfen', 'Paketband abrollen', 'Staubsaugerbeutel leeren',
          'Bügeleisen reinigen', 'Klingel reparieren', 'Fensterrahmen streichen', 'Mülltonne spülen', 'Lampenfassung wechseln',
          'Briefkasten leeren', 'Rasen mähen', 'Wäsche aufhängen', 'Kleidung bügeln', 'Schuhe putzen',
          'Bett machen', 'Tisch decken', 'Geschirr spülen', 'Küche aufräumen', 'Wohnzimmer aufräumen',
          'Staub wischen', 'Boden fegen', 'Boden wischen', 'Fenster putzen', 'Spiegel putzen',
          'Badezimmer putzen', 'Klo putzen', 'Waschbecken reinigen', 'Dusche putzen', 'Badewanne reinigen',
          'Wäsche waschen', 'Wäsche trocknen', 'Wäsche sortieren', 'Kleidung bügeln', 'Schuhe binden',
          'Koffer packen', 'Koffer auspacken', 'Tasche packen', 'Tasche leeren', 'Schublade aufräumen',
          'Regal sortieren', 'Bücher sortieren', 'Zeitschriften sortieren', 'Post sortieren', 'Rechnungen sortieren',
          'Pflanzen gießen', 'Blumen pflücken', 'Rasen mähen', 'Hecke schneiden', 'Laub harken',
          'Schnee schippen', 'Blätter zusammenrechen', 'Kompost umsetzen', 'Garten umgraben', 'Beete anlegen',
          // SCHWER (anspruchsvoll)
          'Computer programmieren', 'Regal aufbauen', 'Waschmaschine installieren', 'Steckdose anschließen', 'Wasserhahn reparieren',
          'Türschloss wechseln', 'Batterie laden', 'WLAN Router einrichten', 'Passwort zurücksetzen', 'Cloud Backup erstellen',
          'App installieren', 'Software updaten', 'Betriebssystem installieren', 'Festplatte formatieren', 'Virus entfernen',
          'Netzwerk einrichten', 'Drucker konfigurieren', 'Smartphone einrichten', 'Tablet konfigurieren', 'Smartwatch synchronisieren',
          'Steckdose montieren', 'Lampenfassung wechseln', 'Leuchtmittel wechseln', 'Schalter anschließen', 'Klingelanlage installieren',
          'Wasserhahn reparieren', 'Dichtung wechseln', 'Heizung entlüften', 'Klimaanlage warten', 'Staubsauger reparieren',
          'Möbel zusammenbauen', 'Regal montieren', 'Schrank aufbauen', 'Tisch reparieren', 'Stuhl reparieren',
          'Fahrrad reparieren', 'Reifen wechseln', 'Kette ölen', 'Bremsen nachstellen', 'Licht reparieren',
          'Auto waschen', 'Auto polieren', 'Reifen wechseln', 'Öl wechseln', 'Scheibenwischer wechseln',
          'Garage aufräumen', 'Keller aufräumen', 'Dachboden aufräumen', 'Schuppen aufräumen', 'Werkzeug sortieren',
          'Kabel organisieren', 'Stecker reparieren', 'Adapter kaufen', 'Ladegerät finden', 'USB-Stick formatieren'
        ];
      case 'Berufe':
        return [
          // EINFACH (allgemein bekannt) - ERWEITERT
          'Koch', 'Lehrer', 'Arzt', 'Polizist', 'Feuerwehrmann', 'Pilot', 'Krankenschwester', 'Bäcker', 'Maler', 'Friseur',
          'Verkäufer', 'Kellner', 'Taxifahrer', 'Bauarbeiter', 'Mechaniker', 'Gärtner', 'Postbote', 'Kassierer', 'Busfahrer', 'Pfleger',
          // NOCH EINFACHER - für Kinder
          'Mama', 'Papa', 'Oma', 'Opa', 'Kind', 'Baby', 'Freund', 'Freundin', 'Nachbar', 'Nachbarin',
          'Spieler', 'Sänger', 'Tänzer', 'Maler', 'Zeichner', 'Musiker', 'Sportler', 'Läufer', 'Schwimmer', 'Fahrer',
          // WEITERE GÄNGIGE BERUFE
          'Supermarkt', 'Kassiererin', 'Verkäuferin', 'Bäckerei', 'Friseursalon', 'Post', 'Bank', 'Apotheke', 'Büro', 'Fabrik',
          'Arbeiter', 'Chef', 'Kollege', 'Kundin', 'Patient', 'Schüler', 'Kindergarten', 'Kindergartenkind', 'Erzieher', 'Hausfrau',
          'Schüler', 'Student', 'Professor', 'Doktor', 'Sanitäter', 'Rettungssanitäter', 'Notarzt', 'Krankenpfleger', 'Krankenschwester', 'Hebamme',
          'Konditor', 'Metzger', 'Bäckerin', 'Köchin', 'Kellnerin', 'Verkäuferin', 'Kassiererin', 'Erzieherin', 'Tagesmutter', 'Kinderpfleger',
          'Florist', 'Floristin', 'Gärtnerin', 'Tierpfleger', 'Tierpflegerin', 'Veterinär', 'Tierarzt', 'Tierärztin', 'Jäger', 'Förster',
          // MITTEL (spezialisierter)
          'Archäologe', 'Astronaut', 'Balletttänzer', 'Chirurg', 'Dirigent', 'Fotograf', 'Geologe', 'Journalist', 'Kameramann', 'Klempner',
          'Kurier', 'Meteorologe', 'Schauspieler', 'Tierarzt', 'Übersetzer', 'Zahnarzt', 'Zoologe', 'Musiker', 'Anwalt', 'Ingenieur',
          'Architekt', 'Designer', 'Grafikdesigner', 'Webdesigner', 'UX Designer', 'UI Designer', 'Produktdesigner', 'Modedesigner', 'Innenarchitekt', 'Landschaftsarchitekt',
          'Schriftsteller', 'Autor', 'Journalist', 'Reporter', 'Redakteur', 'Lektor', 'Übersetzer', 'Dolmetscher', 'Fremdsprachenkorrespondent', 'Werbetexter',
          'Programmierer', 'Softwareentwickler', 'Webentwickler', 'App Entwickler', 'Systemadministrator', 'IT-Support', 'Datenbankadministrator', 'Netzwerkadministrator', 'Cybersicherheitsexperte', 'Ethical Hacker',
          'Marketing Manager', 'Vertriebsmitarbeiter', 'Account Manager', 'Projektmanager', 'Eventmanager', 'PR Manager', 'Social Media Manager', 'Content Manager', 'SEO Experte', 'Online Marketing Manager',
          'Finanzberater', 'Bankkaufmann', 'Investmentbanker', 'Versicherungsvertreter', 'Immobilienmakler', 'Steuerberater', 'Wirtschaftsprüfer', 'Buchhalter', 'Controller', 'CFO',
          'Personal Manager', 'Recruiter', 'Headhunter', 'Coach', 'Trainer', 'Berater', 'Unternehmensberater', 'Strategieberater', 'Change Manager', 'Organisationsentwickler',
          // SCHWER (anspruchsvoll)
          'Astrophysiker', 'Neurochirurg', 'Quantenphysiker', 'Biorobotics-Entwickler', 'Forensiker', 'Kryptograph', 'Epigenetiker',
          'Marinebiologe', 'Seismologe', 'Virologe', 'Pharmakologe', 'Ethnologe', 'Klimatologe', 'Astrobiologe', 'Psychoneurolinguist',
          'Nuklearingenieur', 'Biotechnologe', 'Gentechniker', 'Nanotechnologe', 'Materialwissenschaftler', 'Chemieingenieur', 'Umweltingenieur', 'Energietechniker', 'Mechatroniker', 'Robotikingenieur',
          'Neurobiologe', 'Kognitionswissenschaftler', 'Psychiater', 'Neurologe', 'Kardiologe', 'Onkologe', 'Immunologe', 'Endokrinologe', 'Hämatologe', 'Dermatologe',
          'Patentanwalt', 'Mediator', 'Richter', 'Staatsanwalt', 'Notar', 'Rechtsanwaltsfachangestellter', 'Rechtspfleger', 'Justizvollzugsbeamter', 'Gerichtsvollzieher', 'Betriebswirt',
          'Diplomat', 'Botschafter', 'Konsul', 'UN Delegierter', 'EU Kommissar', 'Parlamentarier', 'Minister', 'Bürgermeister', 'Landrat', 'Regierungspräsident'
        ];
      case 'Sportarten':
        return [
          // EINFACH (populär) - ERWEITERT
          'Fußball', 'Basketball', 'Tennis', 'Schwimmen', 'Laufen', 'Radfahren', 'Ski fahren', 'Tanzen', 'Joggen', 'Wandern',
          'Volleyball', 'Golf', 'Boxen', 'Reiten', 'Yoga', 'Fitness', 'Aerobic', 'Pilates', 'Badminton', 'Tischtennis',
          // NOCH EINFACHER - für Kinder
          'Ball', 'Werfen', 'Fangen', 'Kicken', 'Springen', 'Hüpfen', 'Rennen', 'Laufen', 'Gehen', 'Stehen',
          'Sitzen', 'Liegen', 'Klettern', 'Rutschen', 'Schaukeln', 'Fahrrad', 'Scooter', 'Roller', 'Schlitten', 'Schneemann',
          // WEITERE EINFACHE SPORTBEGRIFFE
          'Spiel', 'Gewinnen', 'Verlieren', 'Trainieren', 'Pause', 'Wiederholen', 'Bewegen', 'Dehnen', 'Aufwärmen', 'Cool-down',
          'Team', 'Mannschaft', 'Gruppe', 'Einzel', 'Partner', 'Gegner', 'Spielplatz', 'Halle', 'Platz', 'Feld',
          'Laufen', 'Sprint', 'Marathon', 'Halbmarathon', 'Ultra Marathon', 'Wandern', 'Bergsteigen', 'Klettern', 'Fahrradfahren', 'Mountainbiken',
          'Schwimmen', 'Brustschwimmen', 'Kraulen', 'Rückenschwimmen', 'Delfin', 'Wasserspringen', 'Synchronschwimmen', 'Wasserball', 'Tauchen', 'Schnorcheln',
          'Fußball', 'Handball', 'Basketball', 'Volleyball', 'Beachvolleyball', 'Tennis', 'Tischtennis', 'Badminton', 'Squash', 'Baseball',
          // MITTEL (spezifischer)
          'Baseball', 'Bogenschießen', 'Eishockey', 'Fechten', 'Handball', 'Judo', 'Klettern', 'Kung Fu', 'Leichtathletik', 'Rudern',
          'Squash', 'Surfen', 'Tauchen', 'Turnen', 'Windsurfen', 'Kajak', 'Karate', 'Kickboxen', 'Paragliding', 'Rugby',
          'Rugby', 'American Football', 'Australian Football', 'Gaelic Football', 'Hurling', 'Lacrosse', 'Polo', 'Eishockey', 'Floorball', 'Unihockey',
          'Fechten', 'Degen', 'Florett', 'Säbel', 'Bogenschießen', 'Bogensport', 'Bogenschießen', 'Bogensport', 'Ringen', 'Wrestling',
          'Boxen', 'Kickboxen', 'Muay Thai', 'Karate', 'Taekwondo', 'Judo', 'Aikido', 'Jiu-Jitsu', 'Brazilian Jiu-Jitsu', 'MMA',
          'Klettern', 'Bouldern', 'Eisklettern', 'Free Climbing', 'Alpinismus', 'Bergsteigen', 'Hochtouren', 'Eisklettern', 'Mixed Climbing', 'Dry Tooling',
          'Surfen', 'Windsurfen', 'Kitesurfen', 'Wellenreiten', 'Bodyboarding', 'Paddeln', 'Kajak', 'Kanufahren', 'Rafting', 'Stand Up Paddling',
          'Schwimmen', 'Triathlon', 'Duathlon', 'Aquathlon', 'Ironman', 'Half Ironman', 'Sprint Triathlon', 'Olympic Triathlon', 'Open Water Schwimmen', 'Meeresschwimmen',
          // SCHWER (exotisch/nischig)
          'Parkour', 'Bouldering', 'Ultimate Frisbee', 'Quidditch', 'Eisklettern', 'Free Running', 'Slacklining', 'Wing Chun',
          'Aikido', 'Capoeira', 'Krav Maga', 'Muay Thai', 'Pole Dancing', 'Trampolinturnen', 'Synchronschwimmen',
          'Zirkeltraining', 'Crossfit', 'Functional Training', 'HIIT', 'Tabata', 'Fartlek', 'Interval Training', 'Hügeltraining', 'Tempo-Lauf', 'Progression Run',
          'Skifahren', 'Snowboarden', 'Langlauf', 'Nordic Skating', 'Eislaufen', 'Eishockey', 'Curling', 'Eisstockschießen', 'Eisschnelllauf', 'Shorttrack',
          'Reiten', 'Dressur', 'Springreiten', 'Westernreiten', 'Voltigieren', 'Fahren', 'Distanzreiten', 'Rennreiten', 'Polo', 'Polocrosse',
          'Golf', 'Minigolf', 'Disc Golf', 'Footgolf', 'Speedgolf', 'Crossgolf', 'Golfen', 'Putting', 'Driving Range', 'Golfplatz',
          'Tanzsport', 'Standardtanz', 'Lateinamerikanischer Tanz', 'Ballett', 'Hip Hop', 'Breakdance', 'Salsa', 'Bachata', 'Tango', 'Swing',
          'Extremsport', 'Bungee Jumping', 'Skydiving', 'Base Jumping', 'Wingsuit Flying', 'Paragliding', 'Hang Gliding', 'Parasailing', 'Zorbing', 'Canyoning'
        ];
      case 'Tiere':
        return [
          // EINFACH (jeder kennt sie) - ERWEITERT
          'Hund', 'Katze', 'Vogel', 'Fisch', 'Maus', 'Hase', 'Pferd', 'Kuh', 'Schwein', 'Huhn',
          'Schaf', 'Ziege', 'Ente', 'Gans', 'Hahn', 'Kaninchen', 'Meerschweinchen', 'Hamster', 'Vogel', 'Papagei',
          // NOCH EINFACHER - für Kinder
          'Wauwau', 'Miau', 'Muh', 'Wau', 'Kikeriki', 'Quak', 'Mäh', 'Iah', 'Oink', 'Määh',
          'Biene', 'Fliege', 'Spinne', 'Wurm', 'Schnecke', 'Frosch', 'Ente', 'Gans', 'Hahn', 'Henne',
          // WEITERE GÄNGIGE TIERE
          'Esel', 'Ziege', 'Schaf', 'Schwein', 'Küken', 'Puten', 'Gänseküken', 'Entenküken', 'Lamm', 'Fohlen',
          'Schweinchen', 'Kätzchen', 'Welpe', 'Mäuschen', 'Häschen', 'Vögelchen', 'Fischlein', 'Bärchen', 'Löwchen', 'Tigerlein',
          'Hund', 'Welpe', 'Katze', 'Kätzchen', 'Vogel', 'Wellensittich', 'Kanarienvogel', 'Fisch', 'Goldfisch', 'Koi',
          'Hamster', 'Meerschweinchen', 'Kaninchen', 'Hase', 'Maus', 'Ratte', 'Chinchilla', 'Degu', 'Streifenhörnchen', 'Rennmaus',
          'Pferd', 'Pony', 'Esel', 'Maultier', 'Kuh', 'Rind', 'Ochse', 'Bulle', 'Kalb', 'Büffel',
          'Schwein', 'Sau', 'Eber', 'Ferkel', 'Schaf', 'Lamm', 'Widder', 'Ziege', 'Geiß', 'Bock',
          // MITTEL (bekannt aber spezifischer)
          'Delfin', 'Eichhörnchen', 'Flamingo', 'Gepard', 'Igel', 'Jaguar', 'Koala', 'Löwe', 'Tiger', 'Affe',
          'Panda', 'Zebra', 'Elefant', 'Giraffe', 'Nashorn', 'Hippopotamus', 'Krokodil', 'Schlange', 'Bär', 'Wolf',
          'Löwe', 'Löwin', 'Tiger', 'Tigerin', 'Leopard', 'Jaguar', 'Gepard', 'Puma', 'Panther', 'Luchs',
          'Bär', 'Braunbär', 'Schwarzbär', 'Eisbär', 'Panda', 'Waschbär', 'Koala', 'Känguru', 'Wallaby', 'Wombat',
          'Elefant', 'Afrikanischer Elefant', 'Asiatischer Elefant', 'Nashorn', 'Nilpferd', 'Flusspferd', 'Giraffe', 'Okapi', 'Zebra', 'Pferdantilope',
          'Affe', 'Schimpanse', 'Gorilla', 'Orang-Utan', 'Makak', 'Meerkatze', 'Kapuzineraffe', 'Klammeraffe', 'Spider Monkey', 'Howler Affe',
          'Wolf', 'Fuchs', 'Kojote', 'Schakal', 'Hyäne', 'Dingo', 'Wildhund', 'Luchs', 'Rotluchs', 'Schneeleopard',
          'Delfin', 'Orca', 'Wal', 'Buckelwal', 'Blauwal', 'Schwertwal', 'Tümmler', 'Schweinswal', 'Beluga', 'Narwal',
          'Hai', 'Weißer Hai', 'Hammerhai', 'Tigerhai', 'Rochen', 'Manta Rochen', 'Stachelrochen', 'Adlerrochen', 'Stechrochen', 'Riffhai',
          // SCHWER (seltener/komplexer)
          'Ameisenbär', 'Chamäleon', 'Lemur', 'Mantis', 'Oktopus', 'Quokka', 'Rochen', 'Seepferdchen', 'Tapir', 'Uhu',
          'Vogelspinne', 'Walross', 'Yak', 'Xenopus', 'Platypus', 'Aye-Aye', 'Tarsier', 'Fossa', 'Okapi', 'Numbat',
          'Vogelspinne', 'Rote Chile Vogelspinne', 'Mexikanische Rotknie Vogelspinne', 'Tarantel', 'Skorpion', 'Vogelspinne', 'Springspinne', 'Wolfsspinne', 'Kreuzspinne', 'Gartenkreuzspinne',
          'Schlange', 'Kobra', 'Python', 'Boa', 'Viper', 'Klapperschlange', 'Mamba', 'Taipan', 'Tigerotter', 'Ringelnatter',
          'Echse', 'Gecko', 'Leguan', 'Warane', 'Agame', 'Chamäleon', 'Skink', 'Bartagame', 'Anolis', 'Gila Monster',
          'Amphibien', 'Frosch', 'Kröt', 'Salamander', 'Molch', 'Axolotl', 'Unke', 'Laubfrosch', 'Pfeilgiftfrosch', 'Schwertschwanzmolch',
          'Vögel', 'Adler', 'Falke', 'Bussard', 'Milan', 'Bussard', 'Geier', 'Krähe', 'Rabe', 'Elster',
          'Eule', 'Uhu', 'Kauz', 'Steinkauz', 'Waldkauz', 'Schleiereule', 'Schneeeule', 'Zwergohreule', 'Raufußkauz', 'Sperlingskauz',
          'Meeresvögel', 'Möwe', 'Seeschwalbe', 'Pelikan', 'Kormoran', 'Reiher', 'Storch', 'Flamingo', 'Pinguin', 'Albatros',
          'Insekten', 'Biene', 'Wespe', 'Hornisse', 'Ameise', 'Termite', 'Käfer', 'Marienkäfer', 'Maikäfer', 'Rüsselkäfer',
          'Schmetterling', 'Motte', 'Libelle', 'Heuschrecke', 'Grille', 'Zikade', 'Floh', 'Laus', 'Wanze', 'Wanze',
          'Spinnentiere', 'Spinne', 'Milbe', 'Zecke', 'Skorpion', 'Vogelspinne', 'Springspinne', 'Wolfsspinne', 'Kreuzspinne', 'Gartenkreuzspinne',
          'Meerestiere', 'Seestern', 'Seeigel', 'Seegurke', 'Koralle', 'Anemone', 'Qualle', 'Seeschnecke', 'Muschel', 'Austern',
          'Krebstiere', 'Krabbe', 'Hummer', 'Garnele', 'Krebs', 'Flusskrebs', 'Taschenkrebs', 'Einsiedlerkrebs', 'Assel', 'Meeresassel'
        ];
      case 'Filme & Serien':
        return [
          // EINFACH (Blockbuster/Jedermann bekannt)
          'Titanic', 'Star Wars', 'Harry Potter', 'Der König der Löwen', 'Findet Nemo', 'Shrek', 'Toy Story', 'Frozen', 'Die Eiskönigin',
          'Jurassic Park', 'Indiana Jones', 'James Bond', 'Batman', 'Superman', 'Spiderman', 'Iron Man', 'Der Herr der Ringe', 'Avatar',
          // MITTEL (populär)
          'Inception', 'Matrix', 'Pulp Fiction', 'Forrest Gump', 'The Godfather', 'E.T.', 'Ghostbusters', 'Rocky', 'Back to the Future',
          'Dirty Dancing', 'La La Land', 'Casino Royale', 'Kill Bill', 'Ocean\'s Eleven', 'V for Vendetta', 'Wonder Woman', 'X-Men',
          'Up', 'Wall-E', 'Ratatouille', 'The Incredibles',
          // SCHWER (Nische/Indie/Alt)
          'Memento', 'The Prestige', 'Fight Club', 'Donnie Darko', 'Eternal Sunshine', 'Amélie', 'Pan\'s Labyrinth', 'Parasite',
          'Oldboy', 'Drive', 'Her', 'Ex Machina', 'Arrival', 'Blade Runner', 'The Shining', 'Psycho', 'Citizen Kane',
          'Breaking Bad', 'Game of Thrones', 'Stranger Things', 'The Crown', 'Chernobyl', 'Band of Brothers'
        ];
      case 'Promis':
        return [
          // EINFACH (weltbekannt)
          'Albert Einstein', 'Marilyn Monroe', 'Elvis Presley', 'Michael Jackson', 'Steve Jobs', 'Muhammad Ali', 'Einstein', 'Da Vinci',
          'Oprah Winfrey', 'Barack Obama', 'Queen Elizabeth', 'Pope Francis', 'Dalai Lama', 'Gandhi', 'Nelson Mandela',
          // MITTEL (aktuell/bekannt)
          'Cristiano Ronaldo', 'Lionel Messi', 'Serena Williams', 'Usain Bolt', 'Michael Phelps', 'Tiger Woods', 'Roger Federer',
          'Leonardo DiCaprio', 'Brad Pitt', 'Tom Cruise', 'Will Smith', 'Dwayne Johnson', 'Robert Downey Jr.', 'Jennifer Lawrence',
          'Scarlett Johansson', 'Meryl Streep', 'Keanu Reeves', 'Ryan Reynolds', 'Tom Hanks', 'Morgan Freeman',
          // SCHWER (Nische/Spezialisten)
          'Elon Musk', 'Jeff Bezos', 'Bill Gates', 'Warren Buffett', 'Mark Zuckerberg', 'Tim Cook', 'Sundar Pichai',
          'Taylor Swift', 'Ariana Grande', 'Drake', 'The Weeknd', 'Beyoncé', 'Rihanna', 'Ed Sheeran',
          'Greta Thunberg', 'Malala Yousafzai', 'Jane Goodall', 'Stephen Hawking', 'Neil deGrasse Tyson',
          'Pablo Picasso', 'Vincent van Gogh', 'Salvador Dalí', 'Frida Kahlo', 'Banksy', 'Damien Hirst'
        ];
      case 'Länder & Städte':
        return [
          // EINFACH (Hauptstädte/Großstädte)
          'Berlin', 'Paris', 'London', 'Rom', 'Madrid', 'Amsterdam', 'Wien', 'Prag', 'Barcelona', 'München',
          'Hamburg', 'Köln', 'Frankfurt', 'Stuttgart', 'Tokio', 'New York', 'Los Angeles', 'Sydney', 'Rio de Janeiro', 'Dubai',
          // MITTEL (bekannte Städte)
          'Florenz', 'Venedig', 'Stockholm', 'Oslo', 'Kopenhagen', 'Edinburgh', 'Dublin', 'Lissabon', 'Athen', 'Istanbul',
          'Jerusalem', 'Kairo', 'Mumbai', 'Bangkok', 'Singapur', 'Hongkong', 'Seoul', 'Buenos Aires', 'Miami', 'San Francisco',
          // SCHWER (weniger bekannt/spezifisch)
          'Cappadocia', 'Machu Picchu', 'Angkor Wat', 'Petra', 'Stonehenge', 'Santorini', 'Bora Bora', 'Maldiven',
          'Ushuaia', 'Tromsø', 'Svalbard', 'Faroe Islands', 'Iceland', 'Greenland', 'Galapagos', 'Easter Island',
          'Bhutan', 'Mongolia', 'Namibia', 'Botswana', 'Myanmar', 'Laos', 'Cambodia', 'Nepal'
        ];
      case 'Abstrakt':
        return [
          // EINFACH (alltägliche Gefühle/Konzepte)
          'Glück', 'Traurigkeit', 'Wut', 'Angst', 'Liebe', 'Freude', 'Stolz', 'Neid', 'Eifersucht', 'Hoffnung',
          'Freundschaft', 'Familie', 'Heimat', 'Freiheit', 'Frieden', 'Krieg', 'Gerechtigkeit', 'Ungerechtigkeit', 'Wahrheit', 'Lüge',
          // MITTEL (komplexer aber verständlich)
          'Ambition', 'Bescheidenheit', 'Charisma', 'Demut', 'Ehrgeiz', 'Geduld', 'Intuition', 'Jugend', 'Kreativität', 'Leidenschaft',
          'Mut', 'Nostalgie', 'Optimismus', 'Passion', 'Qualität', 'Respekt', 'Toleranz', 'Überzeugung', 'Verantwortung', 'Weisheit',
          'Zufriedenheit', 'Dankbarkeit', 'Vertrauen', 'Verzeihen', 'Selbstbewusstsein', 'Demut', 'Mitgefühl', 'Empathie',
          // SCHWER (philosophisch/tiefgründig)
          'Existenzialismus', 'Nihilismus', 'Determinismus', 'Freiheitsbegriff', 'Moralphilosophie', 'Epistemologie', 'Ontologie',
          'Metaphysik', 'Hermeneutik', 'Pragmatismus', 'Utilitarismus', 'Stoizismus', 'Transzendenz', 'Immanenz', 'Dialektik',
          'Paradoxon', 'Absurdität', 'Sinnsuche', 'Selbsttranszendenz', 'Memento Mori', 'Carpe Diem', 'Xenophilie', 'Yin und Yang'
        ];
      case 'Kinder':
        return [
          // EINFACH (einfache Aktivitäten)
          'Spielen', 'Lachen', 'Hüpfen', 'Laufen', 'Rennen', 'Springen', 'Klettern', 'Rutschen', 'Schaukeln', 'Tanzen',
          'Singen', 'Malen', 'Zeichnen', 'Lego bauen', 'Puzzle lösen', 'Bücher lesen', 'Basteln', 'Verstecken spielen', 'Fangen spielen',
          'Ball spielen', 'Seilspringen', 'Fahrrad fahren', 'Scooter fahren', 'Schlitten fahren', 'Schneemann bauen',
          // MITTEL (spezifische Aktivitäten)
          'Bauklötze stapeln', 'Fingerpuppen spielen', 'Hüpfseil springen', 'Kreide malen', 'Mikado spielen', 'Sandburg bauen',
          'Teddybär kuscheln', 'Wasserpistole', 'Xylophon spielen', 'Yoyo tricksen', 'Zaubertricks', 'Gummitwist', 'Himmel und Hölle',
          'Murmelspiel', 'Kartenspiel', 'Mensch ärgere dich nicht', 'Brettspiel', 'Lego Technic', 'Knete formen', 'Origami falten',
          // SCHWER (komplexer/anspruchsvoller)
          'Chemie-Experiment', 'Roboter bauen', 'Mathematik-Rätsel lösen', 'Schach spielen', 'Programmieren lernen',
          'Musik komponieren', 'Theaterstück proben', 'Tanz-Choreografie einstudieren', 'Akrobatik üben', 'Zaubertrick einüben'
        ];
      case 'Essen & Trinken':
        return [
          // EINFACH (Alltagsessen) - ERWEITERT
          'Brot', 'Butter', 'Käse', 'Wurst', 'Eier', 'Milch', 'Apfel', 'Banane', 'Orange', 'Tomate',
          'Kartoffel', 'Nudeln', 'Reis', 'Fleisch', 'Fisch', 'Salat', 'Suppe', 'Pizza', 'Burger', 'Pommes',
          'Kuchen', 'Eis', 'Schokolade', 'Kekse', 'Bonbons', 'Wasser', 'Saft', 'Tee', 'Kaffee', 'Limo',
          // NOCH EINFACHER - für Kinder
          'Essen', 'Trinken', 'Schmecken', 'Kauen', 'Schlucken', 'Beißen', 'Lecken', 'Schnüffeln', 'Riechen', 'Probieren',
          'Süß', 'Sauer', 'Salzig', 'Scharf', 'Heiß', 'Kalt', 'Warm', 'Lecker', 'Hungrig', 'Durstig',
          // WEITERE GÄNGIGE ESSENS-BEGRIFFE
          'Frühstück', 'Mittag', 'Abendessen', 'Snack', 'Mahlzeit', 'Brotzeit', 'Jause', 'Pause', 'Kaffeezeit', 'Teezeit',
          'Kochen', 'Backen', 'Braten', 'Kochen', 'Dämpfen', 'Grillen', 'Rühren', 'Mischen', 'Würzen', 'Abschmecken',
          'Messer', 'Gabel', 'Löffel', 'Teller', 'Glas', 'Tasse', 'Schüssel', 'Topf', 'Pfanne', 'Backofen',
          'Brötchen', 'Croissant', 'Toast', 'Müsli', 'Joghurt', 'Quark', 'Frischkäse', 'Salami', 'Schinken', 'Bacon',
          'Kartoffeln', 'Pommes', 'Bratkartoffeln', 'Kartoffelsalat', 'Kartoffelpuffer', 'Kartoffelbrei', 'Pellkartoffeln', 'Ofenkartoffeln', 'Wedges', 'Chips',
          'Nudeln', 'Spaghetti', 'Penne', 'Fusilli', 'Linguine', 'Lasagne', 'Ravioli', 'Tortellini', 'Gnocchi', 'Tagliatelle',
          // MITTEL (spezifische Gerichte)
          'Avocado toast', 'Bruschetta', 'Cappuccino', 'Döner', 'Espresso', 'Falafel', 'Gazpacho', 'Hummus', 'Iced Coffee',
          'Joghurt', 'Kaffee Latte', 'Lasagne', 'Margherita Pizza', 'Omelett', 'Pasta Carbonara', 'Quiche', 'Risotto', 'Smoothie',
          'Tiramisu', 'Udon Nudeln', 'Veggie Burger', 'Waffeln', 'Xiaolongbao', 'Yakitori', 'Zucchini', 'Sushi', 'Ramen',
          'Pad Thai', 'Curry', 'Burrito', 'Tacos', 'Paella', 'Bouillabaisse', 'Ratatouille', 'Goulash', 'Schnitzel',
          'Pizza', 'Margherita', 'Hawaii', 'Pepperoni', 'Quattro Stagioni', 'Calzone', 'Flammkuchen', 'Focaccia', 'Pide', 'Lahmacun',
          'Sushi', 'Maki', 'Nigiri', 'Sashimi', 'California Roll', 'Dragon Roll', 'Philadelphia Roll', 'Tempura Roll', 'Chirashi', 'Gunkan',
          'Pasta', 'Carbonara', 'Bolognese', 'Amatriciana', 'Arrabbiata', 'Pesto', 'Aglio e Olio', 'Cacio e Pepe', 'Vongole', 'Frutti di Mare',
          'Steak', 'Filet', 'Ribeye', 'T-Bone', 'Entrecôte', 'Rumpsteak', 'Schnitzel', 'Gulasch', 'Roulade', 'Braten',
          'Salat', 'Caesar Salad', 'Griechischer Salat', 'Caprese', 'Waldorfsalat', 'Kartoffelsalat', 'Nudelsalat', 'Reissalat', 'Krautsalat', 'Feldsalat',
          'Suppe', 'Tomatenuppe', 'Hühnersuppe', 'Minestrone', 'Gazpacho', 'Borscht', 'Miso Suppe', 'Pho', 'Ramen', 'Gulaschsuppe',
          // SCHWER (gourmet/selten)
          'Foie Gras', 'Caviar', 'Truffle Pasta', 'Wagyu Beef', 'Molecular Gastronomy', 'Sous Vide', 'Fermentieren',
          'Kombucha brauen', 'Käse reifen', 'Wein degustieren', 'Cocktail mixen', 'Sake', 'Whiskey', 'Champagner',
          'Wein', 'Rotwein', 'Weißwein', 'Rosé', 'Champagner', 'Prosecco', 'Sekt', 'Likör', 'Schnaps', 'Gin',
          'Cocktail', 'Mojito', 'Pina Colada', 'Margarita', 'Cosmopolitan', 'Martini', 'Old Fashioned', 'Negroni', 'Manhattan', 'Daiquiri',
          'Kaffee', 'Espresso', 'Cappuccino', 'Latte Macchiato', 'Americano', 'Frappé', 'Cold Brew', 'Flat White', 'Cortado', 'Doppio',
          'Kuchen', 'Torte', 'Cheesecake', 'Brownie', 'Muffin', 'Cupcake', 'Donut', 'Eclair', 'Profiterole', 'Macaron',
          'Eis', 'Vanilleeis', 'Schokoladeneis', 'Erdbeereis', 'Zitroneneis', 'Stracciatella', 'Amarena', 'Pistazieneis', 'Tiramisu', 'Biscotto',
          'Früchte', 'Apfel', 'Banane', 'Orange', 'Erdbeere', 'Himbeere', 'Blaubeere', 'Kiwi', 'Mango', 'Ananas',
          'Gemüse', 'Karotte', 'Paprika', 'Zucchini', 'Aubergine', 'Brokkoli', 'Blumenkohl', 'Spinat', 'Salat', 'Gurke'
        ];
      case 'Gegenstände':
        return [
          // EINFACH (Alltagsgegenstände)
          'Stift', 'Buch', 'Tasche', 'Schuhe', 'Jacke', 'Mütze', 'Schlüssel', 'Handy', 'Uhr', 'Brille',
          'Tasse', 'Teller', 'Gabel', 'Messer', 'Löffel', 'Besteck', 'Becher', 'Flasche', 'Glas', 'Stuhl',
          'Tisch', 'Bett', 'Lampe', 'Fenster', 'Tür', 'Spiegel', 'Bild', 'Teppich', 'Kissen', 'Decke',
          // MITTEL (spezifischer)
          'Regenschirm', 'Kamera', 'Laptop', 'Tablet', 'Fernseher', 'Lautsprecher', 'Kopfhörer', 'Batterie', 'Kabel',
          'Steckdose', 'Glühbirne', 'Staubsauger', 'Waschmaschine', 'Kühlschrank', 'Mikrowelle', 'Toaster', 'Kaffeemaschine',
          'Bügeleisen', 'Haarföhn', 'Rasierer', 'Zahnbürste', 'Seife', 'Shampoo', 'Handtuch', 'Bettwäsche', 'Wäschekorb',
          // SCHWER (komplex/selten)
          '3D-Drucker', 'VR-Brille', 'Drohne', 'Smartwatch', 'Fitness-Tracker', 'E-Reader', 'Graphiktablett', 'Mikroskop',
          'Teleskop', 'Taschenlampe', 'Multimeter', 'Lötkolben', 'Oszilloskop', 'Frequenzgenerator', 'Spektrometer'
        ];
      default:
        return ['Abenteuer', 'Bewegung', 'Chance', 'Dynamik', 'Energie', 'Freude', 'Geschwindigkeit', 'Harmonie', 'Inspiration', 'Jubel', 'Kraft', 'Lebendigkeit', 'Magie', 'Natur', 'Optimismus', 'Power', 'Qualität', 'Rhythmus', 'Stärke', 'Tempo', 'Überraschung', 'Vitalität', 'Wunder', 'X-Faktor', 'Yin-Yang', 'Zauber'];
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          if (_isTimeMode) {
            _currentPlayerTime--; // Zeitmodus: Spieler-Zeit läuft
            if (_currentPlayerTime <= 0) {
              _endPlayerTurnTimeMode();
            }
          } else {
            _currentTime--; // Klassischer Modus: Wort-Zeit läuft
        if (_currentTime <= 0) {
          _endPlayerTurn();
        }
          }
        });
      }
    });
  }

  void _correctGuess() {
    // Punkte für richtige Antwort geben
    final points = _calculatePoints();
    _playerScores[_currentPlayerIndex] = (_playerScores[_currentPlayerIndex] ?? 0) + points;
    
    // Sofort nächstes Wort
    _nextWord();
  }

  void _skipWord() {
    // Keine Punkte für Überspringen
    _nextWord();
  }
  
  // Zeitmodus-Funktionen
  void _solveWord() {
    _playerWordsSolved[_currentPlayerIndex] = (_playerWordsSolved[_currentPlayerIndex] ?? 0) + 1;
    _nextWordTimeMode();
  }
  
  void _skipWordTimeMode() {
    _playerWordsSkipped[_currentPlayerIndex] = (_playerWordsSkipped[_currentPlayerIndex] ?? 0) + 1;
    _nextWordTimeMode();
  }
  
  void _nextWordTimeMode() {
    // Neues Wort, aber Timer läuft weiter
    _currentWord = _getRandomWord();
    _currentMode = CharadeMode.pantomime; // Im Zeitmodus immer Pantomime
    
    setState(() {
      _isFlipped = false;
      _showAnswer = false;
    });
  }
  
  // Hilfsfunktion für Statistik-Anzeige
  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          '$value',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppTheme.secondaryColor,
          ),
        ),
      ],
    );
  }

  void _nextWord() {
    setState(() {
      _isFlipped = false;
      _showAnswer = false;
    });
    
    _flipController.reset();
    
    // Neues Wort, aber Timer läuft weiter
    _currentWord = _getRandomWord();
    _currentMode = widget.randomModeSelection 
        ? widget.selectedModes[_random.nextInt(widget.selectedModes.length)]
        : widget.selectedModes[_currentRound % widget.selectedModes.length];
    
    // Timer läuft weiter - nicht zurücksetzen!
  }

  void _endPlayerTurn() {
    _timer?.cancel();
    _timerController.stop();
    
    setState(() {
      _isPlayerTurn = false;
    });
    
    // Kurze Pause, dann nächster Spieler
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _nextPlayer();
      }
    });
  }
  
  // Zeitmodus: Spieler-Zeit ist abgelaufen
  void _endPlayerTurnTimeMode() {
    _timer?.cancel();
    _timerController.stop();
    
    setState(() {
      _isPlayerTurn = false;
    });
    
    // Kurze Pause, dann nächster Spieler
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _nextPlayerTimeMode();
      }
    });
  }

  int _calculatePoints() {
    // Einheitliches Punkte-System: +1 pro richtiger Karte
    return 1;
  }

  void _nextPlayer() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _shuffledPlayers.length;
      _currentPlayerRound = 1;
      _isPlayerTurn = false; // Spieler ist noch nicht dran
    });
    
    // Prüfe ob alle Spieler dran waren
    if (_currentPlayerIndex == 0) {
      _currentRound++;
      if (_currentRound > _totalRounds) {
        _endGame();
        return;
      }
    }
    
    // Zeige "Nächster Spieler bereit?" Screen statt direkt Countdown
    _showNextPlayerScreen = true;
  }
  
  void _startNextPlayer() {
    setState(() {
      _showNextPlayerScreen = false;
      _isPlayerTurn = false; // Noch nicht dran, erst Countdown
      // Starte Countdown nach "Weiter" Button
      _showCountdown = true;
      _startCountdown();
    });
  }
  
  // Zeitmodus: Nächster Spieler
  void _nextPlayerTimeMode() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _shuffledPlayers.length;
      _isPlayerTurn = false; // Spieler ist noch nicht dran
      _currentPlayerTime = widget.timerSeconds; // Zeit für neuen Spieler zurücksetzen
    });
    
    // Prüfe ob alle Spieler dran waren
    if (_currentPlayerIndex == 0) {
      _endGameTimeMode(); // Spiel beenden
      return;
    }
    
    // Zeige "Nächster Spieler bereit?" Screen statt direkt Countdown
    _showNextPlayerScreen = true;
  }
  
  void _startNextPlayerTimeMode() {
    setState(() {
      _showNextPlayerScreen = false;
      _isPlayerTurn = false; // Noch nicht dran, erst Countdown
      // Starte Countdown nach "Weiter" Button
      _showCountdown = true;
      _startCountdown();
    });
  }

  void _endGame() async {
    setState(() {
      _gameEnded = true;
    });
    
    // Statistiken speichern
    try {
      final statisticsService = StatisticsService();
      await statisticsService.initialize();
      
      // Finde höchsten Score
      int highestScore = 0;
      for (final score in _playerScores.values) {
        if (score > highestScore) {
          highestScore = score;
        }
      }
      
      // Geschätzte Spieldauer (Runden * Timer * Spieler)
      final estimatedDuration = _totalRounds * widget.timerSeconds * widget.players.length;
      
      await statisticsService.addGameStatistic(
        gameMode: 'CharadeMaster',
        score: highestScore,
        duration: estimatedDuration,
        players: widget.players.length,
      );
    } catch (e) {
      print('Fehler beim Speichern der Statistiken: $e');
    }
    
    // Zeige Gewinner-Dialog
    _showWinnerDialog();
  }
  
  // Zeitmodus: Spiel beenden
  void _endGameTimeMode() async {
    setState(() {
      _gameEnded = true;
    });
    
    // Statistiken speichern
    try {
      final statisticsService = StatisticsService();
      await statisticsService.initialize();
      
      // Finde höchste Anzahl gelöster Wörter
      int highestWords = 0;
      for (final words in _playerWordsSolved.values) {
        if (words > highestWords) {
          highestWords = words;
        }
      }
      
      // Geschätzte Spieldauer (Anzahl Spieler * Timer)
      final estimatedDuration = widget.players.length * widget.timerSeconds;
      
      await statisticsService.addGameStatistic(
        gameMode: 'CharadeMaster_TimeMode',
        score: highestWords,
        duration: estimatedDuration,
        players: widget.players.length,
      );
    } catch (e) {
      print('Fehler beim Speichern der Statistiken: $e');
    }
    
    // Zeige Zeitmodus-Gewinner-Dialog
    _showTimeModeWinnerDialog();
  }
  
  // Zeitmodus: Neue Spieler-Runde starten
  void _startNewPlayerTurnTimeMode() {
    _showCountdown = false; // Countdown ist fertig, starte Spiel
    setState(() {
      _currentWord = _getRandomWord();
      _currentMode = CharadeMode.pantomime;
      _isFlipped = false;
      _showAnswer = false;
    });
    
    // Timer für neuen Spieler starten
    _timerController.reset();
    _timerController.forward();
    _startTimer();
  }

  void _showWinnerDialog() {
    // Finde den Gewinner
    int winnerIndex = 0;
    int highestScore = 0;
    
    for (final entry in _playerScores.entries) {
      if (entry.value > highestScore) {
        highestScore = entry.value;
        winnerIndex = entry.key;
      }
    }
    
    final winner = widget.players[winnerIndex];
    final winnerName = winner.controller.text.isNotEmpty 
        ? winner.controller.text 
        : winner.name;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber, size: 32),
            const SizedBox(width: 12),
            Text(
              'Spiel beendet!',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🏆 $winnerName gewinnt!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 16),
                         Text(
               'Punkte: $highestScore',
               style: GoogleFonts.poppins(
                 fontSize: 18,
                 color: AppTheme.secondaryColor,
               ),
             ),
            const SizedBox(height: 24),
            // Alle Spieler-Punkte anzeigen
            ...widget.players.asMap().entries.map((entry) {
              final index = entry.key;
              final player = entry.value;
              final score = _playerScores[index] ?? 0;
              final playerName = player.controller.text.isNotEmpty 
                  ? player.controller.text 
                  : player.name;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: index == winnerIndex 
                      ? Colors.amber.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: index == winnerIndex 
                        ? Colors.amber.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: AssetImage(player.avatar),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        playerName,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    Text(
                      '$score Punkte',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: index == winnerIndex ? Colors.amber : AppTheme.secondaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Dialog schließen
              Navigator.of(context).pop(); // Zurück zum Hauptmenü
            },
            child: Text(
              'Neues Spiel',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.purpleAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Zeitmodus-Gewinner-Dialog
  void _showTimeModeWinnerDialog() {
    // Finde den Gewinner (meiste gelöste Wörter)
    int winnerIndex = 0;
    int highestWords = 0;
    
    for (final entry in _playerWordsSolved.entries) {
      if (entry.value > highestWords) {
        highestWords = entry.value;
        winnerIndex = entry.key;
      }
    }
    
    final winner = widget.players[winnerIndex];
    final winnerName = winner.controller.text.isNotEmpty 
        ? winner.controller.text 
        : winner.name;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.timer, color: Colors.blue, size: 32),
            const SizedBox(width: 12),
            Text(
              'Zeitmodus beendet!',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🏆 $winnerName gewinnt!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Gelöste Wörter: $highestWords',
              style: GoogleFonts.poppins(
                fontSize: 18,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 24),
            // Alle Spieler-Statistiken anzeigen
            ...widget.players.asMap().entries.map((entry) {
              final index = entry.key;
              final player = entry.value;
              final wordsSolved = _playerWordsSolved[index] ?? 0;
              final wordsSkipped = _playerWordsSkipped[index] ?? 0;
              final playerName = player.controller.text.isNotEmpty 
                  ? player.controller.text 
                  : player.name;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: index == winnerIndex 
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: index == winnerIndex 
                        ? Colors.blue.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage: AssetImage(player.avatar),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            playerName,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem('Gelöst', wordsSolved, Colors.green),
                        _buildStatItem('Übersprungen', wordsSkipped, Colors.orange),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Dialog schließen
              Navigator.of(context).pop(); // Zurück zum Hauptmenü
            },
            child: Text(
              'Neues Spiel',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Bestätigungs-Dialog beim Verlassen des Spiels
  void _showExitConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange, size: 32),
            const SizedBox(width: 12),
            Text(
              'Spiel verlassen?',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        content: Text(
          'Möchten Sie das Spiel wirklich verlassen? Alle Fortschritte gehen verloren.',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: AppTheme.secondaryColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Abbrechen',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.secondaryColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Dialog schließen
              Navigator.of(context).pop(); // Spiel verlassen
            },
            child: Text(
              'Verlassen',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
    
    if (_isPaused) {
      _timer?.cancel();
      _timerController.stop();
    } else {
      _startTimer();
      _timerController.forward();
    }
  }

  void _flipCard() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
    
    if (_isFlipped) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    
    // "Nächster Spieler bereit?" Screen anzeigen (wie im Classic Mode)
    if (_showNextPlayerScreen) {
      final currentPlayer = _shuffledPlayers.isNotEmpty ? _shuffledPlayers[_currentPlayerIndex] : widget.players[_currentPlayerIndex];
      final currentPlayerName = currentPlayer.controller.text.isNotEmpty ? currentPlayer.controller.text : currentPlayer.name;
      
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Container(
            padding: EdgeInsets.all(isWide ? 40 : 32),
            margin: EdgeInsets.symmetric(horizontal: isWide ? 60 : 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: currentPlayer.color.withOpacity(0.5), width: 2),
              boxShadow: [
                BoxShadow(
                  color: currentPlayer.color.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Nächster Spieler',
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 32 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.purpleAccent,
                  ),
                ),
                SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: currentPlayer.color.withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      currentPlayer.avatar,
                      width: isWide ? 100 : 120,
                      height: isWide ? 100 : 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: isWide ? 100 : 120,
                          height: isWide ? 100 : 120,
                          alignment: Alignment.center,
                          child: const Text('👤', style: TextStyle(fontSize: 48)),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  currentPlayerName,
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 24 : 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 32),
                Text(
                  'Bereit?',
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 18 : 16,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isTimeMode ? _startNextPlayerTimeMode : _startNextPlayer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentPlayer.color,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 48 : 40, vertical: isWide ? 16 : 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Weiter',
                    style: GoogleFonts.poppins(
                      fontSize: isWide ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    // Countdown-Screen anzeigen
    if (_showCountdown) {
      final currentPlayer = _shuffledPlayers.isNotEmpty ? _shuffledPlayers[_currentPlayerIndex] : widget.players[_currentPlayerIndex];
      final currentPlayerName = currentPlayer.controller.text.isNotEmpty ? currentPlayer.controller.text : currentPlayer.name;
      
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                currentPlayerName,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                '$_countdownNumber',
                style: GoogleFonts.poppins(
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                  color: Colors.purpleAccent,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Es geht los!',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  color: AppTheme.secondaryColor,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    final currentPlayer = _shuffledPlayers.isNotEmpty ? _shuffledPlayers[_currentPlayerIndex] : widget.players[_currentPlayerIndex];
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: true, // Automatischer Zurück-Button
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () {
            // Bestätigungs-Dialog wenn Spiel läuft
            if (_isPlayerTurn && !_gameEnded) {
              _showExitConfirmationDialog();
            } else {
              Navigator.of(context).pop();
            }
          },
          tooltip: 'Zurück',
        ),
        title: Text(
          'Charade-Master',
          style: GoogleFonts.poppins(
            fontSize: isWide ? 20 : 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.home, color: AppTheme.primaryColor),
            onPressed: () {
              // Bestätigungs-Dialog wenn Spiel läuft
              if (_isPlayerTurn && !_gameEnded) {
                _showExitConfirmationDialog();
              } else {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            tooltip: 'Zur Hauptseite',
          ),
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause, color: AppTheme.primaryColor),
            onPressed: _togglePause,
            tooltip: _isPaused ? 'Fortsetzen' : 'Pausieren',
          ),
        ],
      ),
      body: Column(
        children: [
          // Timer und Spieler-Info
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Timer
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Zeit',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedBuilder(
                        animation: _timerController,
                        builder: (context, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 60,
                                height: 60,
                                child: CircularProgressIndicator(
                                  value: _currentTime / widget.timerSeconds,
                                  strokeWidth: 6,
                                  backgroundColor: Colors.grey.withOpacity(0.3),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _currentTime <= 10 ? Colors.red : Colors.purpleAccent,
                                  ),
                                ),
                              ),
                              Text(
                                '$_currentTime',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                
                // Aktueller Spieler
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Aktueller Spieler',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage: AssetImage(currentPlayer.avatar),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              currentPlayer.controller.text.isNotEmpty 
                                  ? currentPlayer.controller.text 
                                  : currentPlayer.name,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                                 // Runde und Punkte
                 Expanded(
                   child: Column(
                     children: [
                       Text(
                         'Runde $_currentRound/$_totalRounds',
                         style: GoogleFonts.poppins(
                           fontSize: 14,
                           color: AppTheme.secondaryColor,
                         ),
                       ),
                       Text(
                         'Spieler ${_currentPlayerIndex + 1}',
                         style: GoogleFonts.poppins(
                           fontSize: 12,
                           color: AppTheme.secondaryColor,
                         ),
                       ),
                       const SizedBox(height: 4),
                       Text(
                         '${_playerScores[_currentPlayerIndex] ?? 0} Punkte',
                         style: GoogleFonts.poppins(
                           fontSize: 16,
                           fontWeight: FontWeight.bold,
                           color: Colors.purpleAccent,
                         ),
                       ),
                     ],
                   ),
                 ),
              ],
            ),
          ),
          
          // Hauptspielbereich
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Darstellungsart
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.purpleAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_currentMode.icon, color: Colors.purpleAccent, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            _currentMode.displayName,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.purpleAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Beschreibung
                    Text(
                      _currentMode.description,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 32),
                    
                                         // Wort-Karte
                     GestureDetector(
                       onTap: _flipCard,
                       child: AnimatedBuilder(
                         animation: _flipController,
                         builder: (context, child) {
                           final flipValue = _flipController.value;
                           final isFlipped = flipValue > 0.5;
                           
                           return Transform(
                             alignment: Alignment.center,
                             transform: Matrix4.identity()
                               ..setEntry(3, 2, 0.001)
                               ..rotateY(flipValue * 3.14159),
                             child: Transform(
                               alignment: Alignment.center,
                               transform: Matrix4.identity()
                                 ..rotateY(isFlipped ? 3.14159 : 0),
                               child: Container(
                                 width: double.infinity,
                                 height: 200,
                                 decoration: BoxDecoration(
                                   gradient: LinearGradient(
                                     colors: isFlipped 
                                         ? [Colors.purpleAccent, Colors.deepPurpleAccent]
                                         : [Colors.grey.shade800, Colors.grey.shade900],
                                     begin: Alignment.topLeft,
                                     end: Alignment.bottomRight,
                                   ),
                                   borderRadius: BorderRadius.circular(20),
                                   boxShadow: [
                                     BoxShadow(
                                       color: Colors.purpleAccent.withOpacity(0.3),
                                       blurRadius: 20,
                                       spreadRadius: 2,
                                     ),
                                   ],
                                 ),
                                 child: Center(
                                   child: isFlipped
                                       ? Column(
                                           mainAxisAlignment: MainAxisAlignment.center,
                                           children: [
                                             Icon(
                                               Icons.lightbulb,
                                               size: 40,
                                               color: Colors.yellow,
                                             ),
                                             const SizedBox(height: 16),
                                             Text(
                                               _currentWord,
                                               style: GoogleFonts.poppins(
                                                 fontSize: isWide ? 32 : 28,
                                                 fontWeight: FontWeight.bold,
                                                 color: Colors.white,
                                               ),
                                               textAlign: TextAlign.center,
                                             ),
                                           ],
                                         )
                                       : Column(
                                           mainAxisAlignment: MainAxisAlignment.center,
                                           children: [
                                             Icon(
                                               Icons.touch_app,
                                               size: 40,
                                               color: Colors.white70,
                                             ),
                                             const SizedBox(height: 16),
                                             Text(
                                               'Tap zum Aufdecken',
                                               style: GoogleFonts.poppins(
                                                 fontSize: 18,
                                                 fontWeight: FontWeight.w500,
                                                 color: Colors.white70,
                                               ),
                                               textAlign: TextAlign.center,
                                             ),
                                           ],
                                         ),
                                 ),
                               ),
                             ),
                           );
                         },
                       ),
                     ),
                    
                    const SizedBox(height: 32),
                    
                                         // Kontroll-Buttons
                     if (!_isFlipped) ...[
                       // Karte noch nicht aufgedeckt
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                         children: [
                           ElevatedButton.icon(
                             onPressed: _flipCard,
                             icon: Icon(Icons.flip, color: Colors.white),
                             label: Text('Karte umdrehen'),
                             style: ElevatedButton.styleFrom(
                               backgroundColor: Colors.purpleAccent,
                               foregroundColor: Colors.white,
                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                             ),
                           ),
                         ],
                       ),
                     ] else ...[
                       // Karte aufgedeckt - Spiel-Buttons
                       Column(
                         children: [
                           // Zeitmodus-Info
                           if (_isTimeMode) ...[
                             Container(
                               padding: const EdgeInsets.all(16),
                               decoration: BoxDecoration(
                                 color: Colors.blue.withOpacity(0.1),
                                 borderRadius: BorderRadius.circular(12),
                                 border: Border.all(color: Colors.blue.withOpacity(0.3)),
                               ),
                               child: Column(
                         children: [
                           Text(
                                     'Zeitmodus aktiv!',
                                     style: GoogleFonts.poppins(
                                       fontSize: 18,
                                       fontWeight: FontWeight.bold,
                                       color: Colors.blue,
                                     ),
                                   ),
                                   const SizedBox(height: 8),
                                   Text(
                                     'Aktueller Spieler: ${widget.players[_currentPlayerIndex].controller.text.isNotEmpty ? widget.players[_currentPlayerIndex].controller.text : widget.players[_currentPlayerIndex].name}',
                                     style: GoogleFonts.poppins(
                                       fontSize: 14,
                                       fontWeight: FontWeight.w500,
                                       color: AppTheme.primaryColor,
                                     ),
                                   ),
                                   const SizedBox(height: 8),
                                   Row(
                                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                     children: [
                                       _buildStatItem('Gelöst', _playerWordsSolved[_currentPlayerIndex] ?? 0, Colors.green),
                                       _buildStatItem('Übersprungen', _playerWordsSkipped[_currentPlayerIndex] ?? 0, Colors.orange),
                                     ],
                                   ),
                                   const SizedBox(height: 8),
                                   Text(
                                     'Verbleibende Zeit: ${_currentPlayerTime}s',
                                     style: GoogleFonts.poppins(
                                       fontSize: 16,
                                       fontWeight: FontWeight.bold,
                                       color: _currentPlayerTime <= 10 ? Colors.red : Colors.blue,
                                     ),
                                   ),
                                 ],
                               ),
                             ),
                             const SizedBox(height: 16),
                           ],
                           
                           Text(
                             _isTimeMode 
                                 ? 'Was möchten Sie tun?'
                                 : 'Wurde das Wort erraten?',
                             style: GoogleFonts.poppins(
                               fontSize: 16,
                               fontWeight: FontWeight.w500,
                               color: AppTheme.primaryColor,
                             ),
                           ),
                           const SizedBox(height: 16),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                             children: [
                               ElevatedButton.icon(
                                 onPressed: _isTimeMode ? _solveWord : _correctGuess,
                                 icon: Icon(Icons.check, color: Colors.white),
                                 label: Text(_isTimeMode ? 'Gelöst!' : 'Richtig!'),
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: Colors.green,
                                   foregroundColor: Colors.white,
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                 ),
                               ),
                               ElevatedButton.icon(
                                 onPressed: _isTimeMode ? _skipWordTimeMode : _skipWord,
                                 icon: Icon(Icons.skip_next, color: Colors.white),
                                 label: Text(_isTimeMode ? 'Neues Wort' : 'Überspringen'),
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: Colors.orange,
                                   foregroundColor: Colors.white,
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                 ),
                               ),
                             ],
                           ),
                         ],
                       ),
                     ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _timer?.cancel();
    _timerController.dispose();
    _cardController.dispose();
    _flipController.dispose();
    super.dispose();
  }
}

class SplashHomePage extends StatefulWidget {
  const SplashHomePage({super.key});

  @override
  State<SplashHomePage> createState() => _SplashHomePageState();
}

class _SplashHomePageState extends State<SplashHomePage> {
  // Performance-Optimierung: Statische Listen als const
  static const List<Color> _cardColors = [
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
  final List<PlayerData> _players = [];
  bool _challengesEnabled = false; // Standard: Challenge Cards deaktiviert
  bool _showRules = false;
  List<String> _selectedCategories = ['Alltag']; // Anfangs ist Alltag vorausgewählt
  int? _selectedTimerSeconds; // Wird aus Settings geladen
  bool _isPaused = false;
  
  // Neue Features
  bool _showPoints = true;
  // soundEnabled wurde entfernt - verwende hapticFeedback
  bool _hapticFeedback = true;
  
  @override
  void initState() {
    super.initState();
    // Lade Einstellungen aus SettingsService
    _selectedTimerSeconds = _settingsService.timerSeconds;
    _roundSeconds = _settingsService.timerSeconds;
    _hapticFeedback = _settingsService.vibrationEnabled;
    // Starte mit 3 Spielern
    for (int i = 0; i < 3; i++) {
      _addPlayer();
    }
  }
  
  // Zeitmodus für Classic Mode
  bool _isTimeMode = false; // Zeitmodus aktiviert
  int _timeModeSeconds = 60; // Standard-Zeit für Zeitmodus
  
  // Classic Mode Einstellungen
  int _roundSeconds = 60; // Wird aus Settings geladen
  int _numberOfRounds = 1; // Anzahl der Runden für Classic Mode

  // Neue Hilfsliste für verfügbare Avatare
  List<String> availableAvatars = List.from(avatarAssets);

  void _showTutorial(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF181A20).withOpacity(0.95),
                const Color(0xFF23242A).withOpacity(0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  gradient: LinearGradient(
                    colors: [Colors.tealAccent.withOpacity(0.2), Colors.cyanAccent.withOpacity(0.1)],
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.school, color: Colors.tealAccent, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                      'Pantomime - Tutorial',
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.tealAccent,
                      ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                    ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.tealAccent),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTutorialStep(
                        icon: Icons.people,
                        title: '1. Spieler hinzufügen',
                        description: 'Füge 2-8 Spieler hinzu und gib ihnen Namen. Jeder Spieler bekommt automatisch einen Avatar.',
                      ),
                      _buildTutorialStep(
                        icon: Icons.category,
                        title: '2. Kategorien wählen',
                        description: 'Wähle eine oder mehrere Kategorien aus. Jede Kategorie hat eigene Begriffe und ein einzigartiges Design.',
                      ),
                      _buildTutorialStep(
                        icon: Icons.timer,
                        title: '3. Zeitlimit einstellen',
                        description: 'Setze ein Zeitlimit (30-60 Sekunden) oder spiele ohne Zeitdruck. Jeder Spieler bekommt die gleiche Zeit.',
                      ),
                      _buildTutorialStep(
                        icon: Icons.flip,
                        title: '4. Karten umdrehen',
                        description: 'Tippe auf eine Karte, um sie umzudrehen. Der Spieler sieht dann seinen Begriff und die Zeit läuft.',
                      ),
                      _buildTutorialStep(
                        icon: Icons.gesture,
                        title: '5. Pantomime spielen',
                        description: 'Der Spieler muss den Begriff durch Gesten und Mimik darstellen. Sprechen ist nicht erlaubt!',
                      ),
                      _buildTutorialStep(
                        icon: Icons.emoji_events,
                        title: '6. Punkte sammeln',
                        description: 'Bei aktiviertem Punkte-System sammeln Spieler Punkte für schnelle und kreative Darstellungen.',
                      ),
                      
                      SizedBox(height: 24),
                      
                      // Tipps
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.tealAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lightbulb, color: Colors.tealAccent),
                                SizedBox(width: 8),
                                Text(
                                  'Profi-Tipps',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.tealAccent,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Text(
                              '• Verwende große, klare Gesten\n• Mache deine Mimik übertrieben\n• Zeige auf Gegenstände im Raum\n• Verwende "Luft-Schreiben" für Buchstaben\n• Bleibe in Bewegung und dynamisch',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTutorialStep({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.tealAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.tealAccent, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addPlayer() {
    setState(() {
      if (availableAvatars.isNotEmpty) {
        final avatarIndex = _random.nextInt(availableAvatars.length);
        final avatar = availableAvatars.removeAt(avatarIndex);
        final color = _cardColors[_random.nextInt(_cardColors.length)];
        final controller = TextEditingController();
        
        _players.add(PlayerData(
          name: 'Spieler ${_players.length + 1}',
          avatar: avatar,
          color: color,
          controller: controller,
        ));
      } else {
        // Wenn alle Avatare verwendet wurden, verwende einen zufälligen Avatar
        final avatar = avatarAssets[_random.nextInt(avatarAssets.length)];
        final color = _cardColors[_random.nextInt(_cardColors.length)];
        final controller = TextEditingController();
        
        _players.add(PlayerData(
          name: 'Spieler ${_players.length + 1}',
          avatar: avatar,
          color: color,
          controller: controller,
        ));
      }
    });
  }

  void _removePlayer(int index) {
    setState(() {
      // Avatar wieder zur verfügbaren Liste hinzufügen
      final removedPlayer = _players[index];
      availableAvatars.add(removedPlayer.avatar);
      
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [],
      ),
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
                  constraints: BoxConstraints(
                    maxWidth: maxContentWidth,
                    minHeight: MediaQuery.of(context).size.height - 100,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: isWide ? 0 : 24.w, vertical: 16.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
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
                              child: Text(
                                'Pantomime',
                                style: GoogleFonts.poppins(
                                  fontSize: isWide ? 38 : 38.sp,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.2,
                                  color: Colors.white, // Einfach weiß, keine Animationen
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: Icon(_showRules ? Icons.info : Icons.info_outline, color: Colors.tealAccent, size: isWide ? 22 : 30),
                            onPressed: () => _showTutorial(context),
                            tooltip: 'Tutorial anzeigen',
                          ),
                        ],
                      ),
                      SizedBox(height: isWide ? 18 : 18.h),
                      // Erweiterte Kategorie-Auswahl mit individuellem Design
                      ElevatedButton.icon(
                        onPressed: () async {
                          final result = await showDialog<List<String>>(
                            context: context,
                            builder: (context) => _CategorySelectionDialog(
                              selectedCategories: _selectedCategories,
                            ),
                          );
                          if (result != null && result.isNotEmpty) {
                            setState(() {
                              _selectedCategories = result;
                            });
                          }
                        },
                        icon: Icon(Icons.category),
                        label: Text('Kategorien (${_selectedCategories.length})'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.tealAccent.withOpacity(0.2),
                          foregroundColor: Colors.tealAccent,
                          side: BorderSide(color: Colors.tealAccent.withOpacity(0.5)),
                        ),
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
                      // Optimierte Spielerliste mit ListView.builder
                      SizedBox(
                        height: _players.length * (isWide ? 80 : 80.h),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _players.length,
                          itemBuilder: (context, index) {
                            return _PlayerCard(
                              player: _players[index],
                              index: index,
                              isWide: isWide,
                              canRemove: _players.length > 2,
                              onRemove: () => _removePlayer(index),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: isWide ? 12 : 12.h),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: (_players.length < 12) ? _addPlayer : null,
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
                      
                      // Classic Mode Einstellungen: Rundenzeit
                      Container(
                        padding: EdgeInsets.all(isWide ? 16 : 16.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.timer, color: Colors.tealAccent, size: isWide ? 20 : 20),
                                SizedBox(width: 8),
                                Text(
                                  'Rundenzeit',
                                  style: GoogleFonts.poppins(
                                    color: Colors.tealAccent[100],
                                    fontSize: isWide ? 16 : 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [30, 45, 60, 90, 120].map((seconds) {
                                final isSelected = _roundSeconds == seconds;
                                return ChoiceChip(
                                  label: Text('${seconds}s'),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                    setState(() {
                                        _roundSeconds = seconds;
                                      });
                                    }
                                  },
                                  selectedColor: Colors.tealAccent,
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.black : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              }).toList(),
                                ),
                              ],
                            ),
                      ),
                      SizedBox(height: isWide ? 20 : 20.h),
                      
                      // Classic Mode Einstellungen: Anzahl der Runden
                      Container(
                        padding: EdgeInsets.all(isWide ? 16 : 16.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                                children: [
                                Icon(Icons.repeat, color: Colors.tealAccent, size: isWide ? 20 : 20),
                                SizedBox(width: 8),
                                  Text(
                                  'Anzahl der Runden',
                                    style: GoogleFonts.poppins(
                                    color: Colors.tealAccent[100],
                                      fontSize: isWide ? 16 : 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [1, 2, 3, 4].map((rounds) {
                                final isSelected = _numberOfRounds == rounds;
                                return ChoiceChip(
                                  label: Text('$rounds ${rounds == 1 ? "Runde" : "Runden"}'),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() {
                                        _numberOfRounds = rounds;
                                      });
                                    }
                                    },
                                  selectedColor: Colors.tealAccent,
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.black : Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              }).toList(),
                              ),
                          ],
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
                          final playerEmojis = _players.map((p) => p.avatar).toList();
                          final playerColors = _players.map((p) => p.color).toList();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GameStartScreen(
                                playerNames: playerNames,
                                playerEmojis: playerEmojis.cast<String>(),
                                playerColors: playerColors,
                                round: 1,
                                challengesEnabled: _challengesEnabled,
                                selectedCategories: _selectedCategories,
                                roundSeconds: _roundSeconds, // Ausgewählte Rundenzeit
                                showPoints: _showPoints,
                                hapticFeedback: _hapticFeedback,
                                isTimeMode: false, // Kein Zeitmodus mehr
                                timeModeSeconds: 60,
                                numberOfRounds: _numberOfRounds, // Anzahl der Runden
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
                      SizedBox(height: 40), // Extra Abstand am Ende für besseres Scrolling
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
  final int? roundSeconds;
  final bool showPoints;
  final bool hapticFeedback;
  final bool isTimeMode; // Neuer Parameter für Zeitmodus
  final int timeModeSeconds; // Zeit für Zeitmodus
  final int numberOfRounds; // Anzahl der Runden für Classic Mode
  final List<int>? shuffledPlayerOrder; // Spielerreihenfolge (nur in Runde 1 shufflen)
  final List<GameScore>? cumulativeScores; // Aufsummierte Punkte über alle Runden
  
  const GameStartScreen({
    super.key, 
    required this.playerNames, 
    required this.playerEmojis, 
    required this.playerColors, 
    required this.round, 
    required this.challengesEnabled, 
    required this.selectedCategories, 
    required this.roundSeconds,
    this.showPoints = true,
    this.hapticFeedback = true,
    this.isTimeMode = false, // Standard: klassischer Modus
    this.timeModeSeconds = 60, // Standard-Zeit
    this.numberOfRounds = 1, // Standard: 1 Runde
    this.shuffledPlayerOrder, // Optional: Reihenfolge von vorheriger Runde
    this.cumulativeScores, // Optional: Akkumulierte Punkte
  });

  @override
  State<GameStartScreen> createState() => _GameStartScreenState();
}

class _GameStartScreenState extends State<GameStartScreen> with SingleTickerProviderStateMixin {
  bool _isPaused = false;
  bool _notEnoughWords = false;
  late List<String> _roundWordsPool = [];
  
  // Haptic Feedback für Sound-Effekte (funktioniert auf allen Plattformen)
  
  // Neue Features
  late List<Challenge> _roundChallenges = [];
  late List<Difficulty> _roundDifficulties = [];
  late List<PlayerData> _playerData = [];
  late List<GameScore> _playerScores = [];
  late List<int> _playerWordsSolved = [];
  late List<int> _playerWordsSkipped = [];
  int _currentCardIndex = 0; // Aktuelle Karten-Index
  
  static final List<String> _sampleWords = [
    // EINFACHSTE Wörter - für Kinder und Anfänger
    'Ball', 'Auto', 'Haus', 'Bus', 'Zug', 'Schule', 'Lehrer', 'Schülerin', 'Apfel', 'Banane',
    'Pizza', 'Kuchen', 'Eis', 'Sonne', 'Regen', 'Schnee', 'Wind', 'Baum', 'Blume', 'Garten',
    'Hund', 'Katze', 'Vogel', 'Fisch', 'Kuh', 'Pferd', 'Huhn', 'Buch', 'Heft', 'Stift',
    'Tisch', 'Stuhl', 'Lampe', 'Fernseher', 'Computer', 'Tablet', 'Handy', 'Rucksack', 'Koffer', 'Ballon',
    // NOCH EINFACHER - Basiswörter
    'Hallo', 'Tschüss', 'Ja', 'Nein', 'Bitte', 'Danke', 'Hilfe', 'Stopp', 'Los', 'Fertig',
    'Essen', 'Trinken', 'Schlafen', 'Aufwachen', 'Gehen', 'Laufen', 'Springen', 'Sitzen', 'Stehen', 'Lachen',
    'Mama', 'Papa', 'Oma', 'Opa', 'Kind', 'Baby', 'Freund', 'Spiel', 'Spielzeug', 'Buch',
    'Haus', 'Tür', 'Fenster', 'Tisch', 'Stuhl', 'Bett', 'Lampe', 'Bild', 'Spielzeug', 'Ball',
    // WEITERE SEHR GÄNGIGE BEGRIFFE
    'Schule', 'Kindergarten', 'Spielplatz', 'Park', 'Strand', 'Wald', 'See', 'Berg', 'Tal', 'Wiese',
    'Sonne', 'Mond', 'Sterne', 'Wolke', 'Regen', 'Schnee', 'Eis', 'Wind', 'Blitz', 'Donner',
    'Frühling', 'Sommer', 'Herbst', 'Winter', 'Tag', 'Nacht', 'Morgen', 'Mittag', 'Abend', 'Mitternacht',
    'Woche', 'Monat', 'Jahr', 'Geburtstag', 'Feiertag', 'Urlaub', 'Ferien', 'Wochenende', 'Arbeitstag', 'Schultag',
    'TikTok-Dance', 'NPC-Streamer', 'Sigma-Face', 'Skibidi-Toilet', 'Trend-Sound', 'CapCut-Template', 'Duett aufnehmen', 'Live-Emoji-Rain', 'Hashtag-Challenge', 'Rizz-Move',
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
    'Du musst einen TikTok-Trend-Tanz einbauen!',
    'Du darfst nur so reden wie ein NPC-Streamer!',
    'Du musst dein Wort wie in einem Storytime-Clip erklären!',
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
  static List<int>? _playerOrder; // Neue Reihenfolge für die Runde
  int _currentPlayer = 0;
  late final String _word;
  late final String _challenge;
  // AudioPlayer wird in initState initialisiert
  final ConfettiController _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  
  // Zeitmodus-Variablen
  List<String> _allWordsForTimeMode = [];
  int _currentWordIndex = 0;
  int _currentPlayerTime = 0;

  int _secondsLeft = 0;
  Timer? _timer;
  // AudioPlayer für Sound-Effekte
  late AudioPlayer _audioPlayer;
  
  // Animation für Kartentausch
  late AnimationController _cardChangeController;
  late Animation<double> _cardChangeAnimation;
  
  // Nächster Spieler Übergang
  bool _showNextPlayerScreen = false;
  
  // Zwischenstand zwischen Runden
  bool _showRoundStandings = false;
  
  // Countdown-Variablen
  bool _showCountdown = false;
  int _countdownNumber = 3;
  Timer? _countdownTimer;
  List<int> _shuffledPlayerOrder = []; // Randomisierte Spieler-Reihenfolge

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
    
    // Initialisiere Animation Controller
    _cardChangeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _cardChangeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardChangeController, curve: Curves.easeInOutCubic),
    );
    
    // Initialisiere AudioPlayer
    _audioPlayer = AudioPlayer();
    
    _roundWordsPool = _getCombinedWords();
    
    if (_roundWordsPool.length < widget.playerNames.length) {
      _notEnoughWords = true;
      return;
    }
    
    // Initialisiere Player-Daten und Scores
    _playerData = List.generate(widget.playerNames.length, (index) => PlayerData(
      name: widget.playerNames[index],
      avatar: widget.playerEmojis[index],
      color: widget.playerColors[index],
      controller: TextEditingController(),
    ));
    
    // Lade akkumulierte Punkte aus vorheriger Runde oder initialisiere neu
    if (widget.cumulativeScores != null && widget.cumulativeScores!.isNotEmpty) {
      _playerScores = List<GameScore>.from(widget.cumulativeScores!);
    } else {
      _playerScores = List.generate(widget.playerNames.length, (index) => GameScore());
    }
    
    _playerWordsSolved = List.generate(widget.playerNames.length, (index) => 0);
    _playerWordsSkipped = List.generate(widget.playerNames.length, (index) => 0);
    
    // Zeitmodus: Lade alle Wörter
    if (widget.isTimeMode) {
      final shuffledWords = List<String>.from(_roundWordsPool)..shuffle();
      _allWordsForTimeMode = shuffledWords;
      _currentWordIndex = 0;
      _currentPlayerTime = widget.timeModeSeconds;
      
      // Starte Zeitmodus
      _startTimeMode();
      return;
    }
    
    // Klassischer Modus: Wörter für Runden - vollständig shufflen für zufällige Reihenfolge
    final shuffledWords = List<String>.from(_roundWordsPool)..shuffle();
    _roundWords = shuffledWords.take(widget.playerNames.length).toList();
    // Stelle sicher, dass _roundWordsPool auch geshuffelt ist für zufällige Wortauswahl
    _roundWordsPool.shuffle();
    
    if (widget.challengesEnabled) {
      // Erweiterte Challenges mit Schwierigkeitsgraden
      final availableChallenges = advancedChallenges.where((challenge) {
        return challenge.categories.any((cat) => widget.selectedCategories.contains(cat));
      }).toList();
      
      if (availableChallenges.isNotEmpty) {
        availableChallenges.shuffle();
        _roundChallenges = availableChallenges.take(widget.playerNames.length).toList();
        _roundDifficulties = _roundChallenges.map((c) => c.difficulty).toList();
      } else {
        // Fallback zu einfachen Challenges - erstelle Challenge-Objekte aus Strings
        final challenges = List<String>.from(_sampleChallenges)..shuffle();
        _roundChallenges = challenges.take(widget.playerNames.length).map((text) => Challenge(
          text: text,
          difficulty: Difficulty.easy,
          categories: widget.selectedCategories,
          timeBonus: 0,
        )).toList();
        _roundDifficulties = List.filled(widget.playerNames.length, Difficulty.easy);
      }
    } else {
      _roundChallenges = [];
      _roundDifficulties = List.filled(widget.playerNames.length, Difficulty.easy);
    }
    
    // Alle Karten sind zu Beginn verdeckt
    _revealedList = List.filled(widget.playerNames.length, false);
    
    // Spieler-Reihenfolge: Nur in Runde 1 shufflen, danach beibehalten
    if (widget.round == 1 || widget.shuffledPlayerOrder == null) {
      _shuffledPlayerOrder = List.generate(widget.playerNames.length, (index) => index)..shuffle();
    } else {
      // Reihenfolge von vorheriger Runde beibehalten
      _shuffledPlayerOrder = List.from(widget.shuffledPlayerOrder!);
    }
    _currentPlayer = 0; // Beginne bei 0
    
    // Starte mit zufälligem Wort für ersten Spieler
    if (_roundWordsPool.isNotEmpty) {
      _currentCardIndex = Random().nextInt(_roundWordsPool.length);
    }
    
    _secondsLeft = widget.roundSeconds ?? 0;
    
    // Starte Countdown nur bei Runde 1 (erste Runde), sonst zeige Zwischenstand
    if (widget.round == 1) {
      _showCountdown = true;
      _startCountdown();
    } else {
      // Ab Runde 2: Zeige Zwischenstand
      _showRoundStandings = true;
    }
  }
  
  void _startCountdown() {
    _countdownNumber = 3;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdownNumber > 1) {
            _countdownNumber--;
          } else {
            _countdownTimer?.cancel();
            _showCountdown = false;
            if (widget.roundSeconds != null) {
              _startTimer();
            }
          }
        });
      }
    });
  }

  void _startTimer() {
    if (widget.roundSeconds == null) return; // Kein Timer
    _timer?.cancel();
    
    // Erweiterte Timer-Logik mit Challenge-Bonus
    int baseTime = widget.roundSeconds!;
    if (_currentPlayer < _roundDifficulties.length) {
      final difficulty = _roundDifficulties[_currentPlayer];
      final challenge = _currentPlayer < _roundChallenges.length ? _roundChallenges[_currentPlayer] : null;
      
      // Zeit-Bonus basierend auf Schwierigkeit und Challenge
      int timeBonus = 0;
      switch (difficulty) {
        case Difficulty.easy:
          timeBonus = 0;
          break;
        case Difficulty.medium:
          timeBonus = 15;
          break;
        case Difficulty.hard:
          timeBonus = 30;
          break;
      }
      
      if (challenge != null) {
        timeBonus += challenge.timeBonus.toInt();
      }
      
      _secondsLeft = baseTime + timeBonus;
    } else {
      _secondsLeft = baseTime;
    }
    
    _isPaused = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_isPaused && mounted) {
        setState(() {
          _secondsLeft--;
        });
        
        // Sound-Effekte nur bei den letzten 5 Sekunden
        if (_secondsLeft <= 5 && _secondsLeft > 0) {
          await SoundHelper.playTick(fast: _secondsLeft <= 3);
        }
        
        // Haptic Feedback bei kritischen Sekunden
        if (_secondsLeft <= 5 && _secondsLeft > 0) {
          VibrationHelper.lightImpact();
        }
        
        if (_secondsLeft <= 0) {
          timer.cancel();
          // Alarm-Sound
          await SoundHelper.playAlarm();
          VibrationHelper.heavyImpact();
          _nextPlayer();
        }
      }
    });
  }


  // Zeitmodus-Funktionen
  void _startTimeMode() {
    setState(() {
      _secondsLeft = _currentPlayerTime;
    });
    _startTimeModeTimer();
  }
  
  void _startTimeModeTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_isPaused && mounted) {
        setState(() {
          _secondsLeft--;
        });
        
        // Sound-Effekte nur bei den letzten 5 Sekunden im Zeitmodus
        if (_secondsLeft <= 5 && _secondsLeft > 0) {
          await SoundHelper.playTick(fast: _secondsLeft <= 3);
          VibrationHelper.lightImpact();
        }
        
        if (_secondsLeft <= 0) {
          timer.cancel();
          // Alarm-Sound im Zeitmodus
          await SoundHelper.playAlarm();
          VibrationHelper.heavyImpact();
          _endPlayerTurnTimeMode();
        }
      }
    });
  }
  
  void _solveWordTimeMode() {
    setState(() {
      _playerWordsSolved[_currentPlayer] = (_playerWordsSolved[_currentPlayer] ?? 0) + 1;
      _playerScores[_currentPlayer].points += 1; // 1 Punkt pro richtige Karte
      _playerScores[_currentPlayer].correctGuesses += 1;
      _nextWordTimeMode();
    });
    // Nur Haptic Feedback (kein Sound)
    VibrationHelper.mediumImpact();
  }
  
  void _skipWordTimeMode() {
    setState(() {
      _playerWordsSkipped[_currentPlayer] = (_playerWordsSkipped[_currentPlayer] ?? 0) + 1;
      _nextWordTimeMode();
    });
    // Nur Haptic Feedback (kein Sound)
    VibrationHelper.lightImpact();
  }
  
  void _nextWordTimeMode() {
    setState(() {
      _currentWordIndex++;
      if (_currentWordIndex >= _allWordsForTimeMode.length) {
        _currentWordIndex = 0;
        _allWordsForTimeMode.shuffle();
      }
      _revealedList = List.filled(widget.playerNames.length, false);
    });
  }
  
  String _getCurrentWordTimeMode() {
    if (_allWordsForTimeMode.isEmpty || _currentWordIndex >= _allWordsForTimeMode.length) {
      return 'Kein Wort';
    }
    return _allWordsForTimeMode[_currentWordIndex];
  }
  
  void _endPlayerTurnTimeMode() {
    _timer?.cancel();
    setState(() {
      _isPaused = false;
    });
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _nextPlayerTimeMode();
      }
    });
  }
  
  void _nextPlayerTimeMode() {
    setState(() {
      _currentPlayer++;
      if (_currentPlayer < widget.playerNames.length) {
        // Zeige Übergangsbildschirm im Zeitmodus
        _showNextPlayerScreen = true;
      } else {
        // Alle Spieler waren dran - Spiel beenden
        _showTimeModeResults();
      }
    });
  }
  
  void _startNextPlayerTimeMode() {
    setState(() {
      _showNextPlayerScreen = false;
      _currentPlayerTime = widget.timeModeSeconds;
      _startTimeMode();
    });
  }
  
  void _showTimeModeResults() {
    _confettiController.play();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xFF181A20).withOpacity(0.95),
      builder: (context) => Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Color(0xFF1E2228),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 40,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Zeitmodus beendet!',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.tealAccent,
                    ),
                  ),
                  SizedBox(height: 24),
                  // Spieler-Statistiken
                  ...List.generate(widget.playerNames.length, (index) {
                    final wordsSolved = _playerWordsSolved[index];
                    final wordsSkipped = _playerWordsSkipped[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: widget.playerColors[index].withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: widget.playerColors[index].withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            widget.playerNames[index],
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: widget.playerColors[index],
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    '$wordsSolved',
                                    style: GoogleFonts.poppins(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                  Text(
                                    'Gelöst',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    '$wordsSkipped',
                                    style: GoogleFonts.poppins(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  Text(
                                    'Übersprungen',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Dialog schließen
                      Navigator.of(context).pop(); // Zurück zu vorherigem Screen
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.tealAccent,
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Fertig',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _nextRound() {
    // Nach jeder Runde zurück zum Hauptmenü
      _roundWords = null;
      _roundChallenges = [];
      _playerOrder = null;
    // Spiel beenden und zurück zum Hauptmenü
      _showModernEndscreen(context);
  }

  // Performance-Optimierung: Entferne _flipCard, da FlipCard das jetzt übernimmt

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

    // Performance-Optimierung: Frühe Rückgabe bei ungültigem Zustand
    if (_currentPlayer >= widget.playerNames.length) {
      return const SizedBox.shrink();
    }

    // Zwischenstand zwischen Runden
    if (_showRoundStandings) {
      return _buildRoundStandings();
    }

    // Übergangsbildschirm für nächsten Spieler
    if (_showNextPlayerScreen) {
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        body: Center(
          child: Container(
            padding: EdgeInsets.all(isWide ? 40 : 32),
            margin: EdgeInsets.symmetric(horizontal: isWide ? 60 : 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: widget.playerColors[_currentPlayer].withOpacity(0.5), width: 2),
              boxShadow: [
                BoxShadow(
                  color: widget.playerColors[_currentPlayer].withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Nächster Spieler',
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 32 : 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.tealAccent,
                  ),
                ),
                SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.playerColors[_currentPlayer].withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      widget.playerEmojis[_currentPlayer],
                      width: isWide ? 100 : 120,
                      height: isWide ? 100 : 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  widget.playerNames[_shuffledPlayerOrder[_currentPlayer]],
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 24 : 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 32),
                Text(
                  'Bereit?',
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 18 : 16,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _startNextPlayer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.playerColors[_currentPlayer],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 48 : 40, vertical: isWide ? 16 : 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Weiter',
                    style: GoogleFonts.poppins(
                      fontSize: isWide ? 18 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_notEnoughWords) {
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [],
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

    // Countdown-Screen anzeigen
    if (_showCountdown) {
      final currentPlayerIndex = _shuffledPlayerOrder.isNotEmpty ? _shuffledPlayerOrder[0] : 0;
      final currentPlayerName = widget.playerNames[currentPlayerIndex];
      
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                currentPlayerName,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.tealAccent,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                '$_countdownNumber',
                style: GoogleFonts.poppins(
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                  color: Colors.tealAccent,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Es geht los!',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  color: Colors.white70,
                ),
              ),
            ],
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
          actions: [],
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
        automaticallyImplyLeading: true, // Stelle sicher, dass der Zurück-Pfeil immer da ist
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Zurück zum Hauptmenü',
        ),
        title: Text(
          'Pantomime',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause, color: Colors.white),
            onPressed: () {
              setState(() {
                _isPaused = !_isPaused;
              });
            },
            tooltip: _isPaused ? 'Fortsetzen' : 'Pausieren',
          ),
          IconButton(
            icon: Icon(Icons.home, color: Colors.white),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            tooltip: 'Zur Hauptseite',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Zeitmodus-spezifische UI
            if (widget.isTimeMode) ...[
              Text(
                widget.playerNames[_shuffledPlayerOrder[_currentPlayer]],
                style: TextStyle(fontSize: isWide ? 28 : 24.sp, color: Colors.tealAccent, fontWeight: FontWeight.bold)
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      _getCurrentWordTimeMode(),
                      style: GoogleFonts.poppins(
                        fontSize: isWide ? 32 : 28.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: _solveWordTimeMode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, size: 20),
                              SizedBox(width: 8),
                              Text('Richtig', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _skipWordTimeMode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.skip_next, size: 20),
                              SizedBox(width: 8),
                              Text('Überspringen', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),
              Text('Zeit: $_secondsLeft s', style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _secondsLeft <= 10 ? Colors.redAccent : Colors.tealAccent,
              )),
              SizedBox(height: 16),
            ] else ...[
              // Klassischer Modus
            Text('Karten für alle Spieler', style: TextStyle(fontSize: isWide ? 28 : 22.sp, color: Colors.tealAccent, fontWeight: FontWeight.bold)),
            SizedBox(height: 24),
            // Optimierte Karten-Anzeige mit FlipCard und Glow-Effekt
            Center(
              child: AnimatedBuilder(
                animation: _cardChangeAnimation,
                builder: (context, child) {
                  // Berechne Glow-Farbe basierend auf Animation
                  double glowIntensity = _cardChangeAnimation.value;
                  
                  // Smooth fading in und out
                  double smoothGlow = 0.0;
                  if (glowIntensity <= 0.5) {
                    smoothGlow = glowIntensity * 2; // 0 -> 1 (0 to 0.5)
                  } else {
                    smoothGlow = (1 - glowIntensity) * 2; // 1 -> 0 (0.5 to 1)
                  }
                  
                  Color glowColor = Color.lerp(
                    widget.playerColors[_currentPlayer],
                    Colors.white,
                    smoothGlow,
                  )!;
                  
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: [
                        BoxShadow(
                          color: glowColor.withOpacity(smoothGlow * 0.95),
                          blurRadius: 40 * smoothGlow,
                          spreadRadius: 15 * smoothGlow,
                        ),
                        BoxShadow(
                          color: Colors.yellowAccent.withOpacity(smoothGlow * 0.5),
                          blurRadius: 60 * smoothGlow,
                          spreadRadius: 5 * smoothGlow,
                        ),
                      ],
                    ),
              child: FlipCard(
                front: _buildCardFront(
                  widget.playerNames[_shuffledPlayerOrder[_currentPlayer]],
                  widget.playerEmojis[_shuffledPlayerOrder[_currentPlayer]],
                  widget.playerColors[_shuffledPlayerOrder[_currentPlayer]],
                  isWide,
                ),
                back: _buildCardBack(
                  widget.playerNames[_shuffledPlayerOrder[_currentPlayer]],
                  widget.playerEmojis[_shuffledPlayerOrder[_currentPlayer]],
                  widget.playerColors[_shuffledPlayerOrder[_currentPlayer]],
                  _roundWordsPool[_currentCardIndex],
                  widget.challengesEnabled && _currentPlayer < _roundChallenges.length ? _roundChallenges[_currentPlayer].text : '',
                  isWide,
                ),
                onFlipBack: () {
                  setState(() {
                    _revealedList[_currentPlayer] = !_revealedList[_currentPlayer];
                  });
                      },
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 32),
            // Aktuelle Punktanzeige
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Text(
                'Punkte: ${_playerScores[_currentPlayer].points}',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            SizedBox(height: 20),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                _correctAnswer();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                elevation: 8,
                                shadowColor: Colors.green.withOpacity(0.3),
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle, size: 20),
                                  SizedBox(width: 8),
                                  Text('Richtig', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                _skipCard();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                elevation: 8,
                                shadowColor: Colors.orange.withOpacity(0.3),
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.skip_next, size: 20),
                                  SizedBox(width: 8),
                                  Text('Überspringen', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
            ),
            SizedBox(height: 18),
            if (widget.roundSeconds != null) ...[
              // Timer-Anzeige wie bisher
              Text('Zeit: $_secondsLeft s', style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _secondsLeft <= 10 ? Colors.redAccent : Colors.tealAccent,
                shadows: [Shadow(blurRadius: 8, color: Colors.black45, offset: Offset(0, 2))],
              )),
            ] else ...[
              // Kein Zeitlimit
              Text('Zeit: Unbegrenzt', style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.tealAccent,
                shadows: [Shadow(blurRadius: 8, color: Colors.black45, offset: Offset(0, 2))],
              )),
            ],
            ], // Ende else-Block für klassischen Modus
          ],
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
        gradient: LinearGradient(
          colors: [Color(0xFF38F9D7), Color(0xFF6D5BFF)], // Nur 2 Farben für smoother Übergang
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 1.0], // Smooth, gleichmäßiger Übergang
        ),
        borderRadius: BorderRadius.circular(36),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 32, offset: Offset(0, 12))],
      ),
      padding: EdgeInsets.all(isWide ? 18 : 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // Verhindert Overflow
        children: [
          ClipOval(child: Image.asset(avatar, width: isWide ? 64 : 100.w, height: isWide ? 64 : 100.w, fit: BoxFit.cover)),
          SizedBox(height: isWide ? 12 : 18.h),
          Flexible(
            child: Text(name, textAlign: TextAlign.center, style: TextStyle(fontSize: isWide ? 22 : 28.sp, fontWeight: FontWeight.bold, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          SizedBox(height: isWide ? 6 : 10.h), // Reduziert wenn Challenge da ist
          Flexible(
            flex: challenge != null && challenge.isNotEmpty ? 2 : 3, // Mehr Platz für Word wenn keine Challenge
            child: Text(word, style: TextStyle(fontSize: isWide ? 18 : 26.sp, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center, maxLines: challenge != null && challenge.isNotEmpty ? 5 : 6, overflow: TextOverflow.fade, softWrap: true), // Mehr Zeilen und softWrap für vollständige Anzeige
          ),
          if (challenge != null && challenge.isNotEmpty) ...[
            SizedBox(height: isWide ? 6 : 8.h), // Reduzierter Abstand
            Flexible(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 4 : 8.w),
                child: Text(challenge, style: TextStyle(fontSize: isWide ? 12 : 15.sp, color: Colors.white70, fontStyle: FontStyle.italic), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
          SizedBox(height: isWide ? 6 : 8.h), // Reduzierter Abstand
          Text('Zum Verdecken tippen', style: TextStyle(fontSize: isWide ? 10 : 13.sp, color: Colors.white.withOpacity(0.7))), // Kleinere Schrift
        ],
      ),
    );
  }

  void _showModernEndscreen(BuildContext context, {List<GameScore>? finalScores}) {
    _confettiController.play();
    
    // Verwende übergebene finale Scores oder berechne sie neu
    if (finalScores != null) {
      _playerScores = finalScores;
    }
    
    // Berechne Awards basierend auf finalen Scores
    _calculateFinalScores();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xFF181A20).withOpacity(0.95),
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
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.numberOfRounds > 1 ? 'Spiel beendet!' : 'Runde beendet!',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.tealAccent,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Punkte-Anzeige
                    if (widget.showPoints) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.tealAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '🏆 Rangliste',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.tealAccent,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ..._getSortedPlayers().take(3).map((player) => _buildScoreRow(player)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    // Spieler-Grid mit erweiterten Informationen
                    SizedBox(
                      height: 200,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.playerNames.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final player = _playerData[i];
                          final score = _playerScores[i];
                          final word = _roundWords != null && i < _roundWords!.length ? _roundWords![i] : '-';
                          final challenge = i < _roundChallenges.length ? _roundChallenges[i] : null;
                          final difficulty = i < _roundDifficulties.length ? _roundDifficulties[i] : Difficulty.easy;
                          
                          return _EndScreenPlayerCard(
                            playerName: player.name,
                            playerAvatar: player.avatar,
                            word: word,
                            challenge: challenge?.text,
                            difficulty: difficulty,
                            points: score.points,
                            awards: score.awards,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: ElevatedButton(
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
                                    showPoints: widget.showPoints,
                                    hapticFeedback: widget.hapticFeedback,
                                    isTimeMode: widget.isTimeMode,
                                    timeModeSeconds: widget.timeModeSeconds,
                                    numberOfRounds: widget.numberOfRounds,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.tealAccent,
                              foregroundColor: Colors.black,
                              minimumSize: const Size(120, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            child: const Text('Nochmal spielen'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Flexible(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Dialog schließen
                              Navigator.of(context).pop(); // Zurück zum Spielemenü (nicht zum Hauptmenü)
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.tealAccent,
                              foregroundColor: Colors.black,
                              minimumSize: const Size(120, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            child: const Text('Zurück zum Menü'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _calculateFinalScores() {
    for (int i = 0; i < _playerScores.length; i++) {
      final score = _playerScores[i];
      final roundPoints = _playerWordsSolved[i];
      final totalPoints = score.points;
      
      // Stelle sicher, dass Korrekt-Angaben mindestens den Gesamtpunkten entsprechen
      if (score.correctGuesses < totalPoints) {
        score.correctGuesses = totalPoints;
      }
      score.fastestGuess = 0; // Wird aktuell nicht verwendet
      
      // Awards basierend auf Performance
      if (totalPoints >= 10) {
        score.addAward('🏆 Pantomime-Meister');
      }
      if (score.correctGuesses >= 5) {
        score.addAward('🎯 Präzisions-Schütze');
      }
      if (totalPoints >= 7 && _playerWordsSkipped[i] <= 1) {
        score.addAward('⚡ Blitz-Schnell');
      }
      if (roundPoints >= 5) {
        score.addAward('🔥 Rundenheld');
      }
    }
  }
  
  List<PlayerData> _getSortedPlayers() {
    final sortedPlayers = List<PlayerData>.from(_playerData);
    sortedPlayers.sort((a, b) {
      final indexA = _playerData.indexOf(a);
      final indexB = _playerData.indexOf(b);
      return _playerScores[indexB].points.compareTo(_playerScores[indexA].points);
    });
    return sortedPlayers;
  }
  
  Widget _buildScoreRow(PlayerData player) {
    final index = _playerData.indexOf(player);
    final score = _playerScores[index];
    final rank = _getSortedPlayers().indexOf(player) + 1;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            '#$rank',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: rank == 1 ? Colors.amber : 
                     rank == 2 ? Colors.grey : 
                     rank == 3 ? Colors.brown : Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          ClipOval(
            child: Image.asset(
              player.avatar,
              width: 24,
              height: 24,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              player.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '${score.points} Pkt',
            style: TextStyle(
              color: Colors.tealAccent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _playFlipSound() async {
    // Audio wurde durch Haptic Feedback ersetzt
  }

  // Neue Funktionen für verbessertes Spielprinzip (wie Charade-Modus)
  void _correctAnswer() {
    if (widget.isTimeMode) {
      _solveWordTimeMode();
      return;
    }
    
    setState(() {
      _playerWordsSolved[_currentPlayer]++;
      _playerScores[_currentPlayer].points += 1;
      _playerScores[_currentPlayer].correctGuesses += 1;
    });
    
    // Nur Haptic Feedback (kein Sound)
    VibrationHelper.mediumImpact();
    
    _nextCard(); // Nächste Karte (wie im Charade-Modus)
  }

  void _skipCard() {
    if (widget.isTimeMode) {
      _skipWordTimeMode();
      return;
    }
    
    setState(() {
      _playerWordsSkipped[_currentPlayer]++;
    });
    
    // Nur Haptic Feedback (kein Sound)
    VibrationHelper.lightImpact();
    
    _nextCard(); // Nächste Karte (wie im Charade-Modus)
  }

  void _nextCard() {
    // Starte Animation für neuen Karteneffekt
    _cardChangeController.forward(from: 0.0);
    
    setState(() {
      // Zufällige neue Karte auswählen statt sequenziell
      if (_roundWordsPool.isNotEmpty) {
        _currentCardIndex = Random().nextInt(_roundWordsPool.length);
      } else {
        _currentCardIndex = (_currentCardIndex + 1) % _roundWordsPool.length;
      }
      _revealedList[_currentPlayer] = false; // Karte zurücksetzen
    });
    
    // Nach kurzer Pause Animation zurücksetzen
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _cardChangeController.reset();
      }
    });
    
    // Timer läuft weiter, Spieler kann weitere Karten erraten
  }

  void _nextPlayer() {
    if (!mounted) return;
    
    setState(() {
      _currentPlayer++;
      if (_currentPlayer < _shuffledPlayerOrder.length) {
        // Zeige Übergangsbildschirm
        _showNextPlayerScreen = true;
      } else {
        // Alle Spieler waren dran - prüfe ob noch Runden übrig sind
        _timer?.cancel();
        final int currentRoundNumber = widget.round;
        
        if (currentRoundNumber < widget.numberOfRounds) {
          // Nächste Runde starten - Reihenfolge und Punkte weitergeben
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => GameStartScreen(
                playerNames: widget.playerNames,
                playerEmojis: widget.playerEmojis,
                playerColors: widget.playerColors,
                round: currentRoundNumber + 1,
                challengesEnabled: widget.challengesEnabled,
                selectedCategories: widget.selectedCategories,
                roundSeconds: widget.roundSeconds,
                showPoints: widget.showPoints,
                hapticFeedback: widget.hapticFeedback,
                isTimeMode: widget.isTimeMode,
                timeModeSeconds: widget.timeModeSeconds,
                numberOfRounds: widget.numberOfRounds,
                shuffledPlayerOrder: _shuffledPlayerOrder, // Reihenfolge beibehalten
                cumulativeScores: _playerScores, // Akkumulierte Punkte weitergeben
              ),
            ),
          );
        } else {
          // Alle Runden vorbei - Endscreenshot zeigen mit finalen Punkten
          _showModernEndscreen(context, finalScores: _playerScores);
        }
      }
    });
  }
  
  void _startNextPlayer() {
    setState(() {
      _showNextPlayerScreen = false;
      _revealedList[_currentPlayer] = false;
      // Wähle zufälliges Wort für neuen Spieler
      if (_roundWordsPool.isNotEmpty) {
        _currentCardIndex = Random().nextInt(_roundWordsPool.length);
      }
      _startTimer();
    });
  }
  
  void _continueToNextRound() {
    setState(() {
      _showRoundStandings = false;
      _showNextPlayerScreen = true;
    });
  }


  Widget _buildPlayerBadge(String emojiOrPath, {double size = 24}) {
    final value = emojiOrPath.trim();
    final looksLikeAsset = value.startsWith('assets/');
    
    if (looksLikeAsset) {
      return ClipOval(
        child: Image.asset(
          value,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person, size: size * 0.65, color: Colors.white70),
          ),
        ),
      );
    }
    
    return Text(
      value,
      style: TextStyle(fontSize: size),
    );
  }
  
  Widget _buildRoundStandings() {
    final isWide = MediaQuery.of(context).size.width > 700;
    
    // Sortiere Spieler nach Punkten
    final sortedPlayers = List.generate(widget.playerNames.length, (index) {
      return {
        'index': index,
        'name': widget.playerNames[index],
        'score': _playerScores[index].points,
        'color': widget.playerColors[index],
        'emoji': widget.playerEmojis[index],
      };
    })..sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Container(
          padding: EdgeInsets.all(isWide ? 40 : 32),
          margin: EdgeInsets.symmetric(horizontal: isWide ? 60 : 24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.purpleAccent.withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Zwischenstand',
                style: GoogleFonts.poppins(
                  fontSize: isWide ? 32 : 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.purpleAccent,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Runde ${widget.round - 1} von ${widget.numberOfRounds}',
                style: GoogleFonts.poppins(
                  fontSize: isWide ? 18 : 16,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 32),
              ...sortedPlayers.map((player) => Container(
                margin: EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (player['color'] as Color).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (player['color'] as Color).withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildPlayerBadge(
                          player['emoji'] as String,
                          size: isWide ? 32 : 28,
                        ),
                        SizedBox(width: 12),
                        Text(
                          player['name'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: isWide ? 18 : 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${player['score']} Punkte',
                      style: GoogleFonts.poppins(
                        fontSize: isWide ? 18 : 16,
                        fontWeight: FontWeight.bold,
                        color: (player['color'] as Color),
                      ),
                    ),
                  ],
                ),
              )),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  VibrationHelper.selectionClick();
                  _continueToNextRound();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'Weiter zur Runde ${widget.round}',
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 18 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _timer?.cancel();
    _cardChangeController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}

// Entfernt - ersetzt durch PlayerData Klasse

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
    'Kaffeemaschine reparieren', 'Regenschirm umdrehen', 'Schlüsselbund sortieren', 'Kühlschrank abtauen', 'Bettlaken falten', 'Kerze auspusten', 'Fahrradkette ölen', 'Blumen umtopfen', 'Paketband abrollen', 'Kaffeefilter wechseln',
    'TikTok-Dance aufnehmen', 'CapCut-Template bauen', 'NPC-Stream imitieren', 'Trend-Sound vorbereiten', 'Sigma-Pose üben', 'Skibidi Dance üben', 'Storytime-Clip planen', 'Live-Emoji-Rain sammeln', 'Duett anfragen', 'Hashtag-Challenge starten',
    'Staubsaugerbeutel leeren', 'Bügeleisen reinigen', 'Klingel reparieren', 'Fensterrahmen streichen', 'Mülltonne spülen', 'Kaffeebohnen mahlen', 'Wasserkocher entkalken', 'Handtuch falten', 'Schuhe polieren', 'Kerze anzünden',
    'Bettlaken wechseln', 'Kühlschrank organisieren', 'Schublade sortieren', 'Kaffeetasse spülen', 'Kerze auspusten', 'Fahrrad reparieren', 'Blumen gießen', 'Paket öffnen', 'Kaffeefilter einsetzen', 'Staubsauger leeren',
    'Bügeleisen reinigen', 'Klingel reparieren', 'Fenster putzen', 'Mülltonne leeren', 'Kaffeebohnen kaufen', 'Wasserkocher reinigen', 'Handtuch aufhängen', 'Schuhe putzen', 'Kerze anzünden', 'Bettlaken falten',
    'Kühlschrank aufräumen', 'Schublade organisieren', 'Kaffeetasse trocknen', 'Kerze auspusten', 'Fahrrad warten', 'Blumen düngen', 'Paket versenden', 'Kaffeefilter wechseln', 'Staubsauger reparieren', 'Bügeleisen reinigen',
    'Klingel installieren', 'Fenster öffnen', 'Mülltonne reinigen', 'Kaffeebohnen rösten', 'Wasserkocher entkalken', 'Handtuch waschen', 'Schuhe schnüren', 'Kerze anzünden', 'Bettlaken wechseln', 'Kühlschrank reinigen',
    'Bücherregal einräumen', 'Schublade aufräumen', 'Tisch abwischen', 'Stuhl rücken', 'Lampe reparieren', 'Steckdose prüfen', 'Wand streichen', 'Nagel einschlagen', 'Batterien wechseln', 'Fernbedienung suchen',
    'Kabel entwirren', 'Karton falten', 'Müll rausbringen', 'Kühlschrank füllen', 'Essen bestellen', 'Wasserkocher entkalken', 'Kissen aufschütteln', 'Decke falten', 'Vorhänge zuziehen', 'Fenster öffnen',
    'Schlüssel abziehen', 'Tasche packen', 'Jacke aufhängen', 'Schuhe putzen', 'Handy suchen', 'Brille putzen', 'Uhr stellen', 'Wecker ausschalten', 'Kaffee kochen', 'Tee aufgießen',
    'Zähne putzen', 'Duschen', 'Haare kämmen', 'Rasieren', 'Decken machen', 'Wäsche waschen', 'Wäsche aufhängen', 'Bügeln', 'Einkaufen gehen', 'Kochen',
    'Spülen', 'Tisch decken', 'Geschirr abräumen', 'Staub wischen', 'Boden wischen', 'Fenster putzen', 'Bad putzen', 'Küche aufräumen', 'Wohnzimmer aufräumen', 'Schlafzimmer aufräumen',
    'Post holen', 'Paket abholen', 'Müll trennen', 'Recycling sortieren', 'Blumen gießen', 'Pflanzen umtopfen', 'Rasen mähen', 'Hecke schneiden', 'Laub harken', 'Schnee schippen',
    // Erweiterte Begriffe
    'Essen', 'Schlafen', 'Lesen', 'Fernsehen', 'Telefonieren', 'Gehen', 'Laufen', 'Sitzen', 'Stehen', 'Lachen',
    'Spazieren', 'Joggen', 'Frühstück', 'Mittagessen', 'Abendessen', 'Aufwachen', 'Einschlafen', 'Arbeiten', 'Lernen', 'Schreiben',
    'Zeitung lesen', 'Kaffee trinken', 'Tee trinken', 'Wasser trinken', 'Zähneputzen', 'Haare waschen', 'Anziehen', 'Ausziehen', 'Schuhe anziehen',
    'Tür öffnen', 'Tür schließen', 'Fenster öffnen', 'Licht anmachen', 'Licht ausmachen', 'Radio hören', 'Brief schreiben', 'E-Mail schreiben', 'Nachrichten schicken',
    'Bett machen', 'Wäsche trocknen', 'Wäsche sortieren', 'Kleidung bügeln', 'Schuhe binden', 'Koffer packen', 'Koffer auspacken', 'Tasche packen', 'Tasche leeren',
    'Regal sortieren', 'Bücher sortieren', 'Zeitschriften sortieren', 'Post sortieren', 'Rechnungen sortieren', 'Schnee schippen', 'Blätter zusammenrechen', 'Kompost umsetzen', 'Garten umgraben', 'Beete anlegen',
    'Computer programmieren', 'Regal aufbauen', 'Waschmaschine installieren', 'Steckdose anschließen', 'Wasserhahn reparieren', 'Türschloss wechseln', 'Batterie laden', 'WLAN Router einrichten', 'Passwort zurücksetzen', 'Cloud Backup erstellen',
    'App installieren', 'Software updaten', 'Betriebssystem installieren', 'Festplatte formatieren', 'Virus entfernen', 'Netzwerk einrichten', 'Drucker konfigurieren', 'Smartphone einrichten', 'Tablet konfigurieren', 'Smartwatch synchronisieren',
    'Steckdose montieren', 'Lampenfassung wechseln', 'Leuchtmittel wechseln', 'Schalter anschließen', 'Klingelanlage installieren', 'Dichtung wechseln', 'Heizung entlüften', 'Klimaanlage warten', 'Staubsauger reparieren',
    'Möbel zusammenbauen', 'Regal montieren', 'Schrank aufbauen', 'Tisch reparieren', 'Stuhl reparieren', 'Fahrrad reparieren', 'Reifen wechseln', 'Kette ölen', 'Bremsen nachstellen', 'Licht reparieren',
    'Auto waschen', 'Auto polieren', 'Öl wechseln', 'Scheibenwischer wechseln', 'Garage aufräumen', 'Keller aufräumen', 'Dachboden aufräumen', 'Schuppen aufräumen', 'Werkzeug sortieren',
    'Kabel organisieren', 'Stecker reparieren', 'Adapter kaufen', 'Ladegerät finden', 'USB-Stick formatieren',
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
    'Psychologe', 'Therapeut', 'Erzieher', 'Kindergärtner', 'Dozent', 'Professor', 'Doktorant', 'Forscher', 'Laborant', 'Techniker',
    'Ingenieur', 'Maschinenbauer', 'Energietechniker', 'Umweltingenieur', 'Informatiker', 'Systemadministrator', 'Datenanalyst', 'UX-Designer', 'Webdesigner', 'Grafikdesigner',
    // Erweiterte Berufe
    'Schüler', 'Student', 'Doktor', 'Sanitäter', 'Rettungssanitäter', 'Notarzt', 'Krankenpfleger', 'Krankenschwester', 'Hebamme',
    'Konditor', 'Metzger', 'Floristin', 'Gärtnerin', 'Tierpflegerin', 'Veterinär', 'Tierärztin', 'Jäger', 'Förster',
    'Archäologe', 'Balletttänzer', 'Chirurg', 'Dirigent', 'Geologe', 'Kameramann', 'Klempner', 'Kurier', 'Meteorologe', 'Übersetzer',
    'Architekt', 'Grafikdesigner', 'Webdesigner', 'UX Designer', 'UI Designer', 'Produktdesigner', 'Modedesigner', 'Innenarchitekt', 'Landschaftsarchitekt',
    'Schriftsteller', 'Autor', 'Reporter', 'Redakteur', 'Lektor', 'Dolmetscher', 'Fremdsprachenkorrespondent', 'Werbetexter',
    'Programmierer', 'Softwareentwickler', 'Webentwickler', 'App Entwickler', 'IT-Support', 'Datenbankadministrator', 'Netzwerkadministrator', 'Cybersicherheitsexperte', 'Ethical Hacker',
    'Marketing Manager', 'Vertriebsmitarbeiter', 'Account Manager', 'Projektmanager', 'Eventmanager', 'PR Manager', 'Social Media Manager', 'Content Manager', 'SEO Experte', 'Online Marketing Manager',
    'Finanzberater', 'Bankkaufmann', 'Investmentbanker', 'Versicherungsvertreter', 'Immobilienmakler', 'Steuerberater', 'Wirtschaftsprüfer', 'Buchhalter', 'Controller', 'CFO',
    'Personal Manager', 'Recruiter', 'Headhunter', 'Coach', 'Trainer', 'Berater', 'Unternehmensberater', 'Strategieberater', 'Change Manager', 'Organisationsentwickler',
    'Astrophysiker', 'Neurochirurg', 'Quantenphysiker', 'Biorobotics-Entwickler', 'Forensiker', 'Kryptograph', 'Epigenetiker',
    'Marinebiologe', 'Seismologe', 'Virologe', 'Pharmakologe', 'Ethnologe', 'Klimatologe', 'Astrobiologe', 'Psychoneurolinguist',
    'Nuklearingenieur', 'Biotechnologe', 'Gentechniker', 'Nanotechnologe', 'Materialwissenschaftler', 'Chemieingenieur', 'Energietechniker', 'Mechatroniker', 'Robotikingenieur',
    'Neurobiologe', 'Kognitionswissenschaftler', 'Psychiater', 'Neurologe', 'Kardiologe', 'Onkologe', 'Immunologe', 'Endokrinologe', 'Hämatologe', 'Dermatologe',
    'Patentanwalt', 'Mediator', 'Staatsanwalt', 'Notar', 'Rechtsanwaltsfachangestellter', 'Rechtspfleger', 'Justizvollzugsbeamter', 'Gerichtsvollzieher', 'Betriebswirt',
    'Diplomat', 'Botschafter', 'Konsul', 'UN Delegierter', 'EU Kommissar', 'Parlamentarier', 'Minister', 'Bürgermeister', 'Landrat', 'Regierungspräsident',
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
    'Hamster', 'Meerschweinchen', 'Chinchilla', 'Kaninchen', 'Gecko', 'Iguana', 'Schildkröte', 'Salamander', 'Axolotl', 'Geier',
    'Adler', 'Falke', 'Bussard', 'Rabe', 'Krähe', 'Elster', 'Meise', 'Fink', 'Amsel', 'Rotkehlchen',
    // Erweiterte Tiere
    'Welpe', 'Kätzchen', 'Wellensittich', 'Kanarienvogel', 'Goldfisch', 'Koi', 'Hamster', 'Meerschweinchen', 'Hase', 'Ratte',
    'Chinchilla', 'Degu', 'Streifenhörnchen', 'Rennmaus', 'Pony', 'Esel', 'Maultier', 'Rind', 'Ochse', 'Bulle',
    'Kalb', 'Büffel', 'Sau', 'Eber', 'Ferkel', 'Lamm', 'Widder', 'Geiß', 'Bock',
    'Löwin', 'Tigerin', 'Leopard', 'Jaguar', 'Gepard', 'Puma', 'Panther', 'Luchs',
    'Braunbär', 'Schwarzbär', 'Eisbär', 'Waschbär', 'Wallaby', 'Wombat',
    'Afrikanischer Elefant', 'Asiatischer Elefant', 'Flusspferd', 'Okapi', 'Pferdantilope',
    'Schimpanse', 'Makak', 'Meerkatze', 'Kapuzineraffe', 'Klammeraffe', 'Spider Monkey', 'Howler Affe',
    'Kojote', 'Schakal', 'Hyäne', 'Dingo', 'Wildhund', 'Rotluchs', 'Schneeleopard',
    'Orca', 'Buckelwal', 'Blauwal', 'Schwertwal', 'Tümmler', 'Schweinswal', 'Beluga', 'Narwal',
    'Weißer Hai', 'Hammerhai', 'Tigerhai', 'Manta Rochen', 'Stachelrochen', 'Adlerrochen', 'Stechrochen', 'Riffhai',
    'Ameisenbär', 'Chamäleon', 'Lemur', 'Mantis', 'Oktopus', 'Quokka', 'Seepferdchen', 'Tapir', 'Platypus', 'Aye-Aye',
    'Tarsier', 'Fossa', 'Numbat', 'Vogelspinne', 'Rote Chile Vogelspinne', 'Mexikanische Rotknie Vogelspinne', 'Tarantel', 'Skorpion', 'Springspinne', 'Wolfsspinne',
    'Kreuzspinne', 'Gartenkreuzspinne', 'Kobra', 'Python', 'Boa', 'Viper', 'Klapperschlange', 'Mamba', 'Taipan', 'Tigerotter',
    'Ringelnatter', 'Gecko', 'Leguan', 'Warane', 'Agame', 'Skink', 'Bartagame', 'Anolis', 'Gila Monster',
    'Frosch', 'Kröt', 'Salamander', 'Molch', 'Unke', 'Laubfrosch', 'Pfeilgiftfrosch', 'Schwertschwanzmolch',
    'Kauz', 'Steinkauz', 'Waldkauz', 'Schleiereule', 'Schneeeule', 'Zwergohreule', 'Raufußkauz', 'Sperlingskauz',
    'Möwe', 'Seeschwalbe', 'Kormoran', 'Reiher', 'Marienkäfer', 'Wespe', 'Hornisse', 'Termite', 'Maikäfer', 'Rüsselkäfer',
    'Motte', 'Libelle', 'Heuschrecke', 'Grille', 'Zikade', 'Floh', 'Laus', 'Wanze', 'Milbe', 'Zecke',
    'Seestern', 'Seeigel', 'Seegurke', 'Koralle', 'Anemone', 'Seeschnecke', 'Muschel', 'Austern',
    'Krabbe', 'Hummer', 'Garnele', 'Krebs', 'Flusskrebs', 'Taschenkrebs', 'Einsiedlerkrebs', 'Assel', 'Meeresassel',
  ],
  'Sportarten': [
    'Fußball', 'Basketball', 'Tennis', 'Schwimmen', 'Laufen', 'Radfahren', 'Boxen', 'Turnen', 'Golf', 'Volleyball',
    'Handball', 'Eishockey', 'Skifahren', 'Snowboarden', 'Reiten', 'Rudern', 'Klettern', 'Surfen', 'Tischtennis', 'Badminton',
    'Baseball', 'Ringen', 'Fechten', 'Judo', 'Skaten', 'Motorradrennen', 'Formel 1', 'Dart', 'Billard', 'Bowling',
    'Schach', 'Rugby', 'Cricket', 'Segeln', 'Windsurfen', 'Triathlon', 'Marathon', 'Hürdenlauf', 'Speerwurf', 'Diskus',
    'Hochsprung', 'Weitsprung', 'Stabhochsprung', 'Synchronschwimmen', 'Eiskunstlauf', 'Bobsport', 'Curling', 'Kanu', 'Wrestling', 'Kickboxen',
    'Taekwondo', 'Karate', 'Jiu-Jitsu', 'Sumo', 'Bogenschießen', 'Schießen', 'Biathlon', 'Nordic Walking', 'Eisklettern', 'Snowkiten',
    'Wasserspringen', 'Turmspringen', 'Synchronspringen', 'Kunstturnen', 'Rhythmische Sportgymnastik', 'Trampolinspringen', 'Cheerleading', 'Basejumping', 'Parkour', 'Slackline',
    // Erweiterte Sportarten
    'Sprint', 'Halbmarathon', 'Ultra Marathon', 'Wandern', 'Bergsteigen', 'Mountainbiken',
    'Brustschwimmen', 'Kraulen', 'Rückenschwimmen', 'Delfin', 'Wasserspringen', 'Synchronschwimmen', 'Wasserball', 'Tauchen', 'Schnorcheln',
    'Beachvolleyball', 'Squash', 'American Football', 'Australian Football', 'Gaelic Football', 'Hurling', 'Lacrosse', 'Polo', 'Floorball', 'Unihockey',
    'Degen', 'Florett', 'Säbel', 'Bogensport', 'Ringen', 'Muay Thai', 'Taekwondo', 'Aikido', 'Brazilian Jiu-Jitsu', 'MMA',
    'Bouldern', 'Free Climbing', 'Alpinismus', 'Hochtouren', 'Mixed Climbing', 'Dry Tooling',
    'Kitesurfen', 'Wellenreiten', 'Bodyboarding', 'Paddeln', 'Kanufahren', 'Rafting', 'Stand Up Paddling',
    'Duathlon', 'Aquathlon', 'Ironman', 'Half Ironman', 'Sprint Triathlon', 'Olympic Triathlon', 'Open Water Schwimmen', 'Meeresschwimmen',
    'Zirkeltraining', 'Crossfit', 'Functional Training', 'HIIT', 'Tabata', 'Fartlek', 'Interval Training', 'Hügeltraining', 'Tempo-Lauf', 'Progression Run',
    'Langlauf', 'Nordic Skating', 'Eislaufen', 'Eisstockschießen', 'Eisschnelllauf', 'Shorttrack',
    'Dressur', 'Springreiten', 'Westernreiten', 'Voltigieren', 'Fahren', 'Distanzreiten', 'Rennreiten', 'Polocrosse',
    'Minigolf', 'Disc Golf', 'Footgolf', 'Speedgolf', 'Crossgolf', 'Putting', 'Driving Range',
    'Standardtanz', 'Lateinamerikanischer Tanz', 'Ballett', 'Hip Hop', 'Breakdance', 'Salsa', 'Bachata', 'Tango', 'Swing',
    'Bungee Jumping', 'Skydiving', 'Base Jumping', 'Wingsuit Flying', 'Paragliding', 'Hang Gliding', 'Parasailing', 'Zorbing', 'Canyoning',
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
    'Titanic', 'Jurassic Park', 'Matrix', 'Inception', 'Avatar', 'Titanic', 'Forrest Gump', 'The Godfather', 'Pulp Fiction', 'Fight Club',
    'The Lion King', 'Aladdin', 'Mulan', 'Tarzan', 'Hercules', 'Beauty and the Beast', 'The Little Mermaid', 'Moana', 'Encanto', 'Coco',
    'The Avengers', 'Black Panther', 'Captain America', 'Thor', 'Hulk', 'Deadpool', 'Wolverine', 'X-Men', 'Transformers', 'Fast & Furious',
    'Stranger Things', 'The Walking Dead', 'House of Cards', 'The Crown', 'The Office', 'How I Met Your Mother', 'The Big Bang Theory', 'Black Mirror', 'Westworld', 'Money Heist',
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
    // Erweiterte Kinder-Aktivitäten
    'Spielen', 'Lachen', 'Rennen', 'Springen', 'Singen', 'Zeichnen', 'Lego Technic', 'Bücher lesen', 'Basteln', 'Verstecken spielen',
    'Fahrrad fahren', 'Scooter fahren', 'Schlitten fahren', 'Schneemann bauen',
    'Bauklötze stapeln', 'Fingerpuppen spielen', 'Hüpfseil springen', 'Mikado spielen', 'Sandburg bauen',
    'Teddybär kuscheln', 'Xylophon spielen', 'Yoyo tricksen', 'Zaubertricks', 'Gummitwist', 'Himmel und Hölle',
    'Murmelspiel', 'Kartenspiel', 'Mensch ärgere dich nicht', 'Brettspiel', 'Lego Technic', 'Knete formen', 'Origami falten',
    'Chemie-Experiment', 'Roboter bauen', 'Mathematik-Rätsel lösen', 'Schach spielen', 'Programmieren lernen',
    'Musik komponieren', 'Theaterstück proben', 'Tanz-Choreografie einstudieren', 'Akrobatik üben', 'Zaubertrick einüben',
  ],
  'Essen & Trinken': [
    'Pizza', 'Spaghetti', 'Suppe', 'Salat', 'Brot', 'Kuchen', 'Eis', 'Apfel', 'Banane', 'Wassermelone',
    'Käse', 'Wurst', 'Milch', 'Kaffee', 'Tee', 'Cola', 'Wasser', 'Saft', 'Pommes', 'Hamburger',
    'Schokolade', 'Bonbon', 'Keks', 'Joghurt', 'Müsli', 'Brötchen', 'Croissant', 'Donut', 'Pfannkuchen', 'Gurke',
    'Tomate', 'Karotte', 'Paprika', 'Traube', 'Birne', 'Pfirsich', 'Erdbeere', 'Kirsche', 'Ananas', 'Kiwi',
    'Mango', 'Avocado', 'Lachs', 'Hähnchen', 'Steak', 'Schnitzel', 'Lasagne', 'Risotto', 'Curry', 'Falafel',
    'Sushi', 'Pasta', 'Burrito', 'Taco', 'Nachos', 'Guacamole', 'Hummus', 'Pita', 'Nudeln', 'Reis',
    'Hähnchenbrust', 'Lachsfilet', 'Garnelen', 'Krabben', 'Muscheln', 'Thunfisch', 'Forelle', 'Zander', 'Braten', 'Gulasch',
    'Kebab', 'Döner', 'Gyros', 'Paella', 'Tapas', 'Fondue', 'Raclette', 'Quiche', 'Tarte', 'Tiramisu',
    'Mousse', 'Pudding', 'Milchshake', 'Smoothie', 'Latte', 'Cappuccino', 'Espresso', 'Macchiato', 'Frappé', 'Heißer Kakao',
    'Baguette', 'Brezel', 'Bagel', 'Muffin', 'Brownie', 'Cupcake', 'Torte', 'Strudel', 'Waffel', 'Crepe',
    // Erweiterte Essen & Trinken Begriffe
    'Brot', 'Butter', 'Käse', 'Wurst', 'Eier', 'Milch', 'Orange', 'Tomate',
    'Kartoffel', 'Fleisch', 'Fisch', 'Quark', 'Frischkäse', 'Salami', 'Schinken', 'Bacon',
    'Kartoffeln', 'Bratkartoffeln', 'Kartoffelsalat', 'Kartoffelpuffer', 'Kartoffelbrei', 'Pellkartoffeln', 'Ofenkartoffeln', 'Wedges', 'Chips',
    'Nudeln', 'Spaghetti', 'Penne', 'Fusilli', 'Linguine', 'Lasagne', 'Ravioli', 'Tortellini', 'Gnocchi', 'Tagliatelle',
    'Avocado toast', 'Bruschetta', 'Döner', 'Falafel', 'Gazpacho',
    'Margherita Pizza', 'Hawaii', 'Pepperoni', 'Quattro Stagioni', 'Calzone', 'Flammkuchen', 'Focaccia', 'Pide', 'Lahmacun',
    'Sushi', 'Maki', 'Nigiri', 'Sashimi', 'California Roll', 'Dragon Roll', 'Philadelphia Roll', 'Tempura Roll', 'Chirashi', 'Gunkan',
    'Carbonara', 'Bolognese', 'Amatriciana', 'Arrabbiata', 'Pesto', 'Aglio e Olio', 'Cacio e Pepe', 'Vongole', 'Frutti di Mare',
    'Filet', 'Ribeye', 'T-Bone', 'Entrecôte', 'Rumpsteak', 'Roulade',
    'Caesar Salad', 'Griechischer Salat', 'Caprese', 'Waldorfsalat', 'Kartoffelsalat', 'Nudelsalat', 'Reissalat', 'Krautsalat', 'Feldsalat',
    'Tomatenuppe', 'Hühnersuppe', 'Minestrone', 'Gazpacho', 'Borscht', 'Miso Suppe', 'Pho', 'Ramen', 'Gulaschsuppe',
    'Foie Gras', 'Caviar', 'Truffle Pasta', 'Wagyu Beef', 'Molecular Gastronomy', 'Sous Vide', 'Fermentieren',
    'Kombucha brauen', 'Käse reifen', 'Wein degustieren', 'Cocktail mixen', 'Sake', 'Whiskey', 'Champagner',
    'Rotwein', 'Weißwein', 'Rosé', 'Prosecco', 'Sekt', 'Likör', 'Schnaps', 'Gin',
    'Mojito', 'Pina Colada', 'Margarita', 'Cosmopolitan', 'Martini', 'Old Fashioned', 'Negroni', 'Manhattan', 'Daiquiri',
    'Espresso', 'Latte Macchiato', 'Americano', 'Frappé', 'Cold Brew', 'Flat White', 'Cortado', 'Doppio',
    'Torte', 'Cheesecake', 'Brownie', 'Muffin', 'Cupcake', 'Donut', 'Eclair', 'Profiterole', 'Macaron',
    'Vanilleeis', 'Schokoladeneis', 'Erdbeereis', 'Zitroneneis', 'Stracciatella', 'Amarena', 'Pistazieneis', 'Tiramisu', 'Biscotto',
    'Himbeere', 'Blaubeere', 'Zucchini', 'Aubergine', 'Brokkoli', 'Blumenkohl', 'Spinat', 'Salat', 'Gurke',
  ],
  'Länder & Städte': [
    'Deutschland', 'Frankreich', 'Italien', 'Spanien', 'USA', 'China', 'Japan', 'Brasilien', 'Ägypten', 'Australien',
    'Berlin', 'Paris', 'Rom', 'London', 'New York', 'Tokio', 'Rio de Janeiro', 'Kairo', 'Sydney', 'Moskau',
    'Hamburg', 'München', 'Köln', 'Barcelona', 'Madrid', 'Lissabon', 'Athen', 'Istanbul', 'Dubai', 'Kapstadt',
    'Wien', 'Prag', 'Budapest', 'Stockholm', 'Oslo', 'Helsinki', 'Kopenhagen', 'Dublin', 'Brüssel', 'Amsterdam',
    'Bern', 'Zürich', 'Genf', 'Luxemburg', 'Monaco', 'San Francisco', 'Los Angeles', 'Toronto', 'Buenos Aires', 'Kapstadt',
    'Indien', 'Mexiko', 'Kanada', 'Argentinien', 'Südafrika', 'Griechenland', 'Türkei', 'Thailand', 'Vietnam', 'Indonesien',
    'Singapur', 'Hong Kong', 'Seoul', 'Taipeh', 'Manila', 'Bangkok', 'Hanoi', 'Jakarta', 'Kuala Lumpur', 'Bombay',
    'Stuttgart', 'Dresden', 'Leipzig', 'Frankfurt', 'Düsseldorf', 'Dortmund', 'Essen', 'Bremen', 'Hannover', 'Nürnberg',
    'Venedig', 'Florenz', 'Neapel', 'Mailand', 'Turin', 'Valencia', 'Sevilla', 'Granada', 'Porto', 'Lyon',
    'Marseille', 'Nizza', 'Bordeaux', 'Lille', 'Toulouse', 'Edinburgh', 'Manchester', 'Liverpool', 'Birmingham', 'Glasgow',
  ],
};

// In SplashHomePage/_SplashHomePageState:
List<String> _selectedCategories = ['Alltag'];

// Performance-Optimierung: Entferne doppelte Widget-Definitionen

// Optimierte PlayerCard als separate Widget-Klasse
class _PlayerCard extends StatelessWidget {
  final PlayerData player;
  final int index;
  final bool isWide;
  final bool canRemove;
  final VoidCallback onRemove;

  const _PlayerCard({
    required this.player,
    required this.index,
    required this.isWide,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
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
            child: ClipOval(
              child: Image.asset(
                player.avatar,
                width: isWide ? 44 : 54.w,
                height: isWide ? 44 : 54.w,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: isWide ? 44 : 54.w,
                    height: isWide ? 44 : 54.w,
                    alignment: Alignment.center,
                    child: const Text('👤', style: TextStyle(fontSize: 24)),
                  );
                },
              ),
            ),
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
          if (canRemove)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: onRemove,
              tooltip: 'Spieler entfernen',
              iconSize: isWide ? 20 : 24,
            ),
        ],
      ),
    );
  }
}

// Optimierte FlipCard mit besseren Animationen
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
      duration: const Duration(milliseconds: 550),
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
        if (mounted) {
          setState(() {
            _isFront = false;
            _canFlip = true;
          });
        }
      });
    } else {
      _controller.reverse().then((_) {
        if (mounted) {
          setState(() {
            _isFront = true;
            _canFlip = true;
          });
          widget.onFlipBack();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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

// Erweiterte Kategorie-Auswahl mit individuellem Design
class _CategorySelectionDialog extends StatefulWidget {
  final List<String> selectedCategories;

  const _CategorySelectionDialog({required this.selectedCategories});

  @override
  State<_CategorySelectionDialog> createState() => _CategorySelectionDialogState();
}

class _CategorySelectionDialogState extends State<_CategorySelectionDialog> {
  late List<String> tempSelected;

  @override
  void initState() {
    super.initState();
    tempSelected = List.from(widget.selectedCategories);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    
    return Dialog(
      backgroundColor: const Color(0xFF23242A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: isWide ? 600 : 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.category, color: Colors.tealAccent, size: isWide ? 28 : 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                  'Kategorien wählen',
                  style: GoogleFonts.poppins(
                      fontSize: isWide ? 22 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${tempSelected.length}',
                  style: TextStyle(
                    color: Colors.tealAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Kategorien-Grid
            SizedBox(
              height: 400,
              child: GridView.builder(
                shrinkWrap: false,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 3 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: categoryDesigns.length,
                itemBuilder: (context, index) {
                  final category = categoryDesigns[index];
                  final isSelected = tempSelected.contains(category.name);
                  final isPremium = category.premium;
                  
                  return GestureDetector(
                    onTap: isPremium ? () {
                      // Quick-Buy Dialog für Premium-Kategorien
                      _showQuickBuyDialog(context, category.name);
                    } : () {
                      setState(() {
                        if (isSelected) {
                          tempSelected.remove(category.name);
                        } else {
                          tempSelected.add(category.name);
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isSelected 
                            ? [category.primaryColor, category.accentColor]
                            : [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected 
                            ? category.accentColor 
                            : Colors.white.withOpacity(0.2),
                          width: 2,
                        ),
                        boxShadow: isSelected ? [
                          BoxShadow(
                            color: category.primaryColor.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ] : null,
                      ),
                      child: Stack(
                        children: [
                          // Background Pattern
                          if (isSelected)
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: CustomPaint(
                                  painter: _CategoryPatternPainter(category.primaryColor),
                                ),
                              ),
                            ),
                          
                          // Content
                          Padding(
                            padding: EdgeInsets.all(isPremium ? 4 : 6),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Icon
                                Container(
                                  padding: EdgeInsets.all(isPremium ? 3 : 4),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                      ? Colors.white.withOpacity(0.2)
                                      : category.primaryColor.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    category.icon,
                                    color: isSelected 
                                      ? Colors.white
                                      : category.primaryColor,
                                    size: isPremium ? 16 : 18,
                                  ),
                                ),
                                SizedBox(height: isPremium ? 2 : 3),
                                
                                // Name
                                Flexible(
                                  child: Text(
                                  category.name,
                                  style: GoogleFonts.poppins(
                                      fontSize: isPremium ? 10 : 11,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected 
                                      ? Colors.white
                                      : Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                    maxLines: isPremium ? 1 : 2,
                                  overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                
                                // Premium Badge
                                if (isPremium)
                                  Icon(Icons.lock, color: Colors.amber, size: 9),
                              ],
                            ),
                          ),
                          
                          // Selection Indicator
                          if (isSelected)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  color: category.primaryColor,
                                  size: 16,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: Text(
                    'Abbrechen',
                    style: TextStyle(color: Colors.white.withOpacity(0.7)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                  ),
                ),
                ),
                SizedBox(width: 8),
                Flexible(
                  child: ElevatedButton(
                  onPressed: tempSelected.isNotEmpty 
                    ? () => Navigator.pop(context, tempSelected)
                    : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                  child: Text(
                    'Übernehmen (${tempSelected.length})',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Quick-Buy Dialog für Premium-Kategorien
  void _showQuickBuyDialog(BuildContext context, String categoryName) async {
    final premiumService = PremiumService();
    final isPremium = premiumService.isPremium;
    
    if (isPremium) {
      // User ist bereits Premium, Kategorie auswählen
      setState(() {
        if (!tempSelected.contains(categoryName)) {
          tempSelected.add(categoryName);
        }
      });
      return;
    }

    final lifetimePrice = premiumService.getPrice(PremiumProductType.premiumLifetime);
    bool isLoading = false;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: const Color(0xFF23242A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header mit Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: const Icon(
                    Icons.stars_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Title
                Text(
                  'Premium freischalten',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                
                // Description
                Text(
                  'Die Kategorie "$categoryName" ist Teil von Premium. Freischalten für alle Premium-Kategorien?',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[300],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Price
                Text(
                  lifetimePrice,
                  style: GoogleFonts.poppins(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFFD700),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Einmal zahlen, dauerhaft alle Premium-Inhalte',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Quick Buy Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () async {
                      setDialogState(() {
                        isLoading = true;
                      });
                      
                      final success = await premiumService.purchasePremiumLifetime();
                      
                      if (!context.mounted) return;
                      
                      if (success) {
                        Navigator.pop(dialogContext, true);
                        // Confetti-Effekt (wird im Premium-Screen gehandhabt)
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Premium erfolgreich aktiviert! 🎉'),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      } else {
                        setDialogState(() {
                          isLoading = false;
                        });
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Kauf fehlgeschlagen. Bitte versuche es erneut.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD700),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Text(
                            'Jetzt freischalten',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Alternative: Premium-Screen öffnen
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PremiumUpgradeScreen(),
                      ),
                    );
                  },
                  child: Text(
                    'Weitere Optionen anzeigen',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Abbrechen
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(
                    'Abbrechen',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Wenn Kauf erfolgreich, Kategorie auswählen
    if (result == true && mounted) {
      setState(() {
        if (!tempSelected.contains(categoryName)) {
          tempSelected.add(categoryName);
        }
      });
    }
  }
}

// Custom Painter für Kategorie-Hintergrund-Muster
class _CategoryPatternPainter extends CustomPainter {
  final Color color;
  
  _CategoryPatternPainter(this.color);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.1)
      ..strokeWidth = 1;
    
    // Zeichne diagonale Linien
    for (int i = 0; i < size.width + size.height; i += 20) {
      canvas.drawLine(
        Offset(i.toDouble(), 0),
        Offset(0, i.toDouble()),
        paint,
      );
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Optimierte EndScreenPlayerCard als separate Widget-Klasse
class _EndScreenPlayerCard extends StatelessWidget {
  final String playerName;
  final String playerAvatar;
  final String word;
  final String? challenge;
  final Difficulty? difficulty;
  final int? points;
  final List<String>? awards;

  const _EndScreenPlayerCard({
    required this.playerName,
    required this.playerAvatar,
    required this.word,
    this.challenge,
    this.difficulty,
    this.points,
    this.awards,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar mit Schwierigkeits-Badge
        Stack(
          children: [
            ClipOval(
              child: Image.asset(
                playerAvatar,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    child: const Text('👤', style: TextStyle(fontSize: 24)),
                  );
                },
              ),
            ),
            if (difficulty != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getDifficultyColor(difficulty!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getDifficultyText(difficulty!),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        
        // Spielername
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            playerName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 4),
        
        // Wort
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.tealAccent.withOpacity(0.13),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            word,
            style: const TextStyle(
              color: Colors.tealAccent,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        
        // Challenge
        if (challenge != null) ...[
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.13),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              challenge!,
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        
        // Punkte
        if (points != null) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.13),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$points Pkt',
              style: const TextStyle(
                color: Colors.green,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        
        // Awards
        if (awards != null && awards!.isNotEmpty) ...[
          const SizedBox(height: 4),
          ...awards!.take(2).map((award) => Container(
            margin: const EdgeInsets.only(bottom: 2),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.13),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              award,
              style: const TextStyle(
                color: Colors.purple,
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          )),
        ],
      ],
    );
  }
  
  Color _getDifficultyColor(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return Colors.green;
      case Difficulty.medium:
        return Colors.orange;
      case Difficulty.hard:
        return Colors.red;
    }
  }
  
  String _getDifficultyText(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return 'EASY';
      case Difficulty.medium:
        return 'MED';
      case Difficulty.hard:
        return 'HARD';
    }
  }
}

// Optimierte ShakeWidget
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

// Performance-Optimierung: Cache für häufig verwendete Styles
class AppStyles {
  static const TextStyle titleStyle = TextStyle(
    fontSize: 38,
    fontWeight: FontWeight.w900,
    letterSpacing: 2.2,
    color: Colors.white,
  );
  
  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  
  static const BoxDecoration cardDecoration = BoxDecoration(
    color: Color(0xFF23242A),
    borderRadius: BorderRadius.all(Radius.circular(16)),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        blurRadius: 8,
        offset: Offset(0, 4),
      ),
    ],
  );
}

// Performance-Optimierung: RepaintBoundary für statische Widgets
class OptimizedPlayerCard extends StatelessWidget {
  final PlayerData player;
  final int index;
  final bool isWide;
  final bool canRemove;
  final VoidCallback onRemove;

  const OptimizedPlayerCard({
    Key? key,
    required this.player,
    required this.index,
    required this.isWide,
    required this.canRemove,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: isWide ? 8 : 8.h),
        padding: EdgeInsets.all(isWide ? 16 : 16.w),
        decoration: AppStyles.cardDecoration,
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                player.avatar,
                width: isWide ? 48 : 48.w,
                height: isWide ? 48 : 48.w,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: isWide ? 16 : 16.w),
            Expanded(
              child: TextField(
                controller: player.controller,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isWide ? 16 : 16.sp,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Spieler ${index + 1}',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  border: InputBorder.none,
                ),
              ),
            ),
            if (canRemove)
              IconButton(
                icon: Icon(Icons.remove_circle, color: Colors.redAccent),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}

// Performance-Optimierung: Optimierte FlipCard-Implementierung
class OptimizedFlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;
  final VoidCallback? onFlipBack;
  final Duration duration;

  const OptimizedFlipCard({
    Key? key,
    required this.front,
    required this.back,
    this.onFlipBack,
    this.duration = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  State<OptimizedFlipCard> createState() => _OptimizedFlipCardState();
}

class _OptimizedFlipCardState extends State<OptimizedFlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_isFlipped) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() {
      _isFlipped = !_isFlipped;
    });
    widget.onFlipBack?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flip,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(_animation.value * 3.14159);
          
          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: _animation.value < 0.5
                ? RepaintBoundary(child: widget.front)
                : Transform(
                    transform: Matrix4.identity()..rotateY(3.14159),
                    alignment: Alignment.center,
                    child: RepaintBoundary(child: widget.back),
                  ),
          );
        },
      ),
    );
  }
}

// Theme-Management für Dark/Light Mode
class AppTheme {
  static const Color primaryColor = Colors.tealAccent;
  static const Color secondaryColor = Colors.cyanAccent;
  
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      fontFamily: GoogleFonts.poppins().fontFamily,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
        ),
      ),
    );
  }
  
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF181A20),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      fontFamily: GoogleFonts.poppins().fontFamily,
      cardTheme: CardThemeData(
        color: const Color(0xFF23242A),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
        ),
      ),
    );
  }
}

// Global Theme Manager
class AppThemeManager {
  static bool _isDarkMode = true; // Standard: Dark Mode (wie vorher)
  
  static bool get isDarkMode => _isDarkMode;
  
  static void toggleTheme() {
    _isDarkMode = !_isDarkMode;
  }
}

// Accessibility-Manager
class AccessibilityManager {
  static bool _highContrast = false;
  static bool _largeText = false;
  static bool _reduceMotion = false;
  
  static bool get highContrast => _highContrast;
  static bool get largeText => _largeText;
  static bool get reduceMotion => _reduceMotion;
  
  static void toggleHighContrast() {
    _highContrast = !_highContrast;
  }
  
  static void toggleLargeText() {
    _largeText = !_largeText;
  }
  
  static void toggleReduceMotion() {
    _reduceMotion = !_reduceMotion;
  }
  
  static TextStyle getAccessibleTextStyle(TextStyle baseStyle) {
    double fontSize = baseStyle.fontSize ?? 14;
    if (_largeText) {
      fontSize *= 1.3;
    }
    
    Color textColor = baseStyle.color ?? Colors.white;
    if (_highContrast) {
      textColor = textColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    }
    
    return baseStyle.copyWith(
      fontSize: fontSize,
      color: textColor,
    );
  }
  
  static Duration getAnimationDuration(Duration baseDuration) {
    if (_reduceMotion) {
      return Duration.zero;
    }
    return baseDuration;
  }
}

// Accessibility-Einstellungsseite
class AccessibilitySettingsPage extends StatefulWidget {
  const AccessibilitySettingsPage({Key? key}) : super(key: key);

  @override
  State<AccessibilitySettingsPage> createState() => _AccessibilitySettingsPageState();
}

class _AccessibilitySettingsPageState extends State<AccessibilitySettingsPage> {
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Barrierefreiheit',
          style: AccessibilityManager.getAccessibleTextStyle(
            TextStyle(fontSize: isWide ? 24 : 20, fontWeight: FontWeight.bold),
          ),
        ),
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSettingCard(
              icon: Icons.contrast,
              title: 'Hoher Kontrast',
              subtitle: 'Erhöht den Kontrast für bessere Lesbarkeit',
              value: AccessibilityManager.highContrast,
              onChanged: (value) {
                AccessibilityManager.toggleHighContrast();
                setState(() {});
              },
            ),
            _buildSettingCard(
              icon: Icons.text_fields,
              title: 'Große Schrift',
              subtitle: 'Vergrößert alle Texte um 30%',
              value: AccessibilityManager.largeText,
              onChanged: (value) {
                AccessibilityManager.toggleLargeText();
                setState(() {});
              },
            ),
            _buildSettingCard(
              icon: Icons.motion_photos_pause,
              title: 'Bewegung reduzieren',
              subtitle: 'Deaktiviert Animationen für weniger Ablenkung',
              value: AccessibilityManager.reduceMotion,
              onChanged: (value) {
                AccessibilityManager.toggleReduceMotion();
                setState(() {});
              },
            ),
            SizedBox(height: 24),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: AppTheme.primaryColor),
                      SizedBox(width: 8),
                      Text(
                        'Barrierefreiheit',
                        style: AccessibilityManager.getAccessibleTextStyle(
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Diese Einstellungen helfen dabei, die App für alle Benutzer zugänglich zu machen. Die Änderungen werden sofort angewendet.',
                    style: AccessibilityManager.getAccessibleTextStyle(
                      TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final isWide = MediaQuery.of(context).size.width > 700;
    
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(isWide ? 20 : 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AccessibilityManager.getAccessibleTextStyle(
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AccessibilityManager.getAccessibleTextStyle(
                    TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}

// Team-Battle-Modus
class TeamBattleMode extends StatefulWidget {
  const TeamBattleMode({Key? key}) : super(key: key);

  @override
  State<TeamBattleMode> createState() => _TeamBattleModeState();
}

class _TeamBattleModeState extends State<TeamBattleMode> {
  final List<Team> _teams = [];
  final List<String> _selectedCategories = ['Alltag'];
  int? _selectedTimerSeconds = 60;
  int _roundsPerTeam = 3;
  bool _showPoints = true;
  bool _hapticFeedback = true;
  bool _isTimeMode = false;
  int _timeModeSeconds = 60;
  
  @override
  void initState() {
    super.initState();
    // Erstelle zwei Standard-Teams
    _teams.add(Team(
      name: 'Team A',
      color: Colors.blue,
      players: [],
    ));
    _teams.add(Team(
      name: 'Team B', 
      color: Colors.red,
      players: [],
    ));
  }

  void _addTeam() {
    if (_teams.length < 4) {
      setState(() {
        _teams.add(Team(
          name: 'Team ${String.fromCharCode(65 + _teams.length)}',
          color: _getTeamColor(_teams.length),
          players: [],
        ));
      });
    }
  }

  void _removeTeam(int index) {
    if (_teams.length > 2) {
      setState(() {
        _teams.removeAt(index);
        // Rename teams
        for (int i = 0; i < _teams.length; i++) {
          _teams[i].name = 'Team ${String.fromCharCode(65 + i)}';
        }
      });
    }
  }

  Color _getTeamColor(int index) {
    final colors = [Colors.blue, Colors.red, Colors.green, Colors.orange];
    return colors[index % colors.length];
  }

  void _addPlayerToTeam(int teamIndex) {
    if (_teams[teamIndex].players.length < 6) {
      setState(() {
        final playerNumber = _teams[teamIndex].players.length + 1;
        _teams[teamIndex].players.add(TeamPlayer(
          name: 'Spieler $playerNumber',
          avatar: avatarAssets[(_teams[teamIndex].players.length - 1) % avatarAssets.length],
        ));
      });
    }
  }

  void _removePlayerFromTeam(int teamIndex, int playerIndex) {
    setState(() {
      _teams[teamIndex].players.removeAt(playerIndex);
    });
  }

  void _startTeamBattle() {
    // Aktualisiere die Namen aus den Controllern
    for (final team in _teams) {
      for (final player in team.players) {
        if (player.controller.text.trim().isNotEmpty) {
          player.name = player.controller.text.trim();
        }
        // Wenn kein Name eingegeben wurde, verwende den Standard-Namen
      }
    }
    
    // Prüfe ob alle Teams mindestens 2 Spieler haben
    bool allTeamsValid = _teams.every((team) => team.players.length >= 2);
    if (!allTeamsValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jedes Team braucht mindestens 2 Spieler!')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamBattleGame(
          teams: _teams,
          selectedCategories: _selectedCategories,
          roundSeconds: _selectedTimerSeconds,
          roundsPerTeam: _roundsPerTeam,
          showPoints: _showPoints,
          hapticFeedback: _hapticFeedback,
          isTimeMode: _isTimeMode,
          timeModeSeconds: _timeModeSeconds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Team Battle Mode',
          style: AccessibilityManager.getAccessibleTextStyle(
            TextStyle(fontSize: isWide ? 24 : 20, fontWeight: FontWeight.bold),
          ),
        ),
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Center(
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(Icons.groups, color: AppTheme.primaryColor, size: isWide ? 60 : 50),
              ),
            ),
            SizedBox(height: 24),
            
            // Team-Management
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.group, color: AppTheme.primaryColor, size: 24),
                SizedBox(width: 8),
            Text(
              'Teams verwalten',
              style: AccessibilityManager.getAccessibleTextStyle(
                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            // Teams anzeigen
            ..._teams.asMap().entries.map((entry) {
              final index = entry.key;
              final team = entry.value;
              return _buildTeamCard(team, index, isWide);
            }),
            
            // Team hinzufügen Button
            if (_teams.length < 4)
              Center(
                child: ElevatedButton.icon(
                  onPressed: _addTeam,
                  icon: Icon(Icons.group_add),
                  label: Text('Team hinzufügen'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
            
            SizedBox(height: 32),
            
            // Einstellungen Header
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.settings, color: AppTheme.primaryColor, size: 24),
                SizedBox(width: 8),
            Text(
              'Spieleinstellungen',
              style: AccessibilityManager.getAccessibleTextStyle(
                TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
              ],
            ),
            SizedBox(height: 20),
            
            // Kategorien
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.category, color: AppTheme.primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Kategorien',
                        style: AccessibilityManager.getAccessibleTextStyle(
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
              onPressed: () async {
                final result = await showDialog<List<String>>(
                  context: context,
                  builder: (context) => _CategorySelectionDialog(
                    selectedCategories: _selectedCategories,
                  ),
                );
                if (result != null && result.isNotEmpty) {
                  setState(() {
                    _selectedCategories.clear();
                    _selectedCategories.addAll(result);
                  });
                }
              },
              icon: Icon(Icons.category),
              label: Text('Kategorien wählen (${_selectedCategories.length})'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                foregroundColor: AppTheme.primaryColor,
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 20),
            
            // Rundenzeit-Einstellung (wie im Classic Mode)
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            Row(
              children: [
                      Icon(Icons.timer, color: AppTheme.primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Zeit pro Runde',
                        style: AccessibilityManager.getAccessibleTextStyle(
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [30, 45, 60, 90, 120].map((seconds) {
                      final isSelected = _selectedTimerSeconds == seconds;
                      return ChoiceChip(
                        label: Text('${seconds}s'),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                    setState(() {
                              _selectedTimerSeconds = seconds;
                            });
                          }
                        },
                        selectedColor: AppTheme.primaryColor,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.black : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 20),
            
            // Anzahl der Runden-Einstellung (wie im Classic Mode)
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.repeat, color: AppTheme.primaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Runden pro Team',
                        style: AccessibilityManager.getAccessibleTextStyle(
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [1, 2, 3, 4, 5].map((rounds) {
                      final isSelected = _roundsPerTeam == rounds;
                      return ChoiceChip(
                        label: Text('$rounds ${rounds == 1 ? "Runde" : "Runden"}'),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                          setState(() {
                              _roundsPerTeam = rounds;
                            });
                          }
                        },
                        selectedColor: AppTheme.primaryColor,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.black : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 32),
            
            // Start Button
            Center(
              child: ElevatedButton(
                onPressed: _startTeamBattle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: Text('Team Battle starten'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamCard(Team team, int teamIndex, bool isWide) {
    return Container(
      margin: EdgeInsets.only(bottom: 24),
      padding: EdgeInsets.all(isWide ? 24 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            team.color.withOpacity(0.1),
            team.color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: team.color.withOpacity(0.4), width: 2),
        boxShadow: [
          BoxShadow(
            color: team.color.withOpacity(0.2),
            blurRadius: 12,
            offset: Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Team Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: team.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: team.color.withOpacity(0.4), width: 2),
                ),
                child: Icon(Icons.group, color: team.color, size: 28),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: GoogleFonts.poppins(
                        fontSize: isWide ? 24 : 20,
                        fontWeight: FontWeight.bold,
                        color: team.color,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${team.players.length} Spieler',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (_teams.length > 2)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red, size: 24),
                    onPressed: () => _removeTeam(teamIndex),
                    tooltip: 'Team löschen',
                  ),
                ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // Spieler Liste
          Text(
            'Spieler:',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
            ),
          ),
          
          SizedBox(height: 12),
          
          // Verbesserte Spieler-Cards
          if (team.players.isEmpty)
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.3), style: BorderStyle.solid),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: Colors.grey, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Noch keine Spieler hinzugefügt',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          else
            ...team.players.asMap().entries.map((entry) {
              final playerIndex = entry.key;
              final player = entry.value;
              return Container(
                margin: EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.all(isWide ? 16 : 14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: team.color.withOpacity(0.3), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: team.color.withOpacity(0.1),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: team.color, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: team.color.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          player.avatar,
                          width: isWide ? 50 : 45,
                          height: isWide ? 50 : 45,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    // Name Input
                    Expanded(
                      child: TextField(
                        controller: player.controller,
                        style: GoogleFonts.poppins(
                          fontSize: isWide ? 16 : 15,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: player.name,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: team.color.withOpacity(0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: team.color, width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    // Entfernen Button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.delete_outline, color: Colors.red, size: 24),
                        onPressed: () => _removePlayerFromTeam(teamIndex, playerIndex),
                        tooltip: 'Spieler entfernen',
                      ),
                    ),
                  ],
                ),
              );
            }),
          
          SizedBox(height: 12),
          
          // Hinzufügen Button
          if (team.players.length < 6)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _addPlayerToTeam(teamIndex),
                icon: Icon(Icons.person_add, size: 20),
                label: Text(
                  'Spieler hinzufügen',
                  style: GoogleFonts.poppins(
                    fontSize: isWide ? 16 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: team.color,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: team.color.withOpacity(0.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    // Cleanup controllers
    for (final team in _teams) {
      for (final player in team.players) {
        player.controller.dispose();
      }
    }
    super.dispose();
  }
}

// Team-Datenstrukturen
class Team {
  String name;
  Color color;
  List<TeamPlayer> players;
  int score = 0;
  
  Team({
    required this.name,
    required this.color,
    required this.players,
  });
}

class TeamPlayer {
  String name;
  String avatar;
  int score = 0;
  final TextEditingController controller;
  
  TeamPlayer({
    required this.name,
    required this.avatar,
  }) : controller = TextEditingController(); // Leerer Controller, kein Standard-Text
}

// Team Battle Game Screen
class TeamBattleGame extends StatefulWidget {
  final List<Team> teams;
  final List<String> selectedCategories;
  final int? roundSeconds;
  final int roundsPerTeam;
  final bool showPoints;
  final bool hapticFeedback;
  final bool isTimeMode;
  final int timeModeSeconds;
  
  const TeamBattleGame({
    Key? key,
    required this.teams,
    required this.selectedCategories,
    required this.roundSeconds,
    required this.roundsPerTeam,
    required this.showPoints,
    required this.hapticFeedback,
    this.isTimeMode = false,
    this.timeModeSeconds = 60,
  }) : super(key: key);

  @override
  State<TeamBattleGame> createState() => _TeamBattleGameState();
}

class _TeamBattleGameState extends State<TeamBattleGame> {
  int _currentTeamIndex = 0;
  int _currentPlayerIndex = 0;
  int _currentRound = 1;
  int _totalRounds = 0;
  List<String> _words = [];
  int _secondsLeft = 0;
  Timer? _timer;
  bool _isPaused = false;
  bool _showNextPlayerScreen = false; // Für "Nächster Spieler bereit?" Screen
  
  // Countdown-Variablen
  bool _showCountdown = true;
  int _countdownNumber = 3;
  Timer? _countdownTimer;
  
  // Zeitmodus-Variablen
  Map<int, int> _teamWordsSolved = {};
  Map<int, int> _teamWordsSkipped = {};
  int _currentTeamTime = 0;
  int _currentWordIndex = 0; // Für Zeitmodus
  int _currentWordIndexClassic = 0; // Für klassischen Modus
  List<String> _allWords = [];
  
  @override
  void initState() {
    super.initState();
    if (widget.isTimeMode) {
      _totalRounds = widget.teams.length;
      _loadAllWords();
      _initializeTeamStats();
      _startCountdown();
    } else {
      _totalRounds = widget.teams.length * widget.roundsPerTeam;
      _loadWords();
      _startCountdown();
    }
  }
  
  void _startCountdown() {
    _countdownNumber = 3;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_countdownNumber > 1) {
            _countdownNumber--;
          } else {
            _countdownTimer?.cancel();
            _showCountdown = false;
            if (widget.isTimeMode) {
              _currentTeamTime = widget.timeModeSeconds;
              _startTimeModeTimer();
            } else {
              _startTimer();
            }
          }
        });
      }
    });
  }
  
  void _loadWords() {
    final List<String> combined = [];
    for (final cat in widget.selectedCategories) {
      if (categoryWords.containsKey(cat)) {
        combined.addAll(categoryWords[cat]!);
      }
    }
    combined.shuffle();
    // Lade alle verfügbaren Wörter, nicht nur so viele wie Runden
    _words = combined; // Alle Wörter verfügbar für viele verschiedene Karten
  }
  
  void _loadAllWords() {
    final List<String> combined = [];
    for (final cat in widget.selectedCategories) {
      if (categoryWords.containsKey(cat)) {
        combined.addAll(categoryWords[cat]!);
      }
    }
    combined.shuffle();
    _allWords = combined;
  }
  
  void _initializeTeamStats() {
    for (int i = 0; i < widget.teams.length; i++) {
      _teamWordsSolved[i] = 0;
      _teamWordsSkipped[i] = 0;
    }
  }
  
  void _startTimeMode() {
    _currentTeamTime = widget.timeModeSeconds;
    _startTimeModeTimer();
  }
  
  void _startTimeModeTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!_isPaused && mounted) {
        setState(() {
          _currentTeamTime--;
        });
        
        if (widget.hapticFeedback && _currentTeamTime <= 10 && _currentTeamTime > 0) {
          VibrationHelper.lightImpact();
        }
        
        if (_currentTeamTime <= 0) {
          timer.cancel();
          if (widget.hapticFeedback) {
            VibrationHelper.heavyImpact();
          }
          _endTeamTurnTimeMode();
        }
      }
    });
  }
  
  void _startTimer() {
    if (widget.roundSeconds == null) return;
    
    _secondsLeft = widget.roundSeconds!;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!_isPaused && mounted) {
        setState(() {
          _secondsLeft--;
        });
        
        if (widget.hapticFeedback && _secondsLeft <= 10 && _secondsLeft > 0) {
          VibrationHelper.lightImpact();
        }
        
        if (_secondsLeft <= 0) {
          timer.cancel();
          if (widget.hapticFeedback) {
            VibrationHelper.heavyImpact();
          }
          _nextTurn();
        }
      }
    });
  }
  
  void _correctAnswer() {
    if (widget.isTimeMode) {
      _solveWordTimeMode();
      return;
    }
    
    // Klassischer Modus: Team bekommt 1 Punkt pro richtiger Karte
    setState(() {
      widget.teams[_currentTeamIndex].score += 1;
      _currentWordIndexClassic++;
      // Wenn alle Wörter durch sind, neu shufflen
      if (_currentWordIndexClassic >= _words.length) {
        _words.shuffle();
        _currentWordIndexClassic = 0;
      }
      VibrationHelper.mediumImpact();
    });
  }
  
  void _skipCard() {
    if (widget.isTimeMode) {
      _skipWordTimeMode();
      return;
    }
    
    // Klassischer Modus: Nächste Karte ohne Punkt
    setState(() {
      _currentWordIndexClassic++;
      // Wenn alle Wörter durch sind, neu shufflen
      if (_currentWordIndexClassic >= _words.length) {
        _words.shuffle();
        _currentWordIndexClassic = 0;
      }
      VibrationHelper.lightImpact();
    });
  }
  
  void _nextTurn() {
    setState(() {
      _currentPlayerIndex++;
      
      if (_currentPlayerIndex >= widget.teams[_currentTeamIndex].players.length) {
        _currentPlayerIndex = 0;
        
        // Teams abwechseln: Team A (Runde 1), Team B (Runde 1), Team A (Runde 2), Team B (Runde 2)...
        // Berechne die nächste Runde und das entsprechende Team
        final totalRoundsPlayed = ((_currentRound - 1) * widget.teams.length) + _currentTeamIndex + 1;
        final totalRoundsNeeded = widget.roundsPerTeam * widget.teams.length;
        
        if (totalRoundsPlayed >= totalRoundsNeeded) {
          // Spiel beendet
          _showGameResults();
          return;
        }
        
        // Nächstes Team: Abwechselnd
        _currentTeamIndex = (_currentTeamIndex + 1) % widget.teams.length;
        
        // Wenn wir wieder beim ersten Team sind, ist eine "Runde" aller Teams vorbei
        if (_currentTeamIndex == 0) {
          _currentRound++;
        }
        
        // Nächstes Team - zeige "Nächster Spieler bereit?" Screen
        _currentWordIndexClassic = 0; // Neues Wort für neues Team
        _showNextPlayerScreen = true;
        return;
      }
      
      // Nächster Spieler im gleichen Team - zeige Next Player Screen
      _showNextPlayerScreen = true;
    });
  }
  
  void _startNextPlayer() {
    setState(() {
      _showNextPlayerScreen = false;
      
      // Countdown für nächsten Spieler
      _showCountdown = true;
      _startCountdown();
    });
  }
  
  @override
  void dispose() {
    _countdownTimer?.cancel();
    _timer?.cancel();
    super.dispose();
  }
  
  void _solveWordTimeMode() {
    setState(() {
      _teamWordsSolved[_currentTeamIndex] = (_teamWordsSolved[_currentTeamIndex] ?? 0) + 1;
      _currentWordIndex++;
    });
    
    if (_currentWordIndex >= _allWords.length) {
      _currentWordIndex = 0;
      _allWords.shuffle();
    }
  }
  
  void _skipWordTimeMode() {
    setState(() {
      _teamWordsSkipped[_currentTeamIndex] = (_teamWordsSkipped[_currentTeamIndex] ?? 0) + 1;
      _currentWordIndex++;
    });
    
    if (_currentWordIndex >= _allWords.length) {
      _currentWordIndex = 0;
      _allWords.shuffle();
    }
  }
  
  void _endTeamTurnTimeMode() {
    if (_currentTeamIndex < widget.teams.length - 1) {
      _nextTeamTimeMode();
    } else {
      _endGameTimeMode();
    }
  }
  
  void _nextTeamTimeMode() {
    setState(() {
      _currentTeamIndex++;
      _currentPlayerIndex = 0;
      _currentWordIndex = 0;
      _currentTeamTime = widget.timeModeSeconds;
    });
    
    // Zeige "Nächster Spieler bereit?" Screen für nächstes Team
    _showNextPlayerScreen = true;
  }
  
  void _endGameTimeMode() {
    _showTimeModeResults();
  }
  
  void _showTimeModeResults() async {
    // Sortiere Teams nach gelösten Wörtern
    final sortedTeams = List<Team>.from(widget.teams);
    sortedTeams.sort((a, b) {
      final aIndex = widget.teams.indexOf(a);
      final bIndex = widget.teams.indexOf(b);
      final aSolved = _teamWordsSolved[aIndex] ?? 0;
      final bSolved = _teamWordsSolved[bIndex] ?? 0;
      return bSolved.compareTo(aSolved);
    });
    
    // Statistiken speichern
    try {
      final statisticsService = StatisticsService();
      await statisticsService.initialize();
      
      // Höchste Anzahl gelöster Wörter
      final highestSolved = sortedTeams.map((team) {
        final teamIndex = widget.teams.indexOf(team);
        return _teamWordsSolved[teamIndex] ?? 0;
      }).reduce((a, b) => a > b ? a : b);
      
      // Geschätzte Spieldauer
      final totalPlayers = widget.teams.fold<int>(0, (sum, team) => sum + team.players.length);
      final estimatedDuration = widget.teams.length * widget.timeModeSeconds;
      
      await statisticsService.addGameStatistic(
        gameMode: 'TeamBattle_TimeMode',
        score: highestSolved,
        duration: estimatedDuration,
        players: totalPlayers,
      );
    } catch (e) {
      print('Fehler beim Speichern der Statistiken: $e');
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Zeitmodus beendet!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🏆 ${sortedTeams.first.name} gewinnt!'),
            SizedBox(height: 16),
            ...widget.teams.map((team) {
              final teamIndex = widget.teams.indexOf(team);
              final solved = _teamWordsSolved[teamIndex] ?? 0;
              final skipped = _teamWordsSkipped[teamIndex] ?? 0;
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: team.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text('${team.name}:'),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('✅ Gelöst: $solved'),
                          Text('⏭️ Übersprungen: $skipped'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text('Zurück zum Menü'),
          ),
        ],
      ),
    );
  }
  
  void _showGameResults() async {
    // Sicherheitscheck: Verhindere RangeError wenn Teams leer sind
    if (widget.teams.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    
    // Sortiere Teams nach Punkten
    final sortedTeams = List<Team>.from(widget.teams);
    sortedTeams.sort((a, b) => b.score.compareTo(a.score));
    
    // Statistiken speichern
    try {
      final statisticsService = StatisticsService();
      await statisticsService.initialize();
      
      // Höchster Team-Score
      final highestScore = sortedTeams.first.score;
      
      // Geschätzte Spieldauer
      final totalPlayers = widget.teams.fold<int>(0, (sum, team) => sum + team.players.length);
      final estimatedDuration = widget.roundsPerTeam * widget.teams.length * (widget.roundSeconds ?? 60);
      
      await statisticsService.addGameStatistic(
        gameMode: widget.isTimeMode ? 'TeamBattle_TimeMode' : 'TeamBattle',
        score: highestScore,
        duration: estimatedDuration,
        players: totalPlayers,
      );
    } catch (e) {
      print('Fehler beim Speichern der Statistiken: $e');
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Team Battle beendet!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🏆 ${sortedTeams.first.name} gewinnt!'),
            SizedBox(height: 16),
            ...sortedTeams.map((team) => Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: team.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text('${team.name}: ${team.score} Punkte'),
                ],
              ),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text('Zurück zum Menü'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    // Sicherheitscheck: Verhindere RangeError wenn Indizes ungültig sind
    if (_currentTeamIndex >= widget.teams.length) {
      return const SizedBox.shrink();
    }
    final currentTeam = widget.teams[_currentTeamIndex];
    if (_currentPlayerIndex >= currentTeam.players.length) {
      return const SizedBox.shrink();
    }
    final currentPlayer = currentTeam.players[_currentPlayerIndex];
    
    // Countdown-Screen anzeigen
    if (_showCountdown) {
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                currentPlayer.name,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: currentTeam.color,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                '$_countdownNumber',
                style: GoogleFonts.poppins(
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                  color: currentTeam.color,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Es geht los!',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    String currentWord;
    if (widget.isTimeMode) {
      currentWord = _allWords.isNotEmpty ? _allWords[_currentWordIndex] : '';
    } else {
      currentWord = _words.isNotEmpty && _currentWordIndexClassic < _words.length ? _words[_currentWordIndexClassic] : '';
    }
    
    // Übergangsbildschirm für nächsten Spieler
    if (_showNextPlayerScreen) {
      return Scaffold(
        backgroundColor: const Color(0xFF181A20),
        body: Center(
          child: Container(
            padding: EdgeInsets.all(32),
            margin: EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: currentTeam.color.withOpacity(0.5), width: 2),
              boxShadow: [
                BoxShadow(
                  color: currentTeam.color.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Nächster Spieler',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 32),
                ClipOval(
                  child: Image.asset(
                    currentPlayer.avatar,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  currentPlayer.name,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: currentTeam.color,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '${currentTeam.name}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 32),
                Text(
                  'Bereit?',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    VibrationHelper.mediumImpact();
                    _startNextPlayer();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentTeam.color,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    'Weiter',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: widget.isTimeMode 
          ? Text('Team Battle - Zeitmodus')
          : Text('Team Battle - Runde $_currentRound'),
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
        leading: IconButton(
          icon: Icon(Icons.home),
          onPressed: () {
            if (widget.isTimeMode || _timer != null) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Spiel beenden?'),
                  content: Text('Möchten Sie das aktuelle Spiel beenden und zum Hauptmenü zurückkehren?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Abbrechen'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      },
                      child: Text('Beenden'),
                    ),
                  ],
                ),
              );
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        actions: [
          // Pause-Button oben rechts
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: () {
              setState(() {
                _isPaused = !_isPaused;
              });
              VibrationHelper.lightImpact();
            },
            tooltip: _isPaused ? 'Fortsetzen' : 'Pause',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Team-Info
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: currentTeam.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: currentTeam.color),
                ),
                child: Column(
                  children: [
                    Text(
                      currentTeam.name,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: currentTeam.color,
                      ),
                    ),
                    if (widget.isTimeMode) ...[
                      Text('✅ Gelöst: ${_teamWordsSolved[_currentTeamIndex] ?? 0}'),
                      Text('⏭️ Übersprungen: ${_teamWordsSkipped[_currentTeamIndex] ?? 0}'),
                    ] else ...[
                      Text('Punkte: ${currentTeam.score}'),
                    ],
                  ],
                ),
              ),
              
              SizedBox(height: 32),
              
              // Aktueller Spieler
              ClipOval(
                child: Image.asset(
                  currentPlayer.avatar,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              
              SizedBox(height: 16),
              
              Text(
                currentPlayer.name,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              
              SizedBox(height: 32),
              
              // Wort-Karte
              OptimizedFlipCard(
                front: _buildCardFront(currentWord),
                back: _buildCardBack(currentWord, currentTeam.color),
                onFlipBack: () {
                  // Wort wurde aufgedeckt
                },
              ),
              
              SizedBox(height: 32),
              
              // Timer
              if (widget.isTimeMode)
                Text(
                  'Zeit: $_currentTeamTime s',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _currentTeamTime <= 10 ? Colors.red : AppTheme.primaryColor,
                  ),
                )
              else if (widget.roundSeconds != null)
                Text(
                  'Zeit: $_secondsLeft s',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _secondsLeft <= 10 ? Colors.red : AppTheme.primaryColor,
                  ),
                ),
              
              SizedBox(height: 16),
              
              // Kontrollen - gleiche Buttons wie Classic Mode
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: widget.isTimeMode ? _solveWordTimeMode : _correctAnswer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shadowColor: Colors.green.withOpacity(0.3),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 20),
                        SizedBox(width: 8),
                        Text('Richtig', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: widget.isTimeMode ? _skipWordTimeMode : _skipCard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shadowColor: Colors.orange.withOpacity(0.3),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.skip_next, size: 20),
                        SizedBox(width: 8),
                        Text('Überspringen', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildCardFront(String word) {
    return Container(
      width: 300,
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.visibility, size: 48, color: AppTheme.primaryColor),
            SizedBox(height: 16),
            Text(
              'Wort aufdecken',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCardBack(String word, Color teamColor) {
    return Container(
      width: 300,
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [teamColor.withOpacity(0.8), AppTheme.primaryColor.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: teamColor.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          word,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// Wavelength-Spiel Datenstrukturen
class WavelengthCard {
  final String leftExtreme;
  final String rightExtreme;
  final String targetWord;
  final double targetPosition; // Position zwischen 0.0 und 1.0
  final String category;
  final Difficulty difficulty;

  const WavelengthCard({
    required this.leftExtreme,
    required this.rightExtreme,
    required this.targetWord,
    required this.targetPosition,
    required this.category,
    required this.difficulty,
  });
}

class WavelengthGame extends StatefulWidget {
  const WavelengthGame({Key? key}) : super(key: key);

  @override
  State<WavelengthGame> createState() => _WavelengthGameState();
}

class _WavelengthGameState extends State<WavelengthGame> with TickerProviderStateMixin {
  late AnimationController _sliderController;
  late AnimationController _cardController;
  late Animation<double> _sliderAnimation;
  late Animation<double> _cardAnimation;
  
  int currentRound = 0;
  int selectedRounds = 1; // Ausgewählte Anzahl Runden (1-4)
  int maxTurns = 2; // Eine Runde = beide Spieler dran (2 Turns pro Runde)
  int currentTurn = 0; // Aktueller Turn (0 oder 1 innerhalb einer Runde)
  double currentGuess = 0.5;
  bool isRevealed = false;
  bool isGameOver = false;
  bool isSetupPhase = true;
  bool isFirstSetup = true; // Für einmalige Namenseingabe
  bool showTutorial = true; // Tutorial für neue Spieler
  
  bool showNextTurnPrompt = false;
  String nextTurnCreator = "";
  String nextTurnGuesser = "";
  String nextTurnCategory = "";
  
  late AudioPlayer audioPlayer;
  late ConfettiController confettiController;
  
  // Sound-Einstellungen (werden aus Settings geladen)
  late bool soundEnabled;
  late bool hapticsEnabled;
  
  @override
  void initState() {
    super.initState();
    // Lade Einstellungen aus SettingsService
    soundEnabled = _settingsService.soundEnabled;
    hapticsEnabled = _settingsService.vibrationEnabled;
    
    // Initialisiere AudioPlayer
    audioPlayer = AudioPlayer();
    
    // Initialisiere ConfettiController
    confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    // Initialisiere Animation Controllers
    _initControllers();
  }
  
  // Statistiken
  int totalGames = 0;
  int totalRoundsPlayed = 0;
  int bestScore = 0;
  int perfectRounds = 0;
  Map<String, int> categoryPerformance = {};
  List<Map<String, dynamic>> recentGames = [];
  
  // Achievements
  Set<String> unlockedAchievements = {};

  // Spieler-Daten
  String player1Name = "Spieler 1";
  String player2Name = "Spieler 2";
  int player1Score = 0;
  int player2Score = 0;
  
  // Aktuelle Runde
  String currentLeftExtreme = "";
  String currentRightExtreme = "";
  String currentTargetWord = "";
  double currentTargetPosition = 0.5;
  String currentCategory = "";
  bool isCreatorPhase = true; // true = Spieler erstellt, false = Spieler rät
  
  // Eingabe-Controller
  final TextEditingController _targetWordController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  // Liste der bereits verwendeten Extreme-Paare
  List<Map<String, String>> usedPairs = [];
  
  // Bestätigungs-Dialog beim Verlassen des Spiels
  void _showExitConfirmationDialog() {
    VibrationHelper.selectionClick();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange, size: 32),
            const SizedBox(width: 12),
            Text(
              'Spiel verlassen?',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        content: Text(
          'Möchten Sie das Spiel wirklich verlassen? Alle Fortschritte gehen verloren.',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: AppTheme.secondaryColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              VibrationHelper.selectionClick();
              Navigator.of(context).pop();
            },
            child: Text(
              'Abbrechen',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.secondaryColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              VibrationHelper.heavyImpact();
              Navigator.of(context).pop(); // Dialog schließen
              Navigator.of(context).pop(); // Spiel verlassen
            },
            child: Text(
              'Verlassen',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Vordefinierte Extreme-Paare - Kreativ und interessant
  final List<Map<String, String>> extremePairs = [
    {"left": "Heiß", "right": "Kalt", "category": "Temperatur"},
    {"left": "Laut", "right": "Leise", "category": "Lautstärke"},
    {"left": "Hell", "right": "Dunkel", "category": "Helligkeit"},
    {"left": "Schnell", "right": "Langsam", "category": "Tempo"},
    {"left": "Ordentlich", "right": "Chaotisch", "category": "Ordnung"},
    {"left": "Mutig", "right": "Vorsichtig", "category": "Mut"},
    {"left": "Abenteuer", "right": "Entspannung", "category": "Freizeit"},
    {"left": "Stadtleben", "right": "Landleben", "category": "Lieblingsort"},
    {"left": "Sommer", "right": "Winter", "category": "Jahreszeiten"},
    {"left": "Süß", "right": "Herzhaft", "category": "Geschmack"},
    {"left": "Sigma-Grindset", "right": "Soft-Life", "category": "TikTok-Trend"},
    {"left": "NPC-Stream", "right": "Storytime", "category": "TikTok-Content"},
    {"left": "Live-Shopping", "right": "IRL-Abenteuer", "category": "Creator-Life"},
    {"left": "CapCut-Template", "right": "Cinema-Edit", "category": "Editing-Style"},
    {"left": "Skibidi-Energy", "right": "Cozy-Vibes", "category": "Trend-Feeling"},
    {"left": "Genie", "right": "Vollidiot", "category": "Intelligenz"},
    {"left": "Adrenalinjunkie", "right": "Couchpotato", "category": "Lebensstil"},
    {"left": "Perfektionist", "right": "Chaos-Mensch", "category": "Persönlichkeit"},
    {"left": "Frühaufsteher", "right": "Nachteule", "category": "Rhythmus"},
    {"left": "Extrovertiert", "right": "Introvertiert", "category": "Charakter"},
    {"left": "Optimist", "right": "Pessimist", "category": "Einstellung"},
    {"left": "Spontan", "right": "Durchgeplant", "category": "Planung"},
    {"left": "Risikofreudig", "right": "Sicherheitsdenker", "category": "Risiko"},
    {"left": "Kreativ", "right": "Analytisch", "category": "Denkweise"},
    {"left": "Teamplayer", "right": "Einzelkämpfer", "category": "Arbeitsstil"},
    {"left": "Digital Native", "right": "Analog-Liebhaber", "category": "Technologie"},
    {"left": "Minimalist", "right": "Sammler", "category": "Besitz"},
    {"left": "Gesundheitsfanatiker", "right": "Genussmensch", "category": "Lifestyle"},
    {"left": "Workaholic", "right": "Work-Life-Balance", "category": "Arbeit"},
    {"left": "Abenteurer", "right": "Heimchen", "category": "Reisen"},
    {"left": "Trendsetter", "right": "Klassiker", "category": "Mode"},
    {"left": "Gamer", "right": "Outdoor-Fan", "category": "Hobbys"},
    {"left": "Foodie", "right": "Funktionale Esser", "category": "Essen"},
    {"left": "Social Media Queen", "right": "Offline-Liebhaber", "category": "Kommunikation"},
    {"left": "Fitness-Freak", "right": "Entspannungsfan", "category": "Sport"},
    {"left": "Bücherwurm", "right": "Streaming-Junkie", "category": "Unterhaltung"},
    {"left": "Kaffeeliebhaber", "right": "Tee-Trinker", "category": "Getränke"},
    {"left": "Katzenmensch", "right": "Hundefreund", "category": "Tiere"},
    {"left": "Sommer-Fan", "right": "Winter-Liebhaber", "category": "Jahreszeiten"},
    {"left": "Stadtmensch", "right": "Landliebhaber", "category": "Umgebung"},
    {"left": "Frühstücksfan", "right": "Dinner-Liebhaber", "category": "Mahlzeiten"},
    {"left": "Morgenmensch", "right": "Abendtyp", "category": "Tageszeit"},
    {"left": "Lautsprecher", "right": "Zuhörer", "category": "Kommunikation"},
    {"left": "Führungskraft", "right": "Mitarbeiter", "category": "Rolle"},
    {"left": "Innovator", "right": "Traditionell", "category": "Einstellung"},
    {"left": "Detailverliebt", "right": "Big Picture", "category": "Fokus"},
    {"left": "Multitasker", "right": "Fokussiert", "category": "Arbeitsweise"},
    {"left": "Netzwerker", "right": "Einzelgänger", "category": "Sozial"},
    {"left": "Konsument", "right": "Produzent", "category": "Konsum"},
    {"left": "Investor", "right": "Sparer", "category": "Geld"},
    {"left": "Experte", "right": "Generalist", "category": "Wissen"},
    {"left": "Spezialist", "right": "Allrounder", "category": "Fähigkeiten"},
    {"left": "Theoretiker", "right": "Praktiker", "category": "Ansatz"},
    {"left": "Visionär", "right": "Realist", "category": "Perspektive"},
    {"left": "Idealist", "right": "Pragmatiker", "category": "Philosophie"},
  ];

  void _initControllers() {
    _sliderController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _sliderAnimation = Tween<double>(begin: 0.5, end: 0.5).animate(
      CurvedAnimation(parent: _sliderController, curve: Curves.easeInOut),
    );
    _cardAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeInOut),
    );
    
    audioPlayer = AudioPlayer();
    confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _sliderController.dispose();
    _cardController.dispose();
    audioPlayer.dispose();
    confettiController.dispose();
    _targetWordController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _onSliderChanged(double value) {
    setState(() {
      currentGuess = value;
    });
  }

  void _startSetup() {
    setState(() {
      isSetupPhase = true;
      _clearControllers();
      showNextTurnPrompt = false;
    });
  }

  void _clearControllers() {
    _targetWordController.clear();
    _categoryController.clear();
  }

  void _selectExtremePair() {
    // Wähle zufällig ein Extreme-Paar aus, das noch nicht verwendet wurde
    final random = Random();
    List<Map<String, String>> availablePairs = List.from(extremePairs);
    
    // Entferne bereits verwendete Paare
    for (var usedPair in usedPairs) {
      availablePairs.removeWhere((pair) => 
        pair["left"] == usedPair["left"] && 
        pair["right"] == usedPair["right"] && 
        pair["category"] == usedPair["category"]
      );
    }
    
    // Falls alle Paare verwendet wurden, setze die Liste zurück
    if (availablePairs.isEmpty) {
      usedPairs.clear();
      availablePairs = List.from(extremePairs);
    }
    
    // Mische die Liste für mehr Variation
    availablePairs.shuffle(random);
    final selectedPair = availablePairs[0];
    
    // Füge das ausgewählte Paar zur Liste der verwendeten Paare hinzu
    usedPairs.add(selectedPair);
    
    setState(() {
      currentLeftExtreme = selectedPair["left"]!;
      currentRightExtreme = selectedPair["right"]!;
      currentCategory = selectedPair["category"]!;
      isSetupPhase = false;
      isCreatorPhase = true;
      _clearControllers();
      nextTurnCreator = currentTurn % 2 == 0 ? player1Name : player2Name;
      nextTurnGuesser = currentTurn % 2 == 0 ? player2Name : player1Name;
      nextTurnCategory = currentCategory;
      showNextTurnPrompt = true;
    });
  }

  void _createWord() {
    if (_targetWordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning, color: Colors.white),
              SizedBox(width: 12),
              Text('Bitte einen Begriff eingeben!'),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() {
      currentTargetWord = _targetWordController.text;
      isCreatorPhase = false;
      isRevealed = false;
      currentGuess = 0.5;
    });
    
    // Button-Sound
    _playButtonSound();
  }

  void _setTargetPosition(double position) {
    setState(() {
      currentTargetPosition = position;
    });
  }

  void _revealAnswer() {
    setState(() {
      isRevealed = true;
    });
    
    // Berechne Score basierend auf Nähe zur korrekten Position
    double distance = (currentGuess - currentTargetPosition).abs();
    int points = (10 - (distance * 10)).round();
    points = points.clamp(0, 10);
    
    // Aktueller Spieler bekommt Punkte (abwechselnd basierend auf Turn)
    // Turn 0: Spieler 1 ist Creator, Spieler 2 rät (Spieler 2 bekommt Punkte)
    // Turn 1: Spieler 2 ist Creator, Spieler 1 rät (Spieler 1 bekommt Punkte)
    if (currentTurn % 2 == 0) {
      setState(() {
        player2Score += points; // Spieler 2 rät
      });
    } else {
      setState(() {
        player1Score += points; // Spieler 1 rät
      });
    }
    
    // Sound & Haptics basierend auf Punkten
    _playScoreFeedback(points);
    
    // KEIN automatisches Weiter - Spieler muss auf "Weiter" drücken
    // Animation bleibt erhalten bis Weiter gedrückt wird
  }

  void _playScoreFeedback(int points) {
    // Sound und Vibration basierend auf Punkten
    if (points >= 9) {
      VibrationHelper.heavyImpact();
      SoundHelper.playAlarm();
    } else if (points >= 7) {
      VibrationHelper.mediumImpact();
      SoundHelper.playTick();
    } else if (points >= 4) {
      VibrationHelper.lightImpact();
      SoundHelper.playTick();
    }
    
    // Statistiken aktualisieren
    _updateStats(points);
  }

  void _updateStats(int points) {
    setState(() {
      totalRoundsPlayed++;
      
      if (points > bestScore) {
        bestScore = points;
      }
      
      if (points == 10) {
        perfectRounds++;
      }
      
      // Kategorie-Performance
      if (categoryPerformance.containsKey(currentCategory)) {
        categoryPerformance[currentCategory] = 
            (categoryPerformance[currentCategory]! + points) ~/ 2;
      } else {
        categoryPerformance[currentCategory] = points;
      }
    });
    
    // Achievements prüfen
    _checkAchievements(points);
  }

  void _checkAchievements(int points) {
    // Erste Runde
    if (totalRoundsPlayed == 1) {
      _unlockAchievement('first_round', 'Erste Runde', 'Du hast deine erste Runde gespielt!');
    }
    
    // Perfekte Runde
    if (points == 10) {
      _unlockAchievement('perfect_round', 'Perfekte Runde', 'Du hast eine perfekte Runde gespielt!');
    }
    
    // 5 perfekte Runden
    if (perfectRounds == 5) {
      _unlockAchievement('perfect_master', 'Perfektionist', 'Du hast 5 perfekte Runden gespielt!');
    }
    
    // 10 Runden gespielt
    if (totalRoundsPlayed == 10) {
      _unlockAchievement('dedicated_player', 'Dedizierter Spieler', 'Du hast 10 Runden gespielt!');
    }
    
    // Beste Kategorie
    if (categoryPerformance.length >= 3) {
      String bestCategory = categoryPerformance.entries
          .reduce((a, b) => a.value > b.value ? a : b).key;
      _unlockAchievement('category_master', 'Kategorie-Meister', 'Du beherrschst $bestCategory!');
    }
  }

  void _unlockAchievement(String id, String title, String description) {
    if (!unlockedAchievements.contains(id)) {
      unlockedAchievements.add(id);
      
      // Achievement-Notification anzeigen
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.amber),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      
      // Sound bei Wavelength entfernt - nur Haptic Feedback für Achievement
      if (hapticsEnabled) {
        VibrationHelper.heavyImpact();
      }
    }
  }

  void _playButtonSound() {
    VibrationHelper.selectionClick();
    SoundHelper.playButtonSound();
  }

  void _nextRound() {
    // Erhöhe den Turn-Counter
    setState(() {
      currentTurn++;
    });
    
    // Wenn beide Spieler dran waren, ist die Runde beendet
    if (currentTurn >= maxTurns) {
      setState(() {
        currentRound++;
        currentTurn = 0;
      });
      
      // Prüfe ob alle Runden vorbei sind
      if (currentRound >= selectedRounds) {
        setState(() {
          isGameOver = true;
          showNextTurnPrompt = false;
        });
        // Statistiken speichern
        _saveWavelengthStatistics();
        return;
      }
    }
    
    // Starte nächste Runde/Turn
    setState(() {
      isSetupPhase = false;
      isCreatorPhase = true;
      isRevealed = false;
      showNextTurnPrompt = false;
      _clearControllers();
    });
    
    // Wähle neue Extreme-Paare für die nächste Runde
    _selectExtremePair();
  }

  void _restartGame() {
    setState(() {
      currentRound = 0;
      currentTurn = 0;
      player1Score = 0;
      player2Score = 0;
      isRevealed = false;
      isGameOver = false;
      isSetupPhase = true;
      isFirstSetup = false; // Behalte die Spielernamen bei
      currentGuess = 0.5;
      _clearControllers();
      // Setze die Liste der verwendeten Paare zurück
      usedPairs.clear();
      showNextTurnPrompt = false;
      nextTurnCreator = player1Name;
      nextTurnGuesser = player2Name;
      nextTurnCategory = "";
      
      // Spiel-Statistik aktualisieren
      totalGames++;
      
      // Aktuelles Spiel zur Historie hinzufügen
      recentGames.add({
        'date': DateTime.now(),
        'player1Score': player1Score,
        'player2Score': player2Score,
        'totalRounds': selectedRounds,
        'winner': player1Score > player2Score ? player1Name : player2Name,
      });
      
      // Nur die letzten 10 Spiele behalten
      if (recentGames.length > 10) {
        recentGames.removeAt(0);
      }
      
      // Statistiken speichern
      _saveWavelengthStatistics();
    });
    // Wähle neue Extreme-Paare für das neue Spiel
    _selectExtremePair();
  }

  // Speichert Wavelength-Statistiken
  void _saveWavelengthStatistics() async {
    try {
      final statisticsService = StatisticsService();
      await statisticsService.initialize();
      
      final maxScore = player1Score > player2Score ? player1Score : player2Score;
      final totalScore = player1Score + player2Score;
      
      await statisticsService.addGameStatistic(
        gameMode: 'Wavelength',
        score: maxScore,
        duration: totalRoundsPlayed * 60, // Geschätzte Dauer
        players: 2,
      );
      
      // Achievements prüfen
      if (totalGames == 1) {
        await statisticsService.addAchievement('first_game');
      }
      if (totalGames == 10) {
        await statisticsService.addAchievement('ten_games');
      }
      if (maxScore >= 50) {
        await statisticsService.addAchievement('high_score');
      }
    } catch (e) {
      print('Fehler beim Speichern der Statistiken: $e');
    }
  }

  void _startTutorial() {
    setState(() {
      showTutorial = false;
      isSetupPhase = true;
      isFirstSetup = true;
      showNextTurnPrompt = false;
    });
  }

  Widget _buildTutorialScreen() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Title
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  Icons.tune,
                  size: 64,
                  color: AppTheme.primaryColor,
                ),
              ),
              
              const SizedBox(height: 32),
              
              Text(
                'Willkommen bei Wavelength!',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              Text(
                'Das Spiel, das gerade TikTok erobert!',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: AppTheme.secondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 48),
              
              // Tutorial Steps
              _buildTutorialStep(
                icon: Icons.person,
                title: '1. Spieler wählt Begriff',
                description: 'Ein Spieler sieht zwei Extreme und wählt einen passenden Begriff dazwischen.',
              ),
              
              const SizedBox(height: 24),
              
              _buildTutorialStep(
                icon: Icons.tune,
                title: '2. Position setzen',
                description: 'Der Spieler setzt die genaue Position seines Begriffs auf der Skala.',
              ),
              
              const SizedBox(height: 24),
              
              _buildTutorialStep(
                icon: Icons.psychology,
                title: '3. Partner rät',
                description: 'Der andere Spieler sieht nur den Begriff und muss die Position erraten.',
              ),
              
              const SizedBox(height: 48),
              
              // Start Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _startTutorial,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Spiel starten!',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              Text(
                'Tipp: Du kannst das Tutorial jederzeit in den Einstellungen wiederholen',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppTheme.secondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppTheme.secondaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTutorialStep({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryColor,
              size: 24,
            ),
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (showTutorial) {
      return _buildTutorialScreen();
    }

    if (isGameOver) {
      return _buildGameOverScreen();
    }

    if (showNextTurnPrompt) {
      return _buildNextTurnPrompt();
    }

    if (isSetupPhase) {
      return _buildSetupScreen();
    }

    if (isCreatorPhase) {
      return _buildCreatorScreen();
    }

    final progress = (currentRound + 1) / selectedRounds;
    // Turn 0: Spieler 1 ist Creator, Spieler 2 rät
    // Turn 1: Spieler 2 ist Creator, Spieler 1 rät
    final guessingPlayer = currentTurn % 2 == 0 ? player2Name : player1Name;
    final creatorPlayer = currentTurn % 2 == 0 ? player1Name : player2Name;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Zum Hauptmenü',
        ),
        title: Text(
          'Wavelength',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$player1Name: $player1Score',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$player2Name: $player2Score',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            // Progress Bar
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppTheme.secondaryColor.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                minHeight: 8,
              ),
            ),
            
            // Spieler-Info
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Runde ${currentRound + 1} von $selectedRounds',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$guessingPlayer muss raten',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Begriff von $creatorPlayer',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentCategory,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            
            // Wavelength-Slider
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  // Extreme Labels - Smooth, weniger bunt
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(0xFF6D5BFF).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Color(0xFF6D5BFF).withOpacity(0.4)),
                          ),
                          child: Text(
                            currentLeftExtreme,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6D5BFF),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(0xFF38F9D7).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Color(0xFF38F9D7).withOpacity(0.4)),
                          ),
                          child: Text(
                            currentRightExtreme,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF38F9D7),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Slider - Smooth, weniger bunt (nur 2 Farben)
                  Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF6D5BFF), Color(0xFF38F9D7)], // Sanfter Übergang: Lila zu Türkis
                        stops: const [0.0, 1.0],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Colors.transparent,
                        inactiveTrackColor: Colors.transparent,
                        thumbColor: Colors.white,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                        overlayColor: Colors.white.withOpacity(0.2),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                      ),
                      child: Slider(
                        value: currentGuess,
                        onChanged: isRevealed ? null : _onSliderChanged,
                        min: 0.0,
                        max: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Target Word
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Dein Begriff:',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentTargetWord,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            
            // Reveal Button
            if (!isRevealed)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: ElevatedButton(
                  onPressed: _revealAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: Text(
                    'Antwort zeigen',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            
            // Ergebnis anzeigen
            if (isRevealed) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getResultColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getResultColor().withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Korrekte Position:',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6D5BFF), Color(0xFF38F9D7)], // Smooth, weniger bunt
                          stops: const [0.0, 1.0],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        children: [
                          // Korrekte Position
                          Positioned(
                            left: (MediaQuery.of(context).size.width - 64) * currentTargetPosition,
                            child: Container(
                              width: 4,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Deine Schätzung
                          Positioned(
                            left: (MediaQuery.of(context).size.width - 64) * currentGuess,
                            child: Container(
                              width: 4,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Punkte: ${_calculatePoints()}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getResultColor(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        _nextRound();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getResultColor(),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Weiter',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Confetti
            SizedBox(
              height: 100,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: confettiController,
                  blastDirection: pi / 2,
                  maxBlastForce: 5,
                  minBlastForce: 2,
                  emissionFrequency: 0.05,
                  numberOfParticles: 50,
                  gravity: 0.05,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextTurnPrompt() {
    final creator = nextTurnCreator.isNotEmpty
        ? nextTurnCreator
        : (currentTurn % 2 == 0 ? player1Name : player2Name);
    final guesser = nextTurnGuesser.isNotEmpty
        ? nextTurnGuesser
        : (currentTurn % 2 == 0 ? player2Name : player1Name);
    final theme = nextTurnCategory.isNotEmpty ? nextTurnCategory : currentCategory;
    final leftExtremeDisplay = currentLeftExtreme.isNotEmpty ? currentLeftExtreme : 'Links';
    final rightExtremeDisplay = currentRightExtreme.isNotEmpty ? currentRightExtreme : 'Rechts';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(Icons.visibility_off, color: AppTheme.primaryColor, size: 54),
              ),
              const SizedBox(height: 24),
              Text(
                'Nächster Turn',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$creator wählt jetzt einen Begriff.\n$guesser darf noch nicht hinschauen!',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: AppTheme.secondaryColor,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kategorie',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      theme,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryColor.withOpacity(0.12),
                            AppTheme.primaryColor.withOpacity(0.05)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              leftExtremeDisplay,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.secondaryColor,
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          Icon(Icons.compare_arrows, color: AppTheme.secondaryColor, size: 20),
                          Expanded(
                            child: Text(
                              rightExtremeDisplay,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.secondaryColor,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      showNextTurnPrompt = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Bereit – Begriff wählen',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getResultColor() {
    double distance = (currentGuess - currentTargetPosition).abs();
    if (distance < 0.1) return Colors.green;
    if (distance < 0.2) return Colors.orange;
    return Colors.red;
  }

  int _calculatePoints() {
    double distance = (currentGuess - currentTargetPosition).abs();
    int points = (10 - (distance * 10)).round();
    return points.clamp(0, 10);
  }

  Widget _buildSetupScreen() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Zum Hauptmenü',
        ),
        title: Text(
          'Wavelength Setup',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Spieler-Namen Setup (nur beim ersten Mal)
            if (isFirstSetup) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spieler-Namen',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: 'Spieler 1',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: (value) => player1Name = value.isEmpty ? "Spieler 1" : value,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: 'Spieler 2',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onChanged: (value) => player2Name = value.isEmpty ? "Spieler 2" : value,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Rundenanzahl wählen
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Anzahl Runden',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Wähle die Anzahl der Runden:',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [1, 2, 3, 4].map((rounds) {
                        return ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedRounds = rounds;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedRounds == rounds 
                                ? AppTheme.primaryColor 
                                : AppTheme.secondaryColor.withOpacity(0.2),
                            foregroundColor: selectedRounds == rounds 
                                ? Colors.white 
                                : AppTheme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            '$rounds',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
            ] else ...[
              // Runden-Info für weitere Runden
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Runde ${currentRound + 1} von $selectedRounds',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nächste Runde starten',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
            ],
            
            // Start Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isFirstSetup ? 'Bereit?' : 'Weiter',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ein zufälliges Extreme-Paar wird ausgewählt.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (isFirstSetup) {
                          setState(() {
                            isFirstSetup = false;
                          });
                        }
                        _selectExtremePair();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isFirstSetup ? 'Spiel starten' : 'Nächste Runde',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatorScreen() {
    // Turn 0: Spieler 1 ist Creator, Spieler 2 rät
    // Turn 1: Spieler 2 ist Creator, Spieler 1 rät
    final currentPlayer = currentTurn % 2 == 0 ? player1Name : player2Name;
    final guessingPlayer = currentTurn % 2 == 0 ? player2Name : player1Name;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Zum Hauptmenü',
        ),
        title: Text(
          'Wavelength',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$player1Name: $player1Score',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$player2Name: $player2Score',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            
            // Extreme-Paar
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Wähle einen Begriff zwischen:',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.withOpacity(0.3)),
                          ),
                          child: Text(
                            currentLeftExtreme,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.red,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.withOpacity(0.3)),
                          ),
                          child: Text(
                            currentRightExtreme,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Begriff eingeben
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dein Begriff:',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                                     TextField(
                     controller: _targetWordController,
                     decoration: InputDecoration(
                       labelText: 'Begriff eingeben',
                       hintText: 'z.B. Warm',
                       border: OutlineInputBorder(
                         borderRadius: BorderRadius.circular(12),
                       ),
                     ),
                   ),
                   const SizedBox(height: 24),
                   
                   // Position auf der Skala festlegen
                   Text(
                     'Position deines Begriffs auf der Skala:',
                     style: GoogleFonts.poppins(
                       fontSize: 14,
                       fontWeight: FontWeight.w600,
                       color: AppTheme.primaryColor,
                     ),
                   ),
                   const SizedBox(height: 8),
                   Container(
                     height: 40,
                     decoration: BoxDecoration(
                       gradient: LinearGradient(
                         colors: [Color(0xFF6D5BFF), Color(0xFF38F9D7)], // Smooth, weniger bunt
                         stops: const [0.0, 1.0],
                       ),
                       borderRadius: BorderRadius.circular(20),
                     ),
                     child: SliderTheme(
                       data: SliderTheme.of(context).copyWith(
                         activeTrackColor: Colors.transparent,
                         inactiveTrackColor: Colors.transparent,
                         thumbColor: Colors.white,
                         thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                         overlayColor: Colors.white.withOpacity(0.2),
                         overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                       ),
                       child: Slider(
                         value: currentTargetPosition,
                         onChanged: _setTargetPosition,
                         min: 0.0,
                         max: 1.0,
                       ),
                     ),
                   ),
                   const SizedBox(height: 16),
                   Text(
                     'Position: ${(currentTargetPosition * 100).round()}%',
                     style: GoogleFonts.poppins(
                       fontSize: 12,
                       color: AppTheme.secondaryColor,
                     ),
                   ),
                   const SizedBox(height: 24),
                   SizedBox(
                     width: double.infinity,
                     child: ElevatedButton(
                       onPressed: _createWord,
                       style: ElevatedButton.styleFrom(
                         backgroundColor: AppTheme.primaryColor,
                         foregroundColor: Colors.white,
                         padding: const EdgeInsets.symmetric(vertical: 16),
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(12),
                         ),
                       ),
                       child: Text(
                         'Begriff festlegen',
                         style: GoogleFonts.poppins(
                           fontSize: 18,
                           fontWeight: FontWeight.w600,
                         ),
                       ),
                     ),
                   ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverScreen() {
    final winner = player1Score > player2Score ? player1Name : 
                  player2Score > player1Score ? player2Name : "Unentschieden";
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              Icon(
                Icons.celebration,
                size: 64,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 24),
              Text(
                'Spiel beendet!',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Gewinner: $winner',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      '$player1Name: $player1Score Punkte',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$player2Name: $player2Score Punkte',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Statistiken
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'Spiel-Statistiken',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: _buildStatItem('Runden', '$totalRoundsPlayed'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatItem('Beste', '$bestScore'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatItem('Perfekt', '$perfectRounds'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        VibrationHelper.selectionClick();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'Hauptmenü',
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        VibrationHelper.selectionClick();
                        _restartGame();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'Nochmal',
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}