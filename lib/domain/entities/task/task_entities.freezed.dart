// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TaskEntities _$TaskEntitiesFromJson(Map<String, dynamic> json) {
  return _TaskEntities.fromJson(json);
}

/// @nodoc
mixin _$TaskEntities {
  bool get doing => throw _privateConstructorUsedError;
  Quadrant get quadrant => throw _privateConstructorUsedError;
  bool get complete => throw _privateConstructorUsedError;
  Priority get priority => throw _privateConstructorUsedError;
  String? get id => throw _privateConstructorUsedError;
  TaskData get task => throw _privateConstructorUsedError;
  TaskMetadata get metadata => throw _privateConstructorUsedError;

  /// Serializes this TaskEntities to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskEntitiesCopyWith<TaskEntities> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskEntitiesCopyWith<$Res> {
  factory $TaskEntitiesCopyWith(
          TaskEntities value, $Res Function(TaskEntities) then) =
      _$TaskEntitiesCopyWithImpl<$Res, TaskEntities>;
  @useResult
  $Res call(
      {bool doing,
      Quadrant quadrant,
      bool complete,
      Priority priority,
      String? id,
      TaskData task,
      TaskMetadata metadata});

  $TaskDataCopyWith<$Res> get task;
}

/// @nodoc
class _$TaskEntitiesCopyWithImpl<$Res, $Val extends TaskEntities>
    implements $TaskEntitiesCopyWith<$Res> {
  _$TaskEntitiesCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? doing = null,
    Object? quadrant = null,
    Object? complete = null,
    Object? priority = null,
    Object? id = freezed,
    Object? task = null,
    Object? metadata = null,
  }) {
    return _then(_value.copyWith(
      doing: null == doing
          ? _value.doing
          : doing // ignore: cast_nullable_to_non_nullable
              as bool,
      quadrant: null == quadrant
          ? _value.quadrant
          : quadrant // ignore: cast_nullable_to_non_nullable
              as Quadrant,
      complete: null == complete
          ? _value.complete
          : complete // ignore: cast_nullable_to_non_nullable
              as bool,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      task: null == task
          ? _value.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskData,
      metadata: null == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ) as $Val);
  }

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaskDataCopyWith<$Res> get task {
    return $TaskDataCopyWith<$Res>(_value.task, (value) {
      return _then(_value.copyWith(task: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TaskEntitiesImplCopyWith<$Res>
    implements $TaskEntitiesCopyWith<$Res> {
  factory _$$TaskEntitiesImplCopyWith(
          _$TaskEntitiesImpl value, $Res Function(_$TaskEntitiesImpl) then) =
      __$$TaskEntitiesImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool doing,
      Quadrant quadrant,
      bool complete,
      Priority priority,
      String? id,
      TaskData task,
      TaskMetadata metadata});

  @override
  $TaskDataCopyWith<$Res> get task;
}

/// @nodoc
class __$$TaskEntitiesImplCopyWithImpl<$Res>
    extends _$TaskEntitiesCopyWithImpl<$Res, _$TaskEntitiesImpl>
    implements _$$TaskEntitiesImplCopyWith<$Res> {
  __$$TaskEntitiesImplCopyWithImpl(
      _$TaskEntitiesImpl _value, $Res Function(_$TaskEntitiesImpl) _then)
      : super(_value, _then);

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? doing = null,
    Object? quadrant = null,
    Object? complete = null,
    Object? priority = null,
    Object? id = freezed,
    Object? task = null,
    Object? metadata = null,
  }) {
    return _then(_$TaskEntitiesImpl(
      doing: null == doing
          ? _value.doing
          : doing // ignore: cast_nullable_to_non_nullable
              as bool,
      quadrant: null == quadrant
          ? _value.quadrant
          : quadrant // ignore: cast_nullable_to_non_nullable
              as Quadrant,
      complete: null == complete
          ? _value.complete
          : complete // ignore: cast_nullable_to_non_nullable
              as bool,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      task: null == task
          ? _value.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskData,
      metadata: null == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskEntitiesImpl extends _TaskEntities {
  const _$TaskEntitiesImpl(
      {this.doing = false,
      this.quadrant = Quadrant.neither,
      this.complete = false,
      required this.priority,
      this.id,
      required this.task,
      this.metadata = const TaskMetadata()})
      : super._();

  factory _$TaskEntitiesImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskEntitiesImplFromJson(json);

  @override
  @JsonKey()
  final bool doing;
  @override
  @JsonKey()
  final Quadrant quadrant;
  @override
  @JsonKey()
  final bool complete;
  @override
  final Priority priority;
  @override
  final String? id;
  @override
  final TaskData task;
  @override
  @JsonKey()
  final TaskMetadata metadata;

  @override
  String toString() {
    return 'TaskEntities(doing: $doing, quadrant: $quadrant, complete: $complete, priority: $priority, id: $id, task: $task, metadata: $metadata)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskEntitiesImpl &&
            (identical(other.doing, doing) || other.doing == doing) &&
            (identical(other.quadrant, quadrant) ||
                other.quadrant == quadrant) &&
            (identical(other.complete, complete) ||
                other.complete == complete) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.task, task) || other.task == task) &&
            (identical(other.metadata, metadata) ||
                other.metadata == metadata));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, doing, quadrant, complete, priority, id, task, metadata);

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskEntitiesImplCopyWith<_$TaskEntitiesImpl> get copyWith =>
      __$$TaskEntitiesImplCopyWithImpl<_$TaskEntitiesImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskEntitiesImplToJson(
      this,
    );
  }
}

abstract class _TaskEntities extends TaskEntities {
  const factory _TaskEntities(
      {final bool doing,
      final Quadrant quadrant,
      final bool complete,
      required final Priority priority,
      final String? id,
      required final TaskData task,
      final TaskMetadata metadata}) = _$TaskEntitiesImpl;
  const _TaskEntities._() : super._();

  factory _TaskEntities.fromJson(Map<String, dynamic> json) =
      _$TaskEntitiesImpl.fromJson;

  @override
  bool get doing;
  @override
  Quadrant get quadrant;
  @override
  bool get complete;
  @override
  Priority get priority;
  @override
  String? get id;
  @override
  TaskData get task;
  @override
  TaskMetadata get metadata;

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskEntitiesImplCopyWith<_$TaskEntitiesImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskData _$TaskDataFromJson(Map<String, dynamic> json) {
  return _TaskData.fromJson(json);
}

/// @nodoc
mixin _$TaskData {
  Recurrence? get recurrence => throw _privateConstructorUsedError;
  int? get monthlyDay => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get dateTime => throw _privateConstructorUsedError;

  /// Serializes this TaskData to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskDataCopyWith<TaskData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskDataCopyWith<$Res> {
  factory $TaskDataCopyWith(TaskData value, $Res Function(TaskData) then) =
      _$TaskDataCopyWithImpl<$Res, TaskData>;
  @useResult
  $Res call(
      {Recurrence? recurrence,
      int? monthlyDay,
      String title,
      DateTime dateTime});
}

/// @nodoc
class _$TaskDataCopyWithImpl<$Res, $Val extends TaskData>
    implements $TaskDataCopyWith<$Res> {
  _$TaskDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recurrence = freezed,
    Object? monthlyDay = freezed,
    Object? title = null,
    Object? dateTime = null,
  }) {
    return _then(_value.copyWith(
      recurrence: freezed == recurrence
          ? _value.recurrence
          : recurrence // ignore: cast_nullable_to_non_nullable
              as Recurrence?,
      monthlyDay: freezed == monthlyDay
          ? _value.monthlyDay
          : monthlyDay // ignore: cast_nullable_to_non_nullable
              as int?,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _value.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TaskDataImplCopyWith<$Res>
    implements $TaskDataCopyWith<$Res> {
  factory _$$TaskDataImplCopyWith(
          _$TaskDataImpl value, $Res Function(_$TaskDataImpl) then) =
      __$$TaskDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {Recurrence? recurrence,
      int? monthlyDay,
      String title,
      DateTime dateTime});
}

/// @nodoc
class __$$TaskDataImplCopyWithImpl<$Res>
    extends _$TaskDataCopyWithImpl<$Res, _$TaskDataImpl>
    implements _$$TaskDataImplCopyWith<$Res> {
  __$$TaskDataImplCopyWithImpl(
      _$TaskDataImpl _value, $Res Function(_$TaskDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recurrence = freezed,
    Object? monthlyDay = freezed,
    Object? title = null,
    Object? dateTime = null,
  }) {
    return _then(_$TaskDataImpl(
      recurrence: freezed == recurrence
          ? _value.recurrence
          : recurrence // ignore: cast_nullable_to_non_nullable
              as Recurrence?,
      monthlyDay: freezed == monthlyDay
          ? _value.monthlyDay
          : monthlyDay // ignore: cast_nullable_to_non_nullable
              as int?,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _value.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskDataImpl extends _TaskData {
  const _$TaskDataImpl(
      {this.recurrence,
      this.monthlyDay,
      required this.title,
      required this.dateTime})
      : super._();

  factory _$TaskDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskDataImplFromJson(json);

  @override
  final Recurrence? recurrence;
  @override
  final int? monthlyDay;
  @override
  final String title;
  @override
  final DateTime dateTime;

  @override
  String toString() {
    return 'TaskData(recurrence: $recurrence, monthlyDay: $monthlyDay, title: $title, dateTime: $dateTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskDataImpl &&
            (identical(other.recurrence, recurrence) ||
                other.recurrence == recurrence) &&
            (identical(other.monthlyDay, monthlyDay) ||
                other.monthlyDay == monthlyDay) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.dateTime, dateTime) ||
                other.dateTime == dateTime));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, recurrence, monthlyDay, title, dateTime);

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskDataImplCopyWith<_$TaskDataImpl> get copyWith =>
      __$$TaskDataImplCopyWithImpl<_$TaskDataImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskDataImplToJson(
      this,
    );
  }
}

abstract class _TaskData extends TaskData {
  const factory _TaskData(
      {final Recurrence? recurrence,
      final int? monthlyDay,
      required final String title,
      required final DateTime dateTime}) = _$TaskDataImpl;
  const _TaskData._() : super._();

  factory _TaskData.fromJson(Map<String, dynamic> json) =
      _$TaskDataImpl.fromJson;

  @override
  Recurrence? get recurrence;
  @override
  int? get monthlyDay;
  @override
  String get title;
  @override
  DateTime get dateTime;

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskDataImplCopyWith<_$TaskDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
