// lib/screens/workshop_screen.dart
//
// Module C: The Genius Workshop — Daily Mistake Analysis + entry point
// to the Profile Builder CRUD tool.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/profile_model.dart';
import '../services/firestore_service.dart';
import '../services/xp_service.dart';
import 'profile_builder_screen.dart';

class WorkshopScreen extends StatefulWidget {
  const WorkshopScreen({super.key});

  @override
  State<WorkshopScreen> createState() => _WorkshopScreenState();
}

class _WorkshopScreenState extends State<WorkshopScreen> {
  final _firestoreService = FirestoreService();
  final DateTime _today = DateTime.now();

  final _mistakeController = TextEditingController();
  final _rootCauseController = TextEditingController();
  final _tomorrowController = TextEditingController();

  bool _initialized = false;
  bool _analyzed = false;

  @override
  void dispose() {
    _mistakeController.dispose();
    _rootCauseController.dispose();
    _tomorrowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Center(child: Text('Not signed in.'));
    }

    return StreamBuilder<MistakeAnalysis>(
      stream: _firestoreService.analysisStream(uid, _today),
      builder: (context, snap) {
        final analysis = snap.data;
        if (analysis != null && !_initialized) {
          _mistakeController.text = analysis.mistake;
          _rootCauseController.text = analysis.rootCause;
          _tomorrowController.text = analysis.tomorrowPlan;
          _analyzed = analysis.analyzed;
          _initialized = true;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THE GENIUS WORKSHOP',
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Where the Silent Philosopher processes the day.',
                style: GoogleFonts.inter(color: Colors.white54, fontSize: 12.5),
              ),
              const SizedBox(height: 20),

              _buildProfileBuilderEntry(context),
              const SizedBox(height: 24),

              Text(
                'DAILY MISTAKE ANALYSIS',
                style: GoogleFonts.orbitron(
                  color: Colors.white38,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              _buildTextArea(
                controller: _mistakeController,
                label: 'What was my biggest mistake today?',
              ),
              const SizedBox(height: 12),
              _buildTextArea(
                controller: _rootCauseController,
                label: 'What was its root cause?',
              ),
              const SizedBox(height: 12),
              _buildTextArea(
                controller: _tomorrowController,
                label: 'What will I do differently tomorrow?',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => _saveAnalysis(uid, analysis),
                  icon: Icon(_analyzed ? Icons.check : Icons.save,
                      color: Colors.white),
                  label: Text(
                    _analyzed
                        ? 'Update Analysis'
                        : 'Save & Claim +5 XP',
                    style: GoogleFonts.orbitron(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7B5CFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileBuilderEntry(BuildContext context) {
    return Material(
      color: const Color(0xFF14142B),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ProfileBuilderScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF7B5CFF).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.groups_outlined,
                    color: Color(0xFF7B5CFF)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile Builder',
                      style: GoogleFonts.orbitron(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Build psychological profiles of the people around you.',
                      style:
                          GoogleFonts.inter(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextArea({
    required TextEditingController controller,
    required String label,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B2E),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white54,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: 3,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Write freely...',
              hintStyle: TextStyle(color: Colors.white24),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAnalysis(String uid, MistakeAnalysis? existing) async {
    final wasAlreadyAnalyzed = existing?.analyzed ?? false;

    final updated = MistakeAnalysis(
      dateId: existing?.dateId ??
          '${_today.year}-${_today.month.toString().padLeft(2, '0')}-${_today.day.toString().padLeft(2, '0')}',
      mistake: _mistakeController.text.trim(),
      rootCause: _rootCauseController.text.trim(),
      tomorrowPlan: _tomorrowController.text.trim(),
      analyzed: true,
      updatedAt: DateTime.now(),
    );

    await _firestoreService.saveAnalysis(uid, updated);

    // Award XP only the first time this day's analysis is completed.
    if (!wasAlreadyAnalyzed && updated.mistake.isNotEmpty) {
      await _firestoreService.addXp(uid, XpService.mistakeAnalyzedXp());
    }

    setState(() => _analyzed = true);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Analysis saved.')),
      );
    }
  }
}
