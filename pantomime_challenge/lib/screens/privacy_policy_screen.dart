import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../ui/theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PantoColors.backstage,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Datenschutzerklärung',
          style: pantoText(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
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
            _buildSection('1. Das Wichtigste', '''
Panto sammelt keine personenbezogenen Daten. Die App hat kein Benutzerkonto, keine Werbung, keine In-App-Käufe und keine Analyse-Dienste. Sie funktioniert ohne Internet.
              '''),

            _buildSection('2. Was auf Ihrem Gerät bleibt', '''
Einstellungen, Spielstatistik, Erfolge, die eigenen Wörter, die Spielernamen und die Köpfe, die Sie dazu gestalten, speichert die App nur auf Ihrem Gerät. Eigene Wörter und Spielernamen können Sie jederzeit wieder entfernen. Teamnamen und Zeichnungen gibt es nur während des Spiels. Nichts davon wird an uns übertragen. Wenn Sie die App löschen, sind auch diese Daten auf dem Gerät gelöscht.

Teilen
Wenn Sie Freunde einladen, öffnet sich das Teilen-Menü Ihres Geräts. Was Sie dort versenden, bestimmen Sie selbst. Es gelten die Datenschutzregeln der gewählten App.

App-Store
Beim Herunterladen verarbeitet der jeweilige App-Store Daten nach seinen eigenen Datenschutzregeln.
              '''),

            _buildSection('3. Ihre Rechte', '''
Sie haben jederzeit das Recht, unentgeltlich Auskunft über Herkunft, Empfänger und Zweck Ihrer gespeicherten personenbezogenen Daten zu erhalten. Sie haben außerdem ein Recht, die Berichtigung oder Löschung dieser Daten zu verlangen.

Widerruf Ihrer Einwilligung zur Datenverarbeitung
Viele Datenverarbeitungsvorgänge sind nur mit Ihrer ausdrücklichen Einwilligung möglich. Sie können eine bereits erteilte Einwilligung jederzeit widerrufen.

Beschwerde bei der zuständigen Aufsichtsbehörde
Im Falle datenschutzrechtlicher Verstöße steht dem Betroffenen ein Beschwerderecht bei der zuständigen Aufsichtsbehörde zu.
              '''),

            _buildSection('4. Kontakt', '''
Bei Fragen zum Datenschutz können Sie uns unter folgender E-Mail-Adresse kontaktieren:

Verantwortlich: Denis Boztepe
E-Mail: denisboztepecontact@gmail.com

Stand: Dezember 2026
              '''),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Container(
      margin: EdgeInsets.only(bottom: 25.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: pantoText(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          SizedBox(height: 10.h),
          Text(
            content,
            style: pantoText(fontSize: 14.sp, color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }
}
