import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:warsha_app/core/theme/app_colors.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;

  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
    this.focusNode,
    this.autofillHints,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofocus = false,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    // A read-only field represents data the user can't change here (e.g.
    // email/phone on Edit Profile) — style it visibly muted so it doesn't
    // read as an ordinary editable field the user might tap expecting to
    // type into.
    final muted = readOnly;
    final disabledColor = context.appColors.textDisabled;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: validator,
      onChanged: onChanged,
      readOnly: readOnly,
      onTap: onTap,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      autofocus: autofocus,
      style: muted ? TextStyle(color: disabledColor) : null,
      cursorColor: muted ? Colors.transparent : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        errorMaxLines: 4,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: muted ? true : null,
        fillColor: muted ? context.appColors.background : null,
        labelStyle: muted ? TextStyle(color: disabledColor) : null,
      ),
    );
  }
}
