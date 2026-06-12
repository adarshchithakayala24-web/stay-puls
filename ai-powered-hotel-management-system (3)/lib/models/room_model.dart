class RoomModel {
  final String id;
  final String roomNumber;
  final String roomType; // 'Deluxe Suite' | 'Penthouse' | 'Royal Suite'
  final double pricePerNight;
  final bool isAvailable;
  final String imageUrl;
  final String description;
  final List<String> amenities;

  RoomModel({
    required this.id,
    required this.roomNumber,
    required this.roomType,
    required this.pricePerNight,
    required this.isAvailable,
    required this.imageUrl,
    required this.description,
    required this.amenities,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomNumber': roomNumber,
      'roomType': roomType,
      'pricePerNight': pricePerNight,
      'isAvailable': isAvailable,
      'imageUrl': imageUrl,
      'description': description,
      'amenities': amenities,
    };
  }

  factory RoomModel.fromMap(Map<String, dynamic> map, String id) {
    return RoomModel(
      id: id,
      roomNumber: map['roomNumber'] ?? '',
      roomType: map['roomType'] ?? 'Deluxe Suite',
      pricePerNight: (map['pricePerNight'] is num) ? (map['pricePerNight'] as num).toDouble() : 150.0,
      isAvailable: map['isAvailable'] ?? true,
      imageUrl: map['imageUrl'] ?? 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461',
      description: map['description'] ?? '',
      amenities: List<String>.from(map['amenities'] ?? []),
    );
  }
}
