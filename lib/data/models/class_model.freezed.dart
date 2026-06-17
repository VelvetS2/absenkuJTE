// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'class_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ClassModel _$ClassModelFromJson(Map<String, dynamic> json) {
  return _ClassModel.fromJson(json);
}

/// @nodoc
mixin _$ClassModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'dosen_id')
  String get dosenId => throw _privateConstructorUsedError;
  @JsonKey(name: 'nama_matkul')
  String get namaMatkul => throw _privateConstructorUsedError;
  @JsonKey(name: 'kode_kelas')
  String get kodeKelas => throw _privateConstructorUsedError;
  DateTime get tanggal => throw _privateConstructorUsedError;
  @JsonKey(name: 'jam_mulai')
  String get jamMulai => throw _privateConstructorUsedError;
  @JsonKey(name: 'jam_selesai')
  String get jamSelesai => throw _privateConstructorUsedError;
  @JsonKey(name: 'password_hash')
  String get passwordHash => throw _privateConstructorUsedError;
  @JsonKey(name: 'radius_gps')
  int get radiusGps => throw _privateConstructorUsedError;
  double? get latitude => throw _privateConstructorUsedError;
  double? get longitude => throw _privateConstructorUsedError;
  @JsonKey(name: 'wifi_ip')
  String? get wifiIp => throw _privateConstructorUsedError;
  @JsonKey(name: 'use_wifi')
  bool get useWifi => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ClassModelCopyWith<ClassModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClassModelCopyWith<$Res> {
  factory $ClassModelCopyWith(
          ClassModel value, $Res Function(ClassModel) then) =
      _$ClassModelCopyWithImpl<$Res, ClassModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'dosen_id') String dosenId,
      @JsonKey(name: 'nama_matkul') String namaMatkul,
      @JsonKey(name: 'kode_kelas') String kodeKelas,
      DateTime tanggal,
      @JsonKey(name: 'jam_mulai') String jamMulai,
      @JsonKey(name: 'jam_selesai') String jamSelesai,
      @JsonKey(name: 'password_hash') String passwordHash,
      @JsonKey(name: 'radius_gps') int radiusGps,
      double? latitude,
      double? longitude,
      @JsonKey(name: 'wifi_ip') String? wifiIp,
      @JsonKey(name: 'use_wifi') bool useWifi,
      String status});
}

/// @nodoc
class _$ClassModelCopyWithImpl<$Res, $Val extends ClassModel>
    implements $ClassModelCopyWith<$Res> {
  _$ClassModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dosenId = null,
    Object? namaMatkul = null,
    Object? kodeKelas = null,
    Object? tanggal = null,
    Object? jamMulai = null,
    Object? jamSelesai = null,
    Object? passwordHash = null,
    Object? radiusGps = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? wifiIp = freezed,
    Object? useWifi = null,
    Object? status = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      dosenId: null == dosenId
          ? _value.dosenId
          : dosenId // ignore: cast_nullable_to_non_nullable
              as String,
      namaMatkul: null == namaMatkul
          ? _value.namaMatkul
          : namaMatkul // ignore: cast_nullable_to_non_nullable
              as String,
      kodeKelas: null == kodeKelas
          ? _value.kodeKelas
          : kodeKelas // ignore: cast_nullable_to_non_nullable
              as String,
      tanggal: null == tanggal
          ? _value.tanggal
          : tanggal // ignore: cast_nullable_to_non_nullable
              as DateTime,
      jamMulai: null == jamMulai
          ? _value.jamMulai
          : jamMulai // ignore: cast_nullable_to_non_nullable
              as String,
      jamSelesai: null == jamSelesai
          ? _value.jamSelesai
          : jamSelesai // ignore: cast_nullable_to_non_nullable
              as String,
      passwordHash: null == passwordHash
          ? _value.passwordHash
          : passwordHash // ignore: cast_nullable_to_non_nullable
              as String,
      radiusGps: null == radiusGps
          ? _value.radiusGps
          : radiusGps // ignore: cast_nullable_to_non_nullable
              as int,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      wifiIp: freezed == wifiIp
          ? _value.wifiIp
          : wifiIp // ignore: cast_nullable_to_non_nullable
              as String?,
      useWifi: null == useWifi
          ? _value.useWifi
          : useWifi // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ClassModelImplCopyWith<$Res>
    implements $ClassModelCopyWith<$Res> {
  factory _$$ClassModelImplCopyWith(
          _$ClassModelImpl value, $Res Function(_$ClassModelImpl) then) =
      __$$ClassModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'dosen_id') String dosenId,
      @JsonKey(name: 'nama_matkul') String namaMatkul,
      @JsonKey(name: 'kode_kelas') String kodeKelas,
      DateTime tanggal,
      @JsonKey(name: 'jam_mulai') String jamMulai,
      @JsonKey(name: 'jam_selesai') String jamSelesai,
      @JsonKey(name: 'password_hash') String passwordHash,
      @JsonKey(name: 'radius_gps') int radiusGps,
      double? latitude,
      double? longitude,
      @JsonKey(name: 'wifi_ip') String? wifiIp,
      @JsonKey(name: 'use_wifi') bool useWifi,
      String status});
}

