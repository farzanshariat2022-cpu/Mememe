// lib/screens/profile_builder_screen.dart
//
// Full CRUD tool for building psychological profiles of people
// Farzan interacts with. Maps to users/{uid}/profiles/{profileId}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/profile_model.dart';
import '../services/firestore_service.dart';

class ProfileBuilderScreen extends StatefulWidget {
  const ProfileBuilderScreen({super.key});

  @override
  State<ProfileBuilderScreen> createState() => _ProfileBuilderScreenState();
}

class _ProfileBuilderScreenState extends State<ProfileBuilderScreen> {
  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('Not signed in.')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        title: Text('Profile Builder',
            style: GoogleFonts.orbitron(color: Colors.white, fontSize: 18)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF7B5CFF),
        onPressed: () => _openEditor(context, uid, null),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<PersonProfile>>(
        stream: _firestoreService.profilesStream(uid),
        builder: (context, snap) {
          final profiles = snap.data ?? [];
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF7B5CFF)));
          }
          if (profiles.isEmpty) {
            return Center(
              child: Text(
                'No profiles yet.\nTap + to analyze your first subject.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: Colors.white38),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: profiles.length,
            itemBuilder: (context, i) {
              final p = profiles[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1B2E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  onTap: () => _openEditor(context, uid, p),
                  title: Text(p.name,
                      style: GoogleFonts.orbitron(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(p.archetype,
                      style: GoogleFonts.inter(color: Colors.white54)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () => _confirmDelete(context, uid, p),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, String uid, PersonProfile p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1B2E),
        title: Text('Delete "${p.name}"?',
            style: const TextStyle(color: Colors.white)),
        content: const Text(
          'This will permanently remove this profile.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _firestoreService.deleteProfile(uid, p.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _openEditor(BuildContext context, String uid, PersonProfile? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14142B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ProfileEditorSheet(
        uid: uid,
        existing: existing,
        firestoreService: _firestoreService,
      ),
    );
  }
}

class _ProfileEditorSheet extends StatefulWidget {
  final String uid;
  final PersonProfile? existing;
  final FirestoreService firestoreService;

  const _ProfileEditorSheet({
    required this.uid,
    required this.existing,
    required this.firestoreService,
  });

  @override
  State<_ProfileEditorSheet> createState() => _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends State<_ProfileEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _archetype;
  late final TextEditingController _strengths;
  late final TextEditingController _weaknesses;
  late final TextEditingController _triggers;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _archetype = TextEditingController(text: e?.archetype ?? '');
    _strengths = TextEditingController(text: e?.strengths ?? '');
    _weaknesses = TextEditingController(text: e?.weaknesses ?? '');
    _triggers = TextEditingController(text: e?.triggerPoints ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _archetype.dispose();
    _strengths.dispose();
    _weaknesses.dispose();
    _triggers.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? 'New Profile' : 'Edit Profile',
              style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _field(_name, 'Name'),
            const SizedBox(height: 10),
            _field(_archetype, 'Archetype (e.g. ENFJ - The Protagonist)'),
            const SizedBox(height: 10),
            _field(_strengths, 'Strengths', maxLines: 2),
            const SizedBox(height: 10),
            _field(_weaknesses, 'Weaknesses', maxLines: 2),
            const SizedBox(height: 10),
            _field(_triggers, 'Trigger Points', maxLines: 2),
            const SizedBox(height: 10),
            _field(_notes, 'Notes', maxLines: 4),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7B5CFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Save Profile',
                  style: GoogleFonts.orbitron(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF1B1B2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;

    if (widget.existing == null) {
      final newProfile = PersonProfile.newProfile(
        id: '', // Firestore will assign one via .add()
        name: _name.text.trim(),
        archetype: _archetype.text.trim(),
        strengths: _strengths.text.trim(),
        weaknesses: _weaknesses.text.trim(),
        triggerPoints: _triggers.text.trim(),
        notes: _notes.text.trim(),
      );
      await widget.firestoreService.createProfile(widget.uid, newProfile);
    } else {
      final updated = widget.existing!.copyWith(
        name: _name.text.trim(),
        archetype: _archetype.text.trim(),
        strengths: _strengths.text.trim(),
        weaknesses: _weaknesses.text.trim(),
        triggerPoints: _triggers.text.trim(),
        notes: _notes.text.trim(),
      );
      await widget.firestoreService.updateProfile(widget.uid, updated);
    }

    if (mounted) Navigator.pop(context);
  }
}
