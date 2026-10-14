/// Whether a theme slider (depth, warmth, contrast) is being dragged
/// (ux-motion r1 P2-9). While it is, the app switches themes without the
/// 200 ms whole-app theme lerp: each step of the drag is one rebuild of
/// the theme's dependents instead of a lerp restarted on every step (12
/// frames of every kept-alive tab each time). Discrete picks keep the
/// lerp.
library;

import 'package:flutter/foundation.dart';

final ValueNotifier<bool> themeSliderDragging = ValueNotifier<bool>(false);
