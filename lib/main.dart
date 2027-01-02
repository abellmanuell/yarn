import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/config/dependencies.dart';
import 'package:yarn/data/repositories/auth_repository.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(YarnApp(await Dependencies.remote()));
}

class YarnApp extends StatelessWidget {
  const YarnApp(this.dependencies, {super.key});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: dependencies.appProviders,
      child: Consumer<AuthRepository>(
        builder: (_, auth, _) {
          final user = auth.currentUser;
          if (user == null) return _app(AppRoutes.auth());
          // Above the navigator, so every screen shares them. A different user
          // gets a new set, and starts from the home screen.
          return MultiProvider(
            key: ValueKey(user.id),
            providers: dependencies.sessionProviders(user),
            child: _app(AppRoutes.home()),
          );
        },
      ),
    );
  }

  static Widget _app(Widget home) => MaterialApp(
    title: 'Yarn',
    debugShowCheckedModeBanner: false,
    theme: yarnTheme(),
    home: home,
  );
}
