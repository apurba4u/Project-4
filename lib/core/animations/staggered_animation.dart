// staggered_animation.dart
// List details block rendering dynamic dynamic staggered feel toirir jonno.
// Index er upor base kore delay dynamically compute kore, jate cards gulo sequence onusare ashe.

import 'package:flutter/material.dart';
import 'slide_animation.dart';
import '../constants/app_durations.dart';

class StaggeredAnimation extends StatelessWidget {
  final int index;
  final Widget child;
  final SlideDirection direction;
  final Duration baseDelay;
  final Duration duration;

  const StaggeredAnimation({
    super.key,
    required this.index,
    required this.child,
    this.direction = SlideDirection.bottomToTop,
    this.baseDelay = Duration.zero,
    this.duration = AppDurations.medium,
  });

  @override
  Widget build(BuildContext context) {
    // Dynamically calculate delay based on list item index
    final itemDelay = baseDelay + Duration(milliseconds: index * 60);

    return SlideAnimation(
      duration: duration,
      delay: itemDelay,
      direction: direction,
      offsetValue: 20.0,
      child: child,
    );
  }
}
