import 'package:json_annotation/json_annotation.dart';

part 'ai_models.g.dart';

@JsonSerializable()
class AiConversationSummaryModel {
  final String id;
  final String? vehicleId;
  final String? vehicleInfo;
  final String? lastMessage;
  final DateTime createdAt;

  const AiConversationSummaryModel({
    required this.id,
    this.vehicleId,
    this.vehicleInfo,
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
  final List<AiMessageModel> messages;

  const AiConversationModel({
    required this.id,
    this.vehicleId,
    this.vehicleInfo,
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

  const AiMessageModel({
    required this.id,
    required this.role,
    required this.message,
    required this.createdAt,
  });

  factory AiMessageModel.fromJson(Map<String, dynamic> json) =>
      _$AiMessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiMessageModelToJson(this);
}

@JsonSerializable()
class AiResponseModel {
  final String conversationId;
  final String response;
  final String? disclaimer;

  const AiResponseModel({
    required this.conversationId,
    required this.response,
    this.disclaimer,
  });

  factory AiResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AiResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AiResponseModelToJson(this);
}
