import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';

class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final authProv = Provider.of<AuthProvider>(context, listen: false);
      if (authProv.isAuthenticated) {
        Provider.of<BookingProvider>(context, listen: false)
            .listenToUserBookings(authProv.currentUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingProv = Provider.of<BookingProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("My Luxury Reservations")),
      body: bookingProv.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : bookingProv.bookings.isEmpty
              ? const Center(
                  child: Text(
                    "You have no historic or active reservations.",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.builder(
                  itemCount: bookingProv.bookings.length,
                  itemBuilder: (context, index) {
                    final booking = bookingProv.bookings[index];
                    return Card(
                      color: AppColors.cardBg,
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  booking.roomType,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: booking.status == 'Confirmed'
                                        ? AppColors.success.withOpacity(0.1)
                                        : booking.status == 'Cancelled'
                                            ? AppColors.error.withOpacity(0.1)
                                            : AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    booking.status,
                                    style: TextStyle(
                                      color: booking.status == 'Confirmed'
                                          ? AppColors.success
                                          : booking.status == 'Cancelled'
                                              ? AppColors.error
                                              : AppColors.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text("Room: ${booking.roomNumber}", style: const TextStyle(color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            Text(
                              "Arrival Check-In: ${booking.checkInDate.toLocal().toString().split(' ')[0]}",
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                            Text(
                              "Departure Check-Out: ${booking.checkOutDate.toLocal().toString().split(' ')[0]}",
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                            const Divider(color: AppColors.divider, height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Total Cost: \$${booking.totalAmount.toStringAsFixed(2)}",
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                                if (booking.status == 'Confirmed')
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.error.withOpacity(0.2),
                                      foregroundColor: AppColors.error,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () async {
                                      await bookingProv.updateStatus(booking.id, 'Cancelled');
                                    },
                                    child: const Text("Cancel"),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
