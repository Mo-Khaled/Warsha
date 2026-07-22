import 'package:json_annotation/json_annotation.dart';

part 'update_profile_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateProfileRequestModel {
  final String? fullName;
  final String? nameAr;
  final String? profileImage;

  const UpdateProfileRequestModel({this.fullName, this.nameAr, this.profileImage});

  factory UpdateProfileRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProfileRequestModelToJson(this);
}
