// slide_animation.dart
// Container gulo screen a entry neoar somoy slide animation use kore.
// Curves.easeOutQuart use kora hoyeche fluid momentum feel er jonno.

import 'package:flutter/material.dart';
import '../constants/app_durations.dart';

enum SlideDirection { bottomToTop, topToBottom, leftToRight, rightToLeft }

class SlideAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final SlideDirection direction;
  final double offsetValue;

  const SlideAnimation({
    super.key,
    required this.child,
    this.duration = AppDurations.medium,
    this.delay = Duration.zero,
    this.direction = SlideDirection.bottomToTop,
    this.offsetValue = 30.0,
  });

  @override
  State<SlideAnimation> createState() => _SlideAnimationState();
}

class _SlideAnimationState extends State<SlideAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    Offset startOffset;
    switch (widget.direction) {
      case SlideDirection.bottomToTop:
        startOffset = Offset(0, widget.offsetValue / 100);
        break;
      case SlideDirection.topToBottom:
        startOffset = Offset(0, -widget.offsetValue / 100);
        break;
      case SlideDirection.leftToRight:
        startOffset = Offset(-widget.offsetValue / 100, 0);
        break;
      case SlideDirection.rightToLeft:
        startOffset = Offset(widget.offsetValue / 100, 0);
        break;
    }

    _slideAnimation = Tween<Offset>(begin: startOffset, end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: widget.child,
      ),
    );
  }
}
