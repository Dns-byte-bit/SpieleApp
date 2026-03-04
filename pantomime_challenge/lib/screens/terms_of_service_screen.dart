import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Nutzungsbedingungen',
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
              '1. Allgemeine Bestimmungen',
              '''
Diese Nutzungsbedingungen regeln die Nutzung der mobilen App "Panto" (nachfolgend "App" genannt).

Durch die Nutzung der App erklären Sie sich mit diesen Nutzungsbedingungen einverstanden. Wenn Sie nicht mit diesen Bedingungen einverstanden sind, nutzen Sie die App nicht.

Die App wird von [Ihr Name/Unternehmen] (nachfolgend "Betreiber" genannt) bereitgestellt.
              ''',
            ),
            
            _buildSection(
              '2. Nutzung der App',
              '''
Die App ist für den persönlichen, nicht-kommerziellen Gebrauch bestimmt. Sie dürfen die App nicht für illegale oder unerlaubte Zwecke nutzen.

Sie verpflichten sich, die App nicht zu missbrauchen, zu beschädigen oder zu manipulieren. Jegliche Versuche, die App zu hacken oder zu umgehen, sind untersagt.

Die App ist für Benutzer ab 6 Jahren geeignet. Kinder unter 13 Jahren sollten die App nur unter Aufsicht von Erwachsenen nutzen.
              ''',
            ),
            
            _buildSection(
              '3. In-App-Käufe und Premium-Features',
              '''
Die App bietet kostenlose und kostenpflichtige Features. Premium-Features können über In-App-Käufe erworben werden.

Alle Käufe werden über die jeweiligen App-Stores (Google Play Store, Apple App Store) abgewickelt und unterliegen deren Geschäftsbedingungen.

Käufe sind grundsätzlich nicht erstattungsfähig, es sei denn, es liegt ein technischer Fehler vor.
              ''',
            ),
            
            _buildSection(
              '4. Werbung',
              '''
Die kostenlose Version der App enthält Werbung. Premium-Nutzer erhalten eine werbefreie Version.

Wir verwenden Google AdMob für die Anzeige von Werbung. Die Personalisierung der Werbung erfolgt basierend auf anonymen Daten.
              ''',
            ),
            
            _buildSection(
              '5. Haftungsausschluss',
              '''
Die App wird "wie besehen" bereitgestellt. Der Betreiber übernimmt keine Gewähr für die Vollständigkeit, Richtigkeit oder Verfügbarkeit der App.

Der Betreiber haftet nicht für Schäden, die durch die Nutzung der App entstehen, es sei denn, es liegt Vorsatz oder grobe Fahrlässigkeit vor.

Wir sind nicht verantwortlich für Inhalte, die von Drittanbietern bereitgestellt werden.
              ''',
            ),
            
            _buildSection(
              '6. Änderungen der Nutzungsbedingungen',
              '''
Wir behalten uns das Recht vor, diese Nutzungsbedingungen jederzeit zu ändern. Änderungen werden in der App veröffentlicht.

Die fortgesetzte Nutzung der App nach Änderungen stellt Ihre Zustimmung zu den neuen Bedingungen dar.
              ''',
            ),
            
            _buildSection(
              '7. Kontakt',
              '''
Bei Fragen zu diesen Nutzungsbedingungen können Sie uns unter folgender E-Mail-Adresse kontaktieren:

E-Mail: legal@pantomime-challenge.com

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
