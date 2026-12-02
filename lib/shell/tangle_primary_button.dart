import 'package:material_ui/material_ui.dart';

import 'package:tangle/services/audio.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_scope.dart';

/// The coral action used by the shell.
class TanglePrimaryButton extends StatelessWidget {
  const TanglePrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () => _press(context, onPressed),
        child: Text(label),
      ),
    );
  }
}

/// A cream outline action. Used for secondary routes and pause.
class TangleSecondaryButton extends StatelessWidget {
  const TangleSecondaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => _press(context, onPressed),
        style: OutlinedButton.styleFrom(
          foregroundColor: TangleColors.cream,
          side: const BorderSide(color: TangleColors.mist, width: 1.5),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

void _press(BuildContext context, VoidCallback onPressed) {
  TangleScope.maybeOf(context)?.audio.play(AudioCue.button);
  onPressed();
}
