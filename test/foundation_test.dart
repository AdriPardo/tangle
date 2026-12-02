import 'package:flutter_test/flutter_test.dart';
import 'package:tangle/core/product_info.dart';
import 'package:tangle/core/release_flags.dart';
import 'package:tangle/core/route_names.dart';
import 'package:tangle/rules/round_config.dart';

void main() {
  test('product identity matches the specification', () {
    expect(ProductInfo.name, 'TANGLE');
    expect(ProductInfo.tagline, 'A simple game. One more round.');
    expect(ProductInfo.saveVersion, 3);
    expect(ProductInfo.companyName, 'Tangle');
    expect(ProductInfo.applicationId, 'com.tangleapp.game');
  });

  test('first store release keeps real-money and ads off', () {
    expect(
      ReleaseFlags.realMoneyAndAds,
      isFalse,
      reason:
          'Turn ReleaseFlags on only with StoreKit and an ads SDK, '
          'then update this test.',
    );
  });

  test('reference layout is a portrait 1080 by 1920 frame', () {
    expect(ProductInfo.referenceWidth, 1080);
    expect(ProductInfo.referenceHeight, 1920);
    expect(
      ProductInfo.referenceHeight,
      greaterThan(ProductInfo.referenceWidth),
    );
    expect(ProductInfo.targetFrameRate, 60);
  });

  test('route names cover bootstrap, main menu, and gameplay', () {
    expect(RouteNames.bootstrap, '/');
    expect(RouteNames.mainMenu, '/menu');
    expect(RouteNames.gameplay, '/play');
    expect(<String>{
      RouteNames.bootstrap,
      RouteNames.mainMenu,
      RouteNames.gameplay,
    }, hasLength(3));
  });

  test('phase 1 round scores 10 and starts with 3 lives', () {
    const RoundConfig config = RoundConfig();
    expect(config.pointsPerCorrect, 10);
    expect(config.startingLives, 3);
    expect(config.beltSpeed, greaterThan(0));
    expect(config.spawnInterval, greaterThan(0));
  });
}
