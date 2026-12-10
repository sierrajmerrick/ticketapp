
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../theme/app_colors.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: user == null
                ? const Center(
                    child: Text(
                      'Please log in to view your orders.',
                    ),
                  )
                : ListView(
                    children: [
                      const Text(
                        'Purchase History',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Preview only — these are sample orders, '
                        'not verified purchases.',
                        style: TextStyle(color: Colors.amber),
                      ),
                      const SizedBox(height: 24),
                      _demoOrder(
                        'DEMO-001',
                        'Example Concert',
                        '2 Tickets',
                        '\$80.00',
                      ),
                      _demoOrder(
                        'DEMO-002',
                        'Example Festival',
                        '1 Ticket',
                        '\$45.00',
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _demoOrder(
    String orderId,
    String title,
    String quantity,
    String total,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: const Icon(
          Icons.confirmation_number_outlined,
          color: Colors.redAccent,
        ),
        title: Text(title),
        subtitle: Text('$orderId • $quantity • Demo only'),
        trailing: Text(
          total,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
