import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    @JsonKey(name: 'full_name') required String fullName,
    required String email,
    required String role,
    @JsonKey(name: 'nim_nidn') String? nimNidn,
    String? prodi,
    String? institusi,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

  factory UserModel.fromSupabase(Map<String, dynamic> data) => UserModel.fromJson(data);

  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel.fromJson({
      ...data,
      'id': id,
    });
  }
}
