import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/room_model.dart';
import '../../providers/room_provider.dart';

class RoomManagementScreen extends StatefulWidget {
  const RoomManagementScreen({super.key});

  @override
  State<RoomManagementScreen> createState() => _RoomManagementScreenState();
}

class _RoomManagementScreenState extends State<RoomManagementScreen> {
  final _roomNumberController = TextEditingController();
  final _roomTypeController = TextEditingController(text: 'Deluxe Suite');
  final _priceController = TextEditingController();
  final _descController = TextEditingController();

  Future<void> _showAddRoomDialog() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text("Create Luxury Suite"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: _roomNumberController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(labelText: "Room Number"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _roomTypeController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(labelText: "Room Type (e.g. Royal Penthouse)"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _priceController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Price Per Night"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descController,
                  maxLines: 2,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(labelText: "Exquisite description"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final room = RoomModel(
                  id: "room_${_roomNumberController.text}",
                  roomNumber: _roomNumberController.text,
                  roomType: _roomTypeController.text,
                  pricePerNight: double.tryParse(_priceController.text) ?? 150.0,
                  isAvailable: true,
                  imageUrl: 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461',
                  description: _descController.text,
                  amenities: ['Private Spa', 'King Bed', 'Ocean View'],
                );

                bool ok = await Provider.of<RoomProvider>(context, listen: false).addRoom(room);
                if (ok && mounted) {
                  _roomNumberController.clear();
                  _priceController.clear();
                  _descController.clear();
                  Navigator.of(context).pop();
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomProv = Provider.of<RoomProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Signature Suites Board")),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _showAddRoomDialog,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: roomProv.rooms.isEmpty
          ? const Center(child: Text("No signature suites registered.", style: TextStyle(color: AppColors.textSecondary)))
          : ListView.builder(
              itemCount: roomProv.rooms.length,
              itemBuilder: (context, index) {
                final r = roomProv.rooms[index];
                return Card(
                  color: AppColors.cardBg,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text("${r.roomType} (Room ${r.roomNumber})"),
                    subtitle: Text("\$${r.pricePerNight} / Night | ${r.isAvailable ? 'Available' : 'Booked'}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      onPressed: () async {
                        await roomProv.deleteRoom(r.id);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
