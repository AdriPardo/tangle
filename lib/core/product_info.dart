/// Product identity and layout constants shared by the shell and tests.
///
/// Balance values for scoring and difficulty do not belong here.
/// This library does not import Flame or Flutter.
abstract final class ProductInfo {
  static const String name = 'TANGLE';
  static const String tagline = 'A simple game. One more round.';

  /// First save-file version. Persistence itself is a later phase.
  static const int saveVersion = 1;

  /// Logical design frame. Screens use Flutter constraints, not a fixed canvas.
  static const int referenceWidth = 1080;
  static const int referenceHeight = 1920;

  /// Commercial frame-rate target. Flutter follows the display refresh rate.
  static const int targetFrameRate = 60;

  /// Store id placeholder. Replace it before TestFlight or Play upload.
  static const String applicationId = 'com.tangle.game';

  static const String companyName = 'Tangle';
}
