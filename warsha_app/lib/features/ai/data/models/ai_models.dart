import 'package:json_annotation/json_annotation.dart';

part 'ai_models.g.dart';

@JsonSerializable()
class AiConversationSummaryModel {
  final String id;
  final String? vehicleId;
  final String? vehicleInfo;
  final String? vehicleInfoAr;
  final String? lastMessage;
  final DateTime createdAt;

  const AiConversationSummaryModel({
    required this.id,
    this.vehicleId,
    this.vehicleInfo,
    this.vehicleInfoAr,
    this.lastMessage,
    required this.createdAt,
  });

  factory AiConversationSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$AiConversationSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiConversationSummaryModelToJson(this);
}

@JsonSerializable()
class AiConversationModel {
  final String id;
  final String? vehicleId;
  final String? vehicleInfo;
  final String? vehicleInfoAr;
  final List<AiMessageModel> messages;

  const AiConversationModel({
    required this.id,
    this.vehicleId,
    this.vehicleInfo,
    this.vehicleInfoAr,
    required this.messages,
  });

  factory AiConversationModel.fromJson(Map<String, dynamic> json) =>
      _$AiConversationModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiConversationModelToJson(this);
}

@JsonSerializable()
class AiMessageModel {
  final String id;
  final String role;
  final String message;
  final DateTime createdAt;
  @JsonKey(defaultValue: [])
  final List<AiSourceModel> sources;

  const AiMessageModel({
    required this.id,
    required this.role,
    required this.message,
    required this.createdAt,
    this.sources = const [],
  });

  factory AiMessageModel.fromJson(Map<String, dynamic> json) =>
      _$AiMessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiMessageModelToJson(this);
}

@JsonSerializable()
class AiSourceModel {
  final String title;
  final String url;

  const AiSourceModel({required this.title, required this.url});

  factory AiSourceModel.fromJson(Map<String, dynamic> json) =>
      _$AiSourceModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiSourceModelToJson(this);
}

@JsonSerializable()
class AiResponseModel {
  final String conversationId;
  final String response;
  final String? disclaimer;
  @JsonKey(defaultValue: [])
  final List<AiSourceModel> sources;

  const AiResponseModel({
    required this.conversationId,
    required this.response,
    this.disclaimer,
    this.sources = const [],
  });

  factory AiResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AiResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiResponseModelToJson(this);
}
