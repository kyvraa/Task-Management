// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_entities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskEntities {
  bool get doing;
  Quadrant get quadrant;
  bool get complete;
  Priority get priority;
  String? get id;
  TaskData get task;
  TaskMetadata get metadata;

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TaskEntitiesCopyWith<TaskEntities> get copyWith =>
      _$TaskEntitiesCopyWithImpl<TaskEntities>(
          this as TaskEntities, _$identity);

  /// Serializes this TaskEntities to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TaskEntities &&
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

  @override
  String toString() {
    return 'TaskEntities(doing: $doing, quadrant: $quadrant, complete: $complete, priority: $priority, id: $id, task: $task, metadata: $metadata)';
  }
}

/// @nodoc
abstract mixin class $TaskEntitiesCopyWith<$Res> {
  factory $TaskEntitiesCopyWith(
          TaskEntities value, $Res Function(TaskEntities) _then) =
      _$TaskEntitiesCopyWithImpl;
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
class _$TaskEntitiesCopyWithImpl<$Res> implements $TaskEntitiesCopyWith<$Res> {
  _$TaskEntitiesCopyWithImpl(this._self, this._then);

  final TaskEntities _self;
  final $Res Function(TaskEntities) _then;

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
    return _then(_self.copyWith(
      doing: null == doing
          ? _self.doing
          : doing // ignore: cast_nullable_to_non_nullable
              as bool,
      quadrant: null == quadrant
          ? _self.quadrant
          : quadrant // ignore: cast_nullable_to_non_nullable
              as Quadrant,
      complete: null == complete
          ? _self.complete
          : complete // ignore: cast_nullable_to_non_nullable
              as bool,
      priority: null == priority
          ? _self.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      id: freezed == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      task: null == task
          ? _self.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskData,
      metadata: null == metadata
          ? _self.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ));
  }

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaskDataCopyWith<$Res> get task {
    return $TaskDataCopyWith<$Res>(_self.task, (value) {
      return _then(_self.copyWith(task: value));
    });
  }
}

/// Adds pattern-matching-related methods to [TaskEntities].
extension TaskEntitiesPatterns on TaskEntities {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_TaskEntities value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskEntities() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_TaskEntities value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskEntities():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_TaskEntities value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskEntities() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            bool doing,
            Quadrant quadrant,
            bool complete,
            Priority priority,
            String? id,
            TaskData task,
            TaskMetadata metadata)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskEntities() when $default != null:
        return $default(_that.doing, _that.quadrant, _that.complete,
            _that.priority, _that.id, _that.task, _that.metadata);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(bool doing, Quadrant quadrant, bool complete,
            Priority priority, String? id, TaskData task, TaskMetadata metadata)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskEntities():
        return $default(_that.doing, _that.quadrant, _that.complete,
            _that.priority, _that.id, _that.task, _that.metadata);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            bool doing,
            Quadrant quadrant,
            bool complete,
            Priority priority,
            String? id,
            TaskData task,
            TaskMetadata metadata)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskEntities() when $default != null:
        return $default(_that.doing, _that.quadrant, _that.complete,
            _that.priority, _that.id, _that.task, _that.metadata);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TaskEntities extends TaskEntities {
  const _TaskEntities(
      {this.doing = false,
      this.quadrant = Quadrant.neither,
      this.complete = false,
      required this.priority,
      this.id,
      required this.task,
      this.metadata = const TaskMetadata()})
      : super._();
  factory _TaskEntities.fromJson(Map<String, dynamic> json) =>
      _$TaskEntitiesFromJson(json);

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

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TaskEntitiesCopyWith<_TaskEntities> get copyWith =>
      __$TaskEntitiesCopyWithImpl<_TaskEntities>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TaskEntitiesToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TaskEntities &&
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

  @override
  String toString() {
    return 'TaskEntities(doing: $doing, quadrant: $quadrant, complete: $complete, priority: $priority, id: $id, task: $task, metadata: $metadata)';
  }
}

/// @nodoc
abstract mixin class _$TaskEntitiesCopyWith<$Res>
    implements $TaskEntitiesCopyWith<$Res> {
  factory _$TaskEntitiesCopyWith(
          _TaskEntities value, $Res Function(_TaskEntities) _then) =
      __$TaskEntitiesCopyWithImpl;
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
class __$TaskEntitiesCopyWithImpl<$Res>
    implements _$TaskEntitiesCopyWith<$Res> {
  __$TaskEntitiesCopyWithImpl(this._self, this._then);

  final _TaskEntities _self;
  final $Res Function(_TaskEntities) _then;

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? doing = null,
    Object? quadrant = null,
    Object? complete = null,
    Object? priority = null,
    Object? id = freezed,
    Object? task = null,
    Object? metadata = null,
  }) {
    return _then(_TaskEntities(
      doing: null == doing
          ? _self.doing
          : doing // ignore: cast_nullable_to_non_nullable
              as bool,
      quadrant: null == quadrant
          ? _self.quadrant
          : quadrant // ignore: cast_nullable_to_non_nullable
              as Quadrant,
      complete: null == complete
          ? _self.complete
          : complete // ignore: cast_nullable_to_non_nullable
              as bool,
      priority: null == priority
          ? _self.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      id: freezed == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      task: null == task
          ? _self.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskData,
      metadata: null == metadata
          ? _self.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ));
  }

  /// Create a copy of TaskEntities
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaskDataCopyWith<$Res> get task {
    return $TaskDataCopyWith<$Res>(_self.task, (value) {
      return _then(_self.copyWith(task: value));
    });
  }
}

