import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/cart_store.dart';
import '../pages/cart_page.dart';
import '../theme/app_colors.dart';

class DaisyNavigationBar extends StatelessWidget {
  const DaisyNavigationBar({
    super.key,
    required this.onPoliciesPressed,
    required this.onDealsPressed,
    required this.onUpcomingShowsPressed,
    required this.onShowtimesPressed,
  });

  final VoidCallback onPoliciesPressed;
  final VoidCallback onDealsPressed;
  final VoidCallback onUpcomingShowsPressed;
  final VoidCallback onShowtimesPressed;

  Widget _navButton(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
      child: Text(
        label,
        style: GoogleFonts.tinos(color: AppColors.textPrimary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      color: AppColors.navbar,
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo_main.png',
            height: 65,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Text(
            'Daisy Chain Tickets',
            style: GoogleFonts.ebGaramond(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 212, 82, 6),
            ),
          ),
          const Spacer(),

          _navButton('Policies', onPoliciesPressed),

          _navButton('Deals', onDealsPressed),

          _navButton('Upcoming Shows', onUpcomingShowsPressed),

          _navButton('Showtimes', onShowtimesPressed),

          AnimatedBuilder(
            animation: cartStore,
            builder: (context, _) => IconButton(
              tooltip: 'Open cart',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const CartPage(),
                  ),
                );
              },
              icon: Badge(
                label: Text('${cartStore.itemCount}'),
                isLabelVisible: cartStore.itemCount > 0,
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
