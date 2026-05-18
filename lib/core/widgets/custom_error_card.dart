// custom_error_card.dart
// Premium system toast notification and card alerting mechanism.
// Supports haptics, slide/fade animation, multiple styled variants, auto-dismiss, and global overlay triggering.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

enum CustomErrorType { error, success, info, warning }

class CustomErrorCard extends StatefulWidget {
  final String message;
  final CustomErrorType type;
  final VoidCallback? onDismiss;
  final bool animate;
  final bool isFloating;

  const CustomErrorCard({
    super.key,
    required this.message,
    this.type = CustomErrorType.error,
    this.onDismiss,
    this.animate = true,
    this.isFloating = false,
  });

  // --- Static Global Overlay Trigger ---
  static OverlayEntry? _currentOverlay;
  static Timer? _dismissTimer;

  static void show(
    BuildContext context, {
    required String message,
    CustomErrorType type = CustomErrorType.error,
    Duration duration = const Duration(seconds: 4),
  }) {
    // Dismiss active notification first
    dismiss();

    // Trigger precise premium haptic feedback based on warning type
    switch (type) {
      case CustomErrorType.error:
        HapticFeedback.heavyImpact();
        break;
      case CustomErrorType.warning:
        HapticFeedback.mediumImpact();
        break;
      case CustomErrorType.success:
        HapticFeedback.lightImpact();
        break;
      case CustomErrorType.info:
        HapticFeedback.selectionClick();
        break;
    }

    final overlayState = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: MediaQuery.of(context).padding.top + AppSpacing.md,
          left: AppSpacing.md,
          right: AppSpacing.md,
          child: Material(
            color: Colors.transparent,
            child: CustomErrorCard(
              message: message,
              type: type,
              isFloating: true,
              onDismiss: () => dismiss(),
            ),
          ),
        );
      },
    );

    _currentOverlay = entry;
    overlayState.insert(entry);

    _dismissTimer = Timer(duration, () {
      dismiss();
    });
  }

  static void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_currentOverlay != null) {
      _currentOverlay!.remove();
      _currentOverlay = null;
    }
  }

  @override
  State<CustomErrorCard> createState() => _CustomErrorCardState();
}

class _CustomErrorCardState extends State<CustomErrorCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<double>(begin: -0.15, end: 0.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    if (widget.animate) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Resolve color styling tokens dynamically
    Color bg;
    Color border;
    Color text;
    IconData icon;

    switch (widget.type) {
      case CustomErrorType.error:
        bg = isDark ? const Color(0xFF2C1616) : const Color(0xFFFEE2E2);
        border = AppColors.error.withOpacity(0.3);
        text = isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B);
        icon = Icons.error_outline_rounded;
        break;
      case CustomErrorType.success:
        bg = isDark ? const Color(0xFF132A1C) : const Color(0xFFECFDF5);
        border = AppColors.success.withOpacity(0.3);
        text = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46);
        icon = Icons.check_circle_outline_rounded;
        break;
      case CustomErrorType.info:
        bg = isDark ? const Color(0xFF162035) : const Color(0xFFEFF6FF);
        border = AppColors.info.withOpacity(0.3);
        text = isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF);
        icon = Icons.info_outline_rounded;
        break;
      case CustomErrorType.warning:
        bg = isDark ? const Color(0xFF2D2214) : const Color(0xFFFEF3C7);
        border = AppColors.warning.withOpacity(0.3);
        text = isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E);
        icon = Icons.warning_amber_rounded;
        break;
    }

    Widget content = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 4.0,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.baseBorder,
        border: Border.all(color: border, width: 1.0),
        boxShadow: widget.isFloating
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
                  blurRadius: 16.0,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: text, size: 20.0),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              widget.message,
              style: AppTypography.bodyMd(color: text).copyWith(
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
          if (widget.onDismiss != null) ...[
            const SizedBox(width: AppSpacing.xs),
            GestureDetector(
              onTap: () {
                _controller.reverse().then((_) => widget.onDismiss?.call());
              },
              child: Icon(
                Icons.close_rounded,
                color: text.withOpacity(0.6),
                size: 18.0,
              ),
            ),
          ],
        ],
      ),
    );

    if (widget.animate) {
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value,
            child: FractionalTranslation(
              translation: Offset(0.0, _slideAnimation.value),
              child: child,
            ),
          );
        },
        child: content,
      );
    }

    return content;
  }
}
