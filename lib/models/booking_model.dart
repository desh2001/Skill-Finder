import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String? id;
  final String providerId;
  final String providerName;
  final String providerCategory;
  final String providerImage;
  final String customerId;
  final String customerName;
  final DateTime date;
  final String time;
  final String address;
  final String description;
  final String? jobImageUrl;
  final String status;
  final DateTime createdAt;

  BookingModel({
    this.id,
    required this.providerId,
    required this.providerName,
    required this.providerCategory,
    required this.providerImage,
    required this.customerId,
    required this.customerName,
    required this.date,
    required this.time,
    required this.address,
    required this.description,
    this.jobImageUrl,
    this.status = 'Pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'providerId': providerId,
      'providerName': providerName,
      'providerCategory': providerCategory,
      'providerImage': providerImage,
      'customerId': customerId,
      'customerName': customerName,
      'date': Timestamp.fromDate(date),
      'time': time,
      'address': address,
      'description': description,
      'jobImageUrl': jobImageUrl,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingModel(
      id: id,
      providerId: map['providerId'] ?? '',
      providerName: map['providerName'] ?? '',
      providerCategory: map['providerCategory'] ?? '',
      providerImage: map['providerImage'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      date: map['date'] is Timestamp ? (map['date'] as Timestamp).toDate() : DateTime.now(),
      time: map['time'] ?? '',
      address: map['address'] ?? '',
      description: map['description'] ?? '',
      jobImageUrl: map['jobImageUrl'],
      status: map['status'] ?? 'Pending',
      createdAt: map['createdAt'] is Timestamp ? (map['createdAt'] as Timestamp).toDate() : DateTime.now(),
    );
  }
}
