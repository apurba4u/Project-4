// app_dropdown.dart
// Premium customized dropdown selector field. Category list (e.g. Food, Gym) select korar jonno use kora hoy.

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

class AppDropdown<T> extends StatelessWidget {
  final String labelText;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;
  final String? hintText;

  const AppDropdown({
    super.key,
    required this.labelText,
    required this.items,
    this.value,
    this.onChanged,
    this.validator,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: AppTypography.labelLg(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          validator: validator,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
          dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          style: AppTypography.bodyMd(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTypography.bodyMd(
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ),
            fillColor: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 4.0,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide: BorderSide(
                color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                width: 1.0,
              ),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide: BorderSide(
                color: AppColors.emeraldPrimary,
                width: 1.5,
              ),
            ),
            errorBorder: const OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide: BorderSide(
                color: AppColors.error,
                width: 1.0,
              ),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderRadius: AppRadius.baseBorder,
              borderSide: BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
            errorStyle: AppTypography.labelSm(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
