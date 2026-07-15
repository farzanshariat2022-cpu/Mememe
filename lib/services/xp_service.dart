// lib/services/xp_service.dart
//
// Encapsulates the RPG rules: what actions grant/deduct XP, and how
// those actions update the DailyLog. Screens call these helpers instead
// of hand-rolling XP math, keeping the game design in one auditable place.

import '../models/daily_log_model.dart';
import '../utils/constants.dart';

class XpService {
  /// +10 XP, +50 study minutes, +1 study block.
  static (DailyLog, int) completeStudyBlock(DailyLog log) {
    final updated = log.copyWith(
      studyMinutes: log.studyMinutes + 50,
      studyBlocksCompleted: log.studyBlocksCompleted + 1,
    );
    return (updated, AppConstants.xpStudyBlock);
  }

  /// +20 XP, +60 study minutes (counts toward Mana too), +1 red zone session.
  static (DailyLog, int) completeRedZone(DailyLog log) {
    final updated = log.copyWith(
      studyMinutes: log.studyMinutes + 60,
      redZoneSessionsCompleted: log.redZoneSessionsCompleted + 1,
    );
    return (updated, AppConstants.xpRedZone);
  }

  /// +15 XP, +45 workout minutes, +1 workout session.
  static (DailyLog, int) completeWorkout(DailyLog log) {
    final updated = log.copyWith(
      workoutMinutes: log.workoutMinutes + 45,
      workoutSessionsCompleted: log.workoutSessionsCompleted + 1,
    );
    return (updated, AppConstants.xpWorkout);
  }

  /// +5 XP, marks a specific side quest complete & +1 social mission.
  static (DailyLog, int) completeSideQuest(DailyLog log, String questId) {
    if (log.sideQuestsCompleted[questId] == true) {
      return (log, 0); // already completed, no double-dipping
    }
    final newMap = Map<String, bool>.from(log.sideQuestsCompleted);
    newMap[questId] = true;
    final updated = log.copyWith(
      sideQuestsCompleted: newMap,
      socialMissionsCompleted: log.socialMissionsCompleted + 1,
    );
    return (updated, AppConstants.xpSideQuest);
  }

  /// +5 XP for completing the daily mistake analysis form.
  static int mistakeAnalyzedXp() => AppConstants.xpMistakeAnalyzed;

  /// Report unplanned phone use. Deducts 5 XP per 30 min *over* the
  /// free daily budget (30 min). Returns (updatedLog, xpDelta - negative).
  static (DailyLog, int) reportPhoneUse(DailyLog log, int additionalMinutes) {
    final previousTotal = log.unplannedPhoneMinutes;
    final newTotal = previousTotal + additionalMinutes;

    int penaltyFor(int minutes) {
      final over = minutes - AppConstants.freePhoneMinutesPerDay;
      if (over <= 0) return 0;
      final blocksOver = (over / 30).ceil();
      return blocksOver * AppConstants.xpPenaltyPhonePer30Min;
    }

    final penaltyBefore = penaltyFor(previousTotal);
    final penaltyAfter = penaltyFor(newTotal);
    final incrementalPenalty = penaltyAfter - penaltyBefore;

    final updated = log.copyWith(unplannedPhoneMinutes: newTotal);
    return (updated, -incrementalPenalty);
  }

  /// -10 XP, self-reported "regretful joke".
  static (DailyLog, int) reportRegretfulJoke(DailyLog log) {
    final updated = log.copyWith(regretfulJokes: log.regretfulJokes + 1);
    return (updated, -AppConstants.xpPenaltyRegretfulJoke);
  }
}
