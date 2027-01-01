import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:yarn/config/dependencies.dart';
import 'package:yarn/routing/app_routes.dart';
import 'package:yarn/ui/core/theme.dart';

void main() {
  runApp(const YarnApp());
}

class YarnApp extends StatelessWidget {
  const YarnApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Above the navigator, so every screen shares the same dependencies.
    return MultiProvider(
      providers: appProviders,
      child: MaterialApp(
        title: 'Yarn',
        debugShowCheckedModeBanner: false,
        theme: yarnTheme(),
        home: AppRoutes.home(),
      ),
    );
  }
}
