import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';
import '../models/booking_model.dart';
import '../models/payment_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Rooms CRUD
  Future<void> addRoom(RoomModel room) async {
    await _db.collection('rooms').doc(room.id).set(room.toMap());
  }

  Future<void> updateRoom(RoomModel room) async {
    await _db.collection('rooms').doc(room.id).update(room.toMap());
  }

  Future<void> deleteRoom(String roomId) async {
    await _db.collection('rooms').doc(roomId).delete();
  }

  Stream<List<RoomModel>> getAvailableRooms() {
    return _db.collection('rooms')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => RoomModel.fromMap(doc.data(), doc.id)).toList());
  }

  Stream<List<RoomModel>> getAllRooms() {
    return _db.collection('rooms')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => RoomModel.fromMap(doc.data(), doc.id)).toList());
  }

  // Bookings CRUD
  Future<void> createBooking(BookingModel booking, PaymentModel payment) async {
    WriteBatch batch = _db.batch();

    DocumentReference bookingRef = _db.collection('bookings').doc();
    DocumentReference paymentRef = _db.collection('payments').doc();
    DocumentReference roomRef = _db.collection('rooms').doc(booking.roomId);

    batch.set(bookingRef, {
      ...booking.toMap(),
      'id': bookingRef.id,
    });
    
    batch.set(paymentRef, {
      ...payment.toMap(),
      'bookingId': bookingRef.id,
      'id': paymentRef.id,
    });

    // Mark room unavailable during duration of stay
    batch.update(roomRef, {'isAvailable': false});

    await batch.commit();
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _db.collection('bookings').doc(bookingId).update({'status': status});
    
    if (status == 'Cancelled' || status == 'CheckedOut') {
      // Release room availability
      DocumentSnapshot bookingDoc = await _db.collection('bookings').doc(bookingId).get();
      if (bookingDoc.exists) {
        String roomId = bookingDoc.get('roomId');
        await _db.collection('rooms').doc(roomId).update({'isAvailable': true});
      }
    }
  }

  Stream<List<BookingModel>> getUserBookings(String userId) {
    return _db.collection('bookings')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => BookingModel.fromMap(doc.data(), doc.id)).toList());
  }

  Stream<List<BookingModel>> getAllBookings() {
    return _db.collection('bookings')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => BookingModel.fromMap(doc.data(), doc.id)).toList());
  }

  // Users management
  Stream<List<UserModel>> getAllUsers() {
    return _db.collection('users')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => UserModel.fromMap(doc.data())).toList());
  }

  // Payments overview
  Stream<List<PaymentModel>> getAllPayments() {
    return _db.collection('payments')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => PaymentModel.fromMap(doc.data(), doc.id)).toList());
  }
}
