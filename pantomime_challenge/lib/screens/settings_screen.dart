import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../ui/theme.dart';

import '../services/settings_service.dart';
import 'privacy_policy_screen.dart';
import 'statistics_screen.dart';
import 'terms_of_service_screen.dart';
import 'tutorial_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    await _settingsService.initialize();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PantoColors.backstage,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Einstellungen',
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
          children: [
            _buildSettingsSection('Spiel', [
              _buildSettingsItem(
                icon: Icons.timer,
                title: 'Zeit pro Zug',
                subtitle: '${_settingsService.timerSeconds} Sekunden',
                onTap: () => _showTimerSettings(),
              ),
              _buildSettingsItem(
                icon: Icons.volume_up,
                title: 'Sound',
                subtitle: _settingsService.soundEnabled ? 'Sound aktiv' : 'Sound deaktiviert',
                onTap: () => _showSoundSettings(),
              ),
              _buildSettingsItem(
                icon: Icons.vibration,
                title: 'Vibration',
                subtitle: _settingsService.vibrationEnabled ? 'Aktiviert' : 'Deaktiviert',
                onTap: () {},
                trailing: Switch(
                  activeThumbColor: PantoColors.ink,
                  activeTrackColor: PantoColors.yellow,
                  value: _settingsService.vibrationEnabled,
                  onChanged: (value) async {
                    await _settingsService.setVibrationEnabled(value);
                    setState(() {});
                  },
                ),
              ),
            ]),
            SizedBox(height: 20.h),
            _buildSettingsSection('Mehr', [
              _buildSettingsItem(
                icon: Icons.bar_chart,
                title: 'Statistiken',
                subtitle: 'Deine Spielstatistiken ansehen',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StatisticsScreen())),
              ),
              _buildSettingsItem(
                icon: Icons.school,
                title: 'So geht’s',
                subtitle: 'Der Ablauf in fünf Schritten',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TutorialScreen(gameMode: 'Allgemein')),
                ),
              ),
            ]),
            SizedBox(height: 20.h),
            _buildSettingsSection('Über', [
              _buildSettingsItem(
                icon: Icons.info,
                title: 'Über die App',
                subtitle: 'Version 1.0.0',
                onTap: () => _showAboutDialog(),
              ),
              _buildSettingsItem(
                icon: Icons.privacy_tip,
                title: 'Datenschutzerklärung',
                subtitle: 'Datenschutz und Datenerfassung',
                onTap: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen())),
              ),
              _buildSettingsItem(
                icon: Icons.description,
                title: 'Nutzungsbedingungen',
                subtitle: 'Rechtliche Hinweise',
                onTap: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const TermsOfServiceScreen())),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: pantoText(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        SizedBox(height: 10.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: Colors.white, size: 20.sp),
      ),
      title: Text(
        title,
        style: pantoText(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white),
      ),
      subtitle: Text(
        subtitle,
        style: pantoText(fontSize: 14.sp, color: Colors.white70),
      ),
      trailing: trailing ?? Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16.sp),
      onTap: onTap,
    );
  }

  void _showTimerSettings() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: PantoColors.backstageCard,
          title: Text(
            'Zeit pro Zug',
            style: pantoText(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Standard-Timer: ${_settingsService.timerSeconds} Sekunden',
                style: pantoText(fontSize: 16.sp, color: Colors.white),
              ),
              SizedBox(height: 20.h),
              ...([30, 45, 60, 90, 120].map(
                (seconds) => RadioListTile<int>(
                  title: Text('$seconds Sekunden', style: pantoText(color: Colors.white)),
                  value: seconds,
                  groupValue: _settingsService.timerSeconds,
                  onChanged: (value) async {
                    if (value != null) {
                      await _settingsService.setTimerSeconds(value);
                      setDialogState(() {});
                      setState(() {});
                    }
                  },
                ),
              )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Schließen', style: pantoText(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSoundSettings() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: PantoColors.backstageCard,
          title: Text(
            'Sound',
            style: pantoText(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text('Sound aktivieren', style: pantoText(color: Colors.white)),
                value: _settingsService.soundEnabled,
                onChanged: (value) async {
                  await _settingsService.setSoundEnabled(value);
                  setDialogState(() {});
                  setState(() {});
                },
              ),
              if (_settingsService.soundEnabled) ...[
                SizedBox(height: 10.h),
                Text(
                  'Lautstärke: ${(_settingsService.soundVolume * 100).toInt()}%',
                  style: pantoText(fontSize: 14.sp, color: Colors.white70),
                ),
                Slider(
                  value: _settingsService.soundVolume,
                  min: 0.0,
                  max: 1.0,
                  divisions: 10,
                  label: '${(_settingsService.soundVolume * 100).toInt()}%',
                  onChanged: (value) async {
                    await _settingsService.setSoundVolume(value);
                    setDialogState(() {});
                    setState(() {});
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Schließen', style: pantoText(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: PantoColors.backstageCard,
        title: Text(
          'Panto',
          style: pantoText(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        content: Text(
          'Version 1.0.0\n\nEine moderne, interaktive Pantomime-Spiel-App mit mehreren Spielmodi und erweiterten Features für Familien und Freunde.\n\nEntwickelt mit ❤️ und Flutter',
          style: pantoText(fontSize: 14.sp, color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Schließen', style: pantoText(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
