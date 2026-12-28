import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../ui/theme.dart';
import '../game/game_mode.dart';
import '../services/game_recorder.dart';
import '../services/statistics_service.dart';
import '../widgets/achievement_badge.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final StatisticsService _statisticsService = StatisticsService();
  Map<String, dynamic> _statistics = {};
  List<String> _achievements = [];

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    await _statisticsService.initialize();
    setState(() {
      _statistics = _statisticsService.getStatistics();
      _achievements = _statisticsService.getAchievements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PantoColors.backstage,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Statistiken',
          style: pantoText(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Allgemeine Statistiken
            Text(
              'Eure Spiele',
              style: pantoText(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  _buildStatRow('Alle Spiele', '${_statistics['total_games'] ?? 0}'),
                  SizedBox(height: 10.h),
                  for (final m in GameMode.values) ...[
                    Divider(color: Colors.white.withValues(alpha: .2)),
                    _buildStatRow(m.label, _modeStats(m)),
                  ],
                ],
              ),
            ),
            SizedBox(height: 30.h),

            // Achievements
            Text(
              'Erfolge',
              style: pantoText(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 10.h),
            ..._getAllAchievements().map(
              (achievement) => AchievementBadge(
                id: achievement['id'],
                title: achievement['title'],
                description: achievement['description'],
                icon: achievement['icon'],
                color: achievement['color'],
                unlocked: _achievements.contains(achievement['id']),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _modeStats(GameMode m) {
    final games = _statistics['${statisticsKey(m)}_games'] as int? ?? 0;
    final best = _statistics['${statisticsKey(m)}_high_score'] as int? ?? 0;
    if (best == 0) return '$games';
    return '$games, Rekord $best ${m.usesMap ? 'Felder' : 'Punkte'}';
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: pantoText(fontSize: 16.sp, color: Colors.white),
        ),
        Text(
          value,
          style: pantoText(fontSize: 16.sp, fontWeight: FontWeight.bold, color: PantoColors.yellow),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getAllAchievements() {
    return [
      {
        'id': 'first_game',
        'title': 'Erstes Spiel',
        'description': 'Spielt euer erstes Spiel',
        'icon': Icons.play_arrow,
        'color': Colors.blue,
      },
      {
        'id': 'ten_games',
        'title': 'Veteran',
        'description': 'Spielt 10 Spiele',
        'icon': Icons.star,
        'color': Colors.amber,
      },
      {
        'id': 'fifty_games',
        'title': 'Meister',
        'description': 'Spielt 50 Spiele',
        'icon': Icons.stars,
        'color': Colors.deepPurple,
      },
      {
        'id': 'high_score',
        'title': 'Weit gekommen',
        'description': 'Lauft 20 Felder in einem Spiel',
        'icon': Icons.emoji_events,
        'color': Colors.purple,
      },
      {
        'id': 'perfect_round',
        'title': 'Perfekter Zug',
        'description': 'Erratet 10 Begriffe in einem Zug',
        'icon': Icons.check_circle,
        'color': Colors.green,
      },
      {
        'id': 'speed_demon',
        'title': 'Blitzschnell',
        'description': 'Erratet 5 Begriffe in 30 Sekunden',
        'icon': Icons.speed,
        'color': Colors.red,
      },
      {
        'id': 'bullseye',
        'title': 'Volltreffer',
        'description': 'Holt 3 Punkte auf einmal in Wavelength',
        'icon': Icons.gps_fixed,
        'color': Colors.lightGreen,
      },
      {
        'id': 'team_player',
        'title': 'Team-Player',
        'description': 'Spielt mit vier Teams',
        'icon': Icons.group,
        'color': Colors.orange,
      },
      {
        'id': 'charade_master',
        'title': 'Mix-Meister',
        'description': 'Spielt 10 Mix-Spiele',
        'icon': Icons.theater_comedy,
        'color': Colors.pink,
      },
    ];
  }
}
