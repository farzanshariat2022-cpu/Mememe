// lib/screens/dashboard_screen.dart
//
// Module A: The Command Center — today's War of the Day overview.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/daily_log_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/ai_briefing_service.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import '../widgets/status_bar.dart';
import 'battlefield_screen.dart';
import 'workshop_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _firestoreService = FirestoreService();
  final _aiService = AiBriefingService();
  final _authService = AuthService();

  String? _briefing;
  bool _loadingBriefing = false;
  int _selectedTab = 0;

  final DateTime _today = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Not signed in.')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            _buildCommandCenter(uid),
            const BattlefieldScreen(),
            const WorkshopScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    return BottomNavigationBar(
      backgroundColor: const Color(0xFF14142B),
      currentIndex: _selectedTab,
      onTap: (i) => setState(() => _selectedTab = i),
      selectedItemColor: const Color(0xFF7B5CFF),
      unselectedItemColor: Colors.white38,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.shield_outlined), label: 'Command Center'),
        BottomNavigationBarItem(
            icon: Icon(Icons.local_fire_department_outlined),
            label: 'Battlefield'),
        BottomNavigationBarItem(
            icon: Icon(Icons.psychology_outlined), label: 'Workshop'),
      ],
    );
  }

  Widget _buildCommandCenter(String uid) {
    return StreamBuilder<ArchitectUser>(
      stream: _firestoreService.userStream(uid),
      builder: (context, userSnap) {
        final user = userSnap.data;
        return StreamBuilder<DailyLog>(
          stream: _firestoreService.dailyLogStream(uid, _today),
          builder: (context, logSnap) {
            final log = logSnap.data;
            if (user == null || log == null) {
              return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF7B5CFF)));
            }

            final persona = AppConstants.personas
                .firstWhere((p) => p.name == log.personaName,
                    orElse: () => AppConstants.personas.first);
            final enemy = AppConstants.enemies
                .firstWhere((e) => e.name == log.enemyName,
                    orElse: () => AppConstants.enemies.first);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(user),
                  const SizedBox(height: 20),
                  _buildPersonaCard(persona),
                  const SizedBox(height: 16),
                  _buildEnemyCard(enemy),
                  const SizedBox(height: 16),
                  _buildBriefingCard(persona, enemy, user),
                  const SizedBox(height: 24),
                  _buildStatusBars(log),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(ArchitectUser user) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THE WAR OF THE DAY',
                style: GoogleFonts.orbitron(
                  color: Colors.white38,
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Lvl ${user.levelDef.level} · ${user.levelDef.title}',
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: user.levelProgress,
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  valueColor:
                      const AlwaysStoppedAnimation(Color(0xFF7B5CFF)),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${user.totalXp} XP total',
                style: GoogleFonts.robotoMono(
                    color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.white38),
          onPressed: () => _authService.signOut(),
        ),
      ],
    );
  }

  Widget _buildPersonaCard(persona) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B5CFF), Color(0xFF4B2FCF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(persona.icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "TODAY'S PERSONA",
                  style: GoogleFonts.orbitron(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  '${persona.name} — ${persona.title}',
                  style: GoogleFonts.orbitron(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '"${persona.mantra}"',
                  style: GoogleFonts.inter(
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnemyCard(enemy) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF2B1414),
        border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(enemy.icon, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY ENEMY',
                  style: GoogleFonts.orbitron(
                    color: Colors.redAccent.withOpacity(0.8),
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  enemy.name,
                  style: GoogleFonts.orbitron(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  enemy.strategy,
                  style: GoogleFonts.inter(
                    color: Colors.white60,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBriefingCard(persona, enemy, ArchitectUser user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF14142B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome,
                  color: Color(0xFF7B5CFF), size: 18),
              const SizedBox(width: 8),
              Text(
                'DAILY MISSION BRIEFING',
                style: GoogleFonts.orbitron(
                  color: Colors.white70,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              if (!_loadingBriefing)
                IconButton(
                  icon: const Icon(Icons.refresh,
                      color: Colors.white38, size: 18),
                  onPressed: () =>
                      _generateBriefing(persona, enemy, user),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loadingBriefing)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: CircularProgressIndicator(
                    color: Color(0xFF7B5CFF), strokeWidth: 2),
              ),
            )
          else
            Text(
              _briefing ??
                  'Tap refresh to generate today\'s tactical briefing.',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _generateBriefing(persona, enemy, ArchitectUser user) async {
    setState(() => _loadingBriefing = true);
    final text = await _aiService.generateDailyBriefing(
      personaName: persona.name,
      enemyName: enemy.name,
      strategy: enemy.strategy,
      level: user.levelDef.level,
      levelTitle: user.levelDef.title,
    );
    if (mounted) {
      setState(() {
        _briefing = text;
        _loadingBriefing = false;
      });
    }
  }

  Widget _buildStatusBars(DailyLog log) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF14142B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STATUS',
            style: GoogleFonts.orbitron(
              color: Colors.white38,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          StatusBar(
            label: 'MANA (Focus)',
            icon: '🔮',
            progress: log.manaProgress,
            color: const Color(0xFF3B82F6),
            subtitle: '${log.studyMinutes} / ${AppConstants.dailyStudyGoalMinutes} min',
          ),
          StatusBar(
            label: 'STRENGTH (Physical)',
            icon: '💪',
            progress: log.strengthProgress,
            color: const Color(0xFFEF4444),
            subtitle:
                '${log.workoutMinutes} / ${AppConstants.dailyWorkoutGoalMinutes} min',
          ),
          StatusBar(
            label: 'INFLUENCE (Social)',
            icon: '🎯',
            progress: log.influenceProgress,
            color: const Color(0xFFF59E0B),
            subtitle:
                '${log.socialMissionsCompleted} / ${AppConstants.dailySocialGoalMissions} missions',
          ),
        ],
      ),
    );
  }
}
