import 'package:json_annotation/json_annotation.dart';

part 'tugas_item.g.dart';

/// Root response from LMS API
@JsonSerializable()
class LMSTaskResponse {
  final List<TugasItem> events;
  final int? firstid;
  final int? lastid;
  
  LMSTaskResponse({
    required this.events,
    this.firstid,
    this.lastid,
  });
  
  factory LMSTaskResponse.fromJson(Map<String, dynamic> json) => 
      _$LMSTaskResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LMSTaskResponseToJson(this);
}

/// Individual task/assignment item
@JsonSerializable()
class TugasItem {
  final int id;
  final String name;
  final String? activityname;
  final int timestart;
  final bool overdue;
  final TugasCourse course;
  final TugasAction? action;
  final String? url;
  
  TugasItem({
    required this.id,
    required this.name,
    this.activityname,
    required this.timestart,
    required this.overdue,
    required this.course,
    this.action,
    this.url,
  });
  
  factory TugasItem.fromJson(Map<String, dynamic> json) => 
      _$TugasItemFromJson(json);
  Map<String, dynamic> toJson() => _$TugasItemToJson(this);
  
  /// Get deadline as DateTime
  DateTime get deadline => DateTime.fromMillisecondsSinceEpoch(timestart * 1000);
  
  /// Get display name (prefer activityname over full name)
  String get displayName => activityname ?? name;
  
  /// Check if task is overdue
  bool get isOverdue => overdue;
  
  /// Get course full name
  String get courseName => course.fullname;
  
  /// Get course code
  String get courseCode => course.shortname;
}

/// Course information
@JsonSerializable()
class TugasCourse {
  final int id;
  final String fullname;
  final String shortname;
  final String? courseimage;
  
  TugasCourse({
    required this.id,
    required this.fullname,
    required this.shortname,
    this.courseimage,
  });
  
  factory TugasCourse.fromJson(Map<String, dynamic> json) => 
      _$TugasCourseFromJson(json);
  Map<String, dynamic> toJson() => _$TugasCourseToJson(this);
}

/// Action information for task submission
@JsonSerializable()
class TugasAction {
  final String name;
  final String url;
  final bool actionable;
  
  TugasAction({
    required this.name,
    required this.url,
    required this.actionable,
  });
  
  factory TugasAction.fromJson(Map<String, dynamic> json) => 
      _$TugasActionFromJson(json);
  Map<String, dynamic> toJson() => _$TugasActionToJson(this);
}
