import 'package:flutter/material.dart';

import 'ui/reels_screen.dart';

/// Root of the Reels destination stack (D2): the vertical scene player
/// (packet P4.4b).
class ReelsRootScreen extends StatelessWidget {
  const ReelsRootScreen({super.key});

  @override
  Widget build(BuildContext context) => const ReelsView();
}
