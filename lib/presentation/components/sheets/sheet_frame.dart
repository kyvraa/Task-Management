import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/button/button.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/components/sheet/bottom_sheet_header.dart';
import 'package:task_management/presentation/components/text_field/text_field.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';

Future<T?> showDaylineSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool isDismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    useSafeArea: true,
    backgroundColor: DaylineColors.surface,
    barrierColor: DaylineColors.scrim,
    shape: const RoundedRectangleBorder(borderRadius: DaylineRadius.sheetTop),
    clipBehavior: Clip.antiAlias,
    builder: (sheetContext) {
      final inset = MediaQuery.of(sheetContext).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: builder(sheetContext),
      );
    },
  );
}

Future<T?> showDaylineDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  double radius = 24,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: DaylineColors.scrim,
    builder: (dialogContext) => Dialog(
      elevation: 8,
      backgroundColor: DaylineColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(dialogContext).size.height * 0.86,
        ),
        child: SingleChildScrollView(child: builder(dialogContext)),
      ),
    ),
  );
}

class DaylineSheetShell extends StatelessWidget {
  const DaylineSheetShell({
    super.key,
    required this.title,
    required this.children,
    this.footer,
    this.maxHeightFactor = 0.92,
  });

  final String title;
  final List<Widget> children;
  final Widget? footer;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * maxHeightFactor,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DaylineBottomSheetHeader(title: title),
              const SizedBox(height: 4),
              const Divider(height: 1, color: DaylineColors.border),
              const SizedBox(height: 12),
              ...children,
              if (footer != null) ...[
                const SizedBox(height: 8),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DaylineDialogContent extends StatelessWidget {
  const DaylineDialogContent({
    super.key,
    required this.title,
    this.description,
    this.children = const <Widget>[],
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.fromLTRB(16, 24, 16, 24),
  });

  final String title;
  final String? description;
  final List<Widget> children;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: DaylineTypography.title.copyWith(
              color: DaylineColors.heading,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 12),
            Text(
              description!,
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.muted,
              ),
            ),
          ],
          if (children.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...children,
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 20),
            ...actions,
          ],
        ],
      ),
    );
  }
}

class DaylineDialogActions extends StatelessWidget {
  const DaylineDialogActions({
    super.key,
    required this.children,
    this.stack = false,
  });

  final List<Widget> children;
  final bool stack;

  @override
  Widget build(BuildContext context) {
    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            children[i],
          ],
        ],
      );
    }
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class DaylineOptionRow extends StatelessWidget {
  const DaylineOptionRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.showRadio = true,
    this.accent = DaylineColors.accent,
    this.trailing,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool showRadio;
  final Color accent;
  final Widget? trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: selected ? DaylineColors.selectedTint : DaylineColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: DaylineTypography.label.copyWith(
                            fontSize: 16,
                            color: DaylineColors.text,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: DaylineTypography.meta.copyWith(
                              color: DaylineColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                  if (showRadio) ...[
                    const SizedBox(width: 12),
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: DaylineColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? accent : DaylineColors.muted,
                          width: 2,
                        ),
                      ),
                      child: selected
                          ? Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: accent,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DaylineLabeledField extends StatelessWidget {
  const DaylineLabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.suffixIcon,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onTap,
          child: AbsorbPointer(
            absorbing: onTap != null,
            child: DaylineTextField(
              controller: controller,
              hintText: hintText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              readOnly: readOnly || onTap != null,
              suffixIcon: suffixIcon,
            ),
          ),
        ),
      ],
    );
  }
}

class DaylineTapField extends StatelessWidget {
  const DaylineTapField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.hintText,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    final text = value ?? hintText ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: DaylineTypography.meta.copyWith(color: DaylineColors.muted),
        ),
        const SizedBox(height: 4),
        Material(
          color: DaylineColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DaylineRadius.field),
            side: const BorderSide(color: DaylineColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: DaylineTypography.body.copyWith(
                          color: value == null
                              ? DaylineColors.muted
                              : DaylineColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const DaylineChevron(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DaylineInfoCard extends StatelessWidget {
  const DaylineInfoCard({
    super.key,
    required this.title,
    this.description,
    this.icon,
    this.backgroundColor = DaylineColors.white,
    this.borderColor = DaylineColors.white,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            DaylineIcon(icon!, size: 18, color: DaylineColors.muted),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: DaylineTypography.label.copyWith(
                    color: DaylineColors.text,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    description!,
                    style: DaylineTypography.meta.copyWith(
                      color: DaylineColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DaylineSectionLabel extends StatelessWidget {
  const DaylineSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: DaylineTypography.section.copyWith(color: DaylineColors.text),
      );
}

class DaylinePrimaryButton extends StatelessWidget {
  const DaylinePrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DaylineButton(
        label: label,
        expand: true,
        onPressed: onPressed,
      );
}

class DaylineOutlineButton extends StatelessWidget {
  const DaylineOutlineButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DaylineButton(
        label: label,
        expand: true,
        variant: DaylineButtonVariant.outline,
        onPressed: onPressed,
      );
}

class DaylineCloseDialogButton extends StatelessWidget {
  const DaylineCloseDialogButton({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DaylineOutlineButton(
        label: label,
        onPressed: () => Navigator.of(context).maybePop(),
      );
}

class DaylineChevron extends StatelessWidget {
  const DaylineChevron({super.key, this.color = DaylineColors.muted});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      DaylineIcon(DaylineIcons.chevronRight, size: 18, color: color);
}
