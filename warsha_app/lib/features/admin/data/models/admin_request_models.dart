import 'package:json_annotation/json_annotation.dart';

part 'admin_request_models.g.dart';

@JsonSerializable()
class AdminBroadcastRequestModel {
  final String type;
  final String title;
  final String message;

  const AdminBroadcastRequestModel({
    required this.type,
    required this.title,
    required this.message,
  });

  factory AdminBroadcastRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AdminBroadcastRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBroadcastRequestModelToJson(this);
}

@JsonSerializable()
class AdminLookupRequestModel {
  final String name;
  final String? nameAr;

  const AdminLookupRequestModel({required this.name, this.nameAr});

  factory AdminLookupRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AdminLookupRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdminLookupRequestModelToJson(this);
}

@JsonSerializable()
class AdminServiceRequestModel {
  final String categoryId;
  final String name;
  final String? description;
  final bool requiresMileage;

  const AdminServiceRequestModel({
    required this.categoryId,
    required this.name,
    this.description,
    this.requiresMileage = false,
  });

  factory AdminServiceRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AdminServiceRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdminServiceRequestModelToJson(this);
}

@JsonSerializable()
class WorkshopPendingUpdateModel {
  final String id;
  final String workshopId;
  final String fieldName;
  final String? oldValue;
  final String? newValue;
  final String status;

  const WorkshopPendingUpdateModel({
    required this.id,
    required this.workshopId,
    required this.fieldName,
    this.oldValue,
    this.newValue,
    required this.status,
  });

  factory WorkshopPendingUpdateModel.fromJson(Map<String, dynamic> json) =>
      _$WorkshopPendingUpdateModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkshopPendingUpdateModelToJson(this);
}
