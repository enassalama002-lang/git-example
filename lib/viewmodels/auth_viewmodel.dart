import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';
import '../models/patient_model.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  Doctor? _currentDoctor;
  Patient? _currentPatient;
  bool _isLoading = false;
  String? _errorMessage;
  String? _role;

  AuthViewModel() {
    // مراقبة حالة تسجيل الدخول لحظياً
    _authService.authStateChanges.listen((user) async {
      _user = user;
      if (user != null) {
        await _fetchUserData(user.uid);
      } else {
        _currentDoctor = null;
        _currentPatient = null;
        _role = null;
        notifyListeners();
      }
    });
  }

  // Getters
  User? get user => _user;
  Doctor? get currentDoctor => _currentDoctor;
  Patient? get currentPatient => _currentPatient;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get role => _role;

  bool get isDoctor => _role == 'doctor';
  bool get isPatient => _role == 'patient';
  bool get isAuthenticated => _user != null;

  // جلب بيانات المستخدم الحالية من Firestore
  Future<void> _fetchUserData(String uid) async {
    try {
      _role = await _authService.getUserRole(uid);
      
      if (_role == 'doctor') {
        DocumentSnapshot doc = await _authService.getDoctorData(uid);
        _currentDoctor = Doctor.fromFirestore(doc);
        _currentPatient = null;
      } else if (_role == 'patient') {
        DocumentSnapshot doc = await _authService.getPatientData(uid);
        _currentPatient = Patient.fromFirestore(doc);
        _currentDoctor = null;
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = "Error fetching user data: ${e.toString()}";
      notifyListeners();
    }
  }

  // تسجيل الدخول الحقيقي عبر Firebase
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = "Login failed: ${e.toString()}";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // تسجيل طبيب جديد في Firestore مباشرة
  Future<bool> registerDoctor(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.registerDoctor(name, email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = "Registration failed: ${e.toString()}";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await _authService.signOut();
  }
}
