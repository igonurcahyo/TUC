import 'package:json_annotation/json_annotation.dart';

part 'intent_response.g.dart';

@JsonSerializable()
class IntentResponse {
  final String text;
  final String intent;
  final double confidence;
  final List<Entity> entities;

  IntentResponse({
    required this.text,
    required this.intent,
    required this.confidence,
    required this.entities,
  });

  factory IntentResponse.fromJson(Map<String, dynamic> json) =>
      _$IntentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$IntentResponseToJson(this);

  @override
  String toString() {
    return 'IntentResponse(text: $text, intent: $intent, confidence: $confidence, entities: ${entities.length})';
  }
}

@JsonSerializable()
class Entity {
  final String entity;
  final String text;

  Entity({
    required this.entity,
    required this.text,
  });

  factory Entity.fromJson(Map<String, dynamic> json) =>
      _$EntityFromJson(json);

  Map<String, dynamic> toJson() => _$EntityToJson(this);

  @override
  String toString() {
    return 'Entity(entity: $entity, text: $text)';
  }
}
