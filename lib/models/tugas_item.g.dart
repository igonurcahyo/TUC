// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tugas_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LMSTaskResponse _$LMSTaskResponseFromJson(Map<String, dynamic> json) =>
    LMSTaskResponse(
      events: (json['events'] as List<dynamic>)
          .map((e) => TugasItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      firstid: (json['firstid'] as num?)?.toInt(),
      lastid: (json['lastid'] as num?)?.toInt(),
    );

Map<String, dynamic> _$LMSTaskResponseToJson(LMSTaskResponse instance) =>
    <String, dynamic>{
      'events': instance.events,
      'firstid': instance.firstid,
      'lastid': instance.lastid,
    };

TugasItem _$TugasItemFromJson(Map<String, dynamic> json) => TugasItem(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  activityname: json['activityname'] as String?,
  timestart: (json['timestart'] as num).toInt(),
  overdue: json['overdue'] as bool,
  course: TugasCourse.fromJson(json['course'] as Map<String, dynamic>),
  action: json['action'] == null
      ? null
      : TugasAction.fromJson(json['action'] as Map<String, dynamic>),
  url: json['url'] as String?,
);

Map<String, dynamic> _$TugasItemToJson(TugasItem instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'activityname': instance.activityname,
  'timestart': instance.timestart,
  'overdue': instance.overdue,
  'course': instance.course,
  'action': instance.action,
  'url': instance.url,
};

TugasCourse _$TugasCourseFromJson(Map<String, dynamic> json) => TugasCourse(
  id: (json['id'] as num).toInt(),
  fullname: json['fullname'] as String,
  shortname: json['shortname'] as String,
  courseimage: json['courseimage'] as String?,
);

Map<String, dynamic> _$TugasCourseToJson(TugasCourse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullname': instance.fullname,
      'shortname': instance.shortname,
      'courseimage': instance.courseimage,
    };

TugasAction _$TugasActionFromJson(Map<String, dynamic> json) => TugasAction(
  name: json['name'] as String,
  url: json['url'] as String,
  actionable: json['actionable'] as bool,
);

Map<String, dynamic> _$TugasActionToJson(TugasAction instance) =>
    <String, dynamic>{
      'name': instance.name,
      'url': instance.url,
      'actionable': instance.actionable,
    };
