import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const YarnApp());
}

class YarnApp extends StatelessWidget {
  const YarnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yarn',
      debugShowCheckedModeBanner: false,
      theme: yarnTheme(),
      home: const HomeScreen(),
    );
  }
}
