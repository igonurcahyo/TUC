// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jadwal_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JadwalItem _$JadwalItemFromJson(Map<String, dynamic> json) => JadwalItem(
  day: json['DAY'] as String?,
  courseId: (json['COURSEID'] as num?)?.toInt(),
  subject: json['SUBJECT'] as String?,
  lecturerCode: json['LECTURERCODE'] as String?,
  className: json['CLASS'] as String?,
  roomName: json['ROOMNAME'] as String?,
  startHour: json['STARTHOUR'] as String?,
  endHour: json['ENDHOUR'] as String?,
  scheduleStatus: json['SCHEDULESTATUS'] as String?,
  rnum: (json['RNUM'] as num?)?.toInt(),
  totalRows: (json['TOTALROWS'] as num?)?.toInt(),
);

Map<String, dynamic> _$JadwalItemToJson(JadwalItem instance) =>
    <String, dynamic>{
      'DAY': instance.day,
      'COURSEID': instance.courseId,
      'SUBJECT': instance.subject,
      'LECTURERCODE': instance.lecturerCode,
      'CLASS': instance.className,
      'ROOMNAME': instance.roomName,
      'STARTHOUR': instance.startHour,
      'ENDHOUR': instance.endHour,
      'SCHEDULESTATUS': instance.scheduleStatus,
      'RNUM': instance.rnum,
      'TOTALROWS': instance.totalRows,
    };
