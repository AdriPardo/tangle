import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:tangle/core/route_names.dart';
import 'package:tangle/shell/shell_chrome.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_widgets.dart';

/// Applies portrait chrome, then opens the main menu.
///
/// There is no artificial delay. The route exists so startup policy stays
/// in one place instead of being hidden inside the menu.
class BootstrapScreen extends StatefulWidget {
  const BootstrapScreen({super.key});

  @override
  State<BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends State<BootstrapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _continue();
    });
  }

  void _continue() {
    // The platform call is asynchronous. Navigation does not wait on it:
    // the manifests already lock portrait, and a missing embedder reply
    // must not leave the player on this route. There is no artificial delay.
    unawaited(applyShellChrome());
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(RouteNames.mainMenu);
  }

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: TangleColors.inkDeep,
      child: Center(child: TangleLogo(size: 56)),
    );
  }
}
