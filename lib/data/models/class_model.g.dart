// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ClassModelImpl _$$ClassModelImplFromJson(Map<String, dynamic> json) =>
    _$ClassModelImpl(
      id: json['id'] as String,
      dosenId: json['dosen_id'] as String,
      namaMatkul: json['nama_matkul'] as String,
      kodeKelas: json['kode_kelas'] as String,
      tanggal: DateTime.parse(json['tanggal'] as String),
      jamMulai: json['jam_mulai'] as String,
      jamSelesai: json['jam_selesai'] as String,
      passwordHash: json['password_hash'] as String,
      radiusGps: (json['radius_gps'] as num?)?.toInt() ?? 100,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      wifiIp: json['wifi_ip'] as String?,
      useWifi: json['use_wifi'] as bool? ?? false,
      status: json['status'] as String? ?? 'aktif',
    );

Map<String, dynamic> _$$ClassModelImplToJson(_$ClassModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'dosen_id': instance.dosenId,
      'nama_matkul': instance.namaMatkul,
      'kode_kelas': instance.kodeKelas,
      'tanggal': instance.tanggal.toIso8601String(),
      'jam_mulai': instance.jamMulai,
      'jam_selesai': instance.jamSelesai,
      'password_hash': instance.passwordHash,
      'radius_gps': instance.radiusGps,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'wifi_ip': instance.wifiIp,
      'use_wifi': instance.useWifi,
      'status': instance.status,
    };
