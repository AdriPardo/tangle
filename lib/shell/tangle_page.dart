import 'package:material_ui/material_ui.dart';

import 'package:tangle/shell/tangle_colors.dart';

/// A titled screen with a back control and the ink background.
class TanglePage extends StatelessWidget {
  const TanglePage({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TangleColors.ink,
      appBar: AppBar(
        backgroundColor: TangleColors.ink,
        foregroundColor: TangleColors.cream,
        elevation: 0,
        title: Text(title),
      ),
      body: SafeArea(top: false, child: child),
    );
  }
}
