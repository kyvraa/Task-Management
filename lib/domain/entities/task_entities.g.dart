// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_entities.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TaskEntitiesImpl _$$TaskEntitiesImplFromJson(Map<String, dynamic> json) =>
    _$TaskEntitiesImpl(
      doing: json['doing'] as bool? ?? false,
      quadrant: $enumDecodeNullable(_$QuadrantEnumMap, json['quadrant']) ??
          Quadrant.neither,
      complete: json['complete'] as bool? ?? false,
      priority: $enumDecode(_$PriorityEnumMap, json['priority']),
      id: json['id'] as String?,
      task: TaskData.fromJson(json['task'] as Map<String, dynamic>),
      metadata: json['metadata'] == null
          ? const TaskMetadata()
          : TaskMetadata.fromJson(
              (json['metadata'] as Map).cast<String, dynamic>()),
    );

Map<String, dynamic> _$$TaskEntitiesImplToJson(_$TaskEntitiesImpl instance) =>
    <String, dynamic>{
      'doing': instance.doing,
      'quadrant': _$QuadrantEnumMap[instance.quadrant]!,
      'complete': instance.complete,
      'priority': _$PriorityEnumMap[instance.priority]!,
      'id': instance.id,
      'task': instance.task.toJson(),
      'metadata': instance.metadata.toJson(),
    };

const _$QuadrantEnumMap = {
  Quadrant.both: 'both',
  Quadrant.important: 'important',
  Quadrant.urgent: 'urgent',
  Quadrant.neither: 'neither',
};

const _$PriorityEnumMap = {
  Priority.low: 'low',
  Priority.medium: 'medium',
  Priority.high: 'high',
};

_$TaskDataImpl _$$TaskDataImplFromJson(Map<String, dynamic> json) =>
    _$TaskDataImpl(
      recurrence: $enumDecodeNullable(_$RecurrenceEnumMap, json['recurrence']),
      monthlyDay: (json['monthlyDay'] as num?)?.toInt(),
      title: json['title'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
    );

Map<String, dynamic> _$$TaskDataImplToJson(_$TaskDataImpl instance) =>
    <String, dynamic>{
      'recurrence': _$RecurrenceEnumMap[instance.recurrence],
      'monthlyDay': instance.monthlyDay,
      'title': instance.title,
      'dateTime': instance.dateTime.toIso8601String(),
    };

const _$RecurrenceEnumMap = {
  Recurrence.daily: 'daily',
  Recurrence.weekly: 'weekly',
  Recurrence.monthly: 'monthly',
};
