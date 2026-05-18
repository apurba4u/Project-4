// custom_text_field.dart
// App er custom input field style, light abong dark mode er state map kore auto-transition kore.
// Focus borders Electric/Emerald active parameters follow kore clean appearance maintain rakhar jonno.

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

class CustomTextField extends StatelessWidget {
  final String labelText;
  final String? placeholder;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputAction textInputAction;
  final void Function(String)? onChanged;
  final int maxLines;

  const CustomTextField({
    super.key,
    required this.labelText,
    this.placeholder,
    this.validator,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final labelStyle = AppTypography.labelLg(
      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    );

    final inputStyle = AppTypography.bodyMd(
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );

    final errorStyle = AppTypography.labelSm(
      color: AppColors.error,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labelText, style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscureText,
          textInputAction: textInputAction,
          onChanged: onChanged,
          maxLines: maxLines,
          style: inputStyle,
          cursorColor: AppColors.emeraldPrimary,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: AppTypography.bodyMd(
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ),
            fillColor: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9), // Subtle clean light fill (#F8FAFC equivalent)
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 4.0,
            ),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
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
            errorStyle: errorStyle,
          ),
        ),
      ],
    );
  }
}
