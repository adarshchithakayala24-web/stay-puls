import 'package:flutter/material.dart';
import '../../models/room_model.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/custom_button.dart';
import 'booking_screen.dart';

class RoomDetailsScreen extends StatelessWidget {
  final RoomModel room;

  const RoomDetailsScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(room.roomType, style: const TextStyle(fontWeight: FontWeight.bold, shadowShadows: [Shadow(color: Colors.black, blurRadius: 4)])),
              background: Image.network(
                room.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: AppColors.surface),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Suite Room ${room.roomNumber}",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      Text(
                        "\$${room.pricePerNight} / Night",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Exquisite Description",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    room.description,
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Premium Amenities Included",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: room.amenities.map((amenity) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline, size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              amenity,
                              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 48),
                  CustomButton(
                    text: room.isAvailable ? "Proceed to Reservation" : "Suite Currently Booked Out",
                    onPressed: () {
                      if (room.isAvailable) {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => BookingScreen(room: room)),
                        );
                      }
                    },
                    backgroundColor: room.isAvailable ? AppColors.primary : AppColors.divider,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
extension on TextStyle {
  get shadowShadows => null;
}
