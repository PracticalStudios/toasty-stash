/// Color adjustments of an image (fork `VideoFilter` as used by the image
/// viewer: brightness, contrast, saturation and red / green / blue, each
/// 0–200 %, 100 = unchanged). Hue and blur are video-only in the fork and
/// are not part of the image filter.
class ImageColorFilter {
  const ImageColorFilter({
    this.brightness = neutral,
    this.contrast = neutral,
    this.saturation = neutral,
    this.red = neutral,
    this.green = neutral,
    this.blue = neutral,
  });

  /// 100 % = no change (fork `COLOR_DEFAULT`).
  static const int neutral = 100;
  static const int min = 0;
  static const int max = 200;

  static const ImageColorFilter none = ImageColorFilter();

  final int brightness;
  final int contrast;
  final int saturation;
  final int red;
  final int green;
  final int blue;

  /// Anything differs from neutral (fork `hasImageFilter`).
  bool get hasEffect =>
      brightness != neutral ||
      contrast != neutral ||
      saturation != neutral ||
      red != neutral ||
      green != neutral ||
      blue != neutral;

  ImageColorFilter copyWith({
    int? brightness,
    int? contrast,
    int? saturation,
    int? red,
    int? green,
    int? blue,
  }) => ImageColorFilter(
    brightness: _clamp(brightness ?? this.brightness),
    contrast: _clamp(contrast ?? this.contrast),
    saturation: _clamp(saturation ?? this.saturation),
    red: _clamp(red ?? this.red),
    green: _clamp(green ?? this.green),
    blue: _clamp(blue ?? this.blue),
  );

  static int _clamp(int v) => v.clamp(min, max);

  Map<String, int> toJson() => <String, int>{
    'brightness': brightness,
    'contrast': contrast,
    'saturation': saturation,
    'red': red,
    'green': green,
    'blue': blue,
  };

  /// Null when [json] is not a filter.
  static ImageColorFilter? fromJson(Object? json) {
    if (json is! Map) return null;
    int read(String k) {
      final Object? v = json[k];
      return v is num ? _clamp(v.round()) : neutral;
    }

    return ImageColorFilter(
      brightness: read('brightness'),
      contrast: read('contrast'),
      saturation: read('saturation'),
      red: read('red'),
      green: read('green'),
      blue: read('blue'),
    );
  }

  /// The 4×5 color matrix (Flutter `ColorFilter.matrix`, offsets in 0–255)
  /// applying, in the fork's order, saturation, the red / green / blue
  /// scale, contrast (around mid grey) and brightness. Null without an
  /// effect. O(1).
  List<double>? matrix() {
    if (!hasEffect) return null;
    List<double> m = _identity;
    if (saturation != neutral) m = _then(m, _saturation(saturation / 100));
    if (red != neutral || green != neutral || blue != neutral) {
      m = _then(m, _scale(red / 100, green / 100, blue / 100, 0));
    }
    if (contrast != neutral) {
      final double c = contrast / 100;
      m = _then(m, _scale(c, c, c, 127.5 * (1 - c)));
    }
    if (brightness != neutral) {
      final double b = brightness / 100;
      m = _then(m, _scale(b, b, b, 0));
    }
    return m;
  }

  static const List<double> _identity = <double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  static List<double> _scale(double r, double g, double b, double offset) =>
      <double>[
        r, 0, 0, 0, offset, //
        0, g, 0, 0, offset, //
        0, 0, b, 0, offset, //
        0, 0, 0, 1, 0, //
      ];

  /// Luminance-preserving saturation (fork `saturationMatrix` weights).
  static List<double> _saturation(double s) {
    const double rw = 0.2999, gw = 0.587, bw = 0.114;
    final double k = 1 - s;
    return <double>[
      rw * k + s, gw * k, bw * k, 0, 0, //
      rw * k, gw * k + s, bw * k, 0, 0, //
      rw * k, gw * k, bw * k + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  /// [first] then [next]: next × first on the homogeneous 5×5 form.
  static List<double> _then(List<double> first, List<double> next) {
    final List<double> out = List<double>.filled(20, 0);
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 5; col++) {
        double v = col == 4 ? next[row * 5 + 4] : 0;
        for (int k = 0; k < 4; k++) {
          v += next[row * 5 + k] * first[k * 5 + col];
        }
        out[row * 5 + col] = v;
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is ImageColorFilter &&
      other.brightness == brightness &&
      other.contrast == contrast &&
      other.saturation == saturation &&
      other.red == red &&
      other.green == green &&
      other.blue == blue;

  @override
  int get hashCode =>
      Object.hash(brightness, contrast, saturation, red, green, blue);

  @override
  String toString() => 'ImageColorFilter(${toJson()})';
}
