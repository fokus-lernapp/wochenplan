# Wochenplan (Version B)

Schlichter Wochenplaner für Montag bis Sonntag: Aufgaben pro Tag anlegen, abhaken und löschen. Oben zeigt eine Fortschrittsanzeige, wie viel Prozent der Wochenaufgaben erledigt sind. Sonntags erscheint automatisch die Vorbereitung für die nächste Woche. Der automatische Wochen-Reset ist ein- und ausschaltbar. Der manuelle Button **„Alle Aufgaben dieser Woche löschen“** entfernt alle Aufgaben der aktuellen Woche endgültig – nur die für die nächste Woche vorgemerkten Aufgaben bleiben erhalten.

Die Web-App ist eine einzelne `index.html` (HTML, CSS und Vanilla JavaScript inline, keine Laufzeitbibliotheken) und lässt sich mit Capacitor als Android-App verpacken.

## Projektstruktur

```text
wochenplan/
├── index.html                        # komplette Web-App (Version B)
├── README.md
├── package.json                      # Start-, Build- und Capacitor-Skripte
├── capacitor.config.json             # Android-Konfiguration
├── scripts/
│   ├── prepare-www.mjs               # kopiert index.html nach www/
│   ├── build-apk.sh                  # APK-Build für Linux/macOS
│   └── build-apk.bat                 # APK-Build für Windows
├── .github/
│   └── workflows/
│       └── android-apk.yml           # baut die APK in GitHub Actions
└── www/                              # generiert: Web-Dateien für Capacitor
    └── index.html
```

`node_modules/`, `www/` und `android/` werden erst durch npm, das Build-Skript bzw. Capacitor erzeugt.

## Web-Version starten

```bash
npm install
npm start        # npx serve .
```

