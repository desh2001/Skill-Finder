import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceProviderModel {
  final String id; // Firestore doc id (e.g., I0001)
  final String name;
  final String contactNumber;
  final String email;
  final int yearsOfExperience;
  final double initialRating; // Named back to initialRating for UI compatibility
  final String? category;
  final String town;
  final List<String> services;
  final String createdBy;
  final DateTime createdAt;
  final String? profileImage;

  ServiceProviderModel({
    required this.id,
    required this.name,
    required this.contactNumber,
    required this.email,
    required this.yearsOfExperience,
    required this.initialRating,
    required this.createdBy,
    required this.createdAt,
    required this.town,
    required this.services,
    this.category,
    this.profileImage,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'contactNumber': contactNumber,
      'email': email,
      'yearsOfExperience': yearsOfExperience,
      'initialRating': initialRating,
      'category': category,
      'town': town,
      'services': services,
      'createdBy': createdBy,
      'createdAt': createdAt.toUtc(),
      'profileImage': profileImage,
    };
  }

  factory ServiceProviderModel.fromMap(String id, Map<String, dynamic> data) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    // Handle 'services' which can be a List or a String (comma separated)
    List<String> parseServices(dynamic servicesData) {
      if (servicesData == null) return [];
      if (servicesData is List) return List<String>.from(servicesData);
      if (servicesData is String) {
        // Handle "Stonemasonry / Plastering / Slab Casting" or comma separated
        return servicesData.split(RegExp(r'[/,]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
      return [];
    }

    return ServiceProviderModel(
      id: id,
      name: data['name'] ?? data['Name'] ?? 'Unknown',
      contactNumber: (data['contactNumber'] ?? data['Phone Number'] ?? '').toString(),
      email: data['email'] ?? data['Email'] ?? '',
      yearsOfExperience: parseInt(data['yearsOfExperience'] ?? data['Experience Years']),
      initialRating: parseDouble(data['initialRating'] ?? data['Feedback Stars'] ?? data['feedbackStars']),
      category: data['category'] ?? data['Category'],
      town: data['town'] ?? data['Town'] ?? 'Unknown Town',
      services: parseServices(data['services'] ?? data['Services']),
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      profileImage: data['profileImage'] ?? data['Profile Image'],
    );
  }
}
