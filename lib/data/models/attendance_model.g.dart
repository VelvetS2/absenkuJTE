// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AttendanceModelImpl _$$AttendanceModelImplFromJson(
        Map<String, dynamic> json) =>
    _$AttendanceModelImpl(
      id: json['id'] as String,
      classId: json['class_id'] as String,
      mahasiswaId: json['mahasiswa_id'] as String,
      timestampHadir: json['timestamp_hadir'] == null
          ? null
          : DateTime.parse(json['timestamp_hadir'] as String),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      distanceMeters: (json['distance_meters'] as num?)?.toInt(),
      gpsVerified: json['gps_verified'] as bool? ?? false,
      status: json['status'] as String? ?? 'hadir',
    );

Map<String, dynamic> _$$AttendanceModelImplToJson(
        _$AttendanceModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'class_id': instance.classId,
      'mahasiswa_id': instance.mahasiswaId,
      'timestamp_hadir': instance.timestampHadir?.toIso8601String(),
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'distance_meters': instance.distanceMeters,
      'gps_verified': instance.gpsVerified,
      'status': instance.status,
    };
