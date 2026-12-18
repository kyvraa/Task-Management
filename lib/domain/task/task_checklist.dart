import 'package:equatable/equatable.dart';

/// A single checklist entry inside a task.
///
/// A required item gates completion: a task cannot move to `Done` while any
/// required item is still open. Optional items are advisory only.
class ChecklistItem extends Equatable {
  /// Stable identity used to toggle an item without relying on its position.
  final String id;

  /// Display text.
  final String title;

  /// Whether the item has been checked off.
  final bool done;

  /// Whether this item blocks completion.
  final bool required;

  const ChecklistItem({
    required this.id,
    required this.title,
    this.done = false,
    this.required = false,
  });

  /// Returns a copy with the requested fields replaced.
  ChecklistItem copyWith({String? id, String? title, bool? done, bool? required}) =>
      ChecklistItem(
        id: id ?? this.id,
        title: title ?? this.title,
        done: done ?? this.done,
        required: required ?? this.required,
      );

  /// Marks this item complete or open.
  ChecklistItem toggle([bool? done]) => copyWith(done: done ?? !this.done);

  /// Decodes a stored checklist item, defaulting missing fields.
  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        done: json['done'] == true,
        required: json['required'] == true,
      );

  /// Encodes this item for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'required': required,
      };

  @override
  List<Object?> get props => [id, title, done, required];
}

/// Whether every required item is complete.
///
/// An empty checklist is satisfied, so tasks without a checklist are never
/// gated by this rule.
bool checklistSatisfied(Iterable<ChecklistItem> items) =>
    items.where((item) => item.required).every((item) => item.done);

/// The required items that still block completion.
List<ChecklistItem> openRequiredItems(Iterable<ChecklistItem> items) =>
    items.where((item) => item.required && !item.done).toList(growable: false);

/// Toggles one checklist item by [id], leaving unknown IDs unchanged.
List<ChecklistItem> toggleChecklistItem(
  Iterable<ChecklistItem> items,
  String id, [
  bool? done,
]) =>
    [
      for (final item in items)
        if (item.id == id) item.toggle(done) else item,
    ];
