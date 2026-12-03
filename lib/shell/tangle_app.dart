import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/product_info.dart';
import 'package:tangle/core/route_names.dart';
import 'package:tangle/services/tangle_services.dart';
import 'package:tangle/shell/bootstrap_screen.dart';
import 'package:tangle/shell/account_card.dart';
import 'package:tangle/shell/challenges_screen.dart';
import 'package:tangle/shell/collection_screen.dart';
import 'package:tangle/shell/gameplay_screen.dart';
import 'package:tangle/shell/main_menu_screen.dart';
import 'package:tangle/shell/missions_screen.dart';
import 'package:tangle/shell/rankings_screen.dart';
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
  final GlobalKey<NavigatorState> _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _services.saveConflict.addListener(_askAboutSave);
    if (widget.services == null) {
      unawaited(_services.attachPlatformSave());
    }
  }

  @override
  void dispose() {
    _services.saveConflict.removeListener(_askAboutSave);
    super.dispose();
  }

  void _askAboutSave() {
    final BuildContext? context = _navigator.currentContext;
    if (_services.saveConflict.value != null && context != null) {
      unawaited(showSaveConflictDialog(context, _services));
    }
  }

  @override
  Widget build(BuildContext context) {
    return TangleScope(
      services: _services,
      child: MaterialApp(
        navigatorKey: _navigator,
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
        // Large system text still applies, up to the size the chunky
        // layouts can hold without clipping buttons or the HUD.
        builder: (BuildContext context, Widget? child) {
          final MediaQueryData media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: media.textScaler.clamp(
                minScaleFactor: 1,
                maxScaleFactor: 1.3,
              ),
            ),
            child: child!,
          );
        },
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
          RouteNames.rankings: (BuildContext context) => const RankingsScreen(),
        },
      ),
    );
  }
}
