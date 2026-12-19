import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Circular Dayline avatar with initials fallback.
class DaylineAvatar extends StatelessWidget {
  const DaylineAvatar({
    super.key,
    this.name,
    this.imageUrl,
    this.size = 40,
    this.semanticLabel,
  });

  final String? name;
  final String? imageUrl;
  final double size;
  final String? semanticLabel;

  String get _initials {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return '?';
    final parts =
        trimmed.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
        .toUpperCase();
  }

  Widget _fallback() {
    final hasName = name != null && name!.trim().isNotEmpty;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DaylineColors.selectedTint,
        shape: BoxShape.circle,
        border: Border.all(color: DaylineColors.border),
      ),
      child: hasName
          ? Text(
              _initials,
              style: DaylineTypography.label.copyWith(
                color: DaylineColors.heading,
                fontSize: size * 0.36,
                height: 1,
              ),
            )
          : DaylineIcon(
              DaylineIcons.user,
              size: size * 0.5,
              color: DaylineColors.heading,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = semanticLabel ?? name ?? context.l10n.avatar;
    final Widget content;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      content = ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          // Decode at display size; Flutter's image cache keeps it in memory.
          cacheWidth: (size * 3).round(),
          cacheHeight: (size * 3).round(),
          errorBuilder: (context, error, stackTrace) => _fallback(),
        ),
      );
    } else {
      content = _fallback();
    }
    return Semantics(label: label, image: true, child: content);
  }
}
