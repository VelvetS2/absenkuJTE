// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SessionModelImpl _$$SessionModelImplFromJson(Map<String, dynamic> json) =>
    _$SessionModelImpl(
      classData: ClassModel.fromJson(json['classData'] as Map<String, dynamic>),
      attendanceCount: (json['attendanceCount'] as num).toInt(),
    );

Map<String, dynamic> _$$SessionModelImplToJson(_$SessionModelImpl instance) =>
    <String, dynamic>{
      'classData': instance.classData,
      'attendanceCount': instance.attendanceCount,
    };
