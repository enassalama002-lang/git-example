import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String uid;
  final String name;
  final String email;
  final List<String> feedback;

  Patient({
    required this.uid,
    required this.name,
    required this.email,
    this.feedback = const [],
  });

  factory Patient.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Patient(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      feedback: List<String>.from(data['feedback'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'feedback': feedback,
      'role': 'patient',
    };
  }
}
