import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/product_info.dart';
import 'package:tangle/core/route_names.dart';
import 'package:tangle/services/tangle_services.dart';
import 'package:tangle/shell/bootstrap_screen.dart';
import 'package:tangle/shell/challenges_screen.dart';
import 'package:tangle/shell/collection_screen.dart';
import 'package:tangle/shell/gameplay_screen.dart';
import 'package:tangle/shell/main_menu_screen.dart';
import 'package:tangle/shell/missions_screen.dart';
import 'package:tangle/shell/settings_screen.dart';
import 'package:tangle/shell/shop_screen.dart';
import 'package:tangle/shell/strings.dart';
import 'package:tangle/shell/tangle_scope.dart';
import 'package:tangle/shell/tangle_theme.dart';

/// Root widget. Bootstrap is the initial route.
class TangleApp extends StatefulWidget {
  const TangleApp({super.key, this.services, this.theme, this.locale});

  /// When set, the app uses this graph instead of opening a platform save.
  final TangleServices? services;

  /// Store screenshots pass a theme whose font is loaded in the test binding.
  final ThemeData? theme;

  /// Forces a language. Null follows the device.
  final Locale? locale;

  @override
  State<TangleApp> createState() => _TangleAppState();
}

class _TangleAppState extends State<TangleApp> {
  late final TangleServices _services = widget.services ?? TangleServices();

  @override
  void initState() {
    super.initState();
    if (widget.services == null) {
      unawaited(_services.attachPlatformSave());
    }
  }

  @override
  Widget build(BuildContext context) {
    return TangleScope(
      services: _services,
      child: MaterialApp(
        title: ProductInfo.name,
        debugShowCheckedModeBanner: false,
        theme: widget.theme ?? tangleTheme(),
        locale: widget.locale,
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          FallbackMaterialLocalizationsDelegate(),
          FallbackWidgetsLocalizationsDelegate(),
          FallbackCupertinoLocalizationsDelegate(),
        ],
        initialRoute: RouteNames.bootstrap,
        routes: <String, WidgetBuilder>{
          RouteNames.bootstrap: (BuildContext context) =>
              const BootstrapScreen(),
          RouteNames.mainMenu: (BuildContext context) => const MainMenuScreen(),
          RouteNames.gameplay: (BuildContext context) => const GameplayScreen(),
          RouteNames.challenges: (BuildContext context) =>
              const ChallengesScreen(),
          RouteNames.shop: (BuildContext context) => const ShopScreen(),
          RouteNames.collection: (BuildContext context) =>
              const CollectionScreen(),
          RouteNames.settings: (BuildContext context) => const SettingsScreen(),
          RouteNames.missions: (BuildContext context) => const MissionsScreen(),
        },
      ),
    );
  }
}
