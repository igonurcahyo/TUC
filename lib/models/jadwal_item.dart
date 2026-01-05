import 'package:json_annotation/json_annotation.dart';

part 'jadwal_item.g.dart';

@JsonSerializable()
class JadwalItem {
  @JsonKey(name: 'DAY')
  final String? day;
  
  @JsonKey(name: 'COURSEID')
  final int? courseId;
  
  @JsonKey(name: 'SUBJECT')
  final String? subject;
  
  @JsonKey(name: 'LECTURERCODE')
  final String? lecturerCode;
  
  @JsonKey(name: 'CLASS')
  final String? className;
  
  @JsonKey(name: 'ROOMNAME')
  final String? roomName;
  
  @JsonKey(name: 'STARTHOUR')
  final String? startHour;
  
  @JsonKey(name: 'ENDHOUR')
  final String? endHour;
  
  @JsonKey(name: 'SCHEDULESTATUS')
  final String? scheduleStatus;
  
  @JsonKey(name: 'RNUM')
  final int? rnum;
  
  @JsonKey(name: 'TOTALROWS')
  final int? totalRows;

  JadwalItem({
    this.day,
    this.courseId,
    this.subject,
    this.lecturerCode,
    this.className,
    this.roomName,
    this.startHour,
    this.endHour,
    this.scheduleStatus,
    this.rnum,
    this.totalRows,
  });

  factory JadwalItem.fromJson(Map<String, dynamic> json) =>
      _$JadwalItemFromJson(json);

  Map<String, dynamic> toJson() => _$JadwalItemToJson(this);
  
  /// Helper method to format time (remove seconds)
  /// "13:30:00" -> "13:30"
  String? get formattedStartTime {
    if (startHour == null) return null;
    return startHour!.length >= 5 ? startHour!.substring(0, 5) : startHour;
  }
  
  String? get formattedEndTime {
    if (endHour == null) return null;
    return endHour!.length >= 5 ? endHour!.substring(0, 5) : endHour;
  }
  
  /// Extract course code from SUBJECT
  /// "CAK4NBB3 - PENGOLAHAN BAHASA ALAMI" -> "CAK4NBB3"
  String? get courseCode {
    if (subject == null) return null;
    final parts = subject!.split(' - ');
    return parts.isNotEmpty ? parts[0].trim() : null;
  }
  
  /// Extract course name from SUBJECT
  /// "CAK4NBB3 - PENGOLAHAN BAHASA ALAMI" -> "PENGOLAHAN BAHASA ALAMI"
  String? get courseName {
    if (subject == null) return null;
    final parts = subject!.split(' - ');
    return parts.length > 1 ? parts[1].trim() : subject;
  }
  
  @override
  String toString() {
    return 'JadwalItem(subject: $subject, day: $day, time: $startHour-$endHour)';
  }
}
