import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/doctor_model.dart';
import '../models/patient_model.dart'; // ستحتاج لتعديل هذا لاحقًا ليتوافق مع Firestore
import '../services/auth_service.dart';
import '../services/firebase_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _firebaseUser;
  Doctor? _currentDoctor;
  Patient? _currentPatient; // ستحتاج لتعديل هذا لاحقًا
  bool _isLoading = false;
  String? _errorMessage;

  AuthViewModel() {
    _authService.user.listen((user) {
      _firebaseUser = user;
      if (user != null) {
        _checkUserRole(user.uid);
      } else {
        _currentDoctor = null;
        _currentPatient = null;
        notifyListeners();
      }
    });
  }

  User? get firebaseUser => _firebaseUser;
  Doctor? get currentDoctor => _currentDoctor;
  Patient? get currentPatient => _currentPatient;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isDoctor => _currentDoctor != null;
  bool get isPatient => _currentPatient != null; // ستحتاج لتعديل هذا لاحقًا
  bool get isAuthenticated => _firebaseUser != null;

  Future<void> _checkUserRole(String uid) async {
    try {
      DocumentSnapshot docSnapshot =
          await FirebaseService.firestore.collection('doctors').doc(uid).get();
      if (docSnapshot.exists) {
        _currentDoctor = Doctor.fromFirestore(docSnapshot);
        _currentPatient = null;
      } else {
        // هنا يمكنك التحقق مما إذا كان المستخدم مريضًا
        // حاليًا، نفترض أنه إذا لم يكن طبيبًا، فهو مريض (أو لا يملك دورًا محددًا بعد)
        // ستحتاج لتعديل هذا الجزء ليتناسب مع نموذج المريض الخاص بك في Firestore
        _currentDoctor = null;
        _currentPatient = Patient(
            uid: uid,
            name: _firebaseUser!.displayName ?? 'Patient',
            email: _firebaseUser!.email ?? ''); // مثال مؤقت
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signInWithEmailAndPassword(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = "An unexpected error occurred: ${e.toString()}";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerDoctor(
      String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.registerDoctor(name, email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = "An unexpected error occurred: ${e.toString()}";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authService.signOut();
    _currentDoctor = null;
    _currentPatient = null;
    _isLoading = false;
    notifyListeners();
  }
}
