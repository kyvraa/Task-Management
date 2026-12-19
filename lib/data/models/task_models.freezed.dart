// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskModels {
  bool get doing;
  @JsonKey(unknownEnumValue: Quadrant.neither)
  Quadrant get quadrant;
  bool get complete;
  String? get id;
  @JsonKey(unknownEnumValue: Priority.low)
  Priority get priority;
  TaskModelsData get task;
  TaskMetadata get metadata;

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TaskModelsCopyWith<TaskModels> get copyWith =>
      _$TaskModelsCopyWithImpl<TaskModels>(this as TaskModels, _$identity);

  /// Serializes this TaskModels to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TaskModels &&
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

  @override
  String toString() {
    return 'TaskModels(doing: $doing, quadrant: $quadrant, complete: $complete, id: $id, priority: $priority, task: $task, metadata: $metadata)';
  }
}

/// @nodoc
abstract mixin class $TaskModelsCopyWith<$Res> {
  factory $TaskModelsCopyWith(
          TaskModels value, $Res Function(TaskModels) _then) =
      _$TaskModelsCopyWithImpl;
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
class _$TaskModelsCopyWithImpl<$Res> implements $TaskModelsCopyWith<$Res> {
  _$TaskModelsCopyWithImpl(this._self, this._then);

  final TaskModels _self;
  final $Res Function(TaskModels) _then;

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
      id: freezed == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      priority: null == priority
          ? _self.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      task: null == task
          ? _self.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskModelsData,
      metadata: null == metadata
          ? _self.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ));
  }

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaskModelsDataCopyWith<$Res> get task {
    return $TaskModelsDataCopyWith<$Res>(_self.task, (value) {
      return _then(_self.copyWith(task: value));
    });
  }
}

/// Adds pattern-matching-related methods to [TaskModels].
extension TaskModelsPatterns on TaskModels {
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
    TResult Function(_TaskModels value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskModels() when $default != null:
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
    TResult Function(_TaskModels value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModels():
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
    TResult? Function(_TaskModels value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModels() when $default != null:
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
            @JsonKey(unknownEnumValue: Quadrant.neither) Quadrant quadrant,
            bool complete,
            String? id,
            @JsonKey(unknownEnumValue: Priority.low) Priority priority,
            TaskModelsData task,
            TaskMetadata metadata)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskModels() when $default != null:
        return $default(_that.doing, _that.quadrant, _that.complete, _that.id,
            _that.priority, _that.task, _that.metadata);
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
    TResult Function(
            bool doing,
            @JsonKey(unknownEnumValue: Quadrant.neither) Quadrant quadrant,
            bool complete,
            String? id,
            @JsonKey(unknownEnumValue: Priority.low) Priority priority,
            TaskModelsData task,
            TaskMetadata metadata)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModels():
        return $default(_that.doing, _that.quadrant, _that.complete, _that.id,
            _that.priority, _that.task, _that.metadata);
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
            @JsonKey(unknownEnumValue: Quadrant.neither) Quadrant quadrant,
            bool complete,
            String? id,
            @JsonKey(unknownEnumValue: Priority.low) Priority priority,
            TaskModelsData task,
            TaskMetadata metadata)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModels() when $default != null:
        return $default(_that.doing, _that.quadrant, _that.complete, _that.id,
            _that.priority, _that.task, _that.metadata);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TaskModels extends TaskModels {
  const _TaskModels(
      {this.doing = false,
      @JsonKey(unknownEnumValue: Quadrant.neither)
      this.quadrant = Quadrant.neither,
      this.complete = false,
      this.id,
      @JsonKey(unknownEnumValue: Priority.low) this.priority = Priority.low,
      required this.task,
      this.metadata = const TaskMetadata()})
      : super._();
  factory _TaskModels.fromJson(Map<String, dynamic> json) =>
      _$TaskModelsFromJson(json);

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

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TaskModelsCopyWith<_TaskModels> get copyWith =>
      __$TaskModelsCopyWithImpl<_TaskModels>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TaskModelsToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TaskModels &&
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

  @override
  String toString() {
    return 'TaskModels(doing: $doing, quadrant: $quadrant, complete: $complete, id: $id, priority: $priority, task: $task, metadata: $metadata)';
  }
}

/// @nodoc
abstract mixin class _$TaskModelsCopyWith<$Res>
    implements $TaskModelsCopyWith<$Res> {
  factory _$TaskModelsCopyWith(
          _TaskModels value, $Res Function(_TaskModels) _then) =
      __$TaskModelsCopyWithImpl;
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
class __$TaskModelsCopyWithImpl<$Res> implements _$TaskModelsCopyWith<$Res> {
  __$TaskModelsCopyWithImpl(this._self, this._then);

  final _TaskModels _self;
  final $Res Function(_TaskModels) _then;

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? doing = null,
    Object? quadrant = null,
    Object? complete = null,
    Object? id = freezed,
    Object? priority = null,
    Object? task = null,
    Object? metadata = null,
  }) {
    return _then(_TaskModels(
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
      id: freezed == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      priority: null == priority
          ? _self.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as Priority,
      task: null == task
          ? _self.task
          : task // ignore: cast_nullable_to_non_nullable
              as TaskModelsData,
      metadata: null == metadata
          ? _self.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as TaskMetadata,
    ));
  }

  /// Create a copy of TaskModels
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaskModelsDataCopyWith<$Res> get task {
    return $TaskModelsDataCopyWith<$Res>(_self.task, (value) {
      return _then(_self.copyWith(task: value));
    });
  }
}

/// @nodoc
mixin _$TaskModelsData {
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  Recurrence? get recurrence;
  int? get monthlyDay;
  String get title;
  @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
  DateTime get dateTime;

  /// Create a copy of TaskModelsData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TaskModelsDataCopyWith<TaskModelsData> get copyWith =>
      _$TaskModelsDataCopyWithImpl<TaskModelsData>(
          this as TaskModelsData, _$identity);

  /// Serializes this TaskModelsData to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TaskModelsData &&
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
    return 'TaskModelsData(recurrence: $recurrence, monthlyDay: $monthlyDay, title: $title, dateTime: $dateTime)';
  }
}

