// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intent_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntentResponse _$IntentResponseFromJson(Map<String, dynamic> json) =>
    IntentResponse(
      text: json['text'] as String,
      intent: json['intent'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      entities: (json['entities'] as List<dynamic>)
          .map((e) => Entity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$IntentResponseToJson(IntentResponse instance) =>
    <String, dynamic>{
      'text': instance.text,
      'intent': instance.intent,
      'confidence': instance.confidence,
      'entities': instance.entities,
    };

Entity _$EntityFromJson(Map<String, dynamic> json) =>
    Entity(entity: json['entity'] as String, text: json['text'] as String);

Map<String, dynamic> _$EntityToJson(Entity instance) => <String, dynamic>{
  'entity': instance.entity,
  'text': instance.text,
};
