# Google Play: Angaben zu Datenschutz und Datensicherheit

> Arbeitshilfe für die Play Console, Stand Dezember 2026. Keine Rechtsberatung; Googles Formulare ändern sich,
> deshalb beim Ausfüllen mit dem aktuellen Wortlaut abgleichen.

## Grundlage

- Die Release-App hat **keine Internetberechtigung** (nur Debug-Builds haben sie für Hot Reload).
- Keine Analyse-, Werbe- oder Absturz-Dienste, kein Konto, kein Server.
- Daten verlassen das Gerät nur, wenn die Person selbst eine Sicherung (ZIP) exportiert und den Ort wählt.

## Formular „Datensicherheit“ (App-Inhalte → Datensicherheit)

| Frage | Antwort | Begründung |
|---|---|---|
| Erhebt oder teilt deine App erforderliche Nutzerdatentypen? | **Nein** | Nach Googles Definition bedeutet „erheben“ die Übertragung vom Gerät weg. Innerweather verarbeitet alles nur lokal. |
| Werden Daten verschlüsselt übertragen? | entfällt | Es werden keine Daten übertragen. |
| Können Nutzer das Löschen ihrer Daten beantragen? | entfällt / Löschen in der App | Daten liegen nur auf dem Gerät; Löschen über die App, „Daten löschen“ oder Deinstallation. |

## Datenschutzerklärung

- Pflicht für Apps mit Gesundheitsbezug, auch ohne Datenübertragung.
- Text: `docs/datenschutz.md` (identisch mit der Anzeige in der App unter Einstellungen → Datenschutz).
- Muss unter einer **öffentlichen URL** erreichbar sein (z. B. GitHub Pages oder eigene Website) und in der
  Play Console unter „Datenschutzerklärung“ eingetragen werden.
- Vorher den Platzhalter `[Name, Anschrift, E-Mail …]` ersetzen – in `docs/datenschutz.md` und in
  `lib/l10n/privacy.dart`.

## Erklärung zu Gesundheits-Apps (App-Inhalte → Gesundheit)

Zutreffende Funktionen ankreuzen, voraussichtlich:

- Menstruations- bzw. Zyklus-Tracking (Periode)
- Psychische Gesundheit / Stimmungs-Tracking (Stimmung, Panik, Belastungen)
- Ernährung (Mahlzeiten)

Die App ist **kein Medizinprodukt** und gibt keine Diagnosen oder Behandlungsempfehlungen. Das sollte auch in der
Store-Beschreibung stehen.

## Weitere Punkte in der Play Console

- **Berechtigungen:** keine eingeschränkten Berechtigungen (keine exakten Alarme, kein Akku-Ausnahme-Dialog; die App
  öffnet nur die App-Infos, wo Nutzer den Akku selbst auf „Nicht eingeschränkt“ stellen).
- **Zielgruppe:** Gesundheitsdaten und psychische Themen sprechen für eine Zielgruppe ab 16 bzw. 18 Jahren.
- **Inhaltsbewertung:** Fragebogen ausfüllen (keine Gewalt, keine Nutzerinteraktion, keine Käufe).
- **Werbung:** „Enthält keine Werbung“.
- **App-ID:** `de.innerweather.innerweather` ist noch ein Platzhalter und lässt sich nach der ersten Veröffentlichung
  nicht mehr ändern (siehe Punkt 19 der Prüfung).
