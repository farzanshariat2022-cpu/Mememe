// lib/utils/constants.dart
//
// Central place for all static game data: personas, daily enemies,
// side-quest pool, XP rewards/penalties, and the 10-level progression.
// Keeping this data-driven means Farzan can tweak his "game design"
// without touching any UI or business logic code.

import 'dart:math';

/// A "Persona" is the mindset the app assigns to Farzan for the day.
class Persona {
  final String name;
  final String title;
  final String mantra;
  final String icon; // emoji used as a lightweight avatar

  const Persona({
    required this.name,
    required this.title,
    required this.mantra,
    required this.icon,
  });
}

/// A "Daily Enemy" is the obstacle the app declares war on today,
/// paired with a short tactical strategy to defeat it.
class DailyEnemy {
  final String name;
  final String strategy;
  final String icon;

  const DailyEnemy({
    required this.name,
    required this.strategy,
    required this.icon,
  });
}

class SideQuest {
  final String id;
  final String title;
  final String description;
  final int xp;

  const SideQuest({
    required this.id,
    required this.title,
    required this.description,
    this.xp = 5,
  });
}

class LevelDef {
  final int level;
  final String title;
  final int xpRequired; // cumulative XP needed to reach this level

  const LevelDef({
    required this.level,
    required this.title,
    required this.xpRequired,
  });
}

class AppConstants {
  AppConstants._();

  // ---------------- Daily Goals ----------------
  static const int dailyStudyGoalMinutes = 420; // Mana
  static const int dailyWorkoutGoalMinutes = 45; // Strength
  static const int dailySocialGoalMissions = 5; // Influence

  // ---------------- XP Economy ----------------
  static const int xpStudyBlock = 10; // per 50-min block
  static const int xpRedZone = 20; // per 60-min red zone session
  static const int xpWorkout = 15; // per 45-min workout
  static const int xpSideQuest = 5;
  static const int xpMistakeAnalyzed = 5;

  static const int xpPenaltyPhonePer30Min = 5; // over the 30-min free budget
  static const int xpPenaltyRegretfulJoke = 10;
  static const int freePhoneMinutesPerDay = 30;

  // ---------------- Personas ----------------
  static const List<Persona> personas = [
    Persona(
      name: 'Patrick Jane',
      title: 'The Mentalist',
      mantra: 'Read the room before the room reads you.',
      icon: '🎩',
    ),
    Persona(
      name: 'Nikola Tesla',
      title: 'The Visionary Inventor',
      mantra: 'Discipline the mind; the world will follow.',
      icon: '⚡',
    ),
    Persona(
      name: 'Sherlock Holmes',
      title: 'The Deductive Genius',
      mantra: 'You see, but you do not observe. Today, observe everything.',
      icon: '🔍',
    ),
    Persona(
      name: 'Hannibal Lecter',
      title: 'The Silent Strategist',
      mantra: 'Control your impulses. Let silence be your weapon.',
      icon: '♟️',
    ),
    Persona(
      name: 'Tony Stark',
      title: 'The Charismatic Builder',
      mantra: 'Genius is 1% talent, 99% relentless iteration.',
      icon: '🛠️',
    ),
    Persona(
      name: 'Light Yagami',
      title: 'The Master Planner',
      mantra: 'Everything happens according to plan.',
      icon: '📓',
    ),
    Persona(
      name: 'The Silent Philosopher',
      title: 'Farzan\'s Own Shadow',
      mantra: 'Withdraw to think. Return to conquer.',
      icon: '🕯️',
    ),
  ];

  static Persona pickPersonaForSeed(int seed) {
    final rng = Random(seed);
    return personas[rng.nextInt(personas.length)];
  }

