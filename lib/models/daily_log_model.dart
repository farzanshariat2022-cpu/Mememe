// lib/models/daily_log_model.dart
//
// Maps to Firestore document: users/{userId}/daily_logs/{YYYY-MM-DD}
//
// This is the heart of "The War of the Day" — everything the dashboard,
// battlefield, and XP engine need for a single day lives here.

import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class DailyLog {
  final String dateId; // YYYY-MM-DD
  final String personaName;
  final String enemyName;

  // Status bars
  final int studyMinutes; // Mana
  final int workoutMinutes; // Strength
  final int socialMissionsCompleted; // Influence

  // Main quest progress (counts of completed reps)
  final int studyBlocksCompleted; // 50-min blocks
  final int redZoneSessionsCompleted; // 60-min hardest-task sessions
  final int workoutSessionsCompleted; // 45-min workouts

  // Side quests: quest id -> completed
  final Map<String, bool> sideQuestsCompleted;
  final List<String> sideQuestIdsForToday;

  // Penalties (self-reported)
  final int unplannedPhoneMinutes;
  final int regretfulJokes;

  // XP earned specifically today (for a nice "+XP today" display)
  final int xpEarnedToday;

  DailyLog({
    required this.dateId,
    required this.personaName,
    required this.enemyName,
    this.studyMinutes = 0,
    this.workoutMinutes = 0,
    this.socialMissionsCompleted = 0,
    this.studyBlocksCompleted = 0,
    this.redZoneSessionsCompleted = 0,
    this.workoutSessionsCompleted = 0,
    Map<String, bool>? sideQuestsCompleted,
    List<String>? sideQuestIdsForToday,
    this.unplannedPhoneMinutes = 0,
    this.regretfulJokes = 0,
    this.xpEarnedToday = 0,
  })  : sideQuestsCompleted = sideQuestsCompleted ?? {},
        sideQuestIdsForToday = sideQuestIdsForToday ?? [];

  static String idForDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  factory DailyLog.freshForDate(DateTime date) {
    final seed = AppConstants.seedForDate(date);
    final persona = AppConstants.pickPersonaForSeed(seed);
    final enemy = AppConstants.pickEnemyForSeed(seed);
    final sideQuests = AppConstants.pickSideQuestsForSeed(seed);
    return DailyLog(
      dateId: idForDate(date),
      personaName: persona.name,
      enemyName: enemy.name,
      sideQuestIdsForToday: sideQuests.map((q) => q.id).toList(),
    );
  }

  factory DailyLog.fromMap(String dateId, Map<String, dynamic> map) {
    return DailyLog(
      dateId: dateId,
      personaName: map['personaName'] ?? '',
      enemyName: map['enemyName'] ?? '',
      studyMinutes: (map['studyMinutes'] ?? 0) as int,
      workoutMinutes: (map['workoutMinutes'] ?? 0) as int,
      socialMissionsCompleted: (map['socialMissionsCompleted'] ?? 0) as int,
      studyBlocksCompleted: (map['studyBlocksCompleted'] ?? 0) as int,
      redZoneSessionsCompleted: (map['redZoneSessionsCompleted'] ?? 0) as int,
      workoutSessionsCompleted: (map['workoutSessionsCompleted'] ?? 0) as int,
      sideQuestsCompleted: Map<String, bool>.from(
          map['sideQuestsCompleted'] ?? <String, bool>{}),
      sideQuestIdsForToday:
          List<String>.from(map['sideQuestIdsForToday'] ?? <String>[]),
      unplannedPhoneMinutes: (map['unplannedPhoneMinutes'] ?? 0) as int,
      regretfulJokes: (map['regretfulJokes'] ?? 0) as int,
      xpEarnedToday: (map['xpEarnedToday'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'personaName': personaName,
      'enemyName': enemyName,
      'studyMinutes': studyMinutes,
      'workoutMinutes': workoutMinutes,
      'socialMissionsCompleted': socialMissionsCompleted,
      'studyBlocksCompleted': studyBlocksCompleted,
      'redZoneSessionsCompleted': redZoneSessionsCompleted,
      'workoutSessionsCompleted': workoutSessionsCompleted,
      'sideQuestsCompleted': sideQuestsCompleted,
      'sideQuestIdsForToday': sideQuestIdsForToday,
      'unplannedPhoneMinutes': unplannedPhoneMinutes,
      'regretfulJokes': regretfulJokes,
      'xpEarnedToday': xpEarnedToday,
      'lastUpdated': FieldValue.serverTimestamp(),
    };
  }

  DailyLog copyWith({
    int? studyMinutes,
    int? workoutMinutes,
    int? socialMissionsCompleted,
    int? studyBlocksCompleted,
    int? redZoneSessionsCompleted,
    int? workoutSessionsCompleted,
    Map<String, bool>? sideQuestsCompleted,
    int? unplannedPhoneMinutes,
    int? regretfulJokes,
    int? xpEarnedToday,
  }) {
    return DailyLog(
      dateId: dateId,
      personaName: personaName,
      enemyName: enemyName,
      studyMinutes: studyMinutes ?? this.studyMinutes,
      workoutMinutes: workoutMinutes ?? this.workoutMinutes,
      socialMissionsCompleted:
          socialMissionsCompleted ?? this.socialMissionsCompleted,
      studyBlocksCompleted: studyBlocksCompleted ?? this.studyBlocksCompleted,
      redZoneSessionsCompleted:
          redZoneSessionsCompleted ?? this.redZoneSessionsCompleted,
      workoutSessionsCompleted:
          workoutSessionsCompleted ?? this.workoutSessionsCompleted,
      sideQuestsCompleted: sideQuestsCompleted ?? this.sideQuestsCompleted,
      sideQuestIdsForToday: sideQuestIdsForToday,
      unplannedPhoneMinutes:
          unplannedPhoneMinutes ?? this.unplannedPhoneMinutes,
      regretfulJokes: regretfulJokes ?? this.regretfulJokes,
      xpEarnedToday: xpEarnedToday ?? this.xpEarnedToday,
    );
  }

  double get manaProgress =>
      (studyMinutes / AppConstants.dailyStudyGoalMinutes).clamp(0.0, 1.0);
  double get strengthProgress =>
      (workoutMinutes / AppConstants.dailyWorkoutGoalMinutes).clamp(0.0, 1.0);
  double get influenceProgress =>
      (socialMissionsCompleted / AppConstants.dailySocialGoalMissions)
          .clamp(0.0, 1.0);
}
