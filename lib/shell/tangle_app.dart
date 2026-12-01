import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/product_info.dart';
import 'package:tangle/core/route_names.dart';
import 'package:tangle/shell/bootstrap_screen.dart';
import 'package:tangle/shell/gameplay_screen.dart';
import 'package:tangle/shell/main_menu_screen.dart';
import 'package:tangle/shell/tangle_theme.dart';

/// Root widget. Bootstrap is the initial route.
class TangleApp extends StatelessWidget {
  const TangleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ProductInfo.name,
      debugShowCheckedModeBanner: false,
      theme: tangleTheme(),
      initialRoute: RouteNames.bootstrap,
      routes: <String, WidgetBuilder>{
        RouteNames.bootstrap: (BuildContext context) => const BootstrapScreen(),
        RouteNames.mainMenu: (BuildContext context) => const MainMenuScreen(),
        RouteNames.gameplay: (BuildContext context) => const GameplayScreen(),
      },
    );
  }
}
