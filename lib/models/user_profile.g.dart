// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    LoginResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: UserProfile.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => UserProfile(
  numberid: json['numberid'] as String,
  authToken: json['authToken'] as String,
  fullname: json['fullname'] as String?,
  studyprogramid: json['studyprogramid'] as String?,
  studyprogram: json['studyprogram'] as String?,
  facultyid: json['facultyid'] as String?,
  faculty: json['faculty'] as String?,
  schoolyear: json['schoolyear'] as String?,
  photo: json['photo'] as String?,
  phone: json['phone'] as String?,
  emergencyphone: json['emergencyphone'] as String?,
  studentclass: json['studentclass'] as String?,
  lecturerguardian: json['lecturerguardian'] as String?,
  address: json['address'] as String?,
  zipcode: json['zipcode'] as String?,
  idcardnumber: json['idcardnumber'] as String?,
  user: json['user'] as String?,
  studenttypeid: json['studenttypeid'] as String?,
  studenttypename: json['studenttypename'] as String?,
  paymentid: json['paymentid'] as String?,
  email: json['email'] as String?,
  ssoRoles: (json['ssoRoles'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  ssoToken: json['ssoToken'] as String?,
);

Map<String, dynamic> _$UserProfileToJson(UserProfile instance) =>
    <String, dynamic>{
      'numberid': instance.numberid,
      'fullname': instance.fullname,
      'studyprogramid': instance.studyprogramid,
      'studyprogram': instance.studyprogram,
      'facultyid': instance.facultyid,
      'faculty': instance.faculty,
      'schoolyear': instance.schoolyear,
      'photo': instance.photo,
      'phone': instance.phone,
      'emergencyphone': instance.emergencyphone,
      'studentclass': instance.studentclass,
      'lecturerguardian': instance.lecturerguardian,
      'address': instance.address,
      'zipcode': instance.zipcode,
      'idcardnumber': instance.idcardnumber,
      'user': instance.user,
      'studenttypeid': instance.studenttypeid,
      'studenttypename': instance.studenttypename,
      'paymentid': instance.paymentid,
      'email': instance.email,
      'ssoRoles': instance.ssoRoles,
      'ssoToken': instance.ssoToken,
      'authToken': instance.authToken,
    };
