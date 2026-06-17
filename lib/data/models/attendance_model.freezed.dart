// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AttendanceModel _$AttendanceModelFromJson(Map<String, dynamic> json) {
  return _AttendanceModel.fromJson(json);
}

/// @nodoc
mixin _$AttendanceModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'class_id')
  String get classId => throw _privateConstructorUsedError;
  @JsonKey(name: 'mahasiswa_id')
  String get mahasiswaId => throw _privateConstructorUsedError;
  @JsonKey(name: 'timestamp_hadir')
  DateTime? get timestampHadir => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  @JsonKey(name: 'distance_meters')
  int? get distanceMeters => throw _privateConstructorUsedError;
  @JsonKey(name: 'gps_verified')
  bool get gpsVerified => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AttendanceModelCopyWith<AttendanceModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AttendanceModelCopyWith<$Res> {
  factory $AttendanceModelCopyWith(
          AttendanceModel value, $Res Function(AttendanceModel) then) =
      _$AttendanceModelCopyWithImpl<$Res, AttendanceModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'class_id') String classId,
      @JsonKey(name: 'mahasiswa_id') String mahasiswaId,
      @JsonKey(name: 'timestamp_hadir') DateTime? timestampHadir,
      double latitude,
      double longitude,
      @JsonKey(name: 'distance_meters') int? distanceMeters,
      @JsonKey(name: 'gps_verified') bool gpsVerified,
      String status});
}

/// @nodoc
class _$AttendanceModelCopyWithImpl<$Res, $Val extends AttendanceModel>
    implements $AttendanceModelCopyWith<$Res> {
  _$AttendanceModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? classId = null,
    Object? mahasiswaId = null,
    Object? timestampHadir = freezed,
    Object? latitude = null,
    Object? longitude = null,
    Object? distanceMeters = freezed,
    Object? gpsVerified = null,
    Object? status = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      classId: null == classId
          ? _value.classId
          : classId // ignore: cast_nullable_to_non_nullable
              as String,
      mahasiswaId: null == mahasiswaId
          ? _value.mahasiswaId
          : mahasiswaId // ignore: cast_nullable_to_non_nullable
              as String,
      timestampHadir: freezed == timestampHadir
          ? _value.timestampHadir
          : timestampHadir // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      distanceMeters: freezed == distanceMeters
          ? _value.distanceMeters
          : distanceMeters // ignore: cast_nullable_to_non_nullable
              as int?,
      gpsVerified: null == gpsVerified
          ? _value.gpsVerified
          : gpsVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AttendanceModelImplCopyWith<$Res>
    implements $AttendanceModelCopyWith<$Res> {
  factory _$$AttendanceModelImplCopyWith(_$AttendanceModelImpl value,
          $Res Function(_$AttendanceModelImpl) then) =
      __$$AttendanceModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'class_id') String classId,
      @JsonKey(name: 'mahasiswa_id') String mahasiswaId,
      @JsonKey(name: 'timestamp_hadir') DateTime? timestampHadir,
      double latitude,
      double longitude,
      @JsonKey(name: 'distance_meters') int? distanceMeters,
      @JsonKey(name: 'gps_verified') bool gpsVerified,
      String status});
}

