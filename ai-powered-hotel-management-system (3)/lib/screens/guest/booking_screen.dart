import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/room_model.dart';
import '../../models/booking_model.dart';
import '../../models/payment_model.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import 'bill_screen.dart';

class BookingScreen extends StatefulWidget {
  final RoomModel room;

  const BookingScreen({super.key, required this.room});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));
  String _selectedPaymentMethod = 'Credit Card';

  int get _stayNights => _checkOutDate.difference(_checkInDate).inDays;
  double get _roomTotal => widget.room.pricePerNight * _stayNights;
  double get _taxAmount => _roomTotal * 0.15; // 15% standard luxury hospitality tax
  double get _totalAmount => _roomTotal + _taxAmount;

  Future<void> _selectCheckInDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _checkInDate) {
      setState(() {
        _checkInDate = picked;
        if (_checkOutDate.isBefore(_checkInDate) || _checkOutDate.isAtSameMomentAs(_checkInDate)) {
          _checkOutDate = _checkInDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectCheckOutDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkOutDate,
      firstDate: _checkInDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _checkOutDate) {
      setState(() {
        _checkOutDate = picked;
      });
    }
  }

  Future<void> _handlePaymentAndReservation() async {
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final bookingProv = Provider.of<BookingProvider>(context, listen: false);

    BookingModel booking = BookingModel(
      id: '', // Generated on server
      userId: authProv.currentUser?.uid ?? '',
      roomId: widget.room.id,
      roomNumber: widget.room.roomNumber,
      roomType: widget.room.roomType,
      checkInDate: _checkInDate,
      checkOutDate: _checkOutDate,
      totalAmount: _totalAmount,
      status: 'Confirmed',
      createdAt: DateTime.now(),
    );

    PaymentModel payment = PaymentModel(
      id: '',
      bookingId: '',
      userId: authProv.currentUser?.uid ?? '',
      amount: _totalAmount,
      method: _selectedPaymentMethod,
      status: 'Paid',
      timestamp: DateTime.now(),
    );

    bool success = await bookingProv.createBooking(booking, payment);
    if (success && mounted) {
      // Clear navigation history Stack and show Bill/Confirmation
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => BillScreen(
            roomNumber: widget.room.roomNumber,
            roomType: widget.room.roomType,
            checkInDate: _checkInDate,
            checkOutDate: _checkOutDate,
            totalNights: _stayNights,
            subtotal: _roomTotal,
            tax: _taxAmount,
            totalAmount: _totalAmount,
            paymentMethod: _selectedPaymentMethod,
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(bookingProv.errorMessage ?? "Reservation Error"), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Confirm Reservation")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selection Panel
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.calendar_today, color: AppColors.primary),
                      title: const Text("Arrival Check-In"),
                      subtitle: Text("${_checkInDate.toLocal()}".split(' ')[0]),
                      onTap: _selectCheckInDate,
                    ),
                    const Divider(color: AppColors.divider),
                    ListTile(
                      leading: const Icon(Icons.outbox, color: AppColors.primary),
                      title: const Text("Departure Check-Out"),
                      subtitle: Text("${_checkOutDate.toLocal()}".split(' ')[0]),
                      onTap: _selectCheckOutDate,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Billing Summary Card
            const Text("Dynamic Invoice Pricing", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 12),
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Subtotal (${_stayNights} Nights)", style: const TextStyle(color: AppColors.textSecondary)),
                        Text("\$${_roomTotal.toStringAsFixed(2)}", style: const TextStyle(color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text("Luxury Tax (15% VAT)", style: TextStyle(color: AppColors.textSecondary)),
                        Text("15.00%", style: TextStyle(color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Tax Amount", style: TextStyle(color: AppColors.textSecondary)),
                        Text("\$${_taxAmount.toStringAsFixed(2)}", style: const TextStyle(color: AppColors.textPrimary)),
                      ],
                    ),
                    const Divider(color: AppColors.divider, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Overall Total Cost", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        Text("\$${_totalAmount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 18)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Payment selection dropdown
            const Text("Premium Payment Method", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedPaymentMethod,
                  isExpanded: true,
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPaymentMethod = val);
                  },
                  items: const [
                    DropdownMenuItem(value: 'Credit Card', child: Text("Credit Card Checkout")),
                    DropdownMenuItem(value: 'Cash', child: Text("Pay On Check-In (Cash)")),
                    DropdownMenuItem(value: 'Bank Transfer', child: Text("Secure Bank Wire")),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
            Consumer<BookingProvider>(
              builder: (context, bookingProv, child) {
                return CustomButton(
                  text: "Secure Reservation",
                  isLoading: bookingProv.isLoading,
                  onPressed: _handlePaymentAndReservation,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
