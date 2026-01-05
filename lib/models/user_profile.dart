import 'package:json_annotation/json_annotation.dart';

part 'user_profile.g.dart';

@JsonSerializable()
class LoginResponse {
  final bool success;
  final String message;
  final UserProfile data;
  
  LoginResponse({
    required this.success,
    required this.message,
    required this.data,
  });
  
  factory LoginResponse.fromJson(Map<String, dynamic> json) => 
      _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);
}

@JsonSerializable()
class UserProfile {
  final String numberid;           // Student ID - PRIMARY FIELD
  final String? fullname;
  final String? studyprogramid;
  final String? studyprogram;
  final String? facultyid;
  final String? faculty;
  final String? schoolyear;
  final String? photo;
  final String? phone;
  final String? emergencyphone;
  final String? studentclass;
  final String? lecturerguardian;
  final String? address;
  final String? zipcode;
  final String? idcardnumber;
  final String? user;
  final String? studenttypeid;
  final String? studenttypename;
  final String? paymentid;
  final String? email;
  final List<String>? ssoRoles;
  final String? ssoToken;
  final String authToken;          // PRIMARY FIELD for API calls
  
  UserProfile({
    required this.numberid,
    required this.authToken,
    this.fullname,
    this.studyprogramid,
    this.studyprogram,
    this.facultyid,
    this.faculty,
    this.schoolyear,
    this.photo,
    this.phone,
    this.emergencyphone,
    this.studentclass,
    this.lecturerguardian,
    this.address,
    this.zipcode,
    this.idcardnumber,
    this.user,
    this.studenttypeid,
    this.studenttypename,
    this.paymentid,
    this.email,
    this.ssoRoles,
    this.ssoToken,
  });
  
  factory UserProfile.fromJson(Map<String, dynamic> json) => 
      _$UserProfileFromJson(json);
  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
  
  /// Helper getter for display name
  String get displayName => fullname?.isNotEmpty == true 
      ? fullname! 
      : 'Mahasiswa';
      
  /// Helper getter for short program name
  String get shortProgram {
    if (studyprogram == null) return '';
    // Extract "S1 Teknik Informatika" from "S1 Teknik Informatika - Kampus Purwokerto"
    final parts = studyprogram!.split(' - ');
    return parts.first;
  }
}
