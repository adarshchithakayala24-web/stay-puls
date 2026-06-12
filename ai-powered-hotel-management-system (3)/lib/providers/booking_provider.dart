import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/booking_model.dart';
import '../models/payment_model.dart';

class BookingProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<BookingModel> _bookings = [];
  List<PaymentModel> _payments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BookingModel> get bookings => _bookings;
  List<PaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  // Listen to bookings
  void listenToUserBookings(String userId) {
    setLoading(true);
    _firestoreService.getUserBookings(userId).listen((data) {
      _bookings = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (err) {
      _errorMessage = err.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  void listenToAllBookings() {
    setLoading(true);
    _firestoreService.getAllBookings().listen((data) {
      _bookings = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (err) {
      _errorMessage = err.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  void listenToPayments() {
    setLoading(true);
    _firestoreService.getAllPayments().listen((data) {
      _payments = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (err) {
      _errorMessage = err.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  // Create booking
  Future<bool> createBooking(BookingModel booking, PaymentModel payment) async {
    try {
      await _firestoreService.createBooking(booking, payment);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update status (Cancel / Check-in / Check-out)
  Future<bool> updateStatus(String bookingId, String status) async {
    try {
      await _firestoreService.updateBookingStatus(bookingId, status);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
