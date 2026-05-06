import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/web.dart';
import 'package:provider/provider.dart';
import 'package:skill_finder/models/service_provider_model.dart';
import 'package:skill_finder/models/booking_model.dart';
import 'package:skill_finder/providers/user_provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../components/custom_button.dart';
import '../utils/custom_colors.dart';

class BookingScreen extends StatefulWidget {
  final ServiceProviderModel provider;
  const BookingScreen({super.key, required this.provider});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: CustomColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: CustomColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  String _getProfileImage() {
    if (widget.provider.profileImage != null && widget.provider.profileImage!.isNotEmpty) {
      return widget.provider.profileImage!;
    }
    final category = widget.provider.category?.toLowerCase() ?? '';
    switch (category) {
      case 'painters': return 'assets/images/painter.png';
      case 'masons': return 'assets/images/mason.png';
      case 'gardeners': return 'assets/images/gardner.png';
      case 'plumbers': return 'assets/images/plumber.png';
      case 'electricians': return 'assets/images/electrician.png';
      case 'carpenters': return 'assets/images/carpenter.png';
      default: return 'assets/images/profile_icon.png';
    }
  }

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      EasyLoading.showError('Please select date and time');
      return;
    }

    EasyLoading.show(status: 'Booking...');

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final user = userProvider.user;
      
      if (user == null) {
        EasyLoading.showError('User not found. Please log in again.');
        return;
      }

      String? imageUrl;
      if (_imageFile != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('booking_images')
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
        await ref.putFile(_imageFile!);
        imageUrl = await ref.getDownloadURL();
      }

      final booking = BookingModel(
        providerId: widget.provider.id,
        providerName: widget.provider.name,
        providerCategory: widget.provider.category ?? 'Uncategorized',
        providerImage: _getProfileImage(),
        customerId: user.uid,
        customerName: user.name,
        date: _selectedDate!,
        time: _selectedTime!.format(context),
        address: _addressController.text,
        description: _descriptionController.text,
        jobImageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      await FirebaseFirestore.instance.collection('bookings').add(booking.toMap());

      EasyLoading.showSuccess('Booking Confirmed!');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      Logger().e('Booking error: $e');
      EasyLoading.showError('Booking failed. Please try again.');
    } finally {
      EasyLoading.dismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Confirm Booking', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Provider Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage(_getProfileImage()),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.provider.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(widget.provider.category ?? '', style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Date Picker
              _buildSectionTitle('Select Date'),
              const SizedBox(height: 12),
              _buildPickerTile(
                icon: Icons.calendar_today_rounded,
                text: _selectedDate == null ? 'Choose a date' : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                onTap: _pickDate,
              ),
              const SizedBox(height: 24),

              // Time Picker
              _buildSectionTitle('Select Time'),
              const SizedBox(height: 12),
              _buildPickerTile(
                icon: Icons.access_time_rounded,
                text: _selectedTime == null ? 'Choose a time' : _selectedTime!.format(context),
                onTap: _pickTime,
              ),
              const SizedBox(height: 24),

              // Address Input
              _buildSectionTitle('Enter Address'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: _buildInputDecoration('Street address, City, etc.'),
                validator: (v) => v == null || v.isEmpty ? 'Address is required' : null,
              ),
              const SizedBox(height: 24),

              // Description Input
              _buildSectionTitle('Job Description'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: _buildInputDecoration('Describe what needs to be done...'),
                validator: (v) => v == null || v.isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 24),

              // Image Picker
              _buildSectionTitle('Job Images (Optional)'),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: _imageFile == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined, color: Colors.grey.shade400, size: 32),
                            const SizedBox(height: 8),
                            Text('Add photo', style: TextStyle(color: Colors.grey.shade400)),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(_imageFile!, fit: BoxFit.cover),
                        ),
                ),
              ),
              const SizedBox(height: 40),

              CustomButton(
                onTap: _confirmBooking,
                buttonColor: CustomColors.primaryColor,
                text: 'Confirm Booking',
                textSize: 16,
                width: double.infinity,
                height: 56,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
    );
  }

  Widget _buildPickerTile({required IconData icon, required String text, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: CustomColors.primaryColor, size: 20),
            const SizedBox(width: 12),
            Text(text, style: TextStyle(color: text.contains('Choose') ? Colors.grey : Colors.black, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: CustomColors.primaryColor, width: 2),
      ),
      contentPadding: const EdgeInsets.all(16),
    );
  }
}
