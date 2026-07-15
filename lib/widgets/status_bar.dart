// lib/widgets/status_bar.dart
//
// Reusable animated RPG-style stat bar (Mana / Strength / Influence).

import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:google_fonts/google_fonts.dart';

class StatusBar extends StatelessWidget {
  final String label;
  final String icon;
  final double progress; // 0.0 - 1.0
  final Color color;
  final String subtitle;

  const StatusBar({
    super.key,
    required this.label,
    required this.icon,
    required this.progress,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.orbitron(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                subtitle,
                style: GoogleFonts.robotoMono(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearPercentIndicator(
                lineHeight: 14,
                percent: value.clamp(0.0, 1.0),
                animation: false,
                barRadius: const Radius.circular(8),
                backgroundColor: Colors.white12,
                linearGradient: LinearGradient(
                  colors: [color.withOpacity(0.6), color],
                ),
                padding: EdgeInsets.zero,
              );
            },
          ),
        ],
      ),
    );
  }
}
