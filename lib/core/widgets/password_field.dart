// password_field.dart
// Password inputs handle korar special widget. Eye-icon press toggling logic ekhane stateful vabe isolated.

import 'package:flutter/material.dart';
import 'custom_text_field.dart';
import '../constants/app_colors.dart';

class PasswordField extends StatefulWidget {
  final String labelText;
  final String? placeholder;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final TextInputAction textInputAction;
  final void Function(String)? onChanged;

  const PasswordField({
    super.key,
    required this.labelText,
    this.placeholder,
    this.validator,
    this.controller,
    this.textInputAction = TextInputAction.done,
    this.onChanged,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  void _toggleObscure() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomTextField(
      labelText: widget.labelText,
      placeholder: widget.placeholder ?? "••••••••",
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _obscureText,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      prefixIcon: Icon(
        Icons.lock_outline,
        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
      ),
      suffixIcon: IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        ),
        onPressed: _toggleObscure,
        splashRadius: 20,
      ),
    );
  }
}
