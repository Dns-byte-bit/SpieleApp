import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Statistiken',
          style: GoogleFonts.poppins(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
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
                'High Scores',
                style: GoogleFonts.poppins(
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
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          score['gameMode'] as String? ?? 'Unknown',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${score['score']} Punkte',
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            color: Colors.grey[300],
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
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  _buildStatRow('Gesamt Spiele', '${_statistics['total_games'] ?? 0}'),
                  SizedBox(height: 10.h),
                  _buildStatRow('Pantomime Spiele', '${_statistics['Pantomime_games'] ?? 0}'),
                  SizedBox(height: 10.h),
                  _buildStatRow('Charade Master Spiele', '${_statistics['CharadeMaster_games'] ?? 0}'),
                  SizedBox(height: 10.h),
                  _buildStatRow('Charade Master Zeitmodus', '${_statistics['CharadeMaster_TimeMode_games'] ?? 0}'),
                  SizedBox(height: 10.h),
                  _buildStatRow('Team Battle Spiele', '${_statistics['TeamBattle_games'] ?? 0}'),
                  SizedBox(height: 10.h),
                  _buildStatRow('Team Battle Zeitmodus', '${_statistics['TeamBattle_TimeMode_games'] ?? 0}'),
                  SizedBox(height: 10.h),
                  _buildStatRow('Wavelength Spiele', '${_statistics['Wavelength_games'] ?? 0}'),
                ],
              ),
            ),
            SizedBox(height: 30.h),

            // Achievements
            Text(
              'Achievements',
              style: GoogleFonts.poppins(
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

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            color: Colors.white,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: Colors.tealAccent,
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
        'title': 'High Score',
        'description': 'Erreiche einen High Score',
        'icon': Icons.emoji_events,
        'color': Colors.purple,
      },
      {
        'id': 'perfect_round',
        'title': 'Perfekte Runde',
        'description': 'Löse 10 Wörter in einer Runde',
        'icon': Icons.check_circle,
        'color': Colors.green,
      },
      {
        'id': 'speed_demon',
        'title': 'Geschwindigkeits-Dämon',
        'description': 'Löse 5 Wörter in 30 Sekunden',
        'icon': Icons.speed,
        'color': Colors.red,
      },
      {
        'id': 'team_player',
        'title': 'Team-Player',
        'description': 'Spiele 5 Team Battle Spiele',
        'icon': Icons.group,
        'color': Colors.orange,
      },
      {
        'id': 'charade_master',
        'title': 'Charade-Meister',
        'description': 'Spiele 10 Charade-Master Spiele',
        'icon': Icons.theater_comedy,
        'color': Colors.pink,
      },
      {
        'id': 'category_explorer',
        'title': 'Kategorien-Entdecker',
        'description': 'Spiele alle Kategorien',
        'icon': Icons.explore,
        'color': Colors.teal,
      },
      {
        'id': 'challenge_king',
        'title': 'Challenge-König',
        'description': 'Meistere 20 Challenge Cards',
        'icon': Icons.workspace_premium,
        'color': Colors.amber,
      },
    ];
  }
}

