import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/custom_button.dart';
import 'guest_dashboard.dart';

class BillScreen extends StatelessWidget {
  final String roomNumber;
  final String roomType;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int totalNights;
  final double subtotal;
  final double tax;
  final double totalAmount;
  final String paymentMethod;

  const BillScreen({
    super.key,
    required this.roomNumber,
    required this.roomType,
    required this.checkInDate,
    required this.checkOutDate,
    required this.totalNights,
    required this.subtotal,
    required this.tax,
    required this.totalAmount,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Your Luxury Receipt"),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.check_circle_rounded, size: 60, color: AppColors.success),
            const SizedBox(height: 16),
            const Text(
              "Reservation Confirmed!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            const Text(
              "Your room key is secured. Welcome to pure luxury.",
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Grand Pavilion Premium Invoice", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
                  const Divider(color: AppColors.divider, height: 28),
                  _buildInvoiceRow("Suite Type", roomType),
                  _buildInvoiceRow("Room #", roomNumber),
                  _buildInvoiceRow("Check-In", "${checkInDate.toLocal()}".split(' ')[0]),
                  _buildInvoiceRow("Check-Out", "${checkOutDate.toLocal()}".split(' ')[0]),
                  _buildInvoiceRow("Stay Nights", "$totalNights Nights"),
                  _buildInvoiceRow("Paid With", paymentMethod),
                  const Divider(color: AppColors.divider, height: 28),
                  _buildInvoiceRow("Subtotal", "\$${subtotal.toStringAsFixed(2)}"),
                  _buildInvoiceRow("Tax (15% VAT)", "\$${tax.toStringAsFixed(2)}"),
                  const Divider(color: AppColors.divider, height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Grand Total Paid", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      Text(
                        "\$${totalAmount.toStringAsFixed(2)}",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 18),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            CustomButton(
              text: "Back to Portal Dashboard",
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const GuestDashboard()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
