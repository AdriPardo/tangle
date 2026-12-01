import 'package:material_ui/material_ui.dart';

/// The single coral action used by the shell.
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
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
