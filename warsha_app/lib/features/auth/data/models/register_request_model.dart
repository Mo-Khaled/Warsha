import 'package:json_annotation/json_annotation.dart';

part 'register_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class RegisterRequestModel {
  final String fullName;
  final String? nameAr;
  final String email;
  final String password;
  final String? phone;
  final String role;

  const RegisterRequestModel({
    required this.fullName,
    this.nameAr,
    required this.email,
    required this.password,
    this.phone,
    required this.role,
  });

  factory RegisterRequestModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterRequestModelToJson(this);
}
