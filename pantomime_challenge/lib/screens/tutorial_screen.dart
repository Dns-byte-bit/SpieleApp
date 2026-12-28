import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../ui/theme.dart';

class TutorialScreen extends StatelessWidget {
  final String gameMode;
  
  const TutorialScreen({Key? key, required this.gameMode}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PantoColors.cobalt,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'So geht’s',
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
            _buildTutorialStep(
              context,
              icon: Icons.play_arrow,
              title: 'Spielen antippen',
              description: 'Wischt zu eurem Modus. Alles andere ist schon eingestellt.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.people,
              title: 'Teams bilden',
              description: 'Zwei Teams stehen bereit. Tippt auf einen Namen, um ihn zu ändern, oder auf „Team“ für ein weiteres.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.category,
              title: 'Handy nehmen',
              description: 'Eine Person nimmt das Handy und tippt auf „Bereit“. Nur sie sieht den Begriff.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.timer,
              title: 'Raten',
              description: 'Das Team rät, bis die Zeit um ist. Erraten: „Richtig“. Zu schwer: „Überspringen“.',
            ),
            SizedBox(height: 20.h),
            _buildTutorialStep(
              context,
              icon: Icons.emoji_events,
              title: 'Weitergeben',
              description: 'Jeder erratene Begriff zählt einen Punkt. Dann ist das nächste Team dran.',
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
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: PantoColors.yellow.withValues(alpha: 0.3),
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
              color: PantoColors.yellow.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: PantoColors.yellow,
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
                  style: pantoText(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  description,
                  style: pantoText(
                    fontSize: 14.sp,
                    color: Colors.white70,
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

