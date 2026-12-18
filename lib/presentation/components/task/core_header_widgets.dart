part of 'core_widgets.dart';

/// Square 48 dp icon button used by Dayline app bars and headers.
class DaylineSquareIconButton extends StatelessWidget {
  const DaylineSquareIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.tooltip,
    this.radius = 12,
    this.borderColor = DaylineColors.border,
    this.backgroundColor = DaylineColors.surface,
    this.iconColor = DaylineColors.text,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? label;
  final String? tooltip;
  final double radius;
  final Color borderColor;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final semantics = label ?? tooltip ?? '';
    final button = Semantics(
      button: true,
      enabled: onPressed != null,
      label: semantics,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: DaylineSpacing.touchTarget,
            height: DaylineSpacing.touchTarget,
            child: DaylineIcon(icon, size: 22, color: iconColor),
          ),
        ),
      ),
    );
    return tooltip == null
        ? button
        : Tooltip(message: tooltip!, child: button);
  }
}

/// Search action with the shared Dayline square box.
class CoreSearchButton extends StatelessWidget {
  const CoreSearchButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DaylineSquareIconButton(
        icon: DaylineIcons.search,
        label: context.l10n.searchTasks,
        tooltip: context.l10n.searchTasks,
        onPressed: onPressed ?? () => context.push('/search'),
      );
}

/// Account avatar that opens the auth or guest account popper.
class CoreAccountButton extends StatelessWidget {
  const CoreAccountButton({super.key});

  @override
  Widget build(BuildContext context) => const DaylineAccountMenuButton();
}

/// Menu action that opens the core navigation sheet.
class CoreMenuButton extends StatelessWidget {
  const CoreMenuButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DaylineSquareIconButton(
        icon: DaylineIcons.list,
        label: context.l10n.openMenu,
        tooltip: context.l10n.openMenu,
        radius: 14,
        onPressed: onPressed ?? () => showCoreMenu(context),
      );
}

/// Large root-screen header with subtitle above the display title.
class CoreRootHeader extends StatelessWidget {
  const CoreRootHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 12),
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subtitle != null) ...[
                  Text(
                    subtitle!,
                    style: DaylineTypography.meta.copyWith(
                      color: DaylineColors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  title,
                  style: DaylineTypography.display.copyWith(
                    color: DaylineColors.heading,
                  ),
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  actions[i],
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact app bar with a square back control and optional actions.
class CoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CoreAppBar({
    super.key,
    this.title,
    this.showBack = true,
    this.onBack,
    this.actions = const <Widget>[],
    this.bottom,
  });

  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(56 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return DaylineAppBar(
      automaticallyImplyLeading: false,
      leading: showBack
          ? Center(
              child: DaylineSquareIconButton(
                icon: DaylineIcons.arrowLeft,
                label: context.l10n.back,
                tooltip: context.l10n.back,
                radius: 16,
                onPressed: onBack ??
                    () {
                      if (navigator.canPop()) {
                        navigator.pop();
                      } else {
                        context.go('/homepage');
                      }
                    },
              ),
            )
          : null,
      title: title == null
          ? null
          : Text(
              title!,
              style: DaylineTypography.section.copyWith(
                color: DaylineColors.text,
              ),
            ),
      actions: actions.isEmpty
          ? null
          : [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      actions[i],
                    ],
                  ],
                ),
              ),
            ],
      bottom: bottom,
    );
  }
}

/// Shows an offline or pending-sync banner from the active account session.
class CoreSyncBanner extends StatelessWidget {
  const CoreSyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AccountSessionScope.service?.current;
    if (session == null) return const SizedBox.shrink();
    return StreamBuilder<String>(
      stream: session.statusChanges,
      initialData: session.status,
      builder: (context, snapshot) {
        final status = (snapshot.data ?? session.status).toLowerCase();
        final pending = status.contains('pending');
        final offline = status.contains('offline') || status.contains('cache');
        if (!pending && !offline) return const SizedBox.shrink();
        final message = pending
            ? context.l10n.pendingSyncChangesSavedOnThis
            : context.l10n.offlineChangesSavedOnThisDevice;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DaylineBanner(message: message),
        );
      },
    );
  }
}

/// Section unit that keeps the heading and content together.
class CoreSection extends StatelessWidget {
  const CoreSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.only(bottom: 16),
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DaylineSectionHeading(title: title, trailing: trailing),
          const SizedBox(height: DaylineSpacing.sectionGap),
          child,
        ],
      ),
    );
  }
}
