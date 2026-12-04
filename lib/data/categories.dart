// Antwortmöglichkeiten und Kategorien des Check-ins.
// Die deutschen Texte sind zugleich gespeicherte Werte und Übersetzungs-Schlüssel (siehe l10n/strings.dart).

const times = ['Morgens', 'Mittags', 'Abends'];
const sleepOptions = ['Gut', 'Geht so', 'Schlecht'];
const yesNoOptions = ['Ja', 'Nein'];
const periodLevels = ['Leicht', 'Mittel', 'Stark'];

/// Stimmung 1–5 (Index 0 = nicht erfasst).
const moodLabels = ['', 'Sehr gut', 'Gut', 'Okay', 'Nicht gut', 'Schlecht'];

/// Belastungen mit Tageszeiten und Auslöser: Frage im Check-in, Kurzname für Kalender/Übersicht.
const symptomCategories = [
  (key: 'panic', title: 'Panik gehabt?', label: 'Panik', hint: 'Mehrfachauswahl möglich'),
  (key: 'stress', title: 'Nicht stressresistent', label: 'Nicht stressresistent', hint: null),
  (key: 'unrest', title: 'Innere Unruhe', label: 'Innere Unruhe', hint: null),
  (key: 'emotional', title: 'Schnell emotional', label: 'Schnell emotional', hint: null),
  (key: 'mental', title: 'Mental bedrückend', label: 'Mental bedrückend', hint: 'Unterschwellig'),
];

/// Geistliche Fragen des Tages (Bereich „Glaube“).
const faithCategories = [
  (key: 'godAtWork', title: 'Wie hat Gott heute in deinem Leben gewirkt?', hint: 'Wo hast du Gott heute erlebt?'),
  (key: 'important', title: 'Was ist dir heute am meisten wichtig gewesen?', hint: 'Das Wichtigste heute …'),
  (key: 'reflection', title: 'Reflexion', hint: 'Was hat dich bewegt? Was nimmst du mit?'),
  (key: 'prayer', title: 'Mein Gebet', hint: 'Herr, …'),
];
