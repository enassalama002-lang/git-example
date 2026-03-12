import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String uid;
  final String id;
  final String name;
  final String email;
  final int age;
  final int heartRate;
  final String bloodPressure;
  final String emgStatus;
  final List<String> feedback;

  Patient({
    required this.uid,
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.heartRate,
    required this.bloodPressure,
    required this.emgStatus,
    this.feedback = const [],
  });

  factory Patient.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return Patient(
      uid: doc.id,
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      age: data['age'] ?? 0,
      heartRate: data['heartRate'] ?? 0,
      bloodPressure: data['bloodPressure'] ?? '',
      emgStatus: data['emgStatus'] ?? 'Normal',
      feedback: List<String>.from(data['feedback'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'age': age,
      'heartRate': heartRate,
      'bloodPressure': bloodPressure,
      'emgStatus': emgStatus,
      'feedback': feedback,
      'role': 'patient',
    };
  }
}

// قائمة مؤقتة للتجربة داخل التطبيق
List<Patient> demoPatients = [];
