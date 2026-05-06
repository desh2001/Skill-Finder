import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:skill_finder/models/booking_model.dart';
import 'package:skill_finder/utils/custom_colors.dart';
import 'package:intl/intl.dart';
import 'package:logger/web.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  final List<String> _statusOptions = ['Pending', 'Confirmed', 'Cancelled', 'Completed'];

  Future<void> _updateBookingStatus(String bookingId, String newStatus) async {
    try {
      EasyLoading.show(status: 'Updating status...');
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(bookingId)
          .update({'status': newStatus});
      EasyLoading.showSuccess('Status updated to $newStatus');
    } catch (e) {
      Logger().e('Error updating status: $e');
      EasyLoading.showError('Failed to update status');
    }
  }

  String _getProfileImage(String category, String savedImage) {
    if (savedImage.startsWith('assets/')) return savedImage;
    if (savedImage.isNotEmpty) return savedImage;
    
    switch (category.toLowerCase()) {
      case 'painters': return 'assets/images/painter.png';
      case 'masons': return 'assets/images/mason.png';
      case 'gardeners': return 'assets/images/gardner.png';
      case 'plumbers': return 'assets/images/plumber.png';
      case 'electricians': return 'assets/images/electrician.png';
      case 'carpenters': return 'assets/images/carpenter.png';
      default: return 'assets/images/profile_icon.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Admin: Manage Bookings', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            // If index is missing, fallback to non-ordered stream
            if (snapshot.error.toString().contains('index')) {
              return _buildUnorderedStream();
            }
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No bookings found in system.'));
          }

          return _buildBookingList(docs);
        },
      ),
    );
  }

  Widget _buildUnorderedStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data?.docs ?? [];
        return _buildBookingList(docs);
      },
    );
  }

  Widget _buildBookingList(List<QueryDocumentSnapshot> docs) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        try {
          final data = docs[index].data() as Map<String, dynamic>;
          final booking = BookingModel.fromMap(data, docs[index].id);
          return _buildAdminBookingCard(booking);
        } catch (e) {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildAdminBookingCard(BookingModel booking) {
    final imagePath = _getProfileImage(booking.providerCategory, booking.providerImage);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: imagePath.startsWith('assets/') 
                      ? AssetImage(imagePath) as ImageProvider
                      : NetworkImage(imagePath),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(booking.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Booking with: ${booking.providerName}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    ],
                  ),
                ),
                _buildStatusDropdown(booking),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey.shade400),
                const SizedBox(width: 6),
                Text(DateFormat('MMM d, yyyy').format(booking.date), style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 16),
                Icon(Icons.access_time_rounded, size: 14, color: Colors.grey.shade400),
                const SizedBox(width: 6),
                Text(booking.time, style: const TextStyle(fontSize: 13)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade400),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(booking.address, style: TextStyle(fontSize: 13, color: Colors.grey.shade600), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
              child: Text(booking.description, style: TextStyle(fontSize: 13, color: Colors.grey.shade800)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(BookingModel booking) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _getStatusColor(booking.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _statusOptions.contains(booking.status) ? booking.status : 'Pending',
          items: _statusOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value, style: TextStyle(color: _getStatusColor(value), fontWeight: FontWeight.bold, fontSize: 12)),
            );
          }).toList(),
          onChanged: (newValue) {
            if (newValue != null && newValue != booking.status) {
              _updateBookingStatus(booking.id!, newValue);
            }
          },
          icon: Icon(Icons.keyboard_arrow_down, color: _getStatusColor(booking.status), size: 18),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Confirmed': return Colors.green;
      case 'Cancelled': return Colors.red;
      case 'Completed': return Colors.blue;
      default: return Colors.orange;
    }
  }
}
