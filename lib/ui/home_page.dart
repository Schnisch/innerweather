import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'calendar/calendar_page.dart';
import 'faith/faith_page.dart';
import 'friends/friends_page.dart';
import 'onboarding/onboarding_screens.dart';
import 'today/today_page.dart';

/// Hält den [AppState] und zeigt je nach Stand die Einrichtung oder die App mit ihren Tabs.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final _state = AppState();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state.load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) {
      _state.onResume();
    } else {
      _state.flush(); // App geht in den Hintergrund: nichts Ungespeichertes zurücklassen
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _state, builder: (context, _) => _screen());

  Widget _screen() {
    final state = _state;
    if (!state.loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (state.gender == null) return GenderScreen(state: state);
    if (state.spiritual == null) return SpiritualScreen(state: state);
    if (state.askReminder) return ReminderSetupScreen(state: state);

    final saveError = state.saveError;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          if (saveError != null)
            Material(
              color: const Color(0xFFF8E9E6),
              child: ListTile(
                leading: const Icon(Icons.error_outline, color: periodRed),
                title: Text(saveError, style: const TextStyle(color: periodRed, fontSize: 13)),
                trailing: TextButton(onPressed: state.retryFailedWrites, child: Text(t('Erneut versuchen'))),
              ),
            ),
          Expanded(
            child: switch (state.currentTab) {
              'today' => TodayPage(state: state),
              'faith' => FaithPage(state: state),
              'friends' => FriendsPage(state: state),
              _ => CalendarPage(state: state),
            },
          ),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.tabs.indexOf(state.currentTab),
        onDestinationSelected: state.selectTab,
        backgroundColor: Colors.white,
        indicatorColor: selectedGreen,
        destinations: [
          _destination(Icons.home_outlined, Icons.home, 'Heute'),
          if (state.showFaith) _destination(Icons.auto_stories_outlined, Icons.auto_stories, 'Glaube'),
          _destination(Icons.people_outline, Icons.people, 'Freunde'),
          _destination(Icons.calendar_today_outlined, Icons.calendar_today, 'Kalender'),
        ],
      ),
    );
  }

  NavigationDestination _destination(IconData icon, IconData selected, String label) => NavigationDestination(
        icon: Icon(icon),
        selectedIcon: Icon(selected, color: primary),
        label: t(label),
      );
}
