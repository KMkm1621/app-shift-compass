# SchichtZeit – Arbeitsstand

## Erledigt
- [x] Erscheinungsbild modernisiert: gemeinsame Kopfzeile, ruhigere Bedienflächen, klarere Startübersicht, Menüleiste und Anmeldung; Daten- und Zugriffsregeln unverändert.
- [x] Grundlayout und Farben nach Vorlage (10 Bildschirme)
- [x] Lovable Cloud zugeschaltet (Datenbank, Anmeldung, Server)
- [x] E-Mail-Anmeldung eingeschaltet
- [x] Zentrale Datenbank mit allen Bereichen: Profile, Rollen, Zeiterfassung, Pausen, Schichtplan, Maschinen, Störungen, Nachrichten, Berichte, Zuschlag-Einstellungen

## In Arbeit
- [x] Zwölf ausgewählte Sicherheitsmeldungen: 14 gezielte Kontosperr-Regeln für Maschinen, Pausen, Zeiteinträge, Nachrichten, Berichte und neue Störungsmeldungen angewendet; 14 Datenbank-Regeltests mit aktiver Identität und Identität ohne Mitgliedschaft sowie 34 automatische Tests bestanden. Bildschirmtexte, gemeinsame Abfragen, Leitung, Entwicklung, Datenbearbeitung und Hintergrundwege gelesen; Betriebsdaten unverändert. Echtes Browser-Testkonto konnte nicht erstellt werden.
- [x] Ausgewählte Sicherheitsmeldung: Störungsmeldungen nach Kontosperre gegen Bearbeitung abgesichert; installierte Regel mit vorübergehenden Meldungen geprüft (aktive Identität erlaubt, Identität ohne aktive Mitgliedschaft abgewiesen), 26 Rollen-/Bereichstests bestanden. Echtes gesperrtes Mitarbeiterkonto nicht vorhanden; bestehender offener Browser-Sperrtest bleibt.
- [x] Ausgewählte Sicherheitsbefunde vom 28.11.: Berichte, Nachrichten, Schichten und Zeiten mit aktiver Lesefreigabe; Leitungsrechte nur für aktive Mitglieder; Rollenabfragen auf eigene Konten oder aktive Leitung beschränkt (acht Befunde). 34 Tests und Datenbankprüfungen bestanden; Eigentümerschutz erhalten.
- [ ] Kontosperre mit tatsächlichem gesperrtem Konto im Browser nachprüfen: Testkonto abgelehnt; vorhandener Eigentümerzugang wird nicht für einen Sperrtest verändert.
- [x] Ausgewählte Sicherheitsbefunde: Selbstfreischaltung gesperrter Konten auf Datenbankebene verhindern (zwei Befunde derselben Ursache)
- [x] Einladungslinks: Leitung lädt nur Mitarbeiter ein; höhere Rollen per Einladung nur durch Entwicklung (direkte Schichtleitungsvergabe bleibt)
- [x] Abteilungsleitung in Rollenverwaltung und Einladungen ergänzt; Einladungsrolle gespeichert und erneut gelesen, Leitungsregeln erweitert
- [x] Bereichszuteilung je Konto eingebaut, gespeichert durch Entwickler und mit Seiten- und Datenzugriffsschutz; Entwicklerkonto gegen Einschränkung geprüft
- [ ] Bereichszuteilung für normales Mitarbeiterkonto vollständig testen (kein weiteres Konto vorhanden; Testkonto abgelehnt)
- [x] Schichtleitungsrolle von korbinian.handy@gmail.com auf Wunsch entfernt; Entwicklerzugang im Browser bestätigt
- [x] Neue Mitarbeiter: Rollenauswahl in der Einladung gespeichert und nach Neuladen bestätigt; Registrierung übernimmt die geschützte Einladungsrolle
- [x] Eigentümerkonto korbinian.handy@gmail.com: Deaktivierung, Profil-Löschung und Rollenentzug mit echter Sitzung abgewiesen; Verwaltungszugang bleibt erreichbar
- [x] Schichtleiter können Mitarbeiter- und Schichtleitungsrollen vergeben; Regeln gespeichert und 15 Rollenprüfungen bestanden
- [ ] Rollenzuweisung mit tatsächlichem Schichtleiterkonto und Registrierung eines eingeladenen Mitarbeiters durchtesten (benötigt diese Konten; bisher nur Entwicklerkonto verfügbar)
- [x] Rollenverwaltung: Schaltflächen und wiederholte Zuweisung mit Entwicklerkonto geprüft; keine doppelten Rollen
- [x] Entwicklerrollen ausschließlich durch Entwicklung; Mitarbeiter- und Schichtleitungsrollen auch durch Schichtleiter
- [x] Ergänzung: Sämtliche Rollen eines Entwicklers gegen Entzug geschützt; direkte Löschversuche mit Entwicklerkonto abgewiesen
- [x] Planeten- und Galaxienhintergrund ohne bunte Farben (Schwarz, Weiß, Grau); Darstellung auf Handy und großem Bildschirm geprüft
- [x] Eigentümerzugriff geprüft: alle drei Rollen vorhanden, Verwaltungsseiten erreichbar; Einstellungen gespeichert und nach Neuladen bestätigt
- [x] Startfehler behoben, Anmeldeseite läuft
- [ ] Nach erster Anmeldung durch Korbinian: alle Bildschirme angemeldet durchtesten
- [ ] Grundstruktur in der App verdrahten: Anmeldebildschirm, Rollen (Mitarbeiter / Schichtleitung / Entwickler), drei Dashboards, Zeiterfassung die wirklich speichert

## Erledigt (Fortsetzung)
- [x] App veröffentlicht unter pressroom-shift-compass.lovable.app (erreichbar, HTTP 200)
- [x] Maschinen-Bearbeitung abgesichert: nur zugewiesene Mitarbeiter oder Leitung

## Offen
- [ ] Zertifikate: HTTPS-Zertifikate für die Web-App klären und Status im Entwickler-Dashboard anzeigen (Kundenfrage vom 04.11.)
- [ ] Störungs-Statuskette vollständig: gemeldet → in Bearbeitung → Maschine erreicht → behoben
- [ ] Push-Benachrichtigungen bei Störungen
- [ ] Auto Care: automatische Sicherungen, Server- und Fehlerüberwachung
- [ ] Exportierbarer Quellcode als Übergabe

## Nicht möglich hier
- Native iPhone-/Android-App, TestFlight, App Store
- Apple-Zertifikate und App-Signierung (nur für native Apps nötig)
- [x] Zugang nur per Einladungslink vom Admin
- [x] Design farbiger machen
- [x] Mehrere Zuschlagsfelder (frei definierbare Zuschläge)
- [x] Feiertagsfeld: Zuschläge für genaue Feiertags-Datumswerte (mit Test geprüft)
- [x] Feiertagszuschläge: selbstbestimmte Zeiten und manueller Steuerabzug (mit Test geprüft)
- [x] KI-Erklärung steuerfreier/steuerpflichtiger Zuschlagsanteile (Schätzung, keine Lohnabrechnung)
