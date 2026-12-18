// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskModels _$TaskModelsFromJson(Map<String, dynamic> json) => _TaskModels(
      doing: json['doing'] as bool? ?? false,
      quadrant: $enumDecodeNullable(_$QuadrantEnumMap, json['quadrant'],
              unknownValue: Quadrant.neither) ??
          Quadrant.neither,
      complete: json['complete'] as bool? ?? false,
      id: json['id'] as String?,
      priority: $enumDecodeNullable(_$PriorityEnumMap, json['priority'],
              unknownValue: Priority.low) ??
          Priority.low,
      task: TaskModelsData.fromJson(json['task'] as Map<String, dynamic>),
      metadata: json['metadata'] == null
          ? const TaskMetadata()
          : TaskMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TaskModelsToJson(_TaskModels instance) =>
    <String, dynamic>{
      'doing': instance.doing,
      'quadrant': _$QuadrantEnumMap[instance.quadrant]!,
      'complete': instance.complete,
      'id': instance.id,
      'priority': _$PriorityEnumMap[instance.priority]!,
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

_TaskModelsData _$TaskModelsDataFromJson(Map<String, dynamic> json) =>
    _TaskModelsData(
      recurrence: $enumDecodeNullable(_$RecurrenceEnumMap, json['recurrence'],
          unknownValue: JsonKey.nullForUndefinedEnumValue),
      monthlyDay: (json['monthlyDay'] as num?)?.toInt(),
      title: json['title'] as String? ?? '',
      dateTime: _decodeDate((json['dateTime'] as num?)?.toInt()),
    );

Map<String, dynamic> _$TaskModelsDataToJson(_TaskModelsData instance) =>
    <String, dynamic>{
      'recurrence': _$RecurrenceEnumMap[instance.recurrence],
      'monthlyDay': instance.monthlyDay,
      'title': instance.title,
      'dateTime': _encodeDate(instance.dateTime),
    };

const _$RecurrenceEnumMap = {
  Recurrence.daily: 'daily',
  Recurrence.weekly: 'weekly',
  Recurrence.monthly: 'monthly',
};
