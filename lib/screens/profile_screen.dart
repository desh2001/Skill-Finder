import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:skill_finder/components/custom_button.dart';
import 'package:skill_finder/models/service_provider_model.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/custom_colors.dart';
import 'booking_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ServiceProviderModel provider;
  const ProfileScreen({super.key, required this.provider});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _openWhatsAppChat() async {
    String rawPhone = widget.provider.contactNumber.trim();

    if (rawPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number available')),
      );
      return;
    }

    rawPhone = rawPhone.replaceAll(RegExp(r'\D'), '');

    String phone;
    if (rawPhone.startsWith('0')) {
      phone = '94${rawPhone.substring(1)}';
    } else {
      phone = rawPhone;
    }

  
    String text = Uri.encodeComponent('Hi ${widget.provider.name}, I found you on Skill Finder.');

    final Uri uri = Uri.parse('https://wa.me/$phone?text=$text');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication); 
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open WhatsApp. Please check if it is installed.')),
      );
    }
  }

  String _getProfileImage() {
    if (widget.provider.profileImage != null && widget.provider.profileImage!.isNotEmpty) {
      return widget.provider.profileImage!;
    }
    final category = widget.provider.category?.toLowerCase() ?? '';
    switch (category) {
      case 'painters':
        return 'assets/images/painter.png';
      case 'masons':
        return 'assets/images/mason.png';
      case 'gardeners':
        return 'assets/images/gardner.png';
      case 'plumbers':
        return 'assets/images/plumber.png';
      case 'electricians':
        return 'assets/images/electrician.png';
      case 'carpenters':
        return 'assets/images/carpenter.png';
      default:
        return 'assets/images/profile_icon.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Service Provider',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header 
            Align(
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 70,
                    backgroundImage: AssetImage(_getProfileImage()),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    widget.provider.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.provider.category?.toUpperCase() ?? '',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        widget.provider.initialRating.toDouble().toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(width: 15),
                      const Icon(Icons.work_history_rounded, color: Colors.blue, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.provider.yearsOfExperience} years',
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Contact Section 
            Section1(
              email: widget.provider.email,
              phone: widget.provider.contactNumber,
              town: widget.provider.town,
            ),

            // Services Section 
            Section2(services: widget.provider.services),


            // Actions 
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: CustomButton(
                onTap: _openWhatsAppChat,
                buttonColor: Colors.green.shade50,
                text: 'Message on WhatsApp',
                textColor: Colors.green.shade700,
                textSize: 16,
                width: double.infinity,
                height: 50,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: CustomButton(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingScreen(provider: widget.provider),
                    ),
                  );
                },
                buttonColor: CustomColors.primaryColor,
                text: 'Book Appointment',
                textSize: 16,
                width: double.infinity,
                height: 50,
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}


class Section1 extends StatelessWidget {
  final String email;
  final String phone;
  final String town;
  const Section1({super.key, required this.email, required this.phone, required this.town});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ListItem(
            title: 'Email',
            subtitle: email,
            icon: const FaIcon(FontAwesomeIcons.envelope, size: 18),
          ),
          ListItem(
            title: 'Phone',
            subtitle: phone,
            icon: const FaIcon(FontAwesomeIcons.phone, size: 18),
          ),
          ListItem(
            title: 'Location',
            subtitle: town,
            icon: const FaIcon(FontAwesomeIcons.locationDot, size: 18),
          ),
        ],
      ),
    );
  }
}

class Section2 extends StatelessWidget {
  final List<String> services;
  const Section2({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Services Offered',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...services.map((s) => ListItem(
            title: s,
            icon: const FaIcon(FontAwesomeIcons.check, size: 16, color: Colors.blue),
          )),
        ],
      ),
    );
  }
}

class ListItem extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget icon;

  const ListItem({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(child: icon),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: TextStyle(color: Colors.grey.shade600))
          : null,
    );
  }
}
