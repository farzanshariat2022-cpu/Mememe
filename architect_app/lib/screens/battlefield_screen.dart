// lib/screens/battlefield_screen.dart
//
// Module B: The Battlefield — RPG-style daily quest list.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/daily_log_model.dart';
import '../services/firestore_service.dart';
import '../services/xp_service.dart';
import '../utils/constants.dart';
import '../widgets/quest_card.dart';

class BattlefieldScreen extends StatefulWidget {
  const BattlefieldScreen({super.key});

  @override
  State<BattlefieldScreen> createState() => _BattlefieldScreenState();
}

class _BattlefieldScreenState extends State<BattlefieldScreen> {
  final _firestoreService = FirestoreService();
  final DateTime _today = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Center(child: Text('Not signed in.'));
    }

    return StreamBuilder<DailyLog>(
      stream: _firestoreService.dailyLogStream(uid, _today),
      builder: (context, snap) {
        final log = snap.data;
        if (log == null) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF7B5CFF)));
        }

        final sideQuests = AppConstants.sideQuestPool
            .where((q) => log.sideQuestIdsForToday.contains(q.id))
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THE BATTLEFIELD',
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Main quests are non-negotiable. Side quests sharpen your edge.',
                style: GoogleFonts.inter(color: Colors.white54, fontSize: 12.5),
              ),
              const SizedBox(height: 20),

              _sectionTitle('MAIN QUESTS'),
              const SizedBox(height: 10),
              QuestCard(
                title: 'Deep Study Block (50 min)',
                description:
                    'Focused, phone-away study session. Repeat up to 3x/day.',
                xpReward: AppConstants.xpStudyBlock,
                currentCount: log.studyBlocksCompleted,
                targetCount: 3,
                accentColor: const Color(0xFF3B82F6),
                onAction: () => _completeAction(
                    uid, log, XpService.completeStudyBlock(log)),
              ),
              QuestCard(
                title: 'The Red Zone (60 min)',
                description:
                    'Attack your single hardest task of the day, uninterrupted.',
                xpReward: AppConstants.xpRedZone,
                currentCount: log.redZoneSessionsCompleted,
                targetCount: 1,
                accentColor: const Color(0xFFDC2626),
                onAction: () =>
                    _completeAction(uid, log, XpService.completeRedZone(log)),
              ),
              QuestCard(
                title: 'Workout (45 min)',
                description: 'Physical training. Body fuels mind.',
                xpReward: AppConstants.xpWorkout,
                currentCount: log.workoutSessionsCompleted,
                targetCount: 1,
                accentColor: const Color(0xFFEF4444),
                onAction: () =>
                    _completeAction(uid, log, XpService.completeWorkout(log)),
              ),

              const SizedBox(height: 24),
              _sectionTitle('SIDE QUESTS — TODAY'),
              const SizedBox(height: 10),
              ...sideQuests.map((q) => QuestCard(
                    title: q.title,
                    description: q.description,
                    xpReward: q.xp,
                    isToggle: true,
                    completed: log.sideQuestsCompleted[q.id] == true,
                    accentColor: const Color(0xFFF59E0B),
                    onAction: () => _completeAction(
                        uid, log, XpService.completeSideQuest(log, q.id)),
                  )),

              const SizedBox(height: 24),
              _sectionTitle('REPORT SETBACKS (honesty = growth)'),
              const SizedBox(height: 10),
              _reportRow(
                icon: Icons.phone_iphone,
                label: 'Log unplanned phone use (+30 min)',
                color: Colors.orange,
                onTap: () => _completeAction(
                    uid, log, XpService.reportPhoneUse(log, 30)),
              ),
              _reportRow(
                icon: Icons.sentiment_dissatisfied,
                label: 'Log a regretful joke (-10 XP)',
                color: Colors.redAccent,
                onTap: () => _completeAction(
                    uid, log, XpService.reportRegretfulJoke(log)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.orbitron(
        color: Colors.white38,
        fontSize: 12,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _reportRow({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: const Color(0xFF1B1B2E),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.inter(color: Colors.white70, fontSize: 13),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _completeAction(
      String uid, DailyLog log, (DailyLog, int) result) async {
    final (updatedLog, xpDelta) = result;
    await _firestoreService.applyDailyLogUpdate(uid, updatedLog, xpDelta);
  }
}
