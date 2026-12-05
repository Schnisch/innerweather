import 'package:material_ui/material_ui.dart';

// Sanfte, warme Palette (Salbei, Creme, Pastell)
const ink = Color(0xFF2A3A33);
const primary = Color(0xFF4A7364);
const muted = Color(0xFF7D8A84);
const faint = Color(0xFF909B95);
const line = Color(0xFFECE7E0);
const divider = Color(0xFFF2EEE8);
const surface = Color(0xFFFCFAF7);
const background = Color(0xFFF8F5F0);
const periodRed = Color(0xFFA95D63);
const selectedGreen = Color(0xFFE6F0E8);
const dueColor = Color(0xFFA9622F); // Treffen fällig
const roseSoft = Color(0xFFFAEAE7); // Hintergrund Periode/Hinweise
const peachSoft = Color(0xFFFBE8DA); // Abzeichen Körperlich
const lavenderSoft = Color(0xFFECE6F5); // Abzeichen Seelisch
const navBackground = Color(0xFFFFFDFA);

/// Farbe je Stimmung 1–5 (Index 0 = nicht erfasst).
const moodColors = [
  Colors.transparent,
  Color(0xFFDDEEDF),
  Color(0xFFCAE3CC),
  Color(0xFFF6E6BC),
  Color(0xFFF7D2B4),
  Color(0xFFEFB9B0),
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
  color: navBackground,
  borderRadius: BorderRadius.all(Radius.circular(18)),
  border: Border.fromBorderSide(BorderSide(color: line)),
  boxShadow: [BoxShadow(color: Color(0x0A6B5A48), blurRadius: 24, offset: Offset(0, 6))],
);

InputDecoration inputDecoration(String hint) => InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: line)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: Color(0xFF8FB0A0))),
    );

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: primary, primary: primary, surface: background),
  scaffoldBackgroundColor: background,
);
