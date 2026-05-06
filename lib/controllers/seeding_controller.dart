import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/web.dart';

class SeedingController {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> seedProviders() async {
    final List<Map<String, dynamic>> sampleProviders = [
      // Carpenters
      {
        'name': 'John Doe',
        'contactNumber': '0771234567',
        'email': 'john.carpenter@example.com',
        'yearsOfExperience': 5,
        'initialRating': 5,
        'category': 'carpenters',
        'profileImage': 'assets/images/carpenter.png',
      },
      {
        'name': 'Saman Kumara',
        'contactNumber': '0712233445',
        'email': 'saman.k@example.com',
        'yearsOfExperience': 10,
        'initialRating': 4,
        'category': 'carpenters',
        'profileImage': 'assets/images/carpenter.png',
      },
      // Electricians
      {
        'name': 'Mike Spark',
        'contactNumber': '0779876543',
        'email': 'mike.electric@example.com',
        'yearsOfExperience': 3,
        'initialRating': 4,
        'category': 'electricians',
        'profileImage': 'assets/images/electrician.png',
      },
      // Plumbers
      {
        'name': 'Wasantha Perera',
        'contactNumber': '0715566778',
        'email': 'wasantha.p@example.com',
        'yearsOfExperience': 8,
        'initialRating': 5,
        'category': 'plumbers',
        'profileImage': 'assets/images/plumber.png',
      },
      // Masons
      {
        'name': 'Kamal Silva',
        'contactNumber': '0751122334',
        'email': 'kamal.m@example.com',
        'yearsOfExperience': 12,
        'initialRating': 4,
        'category': 'masons',
        'profileImage': 'assets/images/mason.png',
      },
      // Gardeners
      {
        'name': 'Sunil Perera',
        'contactNumber': '0723344556',
        'email': 'sunil.g@example.com',
        'yearsOfExperience': 6,
        'initialRating': 5,
        'category': 'gardeners',
        'profileImage': 'assets/images/gardner.png',
      },
      // Painters
      {
        'name': 'Amara Dias',
        'contactNumber': '0774455667',
        'email': 'amara.p@example.com',
        'yearsOfExperience': 4,
        'initialRating': 4,
        'category': 'painters',
        'profileImage': 'assets/images/painter.png',
      },
    ];

    final currentUser = _auth.currentUser;
    final uid = currentUser?.uid ?? 'unknown';

    final DocumentReference counterRef =
        _firestore.collection('metadata').doc('providerCounter');

    try {
      await _firestore.runTransaction((transaction) async {
        final DocumentSnapshot counterSnapshot =
            await transaction.get(counterRef);

        int currentLastId = 0;
        if (counterSnapshot.exists && counterSnapshot.data() != null) {
          final data = counterSnapshot.data() as Map<String, dynamic>;
          currentLastId = data['lastId'] as int? ?? 0;
        }

        for (var i = 0; i < sampleProviders.length; i++) {
          final int nextId = currentLastId + i + 1;

          // Format as I0001, I0002, I0003, ...
          final String formattedId = 'I${nextId.toString().padLeft(4, '0')}';

          final Map<String, dynamic> providerData =
              Map<String, dynamic>.from(sampleProviders[i]);

          providerData['providerId'] = formattedId;
          providerData['createdBy'] = uid;
          providerData['createdAt'] = FieldValue.serverTimestamp();

          final DocumentReference newProviderRef =
              _firestore.collection('serviceProviders').doc(formattedId);
          transaction.set(newProviderRef, providerData);
        }

        // Update counter to the last used ID
        transaction.set(
          counterRef,
          {'lastId': currentLastId + sampleProviders.length},
          SetOptions(merge: true),
        );
      });

      Logger().i('Seeding successful. ${sampleProviders.length} providers added.');
    } catch (e) {
      Logger().e('Error seeding data: $e');
    }
  }
}
