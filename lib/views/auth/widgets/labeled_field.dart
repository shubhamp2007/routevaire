import 'package:flutter/material.dart';
import 'package:routevaire/config/app_colors.dart';

class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.hint,
    this.obscure = false,
    this.onToggleObscure,
    this.errorText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
    this.controller,
    this.onChanged,
    this.isValid = true,
    this.focusNode,
    this.errorWidget,
  });

  final String label;
  final String hint;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool isValid;
  final FocusNode? focusNode;
  final Widget? errorWidget;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(color: Colors.white, fontSize: 12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            height: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          autocorrect: false,
          enableSuggestions: false,
          style: textStyle,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: textStyle,
            filled: true,
            fillColor: Colors.black,
            isDense: true,
            contentPadding: const EdgeInsets.all(18),
            border: _border(isValid ? AppColors.brightViolet : AppColors.gray),
            enabledBorder: _border(
              isValid ? AppColors.brightViolet : AppColors.gray,
            ),
            focusedBorder: _border(
              isValid ? AppColors.brightViolet : AppColors.lavender,
            ),
            errorBorder: _border(AppColors.errorRed),
            focusedErrorBorder: _border(AppColors.errorRed),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 46,
            ),
            suffixIcon: onToggleObscure == null
                ? null
                : IconButton(
                    onPressed: onToggleObscure,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    tooltip: obscure ? 'Show password' : 'Hide password',
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        errorWidget ??
            Text(
              errorText ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.errorRed,
                fontSize: 12,
                height: 1,
              ),
            ),
      ],
    );
  }
}
