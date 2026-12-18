// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TaskModels _$TaskModelsFromJson(Map<String, dynamic> json) {
  return _TaskModels.fromJson(json);
}

/// @nodoc
mixin _$TaskModels {
  bool get doing => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: Quadrant.neither)
  Quadrant get quadrant => throw _privateConstructorUsedError;
  bool get complete => throw _privateConstructorUsedError;
  String? get id => throw _privateConstructorUsedError;
  @JsonKey(unknownEnumValue: Priority.low)
  Priority get priority => throw _privateConstructorUsedError;
  TaskModelsData get task => throw _privateConstructorUsedError;
  TaskMetadata get metadata => throw _privateConstructorUsedError;

  /// Serializes this TaskModels to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskModelsCopyWith<TaskModels> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskModelsCopyWith<$Res> {
  factory $TaskModelsCopyWith(
          TaskModels value, $Res Function(TaskModels) then) =
      _$TaskModelsCopyWithImpl<$Res, TaskModels>;
  @useResult
  $Res call(
      {bool doing,
      @JsonKey(unknownEnumValue: Quadrant.neither) Quadrant quadrant,
      bool complete,
      String? id,
      @JsonKey(unknownEnumValue: Priority.low) Priority priority,
      TaskModelsData task,
      TaskMetadata metadata});

  $TaskModelsDataCopyWith<$Res> get task;
}

