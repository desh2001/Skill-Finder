import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/web.dart';

class ServiceProviderController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Creates a new service provider with a unique IXXXX document ID.
  Future<bool> createAndSaveProvider({
    required String name,
    required String contactNumber,
    required String email,
    required int yearsOfExperience,
    required double initialRating, // Changed to double
    required String? category,
    String town = 'Unknown', // Added default
    List<String> services = const [], // Added default
    String? profileImage, // Optional profile image
  }) async {
    try {
      // Assign default profile image based on category if none provided
      if (profileImage == null || profileImage.isEmpty) {
        switch (category?.toLowerCase()) {
          case 'painters':
            profileImage = 'assets/images/painter.png';
            break;
          case 'masons':
            profileImage = 'assets/images/mason.png';
            break;
          case 'gardeners':
            profileImage = 'assets/images/gardner.png';
            break;
          case 'plumbers':
            profileImage = 'assets/images/plumber.png';
            break;
          case 'electricians':
            profileImage = 'assets/images/electrician.png';
            break;
          case 'carpenters':
            profileImage = 'assets/images/carpenter.png';
            break;
          default:
            profileImage = 'assets/images/profile_icon.png';
        }
      }

      final DocumentReference counterRef =
          _firestore.collection('metadata').doc('providerCounter');

      String formattedId = '';
      await _firestore.runTransaction((transaction) async {
        final DocumentSnapshot counterSnapshot =
            await transaction.get(counterRef);

        int nextId = 1;
        int currentCounterLastId = 0;
        
        if (counterSnapshot.exists && counterSnapshot.data() != null) {
          final data = counterSnapshot.data() as Map<String, dynamic>;
          currentCounterLastId = data['lastId'] as int? ?? 0;
        }

        // Automatic sync logic
        final querySnapshot = await _firestore.collection('serviceProviders').get();
        int maxFoundId = 0;
        for (var doc in querySnapshot.docs) {
          final idStr = doc.id;
          if (idStr.startsWith('I')) {
            final numPart = int.tryParse(idStr.substring(1));
            if (numPart != null && numPart > maxFoundId) {
              maxFoundId = numPart;
            }
          }
        }

        int actualLastId = currentCounterLastId > maxFoundId ? currentCounterLastId : maxFoundId;
        nextId = actualLastId + 1;
        formattedId = 'I${nextId.toString().padLeft(4, '0')}';

        final Map<String, dynamic> providerData = {
          'providerId': formattedId,
          'name': name,
          'contactNumber': contactNumber,
          'email': email,
          'category': category?.toLowerCase(),
          'yearsOfExperience': yearsOfExperience,
          'initialRating': initialRating, // Saves as double
          'town': town,
          'services': services,
          'profileImage': profileImage, // Save profile image
          'createdAt': FieldValue.serverTimestamp(),
        };

        final DocumentReference newProviderRef =
            _firestore.collection('serviceProviders').doc(formattedId);
        transaction.set(newProviderRef, providerData);

        transaction.set(
          counterRef,
          {'lastId': nextId},
          SetOptions(merge: true),
        );
      });

      Logger().i('Provider saved successfully. ID: $formattedId');
      return true;
    } catch (e) {
      Logger().e('Error saving provider: $e');
      return false;
    }
  }

  Future<int> syncCounter() async {
    try {
      final querySnapshot = await _firestore.collection('serviceProviders').get();
      int maxId = 0;
      for (var doc in querySnapshot.docs) {
        final idStr = doc.id;
        if (idStr.startsWith('I')) {
          final numPart = int.tryParse(idStr.substring(1));
          if (numPart != null && numPart > maxId) {
            maxId = numPart;
          }
        }
      }
      await _firestore.collection('metadata').doc('providerCounter').set(
        {'lastId': maxId},
        SetOptions(merge: true),
      );
      return maxId;
    } catch (e) {
      return -1;
    }
  }
}