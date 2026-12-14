import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';

/// A labelled input: white box with a thin border, turning primary while
/// focused. [prefix] sits before the text (e.g. a country code picker).
/// With [minLines] it grows into a multi-line box (notes, complaints); with
/// [readOnly] and [onTap] it acts as a picker field. A non-null [errorText]
/// turns the border red and shows the message under the box.
/// With [obscureText] and no [suffix], an eye button shows / hides the text.
class AppTextField extends StatefulWidget {
  final String? label;
  final String hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final Widget? prefix;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final int? minLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? errorText;

  const AppTextField({
    super.key,
    this.label,
    required this.hint,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.prefix,
    this.suffix,
    this.onSubmitted,
    this.onChanged,
    this.minLines,
    this.readOnly = false,
    this.onTap,
    this.errorText,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final label = w.label;
    final prefix = w.prefix;
    final minLines = w.minLines;
    final readOnly = w.readOnly;
    final errorText = w.errorText;
    final isPassword = w.obscureText && w.suffix == null;
    final suffix =
        isPassword
            ? Semantics(
              button: true,
              label: _hidden ? 'Show password' : 'Hide password',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _hidden = !_hidden),
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Icon(
                    _hidden
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20.w,
                    color: AppColors.grey700,
                  ),
                ),
              ),
            )
            : w.suffix;

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(5.w),
      borderSide: BorderSide(color: color),
    );
    final multiline = minLines != null;

    final field = TextField(
      controller: w.controller,
      keyboardType: multiline ? TextInputType.multiline : w.keyboardType,
      textInputAction: w.textInputAction,
      inputFormatters: w.inputFormatters,
      obscureText: w.obscureText && _hidden,
      enableSuggestions: !w.obscureText,
      autocorrect: !w.obscureText,
      onSubmitted: w.onSubmitted,
      onChanged: w.onChanged,
      readOnly: readOnly,
      onTap: w.onTap,
      showCursor: !readOnly,
      minLines: minLines,
      maxLines: multiline ? null : 1,
      cursorColor: AppColors.primary,
      style: AppTextStyles.roboto(14),
      textAlignVertical:
          multiline ? TextAlignVertical.top : TextAlignVertical.center,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        hintText: w.hint,
        hintStyle: AppTextStyles.roboto(14, color: AppColors.grey700),
        // 16px text + 2 × 17px + borders ≈ the design's 52px box.
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: (multiline ? 16 : 17).w,
        ),
        prefixIcon:
            prefix == null
                ? null
                : Padding(
                  padding: EdgeInsetsDirectional.only(start: 16.w, end: 4.w),
                  child: prefix,
                ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon:
            suffix == null
                ? null
                : Padding(
                  padding: EdgeInsetsDirectional.only(end: 16.w),
                  child: suffix,
                ),
        suffixIconConstraints: const BoxConstraints(),
        border: border(AppColors.fieldBorder),
        enabledBorder: border(AppColors.fieldBorder),
        focusedBorder: border(
          readOnly ? AppColors.fieldBorder : AppColors.primary,
        ),
        errorText: errorText,
        errorMaxLines: 2,
        errorStyle: AppTextStyles.roboto(12, color: AppColors.error),
        errorBorder: border(AppColors.error),
        focusedErrorBorder: border(AppColors.error),
      ),
    );

    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [FieldLabel(label), SizedBox(height: 5.h), field],
    );
  }
}

/// The dark label above inputs and pickers.
class FieldLabel extends StatelessWidget {
  final String text;
  final double size;

  const FieldLabel(this.text, {super.key, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.roboto(
        size,
        weight: FontWeight.w500,
        color: AppColors.grey900,
      ),
    );
  }
}
