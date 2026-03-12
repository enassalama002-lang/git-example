import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // تسجيل الدخول باستخدام البريد الإلكتروني وكلمة المرور
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw e;
    }
  }

  // تسجيل طبيب جديد
  Future<UserCredential?> registerDoctor(String name, String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // حفظ بيانات الطبيب في Firestore
      await _firestore.collection('doctors').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'role': 'doctor',
      });
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw e;
    }
  }

  // تسجيل خروج
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  // الحصول على حالة المستخدم الحالية
  Stream<User?> get user => _firebaseAuth.authStateChanges();
}
