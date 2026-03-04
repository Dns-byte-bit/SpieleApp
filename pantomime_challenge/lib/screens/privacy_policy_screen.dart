import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Datenschutzerklärung',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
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
            _buildSection(
              '1. Datenschutz auf einen Blick',
              '''
Allgemeine Hinweise
Die folgenden Hinweise geben einen einfachen Überblick darüber, was mit Ihren personenbezogenen Daten passiert, wenn Sie diese App nutzen. Personenbezogene Daten sind alle Daten, mit denen Sie persönlich identifiziert werden können.

Datenerfassung in dieser App
Wer ist verantwortlich für die Datenerfassung auf dieser App?
Die Datenverarbeitung auf dieser App erfolgt durch den App-Betreiber.

Wie erfassen wir Ihre Daten?
Ihre Daten werden zum einen dadurch erhoben, dass Sie uns diese mitteilen. Hierbei kann es sich z.B. um Daten handeln, die Sie in ein Kontaktformular eingeben.
Andere Daten werden automatisch oder nach Ihrer Einwilligung beim Besuch der App durch unsere IT-Systeme erfasst. Das sind vor allem technische Daten (z.B. Internetbrowser, Betriebssystem oder Uhrzeit des Seitenaufrufs). Die Erfassung dieser Daten erfolgt automatisch, sobald Sie diese App betreten.
              ''',
            ),
            
            _buildSection(
              '2. Datenerfassung in dieser App',
              '''
Analytics
Wir verwenden Firebase Analytics, um die Nutzung unserer App zu analysieren. Dies hilft uns, die App zu verbessern und bessere Funktionen zu entwickeln.

In-App-Purchases
Für In-App-Käufe verwenden wir die nativen Plattform-Services (Google Play Store, Apple App Store). Diese Services sammeln und verarbeiten Ihre Zahlungsdaten.

Werbeanzeigen
Wir verwenden Google AdMob für die Anzeige von Werbung. AdMob sammelt anonyme Daten zur Personalisierung der Werbung.
              ''',
            ),
            
            _buildSection(
              '3. Ihre Rechte',
              '''
Sie haben jederzeit das Recht, unentgeltlich Auskunft über Herkunft, Empfänger und Zweck Ihrer gespeicherten personenbezogenen Daten zu erhalten. Sie haben außerdem ein Recht, die Berichtigung oder Löschung dieser Daten zu verlangen.

Widerruf Ihrer Einwilligung zur Datenverarbeitung
Viele Datenverarbeitungsvorgänge sind nur mit Ihrer ausdrücklichen Einwilligung möglich. Sie können eine bereits erteilte Einwilligung jederzeit widerrufen.

Beschwerde bei der zuständigen Aufsichtsbehörde
Im Falle datenschutzrechtlicher Verstöße steht dem Betroffenen ein Beschwerderecht bei der zuständigen Aufsichtsbehörde zu.
              ''',
            ),
            
            _buildSection(
              '4. Datensicherheit',
              '''
Wir verwenden innerhalb des Besuchs unserer App das verbreitete SSL-Verfahren (Secure Socket Layer) in Verbindung mit der jeweils höchsten Verschlüsselungsstufe, die von Ihrem Browser unterstützt wird.

Die Datenübertragung zu dieser App erfolgt verschlüsselt. Die Datenübertragung von der App zu unserem Server erfolgt verschlüsselt.
              ''',
            ),
            
            _buildSection(
              '5. Kontakt',
              '''
Bei Fragen zum Datenschutz können Sie uns unter folgender E-Mail-Adresse kontaktieren:

E-Mail: privacy@pantomime-challenge.com

Stand: ${DateTime.now().year}
              ''',
            ),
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
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            content,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.grey[300],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