/// @nodoc
abstract mixin class $TaskModelsDataCopyWith<$Res> {
  factory $TaskModelsDataCopyWith(
          TaskModelsData value, $Res Function(TaskModelsData) _then) =
      _$TaskModelsDataCopyWithImpl;
  @useResult
  $Res call(
      {@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
      Recurrence? recurrence,
      int? monthlyDay,
      String title,
      @JsonKey(fromJson: _decodeDate, toJson: _encodeDate) DateTime dateTime});
}

/// @nodoc
class _$TaskModelsDataCopyWithImpl<$Res>
    implements $TaskModelsDataCopyWith<$Res> {
  _$TaskModelsDataCopyWithImpl(this._self, this._then);

  final TaskModelsData _self;
  final $Res Function(TaskModelsData) _then;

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

/// Adds pattern-matching-related methods to [TaskModelsData].
extension TaskModelsDataPatterns on TaskModelsData {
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
    TResult Function(_TaskModelsData value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskModelsData() when $default != null:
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
    TResult Function(_TaskModelsData value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModelsData():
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
    TResult? Function(_TaskModelsData value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModelsData() when $default != null:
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
            @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
            Recurrence? recurrence,
            int? monthlyDay,
            String title,
            @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
            DateTime dateTime)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TaskModelsData() when $default != null:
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
    TResult Function(
            @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
            Recurrence? recurrence,
            int? monthlyDay,
            String title,
            @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
            DateTime dateTime)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModelsData():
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
    TResult? Function(
            @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
            Recurrence? recurrence,
            int? monthlyDay,
            String title,
            @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
            DateTime dateTime)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TaskModelsData() when $default != null:
        return $default(
            _that.recurrence, _that.monthlyDay, _that.title, _that.dateTime);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TaskModelsData extends TaskModelsData {
  const _TaskModelsData(
      {@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
      this.recurrence,
      this.monthlyDay,
      this.title = '',
      @JsonKey(fromJson: _decodeDate, toJson: _encodeDate)
      required this.dateTime})
      : super._();
  factory _TaskModelsData.fromJson(Map<String, dynamic> json) =>
      _$TaskModelsDataFromJson(json);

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

  /// Create a copy of TaskModelsData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TaskModelsDataCopyWith<_TaskModelsData> get copyWith =>
      __$TaskModelsDataCopyWithImpl<_TaskModelsData>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TaskModelsDataToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TaskModelsData &&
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
    return 'TaskModelsData(recurrence: $recurrence, monthlyDay: $monthlyDay, title: $title, dateTime: $dateTime)';
  }
}

/// @nodoc
abstract mixin class _$TaskModelsDataCopyWith<$Res>
    implements $TaskModelsDataCopyWith<$Res> {
  factory _$TaskModelsDataCopyWith(
          _TaskModelsData value, $Res Function(_TaskModelsData) _then) =
      __$TaskModelsDataCopyWithImpl;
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
class __$TaskModelsDataCopyWithImpl<$Res>
    implements _$TaskModelsDataCopyWith<$Res> {
  __$TaskModelsDataCopyWithImpl(this._self, this._then);

  final _TaskModelsData _self;
  final $Res Function(_TaskModelsData) _then;

  /// Create a copy of TaskModelsData
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? recurrence = freezed,
    Object? monthlyDay = freezed,
    Object? title = null,
    Object? dateTime = null,
  }) {
    return _then(_TaskModelsData(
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
