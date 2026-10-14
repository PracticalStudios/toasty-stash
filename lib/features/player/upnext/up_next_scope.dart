import 'package:flutter/widgets.dart';

/// Identifies one player's Up next list. The player route makes one when it
/// opens and keeps it with the screen (it moves with the screen to the mini
/// player and back), so two players never share a list and the app's
/// provider container stays the only container.
final class UpNextKey {
  UpNextKey();

  /// The list of a player that has no route scope (unit tests, a screen
  /// mounted on its own).
  static final UpNextKey shared = UpNextKey();
}

/// Gives the widgets under a player the [UpNextKey] of its list.
class UpNextScope extends InheritedWidget {
  const UpNextScope({super.key, required this.upNextKey, required super.child});

  final UpNextKey upNextKey;

  /// The key of the player above [context] ([UpNextKey.shared] outside one).
  static UpNextKey of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UpNextScope>()?.upNextKey ??
      UpNextKey.shared;

  @override
  bool updateShouldNotify(UpNextScope old) =>
      !identical(upNextKey, old.upNextKey);
}
