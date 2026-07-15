// lib/services/firestore_service.dart
//
// All Firestore reads/writes go through this service so screens stay
// free of database plumbing. Collections used:
//
//   users/{userId}
//   users/{userId}/daily_logs/{YYYY-MM-DD}
//   users/{userId}/analyses/{YYYY-MM-DD}
//   users/{userId}/profiles/{profileId}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/daily_log_model.dart';
import '../models/profile_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _users.doc(uid);

  CollectionReference<Map<String, dynamic>> _dailyLogs(String uid) =>
      _userDoc(uid).collection('daily_logs');

  CollectionReference<Map<String, dynamic>> _analyses(String uid) =>
      _userDoc(uid).collection('analyses');

  CollectionReference<Map<String, dynamic>> _profiles(String uid) =>
      _userDoc(uid).collection('profiles');

  // ---------------- User document ----------------

  Stream<ArchitectUser> userStream(String uid) {
    return _userDoc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return ArchitectUser.newUser(uid);
      }
      return ArchitectUser.fromMap(uid, snap.data()!);
    });
  }

  Future<void> ensureUserDocExists(String uid, {String displayName = 'Farzan'}) async {
    final doc = await _userDoc(uid).get();
    if (!doc.exists) {
      await _userDoc(uid).set(ArchitectUser.newUser(uid, displayName: displayName).toMap());
    }
  }

  /// Atomically add (or subtract, if negative) XP and recompute level.
  Future<void> addXp(String uid, int delta) async {
    await _db.runTransaction((transaction) async {
      final ref = _userDoc(uid);
      final snap = await transaction.get(ref);
      final currentXp = snap.exists ? ((snap.data()?['totalXp'] ?? 0) as int) : 0;
      final newXp = (currentXp + delta).clamp(0, 1 << 30);
      final newLevel = AppConstants.levelForXp(newXp).level;
      transaction.set(
        ref,
        {'totalXp': newXp, 'level': newLevel},
        SetOptions(merge: true),
      );
    });
  }

  // ---------------- Daily logs ----------------

  Stream<DailyLog> dailyLogStream(String uid, DateTime date) {
    final id = DailyLog.idForDate(date);
    return _dailyLogs(uid).doc(id).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return DailyLog.freshForDate(date);
      }
      return DailyLog.fromMap(id, snap.data()!);
    });
  }

  Future<DailyLog> getOrCreateDailyLog(String uid, DateTime date) async {
    final id = DailyLog.idForDate(date);
    final ref = _dailyLogs(uid).doc(id);
    final snap = await ref.get();
    if (snap.exists && snap.data() != null) {
      return DailyLog.fromMap(id, snap.data()!);
    }
    final fresh = DailyLog.freshForDate(date);
    await ref.set(fresh.toMap());
    return fresh;
  }

  Future<void> saveDailyLog(String uid, DailyLog log) async {
    await _dailyLogs(uid).doc(log.dateId).set(log.toMap(), SetOptions(merge: true));
  }

  /// Convenience: apply a field delta + xp delta atomically-ish
  /// (Firestore merge writes are not a full transaction here, but since
  /// this is a single-user app with a single active client, a merge
  /// write is sufficient and keeps the code simple).
  Future<void> applyDailyLogUpdate(
    String uid,
    DailyLog updatedLog,
    int xpDelta,
  ) async {
    final withXp = updatedLog.copyWith(
      xpEarnedToday: updatedLog.xpEarnedToday + xpDelta,
    );
    await saveDailyLog(uid, withXp);
    await addXp(uid, xpDelta);
  }

  // ---------------- Mistake analyses ----------------

  Stream<MistakeAnalysis> analysisStream(String uid, DateTime date) {
    final id = DailyLog.idForDate(date);
    return _analyses(uid).doc(id).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return MistakeAnalysis.empty(id);
      }
      return MistakeAnalysis.fromMap(id, snap.data()!);
    });
  }

  Future<void> saveAnalysis(String uid, MistakeAnalysis analysis) async {
    await _analyses(uid).doc(analysis.dateId).set(analysis.toMap(), SetOptions(merge: true));
  }

  // ---------------- Profile builder (CRUD) ----------------

  Stream<List<PersonProfile>> profilesStream(String uid) {
    return _profiles(uid).orderBy('updatedAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((d) => PersonProfile.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<String> createProfile(String uid, PersonProfile profile) async {
    final ref = await _profiles(uid).add(profile.toMap());
    return ref.id;
  }

  Future<void> updateProfile(String uid, PersonProfile profile) async {
    await _profiles(uid).doc(profile.id).set(profile.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteProfile(String uid, String profileId) async {
    await _profiles(uid).doc(profileId).delete();
  }
}
