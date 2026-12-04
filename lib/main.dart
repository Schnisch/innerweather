import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'ui/home_page.dart';

void main() => runApp(const InnerweatherApp());

class InnerweatherApp extends StatelessWidget {
  const InnerweatherApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Innerweather',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const HomePage(),
      );
}
