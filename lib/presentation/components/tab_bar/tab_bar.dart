import 'package:flutter/material.dart';
import 'package:task_management/presentation/components/icon/icon.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/font/font.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// One destination in [DaylineTabBar].
class DaylineTabItem {
  const DaylineTabItem({
    required this.icon,
    required this.label,
    this.badgeCount,
  });

  final IconData icon;
  final String label;
  final int? badgeCount;
}

/// Bottom tab bar. The selected destination is a bold label with a centered
/// pink dot and no background box; badges sit next to the icon.
class DaylineTabBar extends StatelessWidget {
  const DaylineTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.height = 84,
    this.scrollable = false,
    this.backgroundColor = Colors.transparent,
  });

  final List<DaylineTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double height;
  final bool scrollable;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final button = _DaylineTabButton(
        item: items[i],
        selected: i == selectedIndex,
        onTap: () => onSelected(i),
      );
      children.add(
        scrollable
            ? SizedBox(width: 72, child: button)
            : Expanded(child: button),
      );
    }

    final row = Row(
      mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );

    final content = scrollable
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: row,
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: row,
          );

    return Material(
      color: backgroundColor,
      child: SizedBox(
        height: height,
        child: Center(child: content),
      ),
    );
  }
}

class _DaylineTabButton extends StatelessWidget {
  const _DaylineTabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final DaylineTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? DaylineColors.heading : DaylineColors.muted;
    final badgeCount = item.badgeCount ?? 0;
    final badgeLabel = badgeCount > 99 ? '99+' : '$badgeCount';

    return Semantics(
      button: true,
      selected: selected,
      label: badgeCount > 0 ? context.l10n.newLabel((item.label).toString(), context.l10n.formatNumber(badgeCount)) : item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    DaylineIcon(item.icon, size: 24, color: color),
                    if (badgeCount > 0)
                      Positioned(
                        top: -4,
                        right: -10,
                        child: Container(
                          height: 16,
                          constraints: const BoxConstraints(minWidth: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: DaylineColors.accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badgeLabel,
                            style: DaylineTypography.meta.copyWith(
                              fontSize: 9,
                              height: 1,
                              fontWeight: FontWeight.w700,
                              color: DaylineColors.surface,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DaylineTypography.meta.copyWith(
                    fontSize: 11,
                    height: 15 / 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? DaylineColors.accent
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
