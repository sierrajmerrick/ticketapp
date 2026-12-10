import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class Deals extends StatelessWidget {
  const Deals({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Text(
            'DEALS',
            style: GoogleFonts.ebGaramond(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: AppColors.card,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'For a limited time, show up early to an event and get '
                '50% off popcorn!',
                textAlign: TextAlign.center,
                style: GoogleFonts.ebGaramond(fontSize: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
