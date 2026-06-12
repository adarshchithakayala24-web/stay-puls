import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/room_model.dart';

class RoomProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<RoomModel> _rooms = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<RoomModel> get rooms => _rooms;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  // Load all rooms from service stream
  void listenToRooms(bool onlyAvailable) {
    setLoading(true);
    final stream = onlyAvailable 
        ? _firestoreService.getAvailableRooms() 
        : _firestoreService.getAllRooms();
        
    stream.listen((data) {
      _rooms = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (err) {
      _errorMessage = err.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  // Add a room (Admin feature)
  Future<bool> addRoom(RoomModel room) async {
    try {
      await _firestoreService.addRoom(room);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update a room (Admin feature)
  Future<bool> updateRoom(RoomModel room) async {
    try {
      await _firestoreService.updateRoom(room);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete a room (Admin feature)
  Future<bool> deleteRoom(String roomId) async {
    try {
      await _firestoreService.deleteRoom(roomId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
