import 'package:material_ui/material_ui.dart';

import 'package:tangle/core/release_flags.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_page.dart';
import 'package:tangle/shell/tangle_scope.dart';

/// Music and effect levels. Both are stored on the local save.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = TangleScope.watch(context);
    final save = services?.progress.save ?? const PlayerSave.initial();

    return TanglePage(
      title: 'Settings',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: <Widget>[
          const Text(
            'Music',
            style: TextStyle(
              color: TangleColors.cream,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Slider(
            value: save.musicVolume,
            activeColor: TangleColors.coral,
            onChanged: services == null
                ? null
                : (double value) {
                    services.progress.setMusicVolume(value);
                    services.audio.setMusicVolume(value);
                  },
          ),
          const Text(
            'Effects',
            style: TextStyle(
              color: TangleColors.cream,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Slider(
            value: save.effectsVolume,
            activeColor: TangleColors.coral,
            onChanged: services == null
                ? null
                : (double value) {
                    services.progress.setEffectsVolume(value);
                    services.audio.setEffectsVolume(value);
                  },
          ),
          if (ReleaseFlags.realMoneyAndAds) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              save.adsRemoved
                  ? 'Interstitials are marked off on this device.'
                  : 'Interstitials are still allowed between rounds.',
              style: const TextStyle(
                color: TangleColors.mist,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'adsRemoved is a local presentation flag. The store must restore '
              'it later. This build does not sell or restore purchases.',
              style: TextStyle(
                color: TangleColors.mist,
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
