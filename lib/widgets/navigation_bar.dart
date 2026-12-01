import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../pages/login_page.dart';
import '../services/auth_service.dart';
import '../pages/cart_page.dart';
import '../pages/account_page.dart';
import '../pages/orders_page.dart';

class DaisyNavigationBar extends StatelessWidget {
  const DaisyNavigationBar({super.key});

  Widget _navButton(String label) {
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
      ),
      child: Text(
        label,
        style: GoogleFonts.tinos(
          color: AppColors.textPrimary,
        ),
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

          _navButton('Policies'),
          
          _navButton('Deals'),

          _navButton('Upcoming Shows'),

          _navButton('Showtimes'),

          const SizedBox(width: 20),

          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              }

              if (snapshot.hasError) {
                return const Text('Account unavailable');
              }

              final user = snapshot.data;

              if (user == null) {
                return TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  child: const Text('Log In / Sign Up'),
                );
              }

              return Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AccountPage(),
                        ),
                      );
                    },
                    child: const Text('My Account'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const OrdersPage(),
                        ),
                      );
                    },
                    child: const Text('My Orders'),
                  ),
                  TextButton(
                    onPressed: () async {
                      await AuthService().logout();
                    },
                    child: const Text('Log Out'),
                  ),
                ],
              );
            },
          ),

          IconButton(
            tooltip: 'My Cart',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CartPage(),
                ),
              );
            },
          ),

        ],
      ),
    );
  }
}