part of 'core_widgets.dart';

/// Surface panel with the Dayline card radius and subtle border.
class CorePanel extends StatelessWidget {
  const CorePanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.backgroundColor = DaylineColors.surface,
    this.borderColor = DaylineColors.border,
    this.radius = DaylineRadius.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color backgroundColor;
  final Color borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor),
        ),
        child: child,
      ),
    );
  }
}

/// Compact metric card used by Today and Insights summaries.
class CoreSummaryMetric extends StatelessWidget {
  const CoreSummaryMetric({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    this.backgroundColor = DaylineColors.surface,
    this.borderColor = DaylineColors.inkLine,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: DaylineTypography.section.copyWith(color: valueColor),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: DaylineTypography.meta.copyWith(
              fontSize: 11,
              height: 15 / 11,
              color: DaylineColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer placeholders for a loading task screen.
class CoreLoadingList extends StatelessWidget {
  const CoreLoadingList({
    super.key,
    this.kind = DaylineShimmerKind.today,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
  });

  final DaylineShimmerKind kind;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      DaylineShimmerScreen(kind: kind, padding: padding);
}

/// Centered error state with the offline illustration and retry action.
class CoreErrorState extends StatelessWidget {
  const CoreErrorState({
    super.key,
    this.title,
    this.description,
    this.onRetry,
    this.retryLabel,
  });

  final String? title;
  final String? description;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/illustrations/offline-cloud.svg',
              width: 170,
              height: 134,
              semanticsLabel: context.l10n.connectionLost,
            ),
            const SizedBox(height: 16),
            Text(
              title ?? context.l10n.couldnTLoadTasks,
              textAlign: TextAlign.center,
              style: DaylineTypography.title.copyWith(
                color: DaylineColors.heading,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description ??
                  context.l10n.connectionLostUnsyncedTasksStaySaved,
              textAlign: TextAlign.center,
              style: DaylineTypography.body.copyWith(
                color: DaylineColors.muted,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              DaylineButton(
                label: retryLabel ?? context.l10n.tryAgain,
                expand: true,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Centered empty state using the shared illustration and title styling.
class CoreEmptyState extends StatelessWidget {
  const CoreEmptyState({
    super.key,
    required this.title,
    this.description,
    this.action,
    this.icon,
    this.illustration,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 32),
  });

  final String title;
  final String? description;
  final Widget? action;
  final IconData? icon;
  final Widget? illustration;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final visual = illustration ??
        (icon != null
            ? DaylineIconBox(icon: icon!, size: 64, iconSize: 30)
            : SvgPicture.asset(
                'assets/illustrations/offline-cloud.svg',
                width: 170,
                height: 134,
                semanticsLabel: title,
              ));
    return Center(
      child: Padding(
        padding: padding,
        child: DaylineEmptyState(
          title: title,
          description: description,
          illustration: visual,
          action: action,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
