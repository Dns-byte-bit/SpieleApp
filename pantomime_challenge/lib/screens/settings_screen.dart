import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/premium_service.dart';
import '../services/settings_service.dart';
import 'premium_upgrade_screen.dart';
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
  final PremiumService _premiumService = PremiumService();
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
    return ValueListenableBuilder<bool>(
      valueListenable: _premiumService.premiumNotifier,
      builder: (context, isPremium, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _premiumService.trendPackActiveNotifier,
          builder: (context, hasTrendPack, __) {
            return Scaffold(
              backgroundColor: const Color(0xFF1A1A2E),
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(
                  'Einstellungen',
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
                  children: [
                    _buildPremiumStatusCard(isPremium, hasTrendPack),
                    SizedBox(height: 30.h),
                    _buildSettingsSection(
                      'Spiel',
                      [
                        _buildSettingsItem(
                          icon: Icons.timer,
                          title: 'Timer-Einstellungen',
                          subtitle: '${_settingsService.timerSeconds} Sekunden',
                          onTap: () => _showTimerSettings(),
                        ),
                        _buildSettingsItem(
                          icon: Icons.volume_up,
                          title: 'Sound-Einstellungen',
                          subtitle: _settingsService.soundEnabled
                              ? 'Sound aktiv'
                              : 'Sound deaktiviert',
                          onTap: () => _showSoundSettings(),
                        ),
                        _buildSettingsItem(
                          icon: Icons.vibration,
                          title: 'Vibration',
                          subtitle: _settingsService.vibrationEnabled
                              ? 'Aktiviert'
                              : 'Deaktiviert',
                          onTap: () {},
                          trailing: Switch(
                            value: _settingsService.vibrationEnabled,
                            onChanged: (value) async {
                              await _settingsService.setVibrationEnabled(value);
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    _buildSettingsSection(
                      'Premium & Trend-Packs',
                      [
                        _buildSettingsItem(
                          icon: Icons.star,
                          title: 'Premium Upgrade',
                          subtitle: isPremium
                              ? 'Premium aktiv'
                              : 'Alle Inhalte jetzt freischalten',
                          onTap: () => _showPremiumUpgrade(),
                          trailing: isPremium
                              ? Icon(Icons.check_circle,
                                  color: Colors.green, size: 20.sp)
                              : Icon(Icons.arrow_forward_ios,
                                  color: Colors.grey, size: 16.sp),
                        ),
                        _buildSettingsItem(
                          icon: Icons.flash_on,
                          title: 'Trend-Pack',
                          subtitle: hasTrendPack
                              ? 'Aktiv bis ${_premiumService.trendPackExpiryLabel}'
                              : 'Aktuelle TikTok-Trends freischalten',
                          onTap: () => _showPremiumUpgrade(),
                          trailing: hasTrendPack
                              ? Icon(Icons.check_circle,
                                  color: Colors.greenAccent, size: 20.sp)
                              : Icon(Icons.arrow_forward_ios,
                                  color: Colors.grey, size: 16.sp),
                        ),
                        if (!isPremium)
                          _buildSettingsItem(
                            icon: Icons.restore,
                            title: 'Käufe wiederherstellen',
                            subtitle:
                                'Premium- oder Trend-Pack-Käufe wiederherstellen',
                            onTap: () => _restorePurchases(),
                          ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    _buildSettingsSection(
                      'Spiel',
                      [
                        _buildSettingsItem(
                          icon: Icons.bar_chart,
                          title: 'Statistiken',
                          subtitle: 'Deine Spielstatistiken ansehen',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const StatisticsScreen()),
                          ),
                        ),
                        _buildSettingsItem(
                          icon: Icons.school,
                          title: 'Tutorial',
                          subtitle: 'Lerne die App kennen',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const TutorialScreen(gameMode: 'Allgemein')),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    _buildSettingsSection(
                      'Über',
                      [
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
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const PrivacyPolicyScreen()),
                          ),
                        ),
                        _buildSettingsItem(
                          icon: Icons.description,
                          title: 'Nutzungsbedingungen',
                          subtitle: 'Rechtliche Hinweise',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const TermsOfServiceScreen()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPremiumStatusCard(bool isPremium, bool hasTrendPack) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPremium
              ? [const Color(0xFFFFD700), const Color(0xFFFFA500)]
              : [const Color(0xFF16213E), const Color(0xFF0F3460)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(
            isPremium ? Icons.star : Icons.star_border,
            size: 40.sp,
            color: Colors.white,
          ),
          SizedBox(height: 10.h),
          Text(
            isPremium ? 'Premium aktiv' : 'Premium Upgrade',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            isPremium
                ? 'Alle Premium-Features verfügbar'
                : 'Erweitere dein Spiel-Erlebnis',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          if (hasTrendPack) ...[
            SizedBox(height: 10.h),
            Text(
              'Trend-Pack aktiv bis ${_premiumService.trendPackExpiryLabel ?? '-'}',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Colors.white70,
              ),
            ),
          ],
          if (!isPremium) ...[
            SizedBox(height: 15.h),
            ElevatedButton(
              onPressed: () => _showPremiumUpgrade(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r),
                ),
              ),
              child: Text(
                'Jetzt upgraden',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> items) {
    return Column(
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
        SizedBox(height: 10.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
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
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 20.sp,
        ),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12.sp,
          color: Colors.grey[400],
        ),
      ),
      trailing: trailing ??
          Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16.sp),
      onTap: onTap,
    );
  }

  void _showPremiumUpgrade() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PremiumUpgradeScreen(),
      ),
    );
  }

  Future<void> _restorePurchases() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final success = await _premiumService.restorePurchases();
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Käufe erfolgreich wiederhergestellt! ✅'
                : 'Keine aktiven Käufe gefunden.',
          ),
          backgroundColor: success ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Wiederherstellen: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showTimerSettings() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF16213E),
          title: Text(
            'Timer-Einstellungen',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Standard-Timer: ${_settingsService.timerSeconds} Sekunden',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20.h),
              ...([30, 45, 60, 90, 120].map(
                (seconds) => RadioListTile<int>(
                  title: Text(
                    '$seconds Sekunden',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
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
              child: Text(
                'Schließen',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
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
          backgroundColor: const Color(0xFF16213E),
          title: Text(
            'Sound-Einstellungen',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text(
                  'Sound aktivieren',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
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
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: Colors.grey[300],
                  ),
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
              child: Text(
                'Schließen',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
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
        backgroundColor: const Color(0xFF16213E),
        title: Text(
          'Panto',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        content: Text(
          'Version 1.0.0\n\nEine moderne, interaktive Pantomime-Spiel-App mit mehreren Spielmodi und erweiterten Features für Familien und Freunde.\n\nEntwickelt mit ❤️ und Flutter',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            color: Colors.grey[300],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Schließen',
              style: GoogleFonts.poppins(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
