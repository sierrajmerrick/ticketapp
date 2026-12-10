import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/show.dart';
import '../theme/app_colors.dart';
import 'show_card.dart';

class ShowsToday extends StatelessWidget {
  const ShowsToday({super.key, required this.shows});

  final List<Show> shows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      color: AppColors.background,
      child: Column(
        children: [
          Text(
            'SHOWS TODAY',
            style: GoogleFonts.ebGaramond(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 30),

          if (shows.isEmpty)
            const Text('No shows are scheduled for today.')
          else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 20,
              children: [
                for (final show in shows)
                  SizedBox(height: 280, child: ShowCard(show: show)),
              ],
            ),
        ],
      ),
    );
  }
}
