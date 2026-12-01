import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/product_info.dart';
import 'package:tangle/core/route_names.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_primary_button.dart';

/// Title, tagline, and the Play action. No gameplay lives here.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double titleSize = (width * 0.13).clamp(44.0, 72.0);
    final double taglineSize = (width * 0.045).clamp(16.0, 22.0);
    final double horizontal = width < 360 ? 20.0 : 32.0;

    return Scaffold(
      backgroundColor: TangleColors.ink,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(horizontal, 24, horizontal, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Spacer(flex: 3),
              Text(
                ProductInfo.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: TangleColors.cream,
                  fontSize: titleSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  height: 1,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ProductInfo.tagline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: TangleColors.mist,
                  fontSize: taglineSize,
                  fontWeight: FontWeight.w400,
                  height: 1.35,
                ),
              ),
              const Spacer(flex: 4),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: TanglePrimaryButton(
                    label: 'Play',
                    onPressed: () {
                      Navigator.of(context).pushNamed(RouteNames.gameplay);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
