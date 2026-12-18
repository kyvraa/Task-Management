import 'package:flutter/material.dart';
import 'package:task_management/presentation/components/shimmer/shimmer.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';
import 'package:task_management/l10n/l10n_extension.dart';

/// Named loading skeletons from the Dayline Shimmer page.
enum DaylineShimmerKind {
  today,
  inbox,
  calendar,
  projects,
  upcoming,
  insights,
  taskDetail,
  projectDetail,
  search,
  workspaceProject,
  templateProject,
  members,
  activity,
  profile,
  settings,
  trash,
}

/// Scrollable page skeleton built from the shared Flow 1 shimmer primitives.
class DaylineShimmerScreen extends StatelessWidget {
  const DaylineShimmerScreen({
    super.key,
    required this.kind,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 104),
  });

  final DaylineShimmerKind kind;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _blocks(),
        ),
      ),
    );
  }

  List<Widget> _blocks() => switch (kind) {
        DaylineShimmerKind.today => _today(),
        DaylineShimmerKind.inbox => _inbox(),
        DaylineShimmerKind.calendar => _calendar(),
        DaylineShimmerKind.projects => _projects(),
        DaylineShimmerKind.upcoming => _upcoming(),
        DaylineShimmerKind.insights => _insights(),
        DaylineShimmerKind.taskDetail => _detail(task: true),
        DaylineShimmerKind.projectDetail => _detail(task: false),
        DaylineShimmerKind.search => _search(),
        DaylineShimmerKind.workspaceProject => _workspaceProject(),
        DaylineShimmerKind.templateProject => _templateProject(),
        DaylineShimmerKind.members => _members(),
        DaylineShimmerKind.activity => _activity(),
        DaylineShimmerKind.profile => _profile(),
        DaylineShimmerKind.settings => _settings(),
        DaylineShimmerKind.trash => _trash(),
      };

  Widget _line({double width = double.infinity, double height = 12}) =>
      DaylineShimmerLine(width: width, height: height);

  Widget _heading({double width = 132}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: DaylineShimmerLine(width: width, height: 17),
        ),
      );

  Widget _row({
    double avatar = 16,
    double titleWidth = 160,
    EdgeInsetsDirectional? padding,
  }) {
    return Padding(
      padding: padding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (avatar > 0) ...[
            DaylineShimmerCircle(size: 36),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: DaylineShimmerLine(width: titleWidth, height: 13),
                ),
                const SizedBox(height: 8),
                _line(width: titleWidth * 0.72, height: 10),
              ],
            ),
          ),
          if (avatar > 0) ...[
            const SizedBox(width: 12),
            DaylineShimmerBox(
              width: 20,
              height: 20,
              borderRadius: BorderRadius.circular(DaylineRadius.chip),
            ),
          ],
        ],
      ),
    );
  }

  Widget _grouped({int rows = 3, double avatar = 16}) {
    final children = <Widget>[];
    for (var i = 0; i < rows; i++) {
      if (i > 0) {
        children.add(const Divider(
          height: 1,
          thickness: 1,
          indent: 16,
          endIndent: 16,
          color: DaylineColors.border,
        ));
      }
      children.add(_row(avatar: avatar, titleWidth: 140.0 + (i % 2) * 42));
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: DaylineColors.surface,
        borderRadius: BorderRadius.circular(DaylineRadius.card),
        border: Border.all(color: DaylineColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _summary([int count = 3]) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              const Expanded(child: DaylineShimmerCard(height: 68)),
            ],
          ],
        ),
      );

  Widget _chips() => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            DaylineShimmerChip(width: 92, height: 36),
            const SizedBox(width: 8),
            DaylineShimmerChip(width: 110, height: 36),
            const SizedBox(width: 8),
            DaylineShimmerChip(width: 72, height: 36),
          ],
        ),
      );

  List<Widget> _today() => [
        _summary(),
        _heading(width: 88),
        _grouped(rows: 3),
        const SizedBox(height: 16),
        _heading(width: 96),
        _grouped(rows: 2, avatar: 8),
      ];

  List<Widget> _inbox() => [
        _heading(width: 152),
        _grouped(rows: 4, avatar: 8),
        const SizedBox(height: 16),
        _heading(width: 112),
        _grouped(rows: 2, avatar: 8),
      ];

  List<Widget> _calendar() => [
        const DaylineShimmerCard(height: 64),
        const SizedBox(height: 16),
        Row(
          children: [
            DaylineShimmerCircle(size: 36),
            const SizedBox(width: 12),
            const Expanded(child: DaylineShimmerLine(width: 140, height: 16)),
            const SizedBox(width: 12),
            DaylineShimmerCircle(size: 36),
          ],
        ),
        const SizedBox(height: 12),
        _grouped(rows: 2, avatar: 0),
        const SizedBox(height: 16),
        _heading(width: 128),
        _grouped(rows: 3, avatar: 8),
      ];

  List<Widget> _projects() => [
        const DaylineShimmerCard(height: 64),
        const SizedBox(height: 12),
        _chips(),
        _heading(width: 132),
        _grouped(rows: 3),
        const SizedBox(height: 16),
        _heading(width: 96),
        _grouped(rows: 2),
      ];

  List<Widget> _upcoming() => [
        _heading(width: 140),
        _grouped(rows: 3, avatar: 8),
        const SizedBox(height: 16),
        _heading(width: 118),
        _grouped(rows: 2, avatar: 8),
      ];

  List<Widget> _insights() => [
        _chips(),
        _summary(),
        _heading(width: 148),
        const DaylineShimmerCard(height: 168),
        const SizedBox(height: 16),
        _heading(width: 126),
        _grouped(rows: 4, avatar: 0),
      ];

  List<Widget> _detail({required bool task}) => [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task) ...[
              DaylineShimmerBox(
                width: 24,
                height: 24,
                borderRadius: BorderRadius.circular(DaylineRadius.chip),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _line(width: 220, height: 24),
                  const SizedBox(height: 8),
                  _line(width: 148, height: 11),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!task) ...[
          const DaylineShimmerCard(height: 96),
          const SizedBox(height: 16),
        ],
        _heading(width: 104),
        _grouped(rows: task ? 5 : 4),
        if (!task) ...[
          const SizedBox(height: 16),
          _heading(width: 126),
          _grouped(rows: 3, avatar: 8),
        ],
      ];

  List<Widget> _search() => [
        const DaylineShimmerCard(height: 56),
        const SizedBox(height: 12),
        _chips(),
        const SizedBox(height: 4),
        _heading(width: 124),
        _grouped(rows: 4, avatar: 8),
      ];

  List<Widget> _workspaceProject() => [
        _line(width: 180, height: 24),
        const SizedBox(height: 8),
        _line(width: 112, height: 11),
        const SizedBox(height: 16),
        _chips(),
        _heading(width: 96),
        _grouped(rows: 3, avatar: 8),
        const SizedBox(height: 16),
        _heading(width: 114),
        _grouped(rows: 2, avatar: 8),
      ];

  List<Widget> _templateProject() => [
        _line(width: 190, height: 24),
        const SizedBox(height: 8),
        _line(width: 188, height: 11),
        const SizedBox(height: 16),
        _heading(width: 84),
        SizedBox(
          height: 116,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              DaylineShimmerCard(width: 190, height: 112),
              SizedBox(width: 12),
              DaylineShimmerCard(width: 190, height: 112),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _heading(width: 164),
        _grouped(rows: 3, avatar: 8),
        const SizedBox(height: 16),
        const DaylineShimmerCard(height: 52),
      ];

  List<Widget> _members() => [
        _line(width: 196, height: 24),
        const SizedBox(height: 8),
        _line(width: 168, height: 11),
        const SizedBox(height: 16),
        const DaylineShimmerCard(height: 52),
        const SizedBox(height: 16),
        _heading(width: 112),
        _grouped(rows: 4),
        const SizedBox(height: 16),
        _heading(width: 140),
        _grouped(rows: 2, avatar: 16),
      ];

  List<Widget> _activity() => [
        _heading(width: 112),
        _grouped(rows: 4),
        const SizedBox(height: 16),
        _heading(width: 92),
        _grouped(rows: 3),
      ];

  List<Widget> _profile() => [
        _line(width: 110, height: 31),
        const SizedBox(height: 8),
        _line(width: 92, height: 11),
        const SizedBox(height: 16),
        _heading(width: 88),
        _grouped(rows: 3),
        const SizedBox(height: 16),
        _heading(width: 96),
        _grouped(rows: 2),
        const SizedBox(height: 16),
        _heading(width: 120),
        _grouped(rows: 2),
      ];

  List<Widget> _settings() => [
        _line(width: 148, height: 31),
        const SizedBox(height: 16),
        _heading(width: 96),
        _grouped(rows: 6, avatar: 0),
      ];

  List<Widget> _trash() => [
        _line(width: 94, height: 24),
        const SizedBox(height: 8),
        _line(width: 220, height: 11),
        const SizedBox(height: 16),
        _heading(width: 108),
        _grouped(rows: 3),
        const SizedBox(height: 12),
        const DaylineShimmerCard(height: 52),
      ];
}
