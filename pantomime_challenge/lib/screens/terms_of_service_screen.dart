import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../ui/theme.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PantoColors.backstage,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Nutzungsbedingungen',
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
            _buildSection('1. Allgemeine Bestimmungen', '''
Diese Nutzungsbedingungen regeln die Nutzung der mobilen App "Panto" (nachfolgend "App" genannt).

Durch die Nutzung der App erklären Sie sich mit diesen Nutzungsbedingungen einverstanden. Wenn Sie nicht mit diesen Bedingungen einverstanden sind, nutzen Sie die App nicht.

Die App wird von [Ihr Name/Unternehmen] (nachfolgend "Betreiber" genannt) bereitgestellt.
              '''),

            _buildSection('2. Nutzung der App', '''
Die App ist für den persönlichen, nicht-kommerziellen Gebrauch bestimmt. Sie dürfen die App nicht für illegale oder unerlaubte Zwecke nutzen.

Sie verpflichten sich, die App nicht zu missbrauchen, zu beschädigen oder zu manipulieren. Jegliche Versuche, die App zu hacken oder zu umgehen, sind untersagt.

Die App ist für Benutzer ab 6 Jahren geeignet. Kinder unter 13 Jahren sollten die App nur unter Aufsicht von Erwachsenen nutzen.
              '''),

            _buildSection('3. Kosten', '''
Die App ist kostenlos. Sie enthält keine Werbung und keine In-App-Käufe.
              '''),

            _buildSection('4. Haftungsausschluss', '''
Die App wird "wie besehen" bereitgestellt. Der Betreiber übernimmt keine Gewähr für die Vollständigkeit, Richtigkeit oder Verfügbarkeit der App.

Der Betreiber haftet nicht für Schäden, die durch die Nutzung der App entstehen, es sei denn, es liegt Vorsatz oder grobe Fahrlässigkeit vor.

Wir sind nicht verantwortlich für Inhalte, die von Drittanbietern bereitgestellt werden.
              '''),

            _buildSection('5. Änderungen der Nutzungsbedingungen', '''
Wir behalten uns das Recht vor, diese Nutzungsbedingungen jederzeit zu ändern. Änderungen werden in der App veröffentlicht.

Die fortgesetzte Nutzung der App nach Änderungen stellt Ihre Zustimmung zu den neuen Bedingungen dar.
              '''),

            _buildSection('6. Kontakt', '''
Bei Fragen zu diesen Nutzungsbedingungen können Sie uns unter folgender E-Mail-Adresse kontaktieren:

E-Mail: legal@pantomime-challenge.com

Stand: ${DateTime.now().year}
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
