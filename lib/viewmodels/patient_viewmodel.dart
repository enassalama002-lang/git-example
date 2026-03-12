import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient_model.dart';
import '../services/firebase_service.dart';

class PatientViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseService.firestore;
  List<Patient> _patients = [];
  Patient? _selectedPatient;
  bool _isLoading = false;
  String? _errorMessage;

  List<Patient> get patients => _patients;
  Patient? get selectedPatient => _selectedPatient;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  PatientViewModel() {
    _listenToPatients();
  }

  void _listenToPatients() {
    _firestore.collection('patients').snapshots().listen((snapshot) {
      _patients = snapshot.docs.map((doc) => Patient.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  void selectPatient(Patient patient) {
    _selectedPatient = patient;
    notifyListeners();
  }

  Future<void> addPatient(Patient patient) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _firestore.collection('patients').doc(patient.uid).set(patient.toFirestore());
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addFeedback(String feedbackText) async {
    if (_selectedPatient == null || feedbackText.isEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Get the current feedback list, add new feedback, and update Firestore
      List<String> updatedFeedback = List<String>.from(_selectedPatient!.feedback);
      updatedFeedback.add(feedbackText);

      await _firestore.collection('patients').doc(_selectedPatient!.uid).update({
        'feedback': updatedFeedback,
      });

      // Update the local selected patient object
      _selectedPatient = Patient(
        uid: _selectedPatient!.uid,
        name: _selectedPatient!.name,
        email: _selectedPatient!.email,
        feedback: updatedFeedback,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void refreshPatients() {
    // Firestore listener handles refreshing automatically
  }
}
