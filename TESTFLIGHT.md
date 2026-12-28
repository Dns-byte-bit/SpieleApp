# Panto auf dem iPhone testen (TestFlight)

Alles geht im Browser, ein Mac ist nicht nötig. Du brauchst das bezahlte Apple-Entwicklerkonto. Codemagic gibt dir auf dem persönlichen Konto 250 Minuten im Monat kostenlos.

Den Schlüssel, das Zertifikat und das Passwort nie weitergeben und nicht auf GitHub legen.

## 1. Schlüssel bei Apple erstellen

1. Öffne https://appstoreconnect.apple.com/access/integrations/api (Users and Access > Integrations > App Store Connect API).
2. Klick auf **+**, nenne den Schlüssel `Panto` und wähle den Zugriff **App Manager**.
3. Klick auf **Generate**, dann auf **Download API Key**. Das geht nur einmal, heb die Datei gut auf.
4. Notiere **Issuer ID** und **Key ID** von derselben Seite.

## 2. Codemagic verbinden

1. Melde dich auf https://codemagic.io mit GitHub an.
2. **Add application**, dann `spieleapp` und **Flutter** auswählen, **Finish: Add application**.
3. In den Team- oder Kontoeinstellungen: **Team integrations > Developer Portal > Manage keys > Add key**.
4. Als Name genau `Panto` eintragen, dazu Issuer ID, Key ID und die Datei aus Schritt 1. **Save**.

## 3. Zertifikat

1. In den Einstellungen: **codemagic.yaml settings > Code signing identities > iOS certificates**.
2. **Generate certificate**, Name `panto_zertifikat`, Typ **Apple Distribution**, Schlüssel `Panto`, **Create certificate**.
3. Lade die Datei herunter und kopiere das Passwort. Beides gibt es nur einmal.
4. Lade die Datei auf derselben Seite wieder hoch (**Choose a .p12 or .pem file**), mit Passwort und Name, **Add certificate**.

## 4. Profil

1. Öffne https://developer.apple.com/account/resources/profiles/add
2. Wähle **App Store Connect**, dann die App-ID `com.pantomime.panto`, dann das neue Zertifikat. Name: `Panto App Store`. **Generate**.
3. Bei Codemagic unter **iOS provisioning profiles**: **Fetch profiles**, das Profil auswählen, Name `panto_profil`, **Download selected**.

## 5. Bauen

1. Öffne in Codemagic die App und klick auf **Start new build**.
2. Wähle den Branch `claude/panto-redesign` und den Ablauf **Panto zu TestFlight**, dann starten.
3. Wenn alles grün ist, erscheint die App nach einiger Zeit in App Store Connect unter **TestFlight**.

## 6. Aufs iPhone

1. Leg in App Store Connect unter **TestFlight** eine interne Gruppe an und füge dich hinzu.
2. Installiere auf dem iPhone die App **TestFlight** aus dem App Store und melde dich mit derselben Apple-ID an.
3. Dort erscheint Panto, auf **Installieren** tippen.
