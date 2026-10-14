/// Settings > Playback > Resume behavior (O-F35, D41.1): what opening a
/// partly watched video does. Stored as its [value].
enum ResumeBehavior {
  ask(0),
  alwaysContinue(1),
  alwaysStartOver(2);

  const ResumeBehavior(this.value);

  /// Stored preference value (`resumeBehavior` choice).
  final int value;

  static ResumeBehavior fromValue(num v) => switch (v.toInt()) {
    1 => alwaysContinue,
    2 => alwaysStartOver,
    _ => ask,
  };
}
