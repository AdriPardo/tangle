import 'package:tangle/rules/object_color.dart';

/// One colored object riding the belt.
///
/// [position] is in belt lengths and is advanced by the round. 0 is the spawn
/// end. Callers must not replace objects in the round's list.
class BeltObject {
  BeltObject({required this.id, required this.color, required this.position});

  final int id;
  final ObjectColor color;
  double position;
}
