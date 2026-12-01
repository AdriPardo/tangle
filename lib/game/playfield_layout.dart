/// One container rectangle in playfield pixels.
class BinFrame {
  const BinFrame({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;

  double get bottom => top + height;
}

/// Where the belt and the three containers sit inside a viewport.
///
/// The belt runs from the top of the playfield down toward the containers.
/// Containers stay inside the viewport on common portrait sizes.
class PlayfieldLayout {
  PlayfieldLayout._({
    required this.width,
    required this.height,
    required this.beltLeft,
    required this.beltTop,
    required this.beltWidth,
    required this.beltHeight,
    required this.objectSize,
    required this.frames,
  });

  factory PlayfieldLayout(double rawWidth, double rawHeight) {
    final double width = rawWidth.isFinite && rawWidth > 0 ? rawWidth : 1;
    final double height = rawHeight.isFinite && rawHeight > 0 ? rawHeight : 1;

    final double clusterWidth = width > 560 ? 520 : width;
    final double clusterLeft = (width - clusterWidth) / 2;
    final double pad = clusterWidth < 360 ? 12 : 16;
    final double gap = clusterWidth < 360 ? 8 : 10;

    const double topMargin = 12;
    const double bottomMargin = 10;
    const double beltToBins = 14;
    final double available = height - topMargin - bottomMargin;

    double binHeight = height * 0.2;
    if (binHeight < 84) {
      binHeight = 84;
    }
    if (binHeight > 124) {
      binHeight = 124;
    }
    final double maxBin = available * 0.42;
    if (binHeight > maxBin) {
      binHeight = maxBin;
    }

    double beltHeight = available - beltToBins - binHeight;
    if (beltHeight < 72 && available > beltToBins + 48) {
      beltHeight = available * 0.58;
      if (beltHeight < 72 && available - beltToBins - 72 > 48) {
        beltHeight = 72;
      }
      binHeight = available - beltToBins - beltHeight;
    }
    if (beltHeight < 1) {
      beltHeight = 1;
    }
    if (binHeight < 1) {
      binHeight = 1;
    }

    final double beltTop = topMargin;
    var binTop = beltTop + beltHeight + beltToBins;
    if (binTop + binHeight > height - 4) {
      binHeight = height - 4 - binTop;
      if (binHeight < 1) {
        binHeight = 1;
        binTop = height - 4 - binHeight;
      }
    }

    var binWidth = (clusterWidth - pad * 2 - gap * 2) / 3;
    if (binWidth < 1) {
      binWidth = 1;
    }
    final double binsLeft = clusterLeft + pad;

    var beltWidth = clusterWidth * 0.48;
    if (beltWidth > 220) {
      beltWidth = 220;
    }
    if (beltWidth < 112) {
      beltWidth = clusterWidth - pad * 2;
    }
    if (beltWidth > width - 16) {
      beltWidth = width - 16;
    }
    if (beltWidth < 1) {
      beltWidth = 1;
    }
    final double beltLeft = (width - beltWidth) / 2;

    var objectSize = beltWidth * 0.56;
    if (objectSize > 84) {
      objectSize = 84;
    }
    if (objectSize < 40) {
      objectSize = beltWidth * 0.7;
    }
    if (objectSize > beltWidth - 8) {
      objectSize = beltWidth - 8;
    }
    if (objectSize < 8) {
      objectSize = 8;
    }

    return PlayfieldLayout._(
      width: width,
      height: height,
      beltLeft: beltLeft,
      beltTop: beltTop,
      beltWidth: beltWidth,
      beltHeight: beltHeight,
      objectSize: objectSize,
      frames: <BinFrame>[
        for (var i = 0; i < 3; i++)
          BinFrame(
            left: binsLeft + i * (binWidth + gap),
            top: binTop,
            width: binWidth,
            height: binHeight,
          ),
      ],
    );
  }

  final double width;
  final double height;
  final double beltLeft;
  final double beltTop;
  final double beltWidth;
  final double beltHeight;
  final double objectSize;
  final List<BinFrame> frames;

  double get beltBottom => beltTop + beltHeight;

  double get objectCenterX => beltLeft + beltWidth / 2;

  BinFrame binFrame(int index) => frames[index];

  /// Center of an object whose belt position is [position] / [beltLength].
  double objectCenterY(double position, double beltLength) {
    final double length = beltLength <= 0 ? 1 : beltLength;
    final double t = (position / length).clamp(0.0, 1.0);
    final double inset = objectSize / 2 + 6;
    final double start = beltTop + inset;
    final double end = beltBottom - inset;
    if (end <= start) {
      return (beltTop + beltBottom) / 2;
    }
    return start + (end - start) * t;
  }

  /// Pixel distance an object travels from the spawn to the end.
  double get objectTravel {
    final double travel = objectCenterY(1, 1) - objectCenterY(0, 1);
    return travel > 0 ? travel : 0;
  }
}
