import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../pages/account_page.dart';
import '../pages/cart_page.dart';
import '../pages/login_page.dart';
import '../pages/orders_page.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../theme/app_colors.dart';

class DaisyNavigationBar extends StatelessWidget {
  const DaisyNavigationBar({
    super.key,
    required this.onPoliciesPressed,
    required this.onDealsPressed,
    required this.onUpcomingShowsPressed,
    required this.onShowtimesPressed,
    this.authStateChanges,
    this.cartListenable,
    this.cartItemCount,
  });

  final VoidCallback onPoliciesPressed;
  final VoidCallback onDealsPressed;
  final VoidCallback onUpcomingShowsPressed;
  final VoidCallback onShowtimesPressed;
  final Stream<User?>? authStateChanges;
  final Listenable? cartListenable;
  final int Function()? cartItemCount;

  void _openPage(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final sections = <({String label, VoidCallback onPressed})>[
      (label: 'Policies', onPressed: onPoliciesPressed),
      (label: 'Deals', onPressed: onDealsPressed),
      (label: 'Upcoming Shows', onPressed: onUpcomingShowsPressed),
      (label: 'Showtimes', onPressed: onShowtimesPressed),
    ];

    return StreamBuilder<User?>(
      stream: authStateChanges ?? FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        final accountActions = <({String label, VoidCallback? onPressed})>[
          if (snapshot.connectionState == ConnectionState.waiting)
            (label: 'Loading account…', onPressed: null)
          else if (snapshot.hasError)
            (label: 'Account unavailable', onPressed: null)
          else if (user == null)
            (
              label: 'Log In / Sign Up',
              onPressed: () => _openPage(context, const LoginPage()),
            )
          else ...[
            (
              label: 'My Account',
              onPressed: () => _openPage(context, const AccountPage()),
            ),
            (
              label: 'My Orders',
              onPressed: () => _openPage(context, const OrdersPage()),
            ),
            (label: 'Log Out', onPressed: () async => AuthService().logout()),
          ],
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 1100;
            return Container(
              constraints: const BoxConstraints(minHeight: 80),
              color: AppColors.navbar,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 40,
                vertical: 7.5,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/logo_main.png',
                          width: 40,
                          height: 65,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Daisy Chain Tickets',
                              maxLines: 1,
                              style: GoogleFonts.ebGaramond(
                                fontSize: compact ? 22 : 24,
                                fontWeight: FontWeight.bold,
                                color: const Color.fromARGB(255, 212, 82, 6),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact)
                    Expanded(
                      flex: 7,
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final section in sections)
                            TextButton(
                              onPressed: section.onPressed,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                              ),
                              child: Text(
                                section.label,
                                style: GoogleFonts.tinos(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          const SizedBox(width: 20),
                          for (final action in accountActions)
                            TextButton(
                              onPressed: action.onPressed,
                              child: Text(action.label),
                            ),
                        ],
                      ),
                    ),
                  ListenableBuilder(
                    listenable: cartListenable ?? CartService.instance,
                    builder: (context, _) {
                      final itemCount =
                          cartItemCount?.call() ??
                          CartService.instance.totalTickets;
                      return IconButton(
                        tooltip: 'My Cart',
                        icon: Badge(
                          label: Text('$itemCount'),
                          isLabelVisible: itemCount > 0,
                          child: const Icon(
                            Icons.shopping_cart_outlined,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        onPressed: () => _openPage(context, const CartPage()),
                      );
                    },
                  ),
                  if (compact)
                    PopupMenuButton<VoidCallback>(
                      tooltip: 'Open navigation menu',
                      icon: const Icon(Icons.menu),
                      onSelected: (action) => action(),
                      itemBuilder: (context) => [
                        for (final section in sections)
                          PopupMenuItem(
                            value: section.onPressed,
                            child: Text(section.label),
                          ),
                        const PopupMenuDivider(),
                        for (final action in accountActions)
                          PopupMenuItem(
                            value: action.onPressed,
                            enabled: action.onPressed != null,
                            child: Text(action.label),
                          ),
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
