// lib/models/user_model.dart
//
// Maps to Firestore document: users/{userId}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class ArchitectUser {
  final String uid;
  final String displayName;
  final int totalXp;
  final int level;
  final DateTime createdAt;

  ArchitectUser({
    required this.uid,
    required this.displayName,
    required this.totalXp,
    required this.level,
    required this.createdAt,
  });

  factory ArchitectUser.newUser(String uid, {String displayName = 'Farzan'}) {
    return ArchitectUser(
      uid: uid,
      displayName: displayName,
      totalXp: 0,
      level: 1,
      createdAt: DateTime.now(),
    );
  }

  factory ArchitectUser.fromMap(String uid, Map<String, dynamic> map) {
    return ArchitectUser(
      uid: uid,
      displayName: map['displayName'] ?? 'Farzan',
      totalXp: (map['totalXp'] ?? 0) as int,
      level: (map['level'] ?? 1) as int,
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'totalXp': totalXp,
      'level': level,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  LevelDef get levelDef => AppConstants.levelForXp(totalXp);
  LevelDef? get nextLevelDef => AppConstants.nextLevel(totalXp);

  /// Progress (0.0 - 1.0) toward the next level, for progress bars.
  double get levelProgress {
    final current = levelDef;
    final next = nextLevelDef;
    if (next == null) return 1.0;
    final span = next.xpRequired - current.xpRequired;
    final progressIntoLevel = totalXp - current.xpRequired;
    if (span <= 0) return 1.0;
    return (progressIntoLevel / span).clamp(0.0, 1.0);
  }
}
