import 'package:material_ui/material_ui.dart';

import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';

/// Resume and quit. The belt is frozen; these controls are not.
class PausePanel extends StatelessWidget {
  const PausePanel({required this.onResume, required this.onMenu, super.key});

  final VoidCallback onResume;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double titleSize = (width * 0.09).clamp(32.0, 44.0);
    final double horizontal = width < 360 ? 20.0 : 32.0;

    return Material(
      color: const Color(0xF21B2430),
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 28),
        child: Column(
          children: <Widget>[
            const Spacer(flex: 3),
            Text(
              'Paused',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: TangleColors.cream,
                fontSize: titleSize,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'The belt is frozen.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: TangleColors.mist,
                fontSize: width < 360 ? 14 : 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(flex: 4),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TanglePrimaryButton(label: 'Resume', onPressed: onResume),
                    const SizedBox(height: 12),
                    TangleSecondaryButton(label: 'Menu', onPressed: onMenu),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