Danach die angezeigte URL öffnen (meist http://localhost:3000). Alternativ `index.html` direkt im Browser öffnen.

## Funktionen

- 7 auf- und zuklappbare Tages-Panels, der heutige Tag ist markiert
- Eingabefeld + „Aufgabe hinzufügen“ pro Tag (auch per Enter)
- Checkboxen; erledigte Aufgaben werden durchgestrichen
- Wochenleiste mit aktueller Kalenderwoche und Datumsbereich
- Wochenfortschritt in Prozent, als Balken und als „x von y Aufgaben erledigt“
- Auto-Reset-Schalter (Standard: an)
- Sonntags automatisch: „Neue Woche vorbereiten“ mit Tagesauswahl; die Aufgaben werden beim Wochenwechsel in die passenden Tage übernommen
- Wochenwechsel wird beim Laden, beim Zurückkehren in den Tab und alle 30 Sekunden geprüft
- Button **„Alle Aufgaben dieser Woche löschen“**: löscht alle Aufgaben der aktuellen Woche nach Bestätigung. Für die nächste Woche vorbereitete Aufgaben bleiben erhalten.
- Responsiv: 1 Spalte mobil, 2 Spalten ab 768 px
- Barrierefrei: `aria-label`s, Tastaturbedienung, sichtbarer Fokus, Screenreader-Statusmeldungen

## Datenspeicherung

`localStorage`-Key: `weeklyPlannerData`

```json
{
  "version": 3,
  "week": "2026-W12",
  "autoReset": true,
  "tasks": { "mo": [{ "id": "…", "text": "Einkaufen", "done": false }], "di": [], "mi": [], "do": [], "fr": [], "sa": [], "so": [] },
  "open": { "mo": true, "di": true, "mi": true, "do": true, "fr": true, "sa": true, "so": true },
  "prepared": {
    "week": "2026-W13",
    "tasks": { "mo": [{ "id": "…", "text": "Wochenstart planen", "done": false }], "di": [], "mi": [], "do": [], "fr": [], "sa": [], "so": [] }
  }
}
```

### Wochenwechsel

- **Auto-Reset an:** Bei einer neuen ISO-Woche werden alle Häkchen der Vorwoche entfernt; die Aufgaben bleiben bestehen.
- **Auto-Reset aus:** Häkchen bleiben erhalten.
- Vorbereitete Aufgaben (`prepared`) werden übernommen, sobald ihre Zielwoche erreicht ist. Ältere Vorbereitungen gehen nicht verloren.
- In beiden Fällen wird die neue Woche gespeichert.

### Manuelles Löschen

Der Button „Alle Aufgaben dieser Woche löschen“ leert nach einer Sicherheitsabfrage die Aufgabenlisten der aktuellen Woche. Das ist endgültig und wird gespeichert. `prepared` (nächste Woche) wird nicht angetastet.

---

## APK erstellen

### Wichtig vorab

Eine fertige `.apk`-Binärdatei kann in dieser Chat-/Hosting-Umgebung **nicht kompiliert** werden: Es gibt hier kein JDK, kein Android SDK und kein Gradle. Das Projekt ist aber vollständig für den APK-Build eingerichtet. Es gibt drei Wege zur `.apk`:

1. **GitHub Actions (empfohlen, ohne lokal installiertes Android SDK)**
2. **Lokal per Kommandozeile** (Node 22, JDK 21, Android SDK 36)
3. **Android Studio** (grafisch)

Ohne Android-SDK geht außerdem dieser Weg: die Web-App öffentlich hosten (z. B. Netlify Drop oder GitHub Pages) und die URL bei [PWABuilder](https://www.pwabuilder.com/) eingeben. PWABuilder erzeugt daraus eine installierbare Android-App; die Planungslogik bleibt identisch.

### Schnellster Weg zur APK: GitHub Actions

1. Projekt in ein GitHub-Repository pushen (`.github/workflows/android-apk.yml` muss mit).
2. **Actions → Android APK bauen → Run workflow**.
3. Nach dem Build: Unter **Artifacts → `wochenplan-debug-apk`** liegt `wochenplan.apk`.
4. Zusätzlich legt der Workflow automatisch einen Release mit der APK als Direkt-Download an (`Releases` im Repository).
5. Datei auf dem Gerät installieren oder per USB: `adb install -r wochenplan.apk`.

Der Workflow installiert Node 22 und JDK 21, richtet Android SDK 36 ein, kopiert die Web-Dateien, erzeugt das Android-Projekt, baut mit Gradle und lädt die APK hoch. Es entsteht eine Debug-APK zum Testen und Installieren, nicht für den Play Store signiert.

### Toolchain (Capacitor 8)

| Werkzeug | Version |
| --- | --- |
| Node.js | 22 oder neuer |
| JDK | 21 |
| Android SDK | API 36 |
| Capacitor | 8.x |
| Android Gradle Plugin | 8.13.0 |
| Gradle Wrapper | 8.14.3 |
| minSdk / compileSdk / targetSdk | 24 / 36 / 36 |

### Weg 1: GitHub Actions (liefert die APK als Download)

1. Projekt in ein GitHub-Repository pushen. Die Datei `.github/workflows/android-apk.yml` muss enthalten sein.
2. Im Repository auf **Actions → Android APK bauen → Run workflow** klicken.
3. Nach ca. 3–8 Minuten unter **Artifacts → `wochenplan-debug-apk`** die Datei `app-debug.apk` herunterladen.
4. Auf einem Android-Gerät installieren (`adb install app-debug.apk` oder Datei direkt öffnen; „Installation aus unbekannten Quellen“ erlauben).

Der Workflow installiert Node 22 und JDK 21, richtet das Android SDK 36 ein, führt `npm run build:web`, `npx cap add android`, `npx cap sync android` und `./gradlew assembleDebug` aus und lädt die APK hoch. Das ist eine Debug-APK, zum Testen und Installieren geeignet, nicht für den Play Store signiert.

### Weg 2: Lokal per Kommandozeile

Voraussetzungen: Node.js 22+, JDK 21, Android SDK 36, `ANDROID_HOME` gesetzt.

Am einfachsten mit dem mitgelieferten Skript – es prüft die Voraussetzungen, installiert die Pakete, erzeugt das Android-Projekt und baut die APK:

```bash
bash scripts/build-apk.sh        # Linux / macOS
scripts\build-apk.bat            # Windows
```

Manuell:

```bash
npm install
npm run build:web        # kopiert index.html nach www/index.html
npx cap add android      # erzeugt den Ordner android/ (einmalig)
npm run android:sync     # build:web + cap sync android
cd android
./gradlew assembleDebug  # Windows: .\gradlew.bat assembleDebug
```

Alternativ alles in einem Schritt:

```bash
npm run apk:debug
```

Die APK liegt danach unter:

```text
android/app/build/outputs/apk/debug/app-debug.apk
```

Nach Änderungen an `index.html` genügt:

```bash
npm run android:sync
cd android && ./gradlew assembleDebug
```

### Weg 3: Android Studio

```bash
npm install
npm run android:sync
npx cap open android
```

In Android Studio:

1. Gradle-Synchronisierung abwarten (Gradle JDK 21 einstellen, falls gefragt).
2. **Build → Build Bundle(s) / APK(s) → Build APK(s)**.
3. APK unter `android/app/build/outputs/apk/debug/app-debug.apk`.

### Release-APK signieren

1. In Android Studio: **Build → Generate Signed Bundle / APK → APK**.
2. Neuen Keystore erstellen oder vorhandenen auswählen.
3. Variante `release` wählen und signieren.
4. Keystore und Passwörter sicher aufbewahren. Für den Play Store wird heute ein **Android App Bundle (AAB)** empfohlen.

Für signierte Builds über CI müssen Keystore und Passwörter als GitHub-Secrets hinterlegt und im Workflow als Gradle-Eigenschaften übergeben werden.

### Capacitor-Konfiguration

`capacitor.config.json`:

```json
{
  "appId": "de.wochenplan.app",
  "appName": "Wochenplan",
  "webDir": "www",
  "server": {
    "androidScheme": "https"
  }
}
```

Lokale Daten (`localStorage`) bleiben im WebView der App über Neustarts hinweg erhalten. Die Web- und die Android-Version nutzen dieselbe `index.html` und damit identisches Verhalten.