/// @nodoc
mixin _$TaskData {
  Recurrence? get recurrence;
  int? get monthlyDay;
  String get title;
  DateTime get dateTime;

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TaskDataCopyWith<TaskData> get copyWith =>
      _$TaskDataCopyWithImpl<TaskData>(this as TaskData, _$identity);

  /// Serializes this TaskData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TaskData &&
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

  @override
  String toString() {
    return 'TaskData(recurrence: $recurrence, monthlyDay: $monthlyDay, title: $title, dateTime: $dateTime)';
  }
}

/// @nodoc
abstract mixin class $TaskDataCopyWith<$Res> {
  factory $TaskDataCopyWith(TaskData value, $Res Function(TaskData) _then) =
      _$TaskDataCopyWithImpl;
  @useResult
  $Res call(
      {Recurrence? recurrence,
      int? monthlyDay,
      String title,
      DateTime dateTime});
}

/// @nodoc
class _$TaskDataCopyWithImpl<$Res> implements $TaskDataCopyWith<$Res> {
  _$TaskDataCopyWithImpl(this._self, this._then);

  final TaskData _self;
  final $Res Function(TaskData) _then;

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
    return _then(_self.copyWith(
      recurrence: freezed == recurrence
          ? _self.recurrence
          : recurrence // ignore: cast_nullable_to_non_nullable
              as Recurrence?,
      monthlyDay: freezed == monthlyDay
          ? _self.monthlyDay
          : monthlyDay // ignore: cast_nullable_to_non_nullable
              as int?,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _self.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// Adds pattern-matching-related methods to [TaskData].
extension TaskDataPatterns on TaskData {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_TaskData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskData() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_TaskData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskData():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_TaskData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskData() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(Recurrence? recurrence, int? monthlyDay, String title,
            DateTime dateTime)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskData() when $default != null:
        return $default(
            _that.recurrence, _that.monthlyDay, _that.title, _that.dateTime);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(Recurrence? recurrence, int? monthlyDay, String title,
            DateTime dateTime)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskData():
        return $default(
            _that.recurrence, _that.monthlyDay, _that.title, _that.dateTime);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(Recurrence? recurrence, int? monthlyDay, String title,
            DateTime dateTime)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskData() when $default != null:
        return $default(
            _that.recurrence, _that.monthlyDay, _that.title, _that.dateTime);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TaskData extends TaskData {
  const _TaskData(
      {this.recurrence,
      this.monthlyDay,
      required this.title,
      required this.dateTime})
      : super._();
  factory _TaskData.fromJson(Map<String, dynamic> json) =>
      _$TaskDataFromJson(json);

  @override
  final Recurrence? recurrence;
  @override
  final int? monthlyDay;
  @override
  final String title;
  @override
  final DateTime dateTime;

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TaskDataCopyWith<_TaskData> get copyWith =>
      __$TaskDataCopyWithImpl<_TaskData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TaskDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TaskData &&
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

  @override
  String toString() {
    return 'TaskData(recurrence: $recurrence, monthlyDay: $monthlyDay, title: $title, dateTime: $dateTime)';
  }
}

/// @nodoc
abstract mixin class _$TaskDataCopyWith<$Res>
    implements $TaskDataCopyWith<$Res> {
  factory _$TaskDataCopyWith(_TaskData value, $Res Function(_TaskData) _then) =
      __$TaskDataCopyWithImpl;
  @override
  @useResult
  $Res call(
      {Recurrence? recurrence,
      int? monthlyDay,
      String title,
      DateTime dateTime});
}

/// @nodoc
class __$TaskDataCopyWithImpl<$Res> implements _$TaskDataCopyWith<$Res> {
  __$TaskDataCopyWithImpl(this._self, this._then);

  final _TaskData _self;
  final $Res Function(_TaskData) _then;

  /// Create a copy of TaskData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? recurrence = freezed,
    Object? monthlyDay = freezed,
    Object? title = null,
    Object? dateTime = null,
  }) {
    return _then(_TaskData(
      recurrence: freezed == recurrence
          ? _self.recurrence
          : recurrence // ignore: cast_nullable_to_non_nullable
              as Recurrence?,
      monthlyDay: freezed == monthlyDay
          ? _self.monthlyDay
          : monthlyDay // ignore: cast_nullable_to_non_nullable
              as int?,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _self.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

// dart format on
