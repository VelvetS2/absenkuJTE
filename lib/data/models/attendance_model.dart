import 'package:freezed_annotation/freezed_annotation.dart';

part 'attendance_model.freezed.dart';
part 'attendance_model.g.dart';

@freezed
class AttendanceModel with _$AttendanceModel {
  const factory AttendanceModel({
    required String id,
    @JsonKey(name: 'class_id') required String classId,
    @JsonKey(name: 'mahasiswa_id') required String mahasiswaId,
    @JsonKey(name: 'timestamp_hadir') DateTime? timestampHadir,
    required double latitude,
    required double longitude,
    @JsonKey(name: 'distance_meters') int? distanceMeters,
    @JsonKey(name: 'gps_verified') @Default(false) bool gpsVerified,
    @Default('hadir') String status,
  }) = _AttendanceModel;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => _$AttendanceModelFromJson(json);

  factory AttendanceModel.fromSupabase(Map<String, dynamic> data) => AttendanceModel.fromJson(data);

  factory AttendanceModel.fromFirestore(Map<String, dynamic> data, String id) {
    dynamic ts = data['timestamp_hadir'];
    DateTime? parsedTs;
    if (ts is String) {
      parsedTs = DateTime.parse(ts);
    } else if (ts is DateTime) {
      parsedTs = ts;
    } else if (ts != null) {
      parsedTs = (ts as dynamic).toDate();
    }
    return AttendanceModel.fromJson({
      ...data,
      'id': id,
      'timestamp_hadir': parsedTs?.toIso8601String(),
    });
  }
}
