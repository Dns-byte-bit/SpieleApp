import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TutorialScreen extends StatelessWidget {
  final String gameMode;
  
  const TutorialScreen({Key? key, required this.gameMode}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Tutorial - $gameMode',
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
            _buildTutorialStep(
              context,
              icon: Icons.play_arrow,
              title: 'Spiel starten',
              description: 'Wähle deinen Spielmodus und beginne das Spiel.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.people,
              title: 'Spieler hinzufügen',
              description: 'Füge Spieler hinzu und wähle ihre Avatare.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.category,
              title: 'Kategorien wählen',
              description: 'Wähle die Kategorien aus, die gespielt werden sollen.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.timer,
              title: 'Timer einstellen',
              description: 'Stelle die Zeit für jede Runde ein.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.emoji_events,
              title: 'Punkte sammeln',
              description: 'Sammle Punkte durch richtige Antworten und schnelle Reaktionen.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTutorialStep(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.tealAccent.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: Colors.tealAccent.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.tealAccent,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Colors.grey[300],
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

