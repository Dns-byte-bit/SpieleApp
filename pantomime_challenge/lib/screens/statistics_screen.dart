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
  List<Map<String, dynamic>> _highScores = [];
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
      _highScores = _statisticsService.getHighScores();
      _achievements = _statisticsService.getAchievements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PantoColors.cobalt,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Statistiken',
          style: pantoText(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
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
            // High Scores
            if (_highScores.isNotEmpty) ...[
              Text(
                'Bestwerte',
                style: pantoText(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10.h),
              ..._highScores.map((score) => Container(
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _modeName(score['gameMode'] as String?),
                          style: pantoText(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${score['score']} Punkte',
                          style: pantoText(
                            fontSize: 14.sp,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.emoji_events, color: Colors.amber, size: 32.sp),
                  ],
                ),
              )),
              SizedBox(height: 30.h),
            ],

            // Allgemeine Statistiken
            Text(
              'Allgemeine Statistiken',
              style: pantoText(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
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
                    _buildStatRow(m.label, '${_statistics['${statisticsKey(m)}_games'] ?? 0}'),
                    Divider(color: Colors.white.withValues(alpha: .2)),
                  ],
                ],
              ),
            ),
            SizedBox(height: 30.h),

            // Achievements
            Text(
              'Erfolge',
              style: pantoText(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10.h),
            ..._getAllAchievements().map((achievement) => AchievementBadge(
              id: achievement['id'],
              title: achievement['title'],
              description: achievement['description'],
              icon: achievement['icon'],
              color: achievement['color'],
              unlocked: _achievements.contains(achievement['id']),
            )),
          ],
        ),
      ),
    );
  }

  String _modeName(String? key) {
    for (final m in GameMode.values) {
      if (statisticsKey(m) == key) return m.label;
    }
    return switch (key) {
      'CharadeMaster_TimeMode' => 'Mix auf Zeit',
      'TeamBattle' || 'TeamBattle_TimeMode' => 'Team Battle',
      _ => 'Spiel',
    };
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: pantoText(
            fontSize: 16.sp,
            color: Colors.white,
          ),
        ),
        Text(
          value,
          style: pantoText(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: PantoColors.yellow,
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getAllAchievements() {
    return [
      {
        'id': 'first_game',
        'title': 'Erstes Spiel',
        'description': 'Spiele dein erstes Spiel',
        'icon': Icons.play_arrow,
        'color': Colors.blue,
      },
      {
        'id': 'ten_games',
        'title': 'Veteran',
        'description': 'Spiele 10 Spiele',
        'icon': Icons.star,
        'color': Colors.amber,
      },
      {
        'id': 'fifty_games',
        'title': 'Meister',
        'description': 'Spiele 50 Spiele',
        'icon': Icons.stars,
        'color': Colors.deepPurple,
      },
      {
        'id': 'high_score',
        'title': 'Punktejäger',
        'description': 'Hole 20 Punkte in einem Spiel',
        'icon': Icons.emoji_events,
        'color': Colors.purple,
      },
      {
        'id': 'perfect_round',
        'title': 'Perfekte Runde',
        'description': 'Löst 10 Wörter in einem Zug',
        'icon': Icons.check_circle,
        'color': Colors.green,
      },
      {
        'id': 'speed_demon',
        'title': 'Blitzschnell',
        'description': 'Löst 5 Wörter in 30 Sekunden',
        'icon': Icons.speed,
        'color': Colors.red,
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

