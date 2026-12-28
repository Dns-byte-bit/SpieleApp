# Panto auf dem iPhone testen (TestFlight)

GitHub baut die App auf einem Mac und schickt sie an Apple. Für öffentliche Projekte ist das kostenlos. Alles geht im Browser.

Den Apple-Schlüssel nie weitergeben und nie als Datei ins Projekt legen. Er gehört nur in die GitHub-Secrets.

## 1. Schlüssel bei Apple erstellen (einmalig)

1. Öffne https://appstoreconnect.apple.com/access/integrations/api
2. Klick bei **Team Keys** auf **+**. Name: `Panto GitHub`, Zugriff: **Admin**. Apple erlaubt das automatische Unterschreiben nur damit.
3. **Generate**, dann **Download**. Die Datei gibt es nur einmal.
4. Lass die Seite offen, du brauchst gleich **Issuer ID** und **Key ID**.

## 2. Schlüssel bei GitHub hinterlegen (einmalig)

Öffne https://github.com/Dns-byte-bit/SpieleApp/settings/secrets/actions und leg mit **New repository secret** drei Einträge an:

| Name | Secret |
|---|---|
| `APPLE_KEY_ID` | die Key ID |
| `APPLE_ISSUER_ID` | die Issuer ID |
| `APPLE_KEY_P8` | der ganze Text aus der heruntergeladenen Datei (mit Notepad öffnen, alles kopieren) |

## 3. Bauen

Den gewünschten Stand auf den Branch `testflight` schieben. Der Bau startet von selbst, zu sehen unter **Actions**.

## 4. Aufs iPhone

1. In App Store Connect bei Panto unter **TestFlight** eine interne Gruppe anlegen und dich hinzufügen.
2. Auf dem iPhone die App **TestFlight** laden, mit derselben Apple-ID anmelden und Panto installieren.
