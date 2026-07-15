// lib/widgets/quest_card.dart
//
// A single quest row used on The Battlefield screen. Supports both
// "counter" style quests (e.g. study blocks: tap to add +1) and
// "toggle" style quests (side quests: tap once to complete).

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuestCard extends StatelessWidget {
  final String title;
  final String description;
  final int xpReward;
  final bool isToggle; // true = side quest (one-shot), false = counter quest
  final bool completed; // used for toggle quests
  final int currentCount; // used for counter quests
  final int targetCount; // used for counter quests
  final VoidCallback onAction;
  final Color accentColor;

  const QuestCard({
    super.key,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.onAction,
    this.isToggle = false,
    this.completed = false,
    this.currentCount = 0,
    this.targetCount = 1,
    this.accentColor = const Color(0xFF7B5CFF),
  });

  @override
  Widget build(BuildContext context) {
    final bool done = isToggle ? completed : currentCount >= targetCount;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: done ? accentColor : Colors.white10,
          width: done ? 1.5 : 1,
        ),
        boxShadow: done
            ? [
                BoxShadow(
                  color: accentColor.withOpacity(0.25),
                  blurRadius: 12,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.orbitron(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '+$xpReward XP',
                        style: GoogleFonts.robotoMono(
                          color: accentColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    color: Colors.white60,
                    fontSize: 12.5,
                  ),
                ),
                if (!isToggle) ...[
                  const SizedBox(height: 8),
                  Text(
                    '$currentCount / $targetCount completed today',
                    style: GoogleFonts.robotoMono(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          _ActionButton(done: done, onTap: done && isToggle ? null : onAction, color: accentColor),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final bool done;
  final VoidCallback? onTap;
  final Color color;

  const _ActionButton({required this.done, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? color : Colors.white10,
        ),
        child: Icon(
          done ? Icons.check : Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}
