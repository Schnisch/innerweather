import 'package:material_ui/material_ui.dart';

// Farben aus dem Figma-Entwurf
const ink = Color(0xFF20322B);
const primary = Color(0xFF315C4C);
const muted = Color(0xFF7D8A84);
const faint = Color(0xFF909B95);
const line = Color(0xFFE4E9E4);
const divider = Color(0xFFEEF0ED);
const surface = Color(0xFFFAFBF9);
const background = Color(0xFFF7F9F6);
const periodRed = Color(0xFFA75558);

/// Hintergrund eines Periodentags im Kalender, kräftiger je Stärke 1–3.
Color periodShade(int strength) => periodRed.withValues(alpha: const [0.0, 0.25, 0.45, 0.7][strength]);
const selectedGreen = Color(0xFFEAF1EB);
const dueColor = Color(0xFFB0622A); // Treffen fällig

/// Farbe je Stimmung 1–5 (Index 0 = nicht erfasst).
const moodColors = [
  Colors.transparent,
  Color(0xFFDCE8D9),
  Color(0xFFC8DBBF),
  Color(0xFFF0DDAA),
  Color(0xFFF1BE91),
  Color(0xFFDD8F7E),
];

const eyebrowStyle = TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.9);
const h1Style = TextStyle(color: ink, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.2, height: 1.15);
const introStyle = TextStyle(color: Color(0xFF78857F), fontSize: 14, height: 1.5);
const noteStyle = TextStyle(color: Color(0xFF98A19C), fontSize: 11);
const sheetTitleStyle = TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w700);
const cardTitleStyle = TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w600);
const labelStyle = TextStyle(color: Color(0xFF59675F), fontSize: 13, fontWeight: FontWeight.w600);
const valueStyle = TextStyle(color: ink, fontSize: 14, height: 1.4);
const hintStyle = TextStyle(color: faint, fontSize: 11);
const inputStyle = TextStyle(fontSize: 14, color: Color(0xFF405149), height: 1.4);

const cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(18)),
  border: Border.fromBorderSide(BorderSide(color: line)),
  boxShadow: [BoxShadow(color: Color(0x092F473B), blurRadius: 25, offset: Offset(0, 7))],
);

InputDecoration inputDecoration(String hint) => InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Color(0xFFE1E6E2))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Color(0xFF789887))),
    );

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: primary, primary: primary, surface: background),
  scaffoldBackgroundColor: background,
);