/// @nodoc
class _$TaskModelsCopyWithImpl<$Res, $Val extends TaskModels>
    implements $TaskModelsCopyWith<$Res> {
  _$TaskModelsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? doing = null,
    Object? quadrant = null,
    Object? complete = null,
    Object? id = freezed,
    Object? priority = null,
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
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      task: null == task
          ? _value.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskModelsData,
      metadata: null == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ) as $Val);
  }

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaskModelsDataCopyWith<$Res> get task {
    return $TaskModelsDataCopyWith<$Res>(_value.task, (value) {
      return _then(_value.copyWith(task: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TaskModelsImplCopyWith<$Res>
    implements $TaskModelsCopyWith<$Res> {
  factory _$$TaskModelsImplCopyWith(
          _$TaskModelsImpl value, $Res Function(_$TaskModelsImpl) then) =
      __$$TaskModelsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool doing,
      @JsonKey(unknownEnumValue: Quadrant.neither) Quadrant quadrant,
      bool complete,
      String? id,
      @JsonKey(unknownEnumValue: Priority.low) Priority priority,
      TaskModelsData task,
      TaskMetadata metadata});

  @override
  $TaskModelsDataCopyWith<$Res> get task;
}

/// @nodoc
class __$$TaskModelsImplCopyWithImpl<$Res>
    extends _$TaskModelsCopyWithImpl<$Res, _$TaskModelsImpl>
    implements _$$TaskModelsImplCopyWith<$Res> {
  __$$TaskModelsImplCopyWithImpl(
      _$TaskModelsImpl _value, $Res Function(_$TaskModelsImpl) _then)
      : super(_value, _then);

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? doing = null,
    Object? quadrant = null,
    Object? complete = null,
    Object? id = freezed,
    Object? priority = null,
    Object? task = null,
    Object? metadata = null,
  }) {
    return _then(_$TaskModelsImpl(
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
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      task: null == task
          ? _value.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskModelsData,
      metadata: null == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskModelsImpl extends _TaskModels {
  const _$TaskModelsImpl(
      {this.doing = false,
      @JsonKey(unknownEnumValue: Quadrant.neither)
      this.quadrant = Quadrant.neither,
      this.complete = false,
      this.id,
      @JsonKey(unknownEnumValue: Priority.low) this.priority = Priority.low,
      required this.task,
      this.metadata = const TaskMetadata()})
      : super._();

  factory _$TaskModelsImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskModelsImplFromJson(json);

  @override
  @JsonKey()
  final bool doing;
  @override
  @JsonKey(unknownEnumValue: Quadrant.neither)
  final Quadrant quadrant;
  @override
  @JsonKey()
  final bool complete;
  @override
  final String? id;
  @override
  @JsonKey(unknownEnumValue: Priority.low)
  final Priority priority;
  @override
  final TaskModelsData task;
  @override
  @JsonKey()
  final TaskMetadata metadata;

  @override
  String toString() {
    return 'TaskModels(doing: $doing, quadrant: $quadrant, complete: $complete, id: $id, priority: $priority, task: $task, metadata: $metadata)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskModelsImpl &&
            (identical(other.doing, doing) || other.doing == doing) &&
            (identical(other.quadrant, quadrant) ||
                other.quadrant == quadrant) &&
            (identical(other.complete, complete) ||
                other.complete == complete) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.task, task) || other.task == task) &&
            (identical(other.metadata, metadata) ||
                other.metadata == metadata));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, doing, quadrant, complete, id, priority, task, metadata);

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskModelsImplCopyWith<_$TaskModelsImpl> get copyWith =>
      __$$TaskModelsImplCopyWithImpl<_$TaskModelsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskModelsImplToJson(
      this,
    );
  }
}

abstract class _TaskModels extends TaskModels {
  const factory _TaskModels(
      {final bool doing,
      @JsonKey(unknownEnumValue: Quadrant.neither) final Quadrant quadrant,
      final bool complete,
      final String? id,
      @JsonKey(unknownEnumValue: Priority.low) final Priority priority,
      required final TaskModelsData task,
      final TaskMetadata metadata}) = _$TaskModelsImpl;
  const _TaskModels._() : super._();

  factory _TaskModels.fromJson(Map<String, dynamic> json) =
      _$TaskModelsImpl.fromJson;

  @override
  bool get doing;
  @override
  @JsonKey(unknownEnumValue: Quadrant.neither)
  Quadrant get quadrant;
  @override
  bool get complete;
  @override
  String? get id;
  @override
  @JsonKey(unknownEnumValue: Priority.low)
  Priority get priority;
  @override
  TaskModelsData get task;
  @override
  TaskMetadata get metadata;

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskModelsImplCopyWith<_$TaskModelsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskModelsData _$TaskModelsDataFromJson(Map<String, dynamic> json) {
  return _TaskModelsData.fromJson(json);
}

/// @nodoc
mixin _$TaskModelsData {
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  Recurrence? get recurrence => throw _privateConstructorUsedError;
  int? get monthlyDay => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
  DateTime get dateTime => throw _privateConstructorUsedError;

  /// Serializes this TaskModelsData to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskModelsData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskModelsDataCopyWith<TaskModelsData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskModelsDataCopyWith<$Res> {
  factory $TaskModelsDataCopyWith(
          TaskModelsData value, $Res Function(TaskModelsData) then) =
      _$TaskModelsDataCopyWithImpl<$Res, TaskModelsData>;
  @useResult
  $Res call(
      {@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
      Recurrence? recurrence,
      int? monthlyDay,
      String title,
      @JsonKey(fromJson: _decodeDate, toJson: _encodeDate) DateTime dateTime});
}

/// @nodoc
class _$TaskModelsDataCopyWithImpl<$Res, $Val extends TaskModelsData>
    implements $TaskModelsDataCopyWith<$Res> {
  _$TaskModelsDataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskModelsData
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
abstract class _$$TaskModelsDataImplCopyWith<$Res>
    implements $TaskModelsDataCopyWith<$Res> {
  factory _$$TaskModelsDataImplCopyWith(_$TaskModelsDataImpl value,
          $Res Function(_$TaskModelsDataImpl) then) =
      __$$TaskModelsDataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
      Recurrence? recurrence,
      int? monthlyDay,
      String title,
      @JsonKey(fromJson: _decodeDate, toJson: _encodeDate) DateTime dateTime});
}

/// @nodoc
class __$$TaskModelsDataImplCopyWithImpl<$Res>
    extends _$TaskModelsDataCopyWithImpl<$Res, _$TaskModelsDataImpl>
    implements _$$TaskModelsDataImplCopyWith<$Res> {
  __$$TaskModelsDataImplCopyWithImpl(
      _$TaskModelsDataImpl _value, $Res Function(_$TaskModelsDataImpl) _then)
      : super(_value, _then);

  /// Create a copy of TaskModelsData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recurrence = freezed,
    Object? monthlyDay = freezed,
    Object? title = null,
    Object? dateTime = null,
  }) {
    return _then(_$TaskModelsDataImpl(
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
class _$TaskModelsDataImpl extends _TaskModelsData {
  const _$TaskModelsDataImpl(
      {@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
      this.recurrence,
      this.monthlyDay,
      this.title = '',
      @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
      required this.dateTime})
      : super._();

  factory _$TaskModelsDataImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskModelsDataImplFromJson(json);

  @override
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final Recurrence? recurrence;
  @override
  final int? monthlyDay;
  @override
  @JsonKey()
  final String title;
  @override
  @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
  final DateTime dateTime;

  @override
  String toString() {
    return 'TaskModelsData(recurrence: $recurrence, monthlyDay: $monthlyDay, title: $title, dateTime: $dateTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskModelsDataImpl &&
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

  /// Create a copy of TaskModelsData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskModelsDataImplCopyWith<_$TaskModelsDataImpl> get copyWith =>
      __$$TaskModelsDataImplCopyWithImpl<_$TaskModelsDataImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskModelsDataImplToJson(
      this,
    );
  }
}

abstract class _TaskModelsData extends TaskModelsData {
  const factory _TaskModelsData(
      {@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
      final Recurrence? recurrence,
      final int? monthlyDay,
      final String title,
      @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
      required final DateTime dateTime}) = _$TaskModelsDataImpl;
  const _TaskModelsData._() : super._();

  factory _TaskModelsData.fromJson(Map<String, dynamic> json) =
      _$TaskModelsDataImpl.fromJson;

  @override
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  Recurrence? get recurrence;
  @override
  int? get monthlyDay;
  @override
  String get title;
  @override
  @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
  DateTime get dateTime;

  /// Create a copy of TaskModelsData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskModelsDataImplCopyWith<_$TaskModelsDataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