/// @nodoc
class __$$AttendanceModelImplCopyWithImpl<$Res>
    extends _$AttendanceModelCopyWithImpl<$Res, _$AttendanceModelImpl>
    implements _$$AttendanceModelImplCopyWith<$Res> {
  __$$AttendanceModelImplCopyWithImpl(
      _$AttendanceModelImpl _value, $Res Function(_$AttendanceModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? classId = null,
    Object? mahasiswaId = null,
    Object? timestampHadir = freezed,
    Object? latitude = null,
    Object? longitude = null,
    Object? distanceMeters = freezed,
    Object? gpsVerified = null,
    Object? status = null,
  }) {
    return _then(_$AttendanceModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      classId: null == classId
          ? _value.classId
          : classId // ignore: cast_nullable_to_non_nullable
              as String,
      mahasiswaId: null == mahasiswaId
          ? _value.mahasiswaId
          : mahasiswaId // ignore: cast_nullable_to_non_nullable
              as String,
      timestampHadir: freezed == timestampHadir
          ? _value.timestampHadir
          : timestampHadir // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      distanceMeters: freezed == distanceMeters
          ? _value.distanceMeters
          : distanceMeters // ignore: cast_nullable_to_non_nullable
              as int?,
      gpsVerified: null == gpsVerified
          ? _value.gpsVerified
          : gpsVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AttendanceModelImpl implements _AttendanceModel {
  const _$AttendanceModelImpl(
      {required this.id,
      @JsonKey(name: 'class_id') required this.classId,
      @JsonKey(name: 'mahasiswa_id') required this.mahasiswaId,
      @JsonKey(name: 'timestamp_hadir') this.timestampHadir,
      required this.latitude,
      required this.longitude,
      @JsonKey(name: 'distance_meters') this.distanceMeters,
      @JsonKey(name: 'gps_verified') this.gpsVerified = false,
      this.status = 'hadir'});

  factory _$AttendanceModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$AttendanceModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'class_id')
  final String classId;
  @override
  @JsonKey(name: 'mahasiswa_id')
  final String mahasiswaId;
  @override
  @JsonKey(name: 'timestamp_hadir')
  final DateTime? timestampHadir;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  @JsonKey(name: 'distance_meters')
  final int? distanceMeters;
  @override
  @JsonKey(name: 'gps_verified')
  final bool gpsVerified;
  @override
  @JsonKey()
  final String status;

  @override
  String toString() {
    return 'AttendanceModel(id: $id, classId: $classId, mahasiswaId: $mahasiswaId, timestampHadir: $timestampHadir, latitude: $latitude, longitude: $longitude, distanceMeters: $distanceMeters, gpsVerified: $gpsVerified, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AttendanceModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.classId, classId) || other.classId == classId) &&
            (identical(other.mahasiswaId, mahasiswaId) ||
                other.mahasiswaId == mahasiswaId) &&
            (identical(other.timestampHadir, timestampHadir) ||
                other.timestampHadir == timestampHadir) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.distanceMeters, distanceMeters) ||
                other.distanceMeters == distanceMeters) &&
            (identical(other.gpsVerified, gpsVerified) ||
                other.gpsVerified == gpsVerified) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, classId, mahasiswaId,
      timestampHadir, latitude, longitude, distanceMeters, gpsVerified, status);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AttendanceModelImplCopyWith<_$AttendanceModelImpl> get copyWith =>
      __$$AttendanceModelImplCopyWithImpl<_$AttendanceModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AttendanceModelImplToJson(
      this,
    );
  }
}

abstract class _AttendanceModel implements AttendanceModel {
  const factory _AttendanceModel(
      {required final String id,
      @JsonKey(name: 'class_id') required final String classId,
      @JsonKey(name: 'mahasiswa_id') required final String mahasiswaId,
      @JsonKey(name: 'timestamp_hadir') final DateTime? timestampHadir,
      required final double latitude,
      required final double longitude,
      @JsonKey(name: 'distance_meters') final int? distanceMeters,
      @JsonKey(name: 'gps_verified') final bool gpsVerified,
      final String status}) = _$AttendanceModelImpl;

  factory _AttendanceModel.fromJson(Map<String, dynamic> json) =
      _$AttendanceModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'class_id')
  String get classId;
  @override
  @JsonKey(name: 'mahasiswa_id')
  String get mahasiswaId;
  @override
  @JsonKey(name: 'timestamp_hadir')
  DateTime? get timestampHadir;
  @override
  double get latitude;
  @override
  double get longitude;
  @override
  @JsonKey(name: 'distance_meters')
  int? get distanceMeters;
  @override
  @JsonKey(name: 'gps_verified')
  bool get gpsVerified;
  @override
  String get status;
  @override
  @JsonKey(ignore: true)
  _$$AttendanceModelImplCopyWith<_$AttendanceModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
