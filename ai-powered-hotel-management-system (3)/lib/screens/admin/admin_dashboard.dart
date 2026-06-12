import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/room_provider.dart';
import 'room_management_screen.dart';
import 'user_management_screen.dart';
import '../auth/login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<BookingProvider>(context, listen: false).listenToAllBookings();
      Provider.of<BookingProvider>(context, listen: false).listenToPayments();
      Provider.of<RoomProvider>(context, listen: false).listenToRooms(false);
    });
  }

  double _calculateTotalRevenue(BookingProvider bookingProv) {
    double revenue = 0;
    for (var p in bookingProv.payments) {
      if (p.status == 'Paid') {
        revenue += p.amount;
      }
    }
    return revenue;
  }

  double _calculateOccupancy(RoomProvider roomProv) {
    if (roomProv.rooms.isEmpty) return 0.0;
    int occupied = roomProv.rooms.where((room) => !room.isAvailable).length;
    return (occupied / roomProv.rooms.length) * 100;
  }

  @override
  Widget build(BuildContext context) {
    final bookingProv = Provider.of<BookingProvider>(context);
    final roomProv = Provider.of<RoomProvider>(context);

    double totalRev = _calculateTotalRevenue(bookingProv);
    double occupancyRate = _calculateOccupancy(roomProv);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Manager Boardroom"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.primary),
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            const Padding(
              padding: EdgeInsets.only(left: 20, top: 24, bottom: 16),
              child: Text(
                "Hotel Capital Analytics",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
            
            // Bento Grid of analytics cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildStatCard("Total Revenue", "\$${totalRev.toStringAsFixed(2)}", Icons.monetization_on, AppColors.success),
                  _buildStatCard("Occupancy Rate", "${occupancyRate.toStringAsFixed(1)}%", Icons.door_front_door_outlined, AppColors.primary),
                  _buildStatCard("Active Bookings", "${bookingProv.bookings.length}", Icons.book_online, AppColors.info),
                  _buildStatCard("Total Suites", "${roomProv.rooms.length}", Icons.meeting_room, AppColors.warning),
                ],
              ),
            ),
            
            // Admin Actions Row
            const Padding(
              padding: EdgeInsets.only(left: 20, top: 28, bottom: 12),
              child: Text("Portal Portfolios", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.primary,
                        surfaceTintColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RoomManagementScreen()),
                        );
                      },
                      icon: const Icon(Icons.manage_accounts_outlined),
                      label: const Text("Manage Suites"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.primary,
                        surfaceTintColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const UserManagementScreen()),
                        );
                      },
                      icon: const Icon(Icons.people_outline_outlined),
                      label: const Text("Manage Users"),
                    ),
                  ),
                ],
              ),
            ),
            
            // Reservations Listing
            const Padding(
              padding: EdgeInsets.only(left: 20, top: 28, bottom: 12),
              child: Text("Reservations Board", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ),
            
            if (bookingProv.bookings.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text("No records registered yet.", style: TextStyle(color: AppColors.textSecondary))),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: bookingProv.bookings.length,
                itemBuilder: (context, index) {
                  final b = bookingProv.bookings[index];
                  return Card(
                    color: AppColors.cardBg,
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      title: Text(b.roomType, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Room: ${b.roomNumber} | Status: ${b.status}"),
                      trailing: Text(
                        "\$${b.totalAmount.toStringAsFixed(2)}",
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String val, IconData icon, Color color) {
    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
              ],
            ),
            Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