/// @nodoc
class __$$ClassModelImplCopyWithImpl<$Res>
    extends _$ClassModelCopyWithImpl<$Res, _$ClassModelImpl>
    implements _$$ClassModelImplCopyWith<$Res> {
  __$$ClassModelImplCopyWithImpl(
      _$ClassModelImpl _value, $Res Function(_$ClassModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dosenId = null,
    Object? namaMatkul = null,
    Object? kodeKelas = null,
    Object? tanggal = null,
    Object? jamMulai = null,
    Object? jamSelesai = null,
    Object? passwordHash = null,
    Object? radiusGps = null,
    Object? latitude = freezed,
    Object? longitude = freezed,
    Object? wifiIp = freezed,
    Object? useWifi = null,
    Object? status = null,
  }) {
    return _then(_$ClassModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      dosenId: null == dosenId
          ? _value.dosenId
          : dosenId // ignore: cast_nullable_to_non_nullable
              as String,
      namaMatkul: null == namaMatkul
          ? _value.namaMatkul
          : namaMatkul // ignore: cast_nullable_to_non_nullable
              as String,
      kodeKelas: null == kodeKelas
          ? _value.kodeKelas
          : kodeKelas // ignore: cast_nullable_to_non_nullable
              as String,
      tanggal: null == tanggal
          ? _value.tanggal
          : tanggal // ignore: cast_nullable_to_non_nullable
              as DateTime,
      jamMulai: null == jamMulai
          ? _value.jamMulai
          : jamMulai // ignore: cast_nullable_to_non_nullable
              as String,
      jamSelesai: null == jamSelesai
          ? _value.jamSelesai
          : jamSelesai // ignore: cast_nullable_to_non_nullable
              as String,
      passwordHash: null == passwordHash
          ? _value.passwordHash
          : passwordHash // ignore: cast_nullable_to_non_nullable
              as String,
      radiusGps: null == radiusGps
          ? _value.radiusGps
          : radiusGps // ignore: cast_nullable_to_non_nullable
              as int,
      latitude: freezed == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double?,
      longitude: freezed == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double?,
      wifiIp: freezed == wifiIp
          ? _value.wifiIp
          : wifiIp // ignore: cast_nullable_to_non_nullable
              as String?,
      useWifi: null == useWifi
          ? _value.useWifi
          : useWifi // ignore: cast_nullable_to_non_nullable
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
class _$ClassModelImpl implements _ClassModel {
  const _$ClassModelImpl(
      {required this.id,
      @JsonKey(name: 'dosen_id') required this.dosenId,
      @JsonKey(name: 'nama_matkul') required this.namaMatkul,
      @JsonKey(name: 'kode_kelas') required this.kodeKelas,
      required this.tanggal,
      @JsonKey(name: 'jam_mulai') required this.jamMulai,
      @JsonKey(name: 'jam_selesai') required this.jamSelesai,
      @JsonKey(name: 'password_hash') required this.passwordHash,
      @JsonKey(name: 'radius_gps') this.radiusGps = 100,
      this.latitude,
      this.longitude,
      @JsonKey(name: 'wifi_ip') this.wifiIp,
      @JsonKey(name: 'use_wifi') this.useWifi = false,
      this.status = 'aktif'});

  factory _$ClassModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ClassModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'dosen_id')
  final String dosenId;
  @override
  @JsonKey(name: 'nama_matkul')
  final String namaMatkul;
  @override
  @JsonKey(name: 'kode_kelas')
  final String kodeKelas;
  @override
  final DateTime tanggal;
  @override
  @JsonKey(name: 'jam_mulai')
  final String jamMulai;
  @override
  @JsonKey(name: 'jam_selesai')
  final String jamSelesai;
  @override
  @JsonKey(name: 'password_hash')
  final String passwordHash;
  @override
  @JsonKey(name: 'radius_gps')
  final int radiusGps;
  @override
  final double? latitude;
  @override
  final double? longitude;
  @override
  @JsonKey(name: 'wifi_ip')
  final String? wifiIp;
  @override
  @JsonKey(name: 'use_wifi')
  final bool useWifi;
  @override
  @JsonKey()
  final String status;

  @override
  String toString() {
    return 'ClassModel(id: $id, dosenId: $dosenId, namaMatkul: $namaMatkul, kodeKelas: $kodeKelas, tanggal: $tanggal, jamMulai: $jamMulai, jamSelesai: $jamSelesai, passwordHash: $passwordHash, radiusGps: $radiusGps, latitude: $latitude, longitude: $longitude, wifiIp: $wifiIp, useWifi: $useWifi, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClassModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.dosenId, dosenId) || other.dosenId == dosenId) &&
            (identical(other.namaMatkul, namaMatkul) ||
                other.namaMatkul == namaMatkul) &&
            (identical(other.kodeKelas, kodeKelas) ||
                other.kodeKelas == kodeKelas) &&
            (identical(other.tanggal, tanggal) || other.tanggal == tanggal) &&
            (identical(other.jamMulai, jamMulai) ||
                other.jamMulai == jamMulai) &&
            (identical(other.jamSelesai, jamSelesai) ||
                other.jamSelesai == jamSelesai) &&
            (identical(other.passwordHash, passwordHash) ||
                other.passwordHash == passwordHash) &&
            (identical(other.radiusGps, radiusGps) ||
                other.radiusGps == radiusGps) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude) &&
            (identical(other.wifiIp, wifiIp) || other.wifiIp == wifiIp) &&
            (identical(other.useWifi, useWifi) || other.useWifi == useWifi) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      dosenId,
      namaMatkul,
      kodeKelas,
      tanggal,
      jamMulai,
      jamSelesai,
      passwordHash,
      radiusGps,
      latitude,
      longitude,
      wifiIp,
      useWifi,
      status);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ClassModelImplCopyWith<_$ClassModelImpl> get copyWith =>
      __$$ClassModelImplCopyWithImpl<_$ClassModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ClassModelImplToJson(
      this,
    );
  }
}

