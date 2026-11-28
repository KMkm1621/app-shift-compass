# App Shift Compass

SchichtZeit – vollständiger Projektauftrag für Newly

Ziel: Eine professionelle SchichtZeit-App für iPhone und Android, die in einem Druckereibetrieb mit etwa 20–25 Mitarbeitern eingesetzt werden kann.

Die App soll vollständig funktionieren, eine zentrale Datenbank besitzen und über einen externen Server betrieben werden.

1. Arbeitszeiterfassung

Arbeitsbeginn und Arbeitsende erfassen.

Pausenzeiten dokumentieren.

Überstunden automatisch berechnen.

Nachtarbeit berücksichtigen.

Arbeitszeitkonten führen.

Persönliche Arbeitszeitübersichten anzeigen.

2. Schichtplanung

Früh-, Spät- und Nachtschichten.

Mitarbeiter den Schichten zuweisen.

Schichtkalender für alle Mitarbeiter.

Änderungen in Echtzeit synchronisieren.

3. Zuschläge

Nachtzuschläge.

Überstundenzuschläge.

Individuell einstellbare Prozentsätze.

Zuschlagszeiten selbst definieren.

Einstellungen jederzeit ändern.

4. Maschinenverwaltung

Maschinen über einen Plus-Button hinzufügen.

Maschinen selbst benennen.

Mitarbeiter Maschinen zuweisen.

Maschinenbelegung anzeigen.

Maschinenstatus verwalten.

Restmengen auf Rollen erfassen.

Warnmeldungen bei niedrigem Bestand.

5. Störungsmeldungen

Störungen direkt an Maschinen melden.

Push-Benachrichtigungen versenden.

Statusanzeige:

Störung gemeldet

In Bearbeitung

Maschine erreicht

Störung behoben

Bearbeitungsstand aktualisieren.

6. Schichtleitungs-Dashboard

Übersicht aller Mitarbeiter.

Aktuelle Maschinenbelegung.

Offene Störungsmeldungen.

Kurze Notizen von Mitarbeitern empfangen.

Nachrichten mit Datum und Uhrzeit.

Wochenberichte im DIN-A6-Format erstellen und versenden.

7. Mitarbeiter-Dashboard

Persönliche Arbeitszeiten.

Schichtübersicht.

Überstundenkonto.

Zuschläge.

Maschinenübersicht.

Störungsmeldungen.

Nachrichten an die Schichtleitung.

8. Dein Entwickler-Dashboard

Du erhältst einen eigenen Zugang mit einer separaten Entwicklerrolle und vollständigen technischen Verwaltungsrechten.

Folgende Funktionen sollen enthalten sein:

Serverstatus überwachen.

Datenbank überwachen.

Serverauslastung anzeigen.

Benutzer und Berechtigungen verwalten.

Fehlerprotokolle einsehen.

Fehlerdiagnose durchführen.

App-Versionen verwalten.

Updates bereitstellen.

Datenbanksicherungen erstellen.

Backups wiederherstellen.

Technische Einstellungen verwalten.

Auto Care überwachen und konfigurieren.

9. Auto Care – automatische Wartung

Die App soll möglichst selbstständig betrieben werden können.

Automatische Serverüberwachung.

Automatische Datenbanksicherungen.

Automatische Updates und Deployments.

SSL/TLS-Zertifikate überwachen und erneuern.

Fehler automatisch erkennen.

Wiederherstellungsversuche durchführen.

Benachrichtigungen bei technischen Problemen.

Automatisierte TestFlight-Builds, soweit technisch möglich.

Wichtig: Apple-Zertifikate und App-Signierung müssen gesondert behandelt werden. Eine automatische Verlängerung aller Apple-Zertifikate kann nicht garantiert werden.

10. Benutzerverwaltung und Sicherheit

Persönliche Mitarbeiterkonten.

Anmeldung mit Passwort.

Rollen- und Rechteverwaltung.

Verschlüsselte Datenübertragung.

Datenschutz und Zugriffsschutz.

Automatische Datensicherung.

11. Design

Weißer Hintergrund.

Blaue und dezente graue Elemente.

Moderne, übersichtliche Gestaltung.

Große Schaltflächen.

Einfache Bedienung.

Optimiert für iPhone und Android.

12. Fertigstellung

Newly soll eine echte Anwendung erstellen und keinen bloßen Design-Prototyp.

Benötigt werden:

Vollständige App.

Funktionierende Datenbank.

Eingerichteter Server.

Drei Dashboards.

Funktionierende Push-Benachrichtigungen.

Auto-Care-System.

Exportierbarer Quellcode.

TestFlight-Version für erste Mitarbeiter.



So soll die App aufgebaut sein

Bereich

Zugriff

Mitarbeiter

Eigene Zeiten und Maschinen

Schichtleitung

Mitarbeiter, Störungen und Notizen

Entwickler (du)

Gesamte technische Verwaltung

Meine Empfehlung für die Umsetzung

Wir sollten Newly zuerst die vollständige Grundstruktur erstellen lassen. Anschließend werden die Funktionen einzeln implementiert und getestet.

Wichtig: Dein bisheriges Swift-Projekt kann als Vorlage dienen. Newly muss es aber gegebenenfalls mit React Native und Expo neu aufbauen.

Damit haben wir jetzt einen gemeinsamen Projektauftrag für die gesamte SchichtZeit-App.

This project was built with [Lovable](https://lovable.dev).

**Live app**: https://app-shift-compass.lovable.app

## Build with Lovable

Continue developing this project in the [Lovable editor](https://lovable.dev/projects/49fac7f3-7fd6-5bf8-a573-0dd984d83200).

- **Ship faster**: describe what you want to build and Lovable handles the code.
- **Stay in sync**: every change made in Lovable is committed straight to this repository.
- **Full ownership**: this code is yours. Push to `main` on GitHub and your changes sync back into Lovable, ready for your next prompt.

## Development

Prefer working locally? You need Node.js and npm — [install with nvm](https://github.com/nvm-sh/nvm#installing-and-updating).

```sh
git clone <this-repository-url>
cd <repository-name>
npm i
npm run dev
```
