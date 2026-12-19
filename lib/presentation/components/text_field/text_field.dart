import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Dayline text field with a 56 dp height, optional search icon, and password
/// visibility toggle. It intentionally has no riso effect.
class DaylineTextField extends StatefulWidget {
  const DaylineTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.enabled = true,
    this.search = false,
    this.obscureText = false,
    this.leadingIcon,
    this.suffixIcon,
    this.focusNode,
    this.maxLines = 1,
    this.errorText,
    this.readOnly = false,
  });

  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final bool enabled;
  final bool search;
  final bool obscureText;
  final IconData? leadingIcon;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final int maxLines;
  final String? errorText;
  final bool readOnly;

  @override
  State<DaylineTextField> createState() => _DaylineTextFieldState();
}

class _DaylineTextFieldState extends State<DaylineTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant DaylineTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final leading = widget.search ? DaylineIcons.search : widget.leadingIcon;
    final hasLeading = leading != null;
    final isPassword = widget.obscureText;
    final hasSuffix = isPassword || widget.suffixIcon != null;

    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      obscureText: isPassword && _obscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      style: DaylineTypography.body.copyWith(color: DaylineColors.text),
      cursorColor: DaylineColors.primary,
      decoration: InputDecoration(
        hintText: widget.hintText ?? widget.labelText,
        errorText: widget.errorText,
        constraints: const BoxConstraints(minHeight: 56),
        contentPadding: EdgeInsets.fromLTRB(
          hasLeading ? 0 : 16,
          18,
          hasSuffix ? 4 : 16,
          18,
        ),
        prefixIcon: hasLeading
            ? Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: DaylineIcon(leading, size: 20, color: DaylineColors.muted),
              )
            : null,
        prefixIconConstraints: const BoxConstraints(
          minWidth: 24,
          minHeight: 24,
        ),
        suffixIcon: isPassword
            ? IconButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: DaylineIcon(
                  _obscured ? DaylineIcons.eye : DaylineIcons.eyeOff,
                  size: 20,
                ),
                color: DaylineColors.muted,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: DaylineSpacing.touchTarget,
                  minHeight: DaylineSpacing.touchTarget,
                ),
                tooltip: _obscured
                    ? context.l10n.showPassword
                    : context.l10n.hidePassword,
              )
            : widget.suffixIcon,
        suffixIconConstraints: hasSuffix
            ? const BoxConstraints(
                minWidth: DaylineSpacing.touchTarget,
                minHeight: DaylineSpacing.touchTarget,
              )
            : null,
        filled: true,
        fillColor: DaylineColors.surface,
        hintStyle: DaylineTypography.body.copyWith(color: DaylineColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.field),
          borderSide: const BorderSide(color: DaylineColors.inkLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.field),
          borderSide: const BorderSide(color: DaylineColors.inkLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.field),
          borderSide: const BorderSide(color: DaylineColors.accent, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.field),
          borderSide: const BorderSide(color: DaylineColors.border),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.field),
          borderSide: const BorderSide(color: DaylineColors.overdue),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DaylineRadius.field),
          borderSide: const BorderSide(color: DaylineColors.overdue, width: 2),
        ),
        errorStyle: DaylineTypography.meta.copyWith(
          color: DaylineColors.overdue,
        ),
      ),
    );
  }
}
