import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // دالة تسجيل الدخول - تعتمد كلياً على Firebase Auth
  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  // دالة تسجيل طبيب جديد - تحفظ البيانات في Firestore مباشرة
  Future<UserCredential> registerDoctor(String name, String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // حفظ بيانات الطبيب في Firestore في مجموعة 'doctors'
      await _db.collection('doctors').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'name': name,
        'email': email,
        'role': 'doctor',
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // الحصول على دور المستخدم (طبيب أو مريض) من Firestore
  Future<String?> getUserRole(String uid) async {
    // نبحث أولاً في مجموعة الأطباء
    DocumentSnapshot doc = await _db.collection('doctors').doc(uid).get();
    if (doc.exists) return 'doctor';
    
    // ثم نبحث في مجموعة المرضى
    DocumentSnapshot patientDoc = await _db.collection('patients').doc(uid).get();
    if (patientDoc.exists) return 'patient';
    
    return null;
  }

  // الحصول على بيانات الطبيب كاملة من Firestore
  Future<DocumentSnapshot> getDoctorData(String uid) {
    return _db.collection('doctors').doc(uid).get();
  }

  // الحصول على بيانات المريض كاملة من Firestore
  Future<DocumentSnapshot> getPatientData(String uid) {
    return _db.collection('patients').doc(uid).get();
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // مراقبة حالة المستخدم الحالية (Stream)
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