abstract class _ClassModel implements ClassModel {
  const factory _ClassModel(
      {required final String id,
      @JsonKey(name: 'dosen_id') required final String dosenId,
      @JsonKey(name: 'nama_matkul') required final String namaMatkul,
      @JsonKey(name: 'kode_kelas') required final String kodeKelas,
      required final DateTime tanggal,
      @JsonKey(name: 'jam_mulai') required final String jamMulai,
      @JsonKey(name: 'jam_selesai') required final String jamSelesai,
      @JsonKey(name: 'password_hash') required final String passwordHash,
      @JsonKey(name: 'radius_gps') final int radiusGps,
      final double? latitude,
      final double? longitude,
      @JsonKey(name: 'wifi_ip') final String? wifiIp,
      @JsonKey(name: 'use_wifi') final bool useWifi,
      final String status}) = _$ClassModelImpl;

  factory _ClassModel.fromJson(Map<String, dynamic> json) =
      _$ClassModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'dosen_id')
  String get dosenId;
  @override
  @JsonKey(name: 'nama_matkul')
  String get namaMatkul;
  @override
  @JsonKey(name: 'kode_kelas')
  String get kodeKelas;
  @override
  DateTime get tanggal;
  @override
  @JsonKey(name: 'jam_mulai')
  String get jamMulai;
  @override
  @JsonKey(name: 'jam_selesai')
  String get jamSelesai;
  @override
  @JsonKey(name: 'password_hash')
  String get passwordHash;
  @override
  @JsonKey(name: 'radius_gps')
  int get radiusGps;
  @override
  double? get latitude;
  @override
  double? get longitude;
  @override
  @JsonKey(name: 'wifi_ip')
  String? get wifiIp;
  @override
  @JsonKey(name: 'use_wifi')
  bool get useWifi;
  @override
  String get status;
  @override
  @JsonKey(ignore: true)
  _$$ClassModelImplCopyWith<_$ClassModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
