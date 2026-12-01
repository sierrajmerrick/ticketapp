
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/show.dart';
import '../theme/app_colors.dart';
import 'payment_popup.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';

class ShowModal extends StatelessWidget {
  final Show show;

  const ShowModal({
    super.key,
    required this.show,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(
        show.title,
        textAlign: TextAlign.center,
        style: GoogleFonts.ebGaramond(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  show.imagePath,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 220,
                      child: Center(
                        child: Icon(
                          Icons.theater_comedy,
                          size: 80,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              Text(
                show.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Date: ${show.date.month}/${show.date.day}/${show.date.year}',
                style: const TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 8),

              Text(
                'Time: ${show.time}',
                style: const TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 8),

              Text(
                'Price: \$${show.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),

      actionsAlignment: MainAxisAlignment.center,

      actions: [
        // Close
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Close'),
        ),

        // Add to Cart
        OutlinedButton.icon(
          onPressed: () {
            final messenger = ScaffoldMessenger.of(context);

            CartService.instance.addItem(
              CartItem(
                showId: show.id.toString(),
                title: show.title,
                unitPrice: show.price.toDouble(),
                quantity: 1,
              ),
            );

            Navigator.of(context).pop();

            messenger.showSnackBar(
              const SnackBar(
                content: Text('Ticket added to cart!'),
              ),
            );
          },
          
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Add to Cart'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(
              color: AppColors.primary,
            ),
          ),
        ),

        // Buy Ticket
        ElevatedButton(
          onPressed: () {
            final navigator = Navigator.of(context);
            final navigatorContext = navigator.context;

            navigator.pop();

            showDialog(
              context: navigatorContext,
              builder: (dialogContext) => PaymentPopup(show: show),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Buy Ticket'),
        ),
      ],
    );
  }
}