  // ---------------- Daily Enemies ----------------
  static const List<DailyEnemy> enemies = [
    DailyEnemy(
      name: 'Mobile Phone',
      strategy:
          'Grayscale mode on. Phone in another room during study blocks.',
      icon: '📱',
    ),
    DailyEnemy(
      name: 'Self-Doubt',
      strategy: 'Write down the doubt, then write the evidence against it.',
      icon: '🌫️',
    ),
    DailyEnemy(
      name: 'Laziness',
      strategy: 'The 2-minute rule: start the task for just 2 minutes.',
      icon: '🛌',
    ),
    DailyEnemy(
      name: 'Overthinking',
      strategy: 'Set a 5-minute timer to decide, then act regardless.',
      icon: '🧠',
    ),
    DailyEnemy(
      name: 'Social Anxiety',
      strategy: 'One small social risk before noon. Momentum beats comfort.',
      icon: '🎭',
    ),
    DailyEnemy(
      name: 'Perfectionism',
      strategy: 'Ship the ugly first draft. Refine only after it exists.',
      icon: '🪞',
    ),
    DailyEnemy(
      name: 'Distraction',
      strategy: 'Single-tab, single-task. One battlefield at a time.',
      icon: '🌀',
    ),
  ];

  static DailyEnemy pickEnemyForSeed(int seed) {
    final rng = Random(seed);
    return enemies[rng.nextInt(enemies.length)];
  }

  // ---------------- Side Quest Pool ----------------
  static const List<SideQuest> sideQuestPool = [
    SideQuest(
      id: 'social_scan',
      title: 'Social Scan',
      description:
          'Silently observe one person today. Write a short psychological profile in The Workshop.',
      xp: 5,
    ),
    SideQuest(
      id: 'whisper_joke',
      title: 'Whisper Joke',
      description: 'Tell one private, well-timed joke to someone today.',
      xp: 5,
    ),
    SideQuest(
      id: 'silent_guardian',
      title: 'Silent Guardian',
      description:
          'Do one small act of kindness today without anyone knowing it was you.',
      xp: 5,
    ),
    SideQuest(
      id: 'cold_read',
      title: 'Cold Read',
      description:
          'Guess one thing about a stranger\'s mood or mindset from body language alone.',
      xp: 5,
    ),
    SideQuest(
      id: 'eye_contact',
      title: 'Held Gaze',
      description:
          'Hold confident eye contact 1 second longer than usual in one conversation today.',
      xp: 5,
    ),
    SideQuest(
      id: 'compliment_stranger',
      title: 'Genuine Spark',
      description: 'Give one genuine, specific compliment to someone today.',
      xp: 5,
    ),
    SideQuest(
      id: 'deep_listen',
      title: 'Deep Listen',
      description:
          'In one conversation, focus 100% on listening. Ask one great follow-up question.',
      xp: 5,
    ),
  ];

  static List<SideQuest> pickSideQuestsForSeed(int seed, {int count = 3}) {
    final rng = Random(seed);
    final pool = List<SideQuest>.from(sideQuestPool)..shuffle(rng);
    return pool.take(count).toList();
  }

  // ---------------- Levels ----------------
  static const List<LevelDef> levels = [
    LevelDef(level: 1, title: 'Recruit', xpRequired: 0),
    LevelDef(level: 2, title: 'Initiate', xpRequired: 100),
    LevelDef(level: 3, title: 'Apprentice Strategist', xpRequired: 250),
    LevelDef(level: 4, title: 'Observer', xpRequired: 450),
    LevelDef(level: 5, title: 'Hunter', xpRequired: 700),
    LevelDef(level: 6, title: 'Analyst', xpRequired: 1000),
    LevelDef(level: 7, title: 'Silent Strategist', xpRequired: 1400),
    LevelDef(level: 8, title: 'Architect', xpRequired: 1900),
    LevelDef(level: 9, title: 'Mentalist', xpRequired: 2500),
    LevelDef(level: 10, title: 'Unbeatable Genius', xpRequired: 3200),
  ];

  static LevelDef levelForXp(int totalXp) {
    LevelDef current = levels.first;
    for (final l in levels) {
      if (totalXp >= l.xpRequired) {
        current = l;
      } else {
        break;
      }
    }
    return current;
  }

  static LevelDef? nextLevel(int totalXp) {
    final current = levelForXp(totalXp);
    final idx = levels.indexWhere((l) => l.level == current.level);
    if (idx == -1 || idx == levels.length - 1) return null;
    return levels[idx + 1];
  }

  /// Deterministic daily seed based on date, so persona/enemy/side-quests
  /// stay stable for the whole day but change every day.
  static int seedForDate(DateTime date) {
    return date.year * 10000 + date.month * 100 + date.day;
  }
}
