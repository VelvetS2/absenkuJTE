import 'package:freezed_annotation/freezed_annotation.dart';

part 'class_model.freezed.dart';
part 'class_model.g.dart';

@freezed
class ClassModel with _$ClassModel {
  const factory ClassModel({
    required String id,
    @JsonKey(name: 'dosen_id') required String dosenId,
    @JsonKey(name: 'nama_matkul') required String namaMatkul,
    @JsonKey(name: 'kode_kelas') required String kodeKelas,
    required DateTime tanggal,
    @JsonKey(name: 'jam_mulai') required String jamMulai,
    @JsonKey(name: 'jam_selesai') required String jamSelesai,
    @JsonKey(name: 'password_hash') required String passwordHash,
    @JsonKey(name: 'radius_gps') @Default(100) int radiusGps,
    double? latitude,
    double? longitude,
    @JsonKey(name: 'wifi_ip') String? wifiIp,
    @JsonKey(name: 'use_wifi') @Default(false) bool useWifi,
    @Default('aktif') String status,
  }) = _ClassModel;

  factory ClassModel.fromJson(Map<String, dynamic> json) => _$ClassModelFromJson(json);

  factory ClassModel.fromSupabase(Map<String, dynamic> data) {
    return ClassModel.fromJson({
      ...data,
      'tanggal': data['tanggal'],
    });
  }

  factory ClassModel.fromFirestore(Map<String, dynamic> data, String id) {
    dynamic tanggalVal = data['tanggal'];
    DateTime parsedTanggal;
    if (tanggalVal is String) {
      parsedTanggal = DateTime.parse(tanggalVal);
    } else if (tanggalVal is DateTime) {
      parsedTanggal = tanggalVal;
    } else {
      parsedTanggal = (tanggalVal as dynamic)?.toDate() ?? DateTime.now();
    }
    return ClassModel.fromJson({
      ...data,
      'id': id,
      'tanggal': parsedTanggal.toIso8601String(),
    });
  }
}
