/// Names reserved for object rules that are not implemented.
///
/// The round does not read this enum. A later config can point at an entry
/// without adding a class per object. Special shapes, color changes, and
/// two-condition objects stay data until a phase implements them.
enum FutureObjectHook {
  specialShape,
  colorChanging,
  twoCondition,
  punishingAction,
  bonus,
}
