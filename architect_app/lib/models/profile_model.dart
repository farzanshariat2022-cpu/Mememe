// lib/models/profile_model.dart
//
// Maps to Firestore document: users/{userId}/profiles/{profileId}
// Used by the "Profile Builder" CRUD tool in The Genius Workshop.

import 'package:cloud_firestore/cloud_firestore.dart';

class PersonProfile {
  final String id;
  final String name;
  final String archetype; // e.g. "ENFJ - The Protagonist"
  final String strengths;
  final String weaknesses;
  final String triggerPoints;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  PersonProfile({
    required this.id,
    required this.name,
    required this.archetype,
    required this.strengths,
    required this.weaknesses,
    required this.triggerPoints,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PersonProfile.newProfile({
    required String id,
    required String name,
    required String archetype,
    String strengths = '',
    String weaknesses = '',
    String triggerPoints = '',
    String notes = '',
  }) {
    final now = DateTime.now();
    return PersonProfile(
      id: id,
      name: name,
      archetype: archetype,
      strengths: strengths,
      weaknesses: weaknesses,
      triggerPoints: triggerPoints,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory PersonProfile.fromMap(String id, Map<String, dynamic> map) {
    return PersonProfile(
      id: id,
      name: map['name'] ?? '',
      archetype: map['archetype'] ?? '',
      strengths: map['strengths'] ?? '',
      weaknesses: map['weaknesses'] ?? '',
      triggerPoints: map['triggerPoints'] ?? '',
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: (map['updatedAt'] is Timestamp)
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'archetype': archetype,
      'strengths': strengths,
      'weaknesses': weaknesses,
      'triggerPoints': triggerPoints,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  PersonProfile copyWith({
    String? name,
    String? archetype,
    String? strengths,
    String? weaknesses,
    String? triggerPoints,
    String? notes,
  }) {
    return PersonProfile(
      id: id,
      name: name ?? this.name,
      archetype: archetype ?? this.archetype,
      strengths: strengths ?? this.strengths,
      weaknesses: weaknesses ?? this.weaknesses,
      triggerPoints: triggerPoints ?? this.triggerPoints,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// Maps to Firestore document: users/{userId}/analyses/{YYYY-MM-DD}
/// Used by the "Daily Mistake Analysis" form.
class MistakeAnalysis {
  final String dateId;
  final String mistake;
  final String rootCause;
  final String tomorrowPlan;
  final bool analyzed; // whether it has been filled/awarded XP
  final DateTime updatedAt;

  MistakeAnalysis({
    required this.dateId,
    required this.mistake,
    required this.rootCause,
    required this.tomorrowPlan,
    required this.analyzed,
    required this.updatedAt,
  });

  factory MistakeAnalysis.empty(String dateId) {
    return MistakeAnalysis(
      dateId: dateId,
      mistake: '',
      rootCause: '',
      tomorrowPlan: '',
      analyzed: false,
      updatedAt: DateTime.now(),
    );
  }

  factory MistakeAnalysis.fromMap(String dateId, Map<String, dynamic> map) {
    return MistakeAnalysis(
      dateId: dateId,
      mistake: map['mistake'] ?? '',
      rootCause: map['rootCause'] ?? '',
      tomorrowPlan: map['tomorrowPlan'] ?? '',
      analyzed: map['analyzed'] ?? false,
      updatedAt: (map['updatedAt'] is Timestamp)
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'mistake': mistake,
      'rootCause': rootCause,
      'tomorrowPlan': tomorrowPlan,
      'analyzed': analyzed,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
