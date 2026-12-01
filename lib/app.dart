import 'package:material_ui/material_ui.dart';
import 'package:pageturn/screens/home_shell.dart';
import 'package:pageturn/state/app_state.dart';
import 'package:pageturn/theme/pageturn_theme.dart';

/// Root Material 3 widget for PageTurn.
class PageTurnApp extends StatelessWidget {
  const PageTurnApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'PageTurn',
          debugShowCheckedModeBanner: false,
          theme: PageTurnTheme.light(),
          darkTheme: PageTurnTheme.dark(),
          themeMode: appState.settings.themePreference.themeMode,
          home: HomeShell(appState: appState),
        );
      },
    );
  }
}
