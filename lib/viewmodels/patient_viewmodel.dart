import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';

class PatientViewModel extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = false;
  String? _errorMessage;

  /// Stream لمتابعة المرضى من Firestore
  Stream<List<Patient>> get patientsStream {
    return _db.collection('patients').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Patient.fromFirestore(doc);
      }).toList();
    });
  }

  /// Getters
  List<Patient> get patients => _patients;
  Patient? get selectedPatient => _selectedPatient;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// اختيار مريض
  void selectPatient(Patient patient) {
    _selectedPatient = patient;
    notifyListeners();
  }

  /// إضافة مريض جديد
  Future<void> addPatient(String name, String email, String doctorUid) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      DocumentReference docRef = _db.collection('patients').doc();

      await docRef.set({
        'name': name,
        'email': email,
        'doctorId': doctorUid,
        'feedback': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = "Failed to add patient: $e";
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// إضافة Feedback لمريض
  Future<void> addFeedback(String feedbackText) async {
    if (_selectedPatient == null || feedbackText.isEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _db.collection('patients').doc(_selectedPatient!.uid).update({
        'feedback': FieldValue.arrayUnion([feedbackText]),
      });

      /// تحديث البيانات محلياً
      List<String> updatedFeedback = List.from(_selectedPatient!.feedback)
        ..add(feedbackText);

      _selectedPatient = Patient(
        uid: _selectedPatient!.uid,
        id: _selectedPatient!.id,
        name: _selectedPatient!.name,
        email: _selectedPatient!.email,
        age: _selectedPatient!.age,
        heartRate: _selectedPatient!.heartRate,
        bloodPressure: _selectedPatient!.bloodPressure,
        emgStatus: _selectedPatient!.emgStatus,
        feedback: updatedFeedback,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = "Failed to add feedback: $e";
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
