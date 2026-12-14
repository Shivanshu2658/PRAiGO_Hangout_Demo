import 'dart:math' as math;

import 'package:flutter/foundation.dart';

// main hangout model, keep it immutable
class Hangout {
  Hangout({
    required this.id,
    required this.title,
    required this.location,
    required this.startTime,
    required this.maxParticipants,
    required this.creatorId,
    required List<String> participantIds,
  }) : participantIds = List<String>.unmodifiable(participantIds);

  final String id;
  final String title;
  final String location;
  final DateTime startTime;
  final int maxParticipants;
  final String creatorId;
  final List<String> participantIds;

  int get currentParticipants => participantIds.length;

  // clamp to 0 just in case
  int get remainingSpots => math.max(0, maxParticipants - currentParticipants);

  bool get isFull => currentParticipants >= maxParticipants;

  bool hasParticipant(String userId) => participantIds.contains(userId);

  Hangout copyWith({
    String? id,
    String? title,
    String? location,
    DateTime? startTime,
    int? maxParticipants,
    String? creatorId,
    List<String>? participantIds,
  }) {
    return Hangout(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      startTime: startTime ?? this.startTime,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      creatorId: creatorId ?? this.creatorId,
      participantIds: participantIds ?? this.participantIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'startTime': startTime.toIso8601String(),
      'maxParticipants': maxParticipants,
      'creatorId': creatorId,
      'participantIds': participantIds,
    };
  }

  factory Hangout.fromJson(Map<String, dynamic> json) {
    final rawParticipants =
        json['participantIds'] as List<dynamic>? ?? const [];
    return Hangout(
      id: json['id'] as String,
      title: json['title'] as String,
      location: json['location'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      maxParticipants: json['maxParticipants'] as int,
      creatorId: json['creatorId'] as String,
      participantIds: rawParticipants.map((e) => e as String).toList(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Hangout &&
        other.id == id &&
        other.title == title &&
        other.location == location &&
        other.startTime == startTime &&
        other.maxParticipants == maxParticipants &&
        other.creatorId == creatorId &&
        listEquals(other.participantIds, participantIds);
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    location,
    startTime,
    maxParticipants,
    creatorId,
    Object.hashAll(participantIds),
  );
}
