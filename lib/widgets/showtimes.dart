import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/show.dart';
import '../theme/app_colors.dart';

class Showtimes extends StatelessWidget {
  const Showtimes({super.key, required this.shows});

  final List<Show> shows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Text(
            'SHOWTIMES',
            style: GoogleFonts.ebGaramond(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 25),

          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: [
              for (final show in shows)
                if (show.time.isNotEmpty) _showtimeCard(show.title, show.time),
            ],
          ),
        ],
      ),
    );
  }

  Widget _showtimeCard(String title, String time) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.ebGaramond(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            time,
            style: const TextStyle(color: AppColors.primary, fontSize: 18),
          ),
        ],
      ),
    );
  }
}
